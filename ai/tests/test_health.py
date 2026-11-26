from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health_live():
    response = client.get("/internal/health/live")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "python-ai"}


def test_health_ready():
    response = client.get("/internal/health/ready", headers={"X-Correlation-ID": "test-corr-123"})
    assert response.status_code == 200
    assert response.json()["status"] == "ready"
    assert response.headers["X-Correlation-ID"] == "test-corr-123"
