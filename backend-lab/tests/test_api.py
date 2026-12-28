import os
from pathlib import Path

LAB = Path(__file__).resolve().parents[1]
os.environ["HOSSEINI_LAB_MODE"] = "1"
os.environ["HOSSEINI_LAB_TOKEN"] = "test-token-" + "x" * 40
os.environ["HOSSEINI_LAB_DB_PATH"] = str(LAB / "data" / "api_test.sqlite3")

from fastapi.testclient import TestClient
from app.database import Base, engine
from app.main import app

Base.metadata.create_all(bind=engine)
client = TestClient(app)

def test_health_is_available():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["mode"] == "isolated"

def test_data_api_rejects_missing_token():
    assert client.get("/lab/status").status_code == 401

def test_data_api_accepts_lab_token_and_writes_test_data():
    headers = {"Authorization": "Bearer " + os.environ["HOSSEINI_LAB_TOKEN"]}
    response = client.post("/lab/smoke-records", json={"label": "synthetic-test"}, headers=headers)
    assert response.status_code == 200
    assert response.json()["label"] == "synthetic-test"
    listed = client.get("/lab/smoke-records", headers=headers)
    assert listed.status_code == 200
    assert any(item["label"] == "synthetic-test" for item in listed.json())
