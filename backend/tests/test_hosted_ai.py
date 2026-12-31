import asyncio
import json

import httpx
import pytest
from fastapi.testclient import TestClient

from backend.app.ai_limits import RateLimiter
from backend.app.hosted_ai import (
    AiFailure, Decision, HostedRequest, OpenAIProvider, candidates, get_provider,
    validate_decision,
)
from backend.app.main import app

A24 = "anbessa_gtfs_10466290"
KRK = "minibus_gtfs_15912956"
REQUEST = {
    "fromStopId": "node/7080440208", "toStopId": "node/7080440203",
    "routeIds": [A24, KRK], "preference": "cheapest", "consent": True,
}


class StubProvider:
    def __init__(self):
        self.calls = []
        self.decision = Decision(routeId=A24, rationale="lowest_fare")

    async def recommend(self, options, preference):
        self.calls.append((options, preference))
        return self.decision


@pytest.fixture
def hosted(monkeypatch):
    provider = StubProvider()
    monkeypatch.setattr(RateLimiter, "allow", lambda self, key: True)
    app.dependency_overrides[get_provider] = lambda: provider
    with TestClient(app) as client:
        yield client, provider
    app.dependency_overrides.pop(get_provider, None)


def test_valid_request_uses_authoritative_fares_and_station_groups(hosted):
    client, provider = hosted
    response = client.post("/ai/suggestion", json=REQUEST)
    assert response.status_code == 200
    assert response.json()["routeId"] == A24
    assert response.json()["source"] == "hosted"
    assert "ETB 20" in response.json()["reason"]
    options, preference = provider.calls[0]
    assert preference == "cheapest"
    assert [o["fareEtb"] for o in options] == [20, 30]
    assert [o["type"] for o in options] == ["anbessa", "minibus"]
    assert all(o["stopCount"] >= 2 for o in options)


@pytest.mark.parametrize("changes", [
    {"consent": False}, {"consent": None}, {"routeIds": []},
    {"routeIds": ["invented"]}, {"routeIds": [A24, A24]},
    {"fromStopId": REQUEST["toStopId"], "toStopId": REQUEST["fromStopId"]},
    {"fromStopId": "missing"}, {"fareEtb": 1},
])
def test_reject_invalid_or_invented_input(hosted, changes):
    client, provider = hosted
    assert client.post("/ai/suggestion", json={**REQUEST, **changes}).status_code == 422
    assert not provider.calls


@pytest.mark.parametrize("decision", [
    Decision(routeId="invented", rationale="lowest_fare"),
    Decision(routeId=KRK, rationale="lowest_fare"),
    Decision(routeId=KRK, rationale="available_option"),
])
def test_reject_invalid_model_decision(hosted, decision):
    client, provider = hosted
    provider.decision = decision
    assert client.post("/ai/suggestion", json=REQUEST).status_code == 502


def test_missing_fares_are_not_invented():
    options = [{"routeId": "r", "name": "Route", "stopCount": 2, "fareEtb": None}]
    with pytest.raises(AiFailure):
        validate_decision(Decision(routeId="r", rationale="lowest_fare"), options, "cheapest")


@pytest.mark.parametrize("status,body,expected", [
    (429, {}, "provider_rate_limited"),
    (503, {}, "provider_unavailable"),
    (200, {"status": "completed", "output": []}, "invalid_provider_response"),
    (200, {"status": "completed", "output": [{"type": "message", "content": [
        {"type": "output_text", "text": '{"routeId":"invented","rationale":"lowest_fare","fareEtb":1}'}
    ]}]}, "invalid_provider_response"),
])
def test_openai_errors_and_malformed_responses(monkeypatch, status, body, expected):
    monkeypatch.setenv("OPENAI_API_KEY", "test-key")
    monkeypatch.setenv("OPENAI_MODEL", "test-model")
    original = httpx.AsyncClient
    def transport(request):
        assert request.headers["Authorization"] == "Bearer test-key"
        payload = json.loads(request.content)
        assert payload["store"] is False
        assert payload["text"]["format"]["strict"] is True
        return httpx.Response(status, json=body)
    monkeypatch.setattr(httpx, "AsyncClient", lambda **kw: original(
        transport=httpx.MockTransport(transport), **kw))
    with pytest.raises(AiFailure) as error:
        asyncio.run(OpenAIProvider().recommend(candidates(HostedRequest(**REQUEST)), "cheapest"))
    assert error.value.code == expected


def test_openai_valid_response(monkeypatch):
    monkeypatch.setenv("OPENAI_API_KEY", "test-key")
    monkeypatch.setenv("OPENAI_MODEL", "test-model")
    original = httpx.AsyncClient
    def transport(request):
        payload = json.loads(request.content)
        assert "test-key" not in request.content.decode()
        assert "node/" not in payload["input"]
        return httpx.Response(200, json={"status": "completed", "output": [
            {"type": "message", "content": [{"type": "output_text",
             "text": json.dumps({"routeId": KRK, "rationale": "lowest_fare"})}]}]})
    monkeypatch.setattr(httpx, "AsyncClient", lambda **kw: original(
        transport=httpx.MockTransport(transport), **kw))
    result = asyncio.run(OpenAIProvider().recommend(candidates(HostedRequest(**REQUEST)), "cheapest"))
    assert result.routeId == KRK


def test_timeout_and_missing_configuration(monkeypatch):
    options = candidates(HostedRequest(**REQUEST))
    monkeypatch.delenv("OPENAI_API_KEY", raising=False)
    with pytest.raises(AiFailure) as error:
        asyncio.run(OpenAIProvider().recommend(options, "cheapest"))
    assert error.value.code == "provider_unavailable"
    monkeypatch.setenv("OPENAI_API_KEY", "test-key")
    monkeypatch.setenv("OPENAI_MODEL", "test-model")
    original = httpx.AsyncClient
    def timeout(request):
        raise httpx.ReadTimeout("timeout", request=request)
    monkeypatch.setattr(httpx, "AsyncClient", lambda **kw: original(
        transport=httpx.MockTransport(timeout), **kw))
    with pytest.raises(AiFailure) as error:
        asyncio.run(OpenAIProvider().recommend(options, "cheapest"))
    assert error.value.code == "provider_timeout"


@pytest.mark.parametrize("missing", ["OPENAI_API_KEY", "OPENAI_MODEL"])
def test_each_required_openai_setting_is_checked(monkeypatch, missing):
    monkeypatch.setenv("OPENAI_API_KEY", "test-key")
    monkeypatch.setenv("OPENAI_MODEL", "test-model")
    monkeypatch.delenv(missing, raising=False)
    with pytest.raises(AiFailure) as error:
        asyncio.run(OpenAIProvider().recommend(candidates(HostedRequest(**REQUEST)), "cheapest"))
    assert error.value.code == "provider_unavailable"


def test_request_size_and_rate_limits(hosted, monkeypatch):
    client, provider = hosted
    assert client.post("/ai/suggestion", content=b"x" * 8193).status_code == 413
    monkeypatch.setattr(RateLimiter, "allow", lambda self, key: False)
    assert client.post("/ai/suggestion", json=REQUEST).status_code == 429
    assert not provider.calls


def test_limiter_window():
    limiter = RateLimiter(limit=2)
    assert limiter.allow("a")
    assert limiter.allow("a")
    assert not limiter.allow("a")
    assert limiter.allow("b")
