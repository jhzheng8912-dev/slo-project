from fastapi import FastAPI
from prometheus_client import Counter, Histogram, generate_latest
from starlette.responses import Response
import time
import random

app = FastAPI()

# ─── Prometheus metrics ───────────────────────────
REQUEST_COUNT = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status_code", "job"]
)

REQUEST_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request duration",
    ["method", "endpoint"],
    buckets=[0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0]
)

# ─── Routes ───────────────────────────────────────
@app.get("/health")
def health():
    REQUEST_COUNT.labels(
        method="GET",
        endpoint="/health",
        status_code="200",
        job="your-api"
    ).inc()
    return {"status": "ok"}

@app.get("/api/v1/items")
def get_items():
    start = time.time()

    # 模擬隨機延遲（測試 latency SLI 用）
    time.sleep(random.uniform(0.01, 0.3))

    # 模擬 1% 錯誤率（測試 availability SLI 用）
    if random.random() < 0.01:
        REQUEST_COUNT.labels(
            method="GET",
            endpoint="/api/v1/items",
            status_code="500",
            job="your-api"
        ).inc()
        return Response(status_code=500)

    duration = time.time() - start
    REQUEST_LATENCY.labels(
        method="GET",
        endpoint="/api/v1/items"
    ).observe(duration)

    REQUEST_COUNT.labels(
        method="GET",
        endpoint="/api/v1/items",
        status_code="200",
        job="your-api"
    ).inc()

    return {"items": ["item1", "item2", "item3"]}

@app.get("/metrics")
def metrics():
    return Response(
        content=generate_latest(),
        media_type="text/plain"
    )
