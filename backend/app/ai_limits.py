"""Bound AI request bodies and per-client request rates."""
import time
from collections import OrderedDict, deque
from threading import Lock

from starlette.responses import JSONResponse


class RateLimiter:
    def __init__(self, limit=10, window=60, max_clients=4096):
        self.limit = limit
        self.window = window
        self.max_clients = max_clients
        self.clients = OrderedDict()
        self.lock = Lock()

    def allow(self, key):
        now = time.monotonic()
        with self.lock:
            if key not in self.clients:
                if len(self.clients) >= self.max_clients:
                    return False
                self.clients[key] = deque()
            entries = self.clients[key]
            while entries and entries[0] <= now - self.window:
                entries.popleft()
            if len(entries) >= self.limit:
                return False
            entries.append(now)
            self.clients.move_to_end(key)
            return True

    def prune(self):
        now = time.monotonic()
        with self.lock:
            for key in list(self.clients):
                entries = self.clients[key]
                if not entries or entries[-1] <= now - self.window:
                    del self.clients[key]


class AiRequestLimits:
    def __init__(self, app, max_bytes=8192):
        self.app = app
        self.max_bytes = max_bytes
        self.limiter = RateLimiter()

    async def __call__(self, scope, receive, send):
        if scope["type"] != "http" or scope["path"] != "/ai/suggestion" or scope["method"] != "POST":
            return await self.app(scope, receive, send)
        client = scope.get("client")
        self.limiter.prune()
        if not self.limiter.allow(client[0] if client else "unknown"):
            return await JSONResponse({"detail": {"code": "rate_limited",
                "message": "Too many requests. Try again later."}}, status_code=429,
                headers={"Retry-After": "60"})(scope, receive, send)
        body = bytearray()
        while True:
            message = await receive()
            if message["type"] == "http.disconnect":
                return
            body.extend(message.get("body", b""))
            if len(body) > self.max_bytes:
                return await JSONResponse({"detail": {"code": "request_too_large",
                    "message": "Request is too large."}}, status_code=413)(scope, receive, send)
            if not message.get("more_body", False):
                break
        delivered = False

        async def replay():
            nonlocal delivered
            if not delivered:
                delivered = True
                return {"type": "http.request", "body": bytes(body), "more_body": False}
            return await receive()

        await self.app(scope, replay, send)
