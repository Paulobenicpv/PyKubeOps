import os
import psycopg
from contextlib import closing

DB_DSN = os.getenv("DB_DSN")  

def check_db() -> bool:
    dsn = DB_DSN
    if not dsn:
        return False
    try:
        with closing(psycopg.connect(dsn, connect_timeout=3)) as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1;")
                cur.fetchone()
        return True
    except Exception:
        return False
