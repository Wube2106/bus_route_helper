"""Environment-specific HTTP configuration. No credentials are returned."""
import os
from urllib.parse import urlsplit


def cors_settings():
    environment = os.getenv("APP_ENVIRONMENT", "development")
    if environment not in ("development", "production"):
        raise ValueError("Invalid APP_ENVIRONMENT.")
    origins = [s.strip() for s in os.getenv("CORS_ALLOWED_ORIGINS", "").split(",") if s.strip()]
    for origin in origins:
        url = urlsplit(origin)
        if (url.scheme != "https" or not url.hostname or url.username or url.password
                or url.path or url.query or url.fragment or "*" in origin):
            raise ValueError("CORS origins must be explicit HTTPS origins.")
    local_regex = r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$"
    return origins, local_regex if environment == "development" else None