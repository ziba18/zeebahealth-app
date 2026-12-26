"""Thirty people at the same moment, on one Wi-Fi: nobody is refused, and the database is never asked for too much."""
import os

os.environ.setdefault("SECRET_KEY", "test-secret-key-for-unit-tests-only-0123456789")
os.environ.setdefault("DATABASE_URL", "sqlite://")

from fastapi.testclient import TestClient  # noqa: E402

from app.database import pool_options  # noqa: E402
from app.main import app  # noqa: E402
from app.services import rate_limit  # noqa: E402

POOLER_LIMIT = 15  # Supabase session pooler, free plan: shared by Cloud Run and Render


def _statuses(path, calls):
    rate_limit._hits.clear()
    client = TestClient(app)
    # An empty body: refused as incomplete (422) before any work, but counted by the limit like a real call.
    seen = [client.post(path, json={}, headers={"X-Forwarded-For": "203.0.113.7, 10.0.0.1"}).status_code for _ in range(calls)]
    rate_limit._hits.clear()
    return seen


def test_thirty_people_can_sign_up_from_one_address_in_a_minute():
    # register, consent and one more try each
    assert 429 not in _statuses("/auth/register", 90)


def test_thirty_phones_can_renew_their_session_from_one_address():
    assert 429 not in _statuses("/auth/refresh", 60)


def test_a_flood_is_still_refused():
    assert _statuses("/auth/login", 160)[-1] == 429


def test_the_database_pool_leaves_room_for_the_second_server():
    options = pool_options("postgresql://u:p@host/db")
    assert options["pool_size"] + options["max_overflow"] <= POOLER_LIMIT - 5
