import os

import pytest
from fastapi import HTTPException

os.environ.setdefault("SECRET_KEY", "test-secret-key-for-unit-tests-only-0123456789")
os.environ.setdefault("DATABASE_URL", "sqlite://")

from app.routers import auth  # noqa: E402
from app.schemas.auth import SocialAuthRequest  # noqa: E402


def _call(monkeypatch, configured):
    """Signs in with Google while GOOGLE_WEB_CLIENT_ID is `configured`; returns the audiences checked."""
    seen = {}

    def verify(token, audiences, access_token):
        seen["audiences"] = audiences
        return {"email": "a@example.com"}

    monkeypatch.setattr(auth.settings, "google_web_client_id", configured)
    monkeypatch.setattr(auth, "verify_google_id_token", verify)
    monkeypatch.setattr(auth, "_issue_tokens_for_social_user", lambda db, email, name: "tokens")
    assert auth.login_with_google(SocialAuthRequest(id_token="t"), db=None) == "tokens"
    return seen["audiences"]


def test_one_web_client_id(monkeypatch):
    assert _call(monkeypatch, "old.apps.googleusercontent.com") == ["old.apps.googleusercontent.com"]


def test_old_and_new_web_client_ids_both_accepted(monkeypatch):
    assert _call(monkeypatch, " old.apps.googleusercontent.com , new.apps.googleusercontent.com,") == [
        "old.apps.googleusercontent.com",
        "new.apps.googleusercontent.com",
    ]


def test_unconfigured_is_a_500(monkeypatch):
    monkeypatch.setattr(auth.settings, "google_web_client_id", " , ")
    with pytest.raises(HTTPException) as e:
        auth.login_with_google(SocialAuthRequest(id_token="t"), db=None)
    assert e.value.status_code == 500
