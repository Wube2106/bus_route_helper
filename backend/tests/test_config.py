import pytest

from backend.app.config import cors_settings


def test_production_only_allows_explicit_https_origins(monkeypatch):
    monkeypatch.setenv("APP_ENVIRONMENT", "production")
    monkeypatch.setenv("CORS_ALLOWED_ORIGINS", "https://app.example.org")
    origins, pattern = cors_settings()
    assert origins == ["https://app.example.org"]
    assert pattern is None


@pytest.mark.parametrize("origin", ["*", "http://localhost", "https://example.org/path"])
def test_invalid_origins_rejected(monkeypatch, origin):
    monkeypatch.setenv("CORS_ALLOWED_ORIGINS", origin)
    with pytest.raises(ValueError):
        cors_settings()