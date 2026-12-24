from fastapi.testclient import TestClient
from app.main import app

def test_health_fails_without_db(monkeypatch):
    monkeypatch.setenv("DATABASE_URL", "postgresql://x:x@127.0.0.1:1/x")
    assert TestClient(app).get("/health").status_code == 503
