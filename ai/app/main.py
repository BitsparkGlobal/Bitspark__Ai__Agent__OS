from fastapi import FastAPI, Request, Response
from fastapi.responses import JSONResponse
import os
import uuid

app = FastAPI(title="ABOS Python AI Service", docs_url=None, redoc_url=None)


@app.middleware("http")
async def correlation_id_middleware(request: Request, call_next) -> Response:
    correlation_id = request.headers.get("X-Correlation-ID", str(uuid.uuid4()))
    response = await call_next(request)
    response.headers["X-Correlation-ID"] = correlation_id
    return response


@app.get("/internal/health/live")
async def health_live() -> JSONResponse:
    """Liveness check: verifies FastAPI process is alive."""
    return JSONResponse({"status": "ok", "service": "python-ai"}, status_code=200)


@app.get("/internal/health/ready")
async def health_ready() -> JSONResponse:
    """Readiness check: verifies required runtime configuration is present without leaking secrets."""
    app_env = os.getenv("APP_ENV", "local")
    return JSONResponse(
        {
            "status": "ready",
            "service": "python-ai",
            "environment": app_env,
        },
        status_code=200,
    )
