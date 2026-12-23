from fastapi import FastAPI
from db import get_conn

app = FastAPI(title="ShopAssist API")

@app.get("/health")
def health():
    with get_conn() as conn:
        ext = conn.execute(
            "SELECT extversion FROM pg_extension WHERE extname = 'vector'"
        ).fetchone()
        orders = conn.execute("SELECT count(*) AS n FROM orders").fetchone()
    return {"status": "ok", "pgvector": ext["extversion"], "orders": orders["n"]}