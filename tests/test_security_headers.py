import pytest
from fastapi.testclient import TestClient

from app.main import SECURITY_HEADERS, app

client = TestClient(app)


@pytest.mark.parametrize(
    ("method", "path", "body"),
    [
        ("GET", "/health", None),
        ("GET", "/products", None),
        ("GET", "/openapi.json", None),
        ("POST", "/products", "not json"),
        ("GET", "/does-not-exist", None),
    ],
)
def test_security_headers_on_every_response(method: str, path: str, body: str | None) -> None:
    response = client.request(method, path, content=body)

    for name, value in SECURITY_HEADERS.items():
        assert response.headers[name] == value
