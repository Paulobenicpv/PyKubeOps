from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse, PlainTextResponse
import os

APP_NAME = os.getenv("APP_NAME", "k8s-python-starter")
APP_ENV  = os.getenv("APP_ENV", "dev")
VERSION  = os.getenv("APP_VERSION", "0.1.0")

app = FastAPI(title=APP_NAME, version=VERSION)

@app.get("/")
async def root():
    return {"app": APP_NAME, "env": APP_ENV, "version": VERSION, "status": "ok"}

@app.get("/healthz")
async def health():
    return {"status": "ok"}

@app.get("/livez")
async def live():
    return {"status": "alive"}

@app.get("/readyz")
async def ready():
    return {"status": "ready"}

@app.post("/echo")
async def echo(payload: dict):
    return {"received": payload}

from app.dbcheck import check_db
from app.deps import check_s3, check_dynamo
import os

S3_BUCKET = os.getenv("S3_BUCKET", "")
DYNAMO_TABLE = os.getenv("DYNAMO_TABLE", "")
ENABLE_READY_DB = os.getenv("ENABLE_READY_DB", "false").lower() == "true"
ENABLE_READY_S3 = os.getenv("ENABLE_READY_S3", "false").lower() == "true"
ENABLE_READY_DDB = os.getenv("ENABLE_READY_DDB", "false").lower() == "true"

@app.get("/readyz")
async def ready():
    ok_db = check_db() if ENABLE_READY_DB else True
    ok_s3 = check_s3(S3_BUCKET) if ENABLE_READY_S3 and S3_BUCKET else True
    ok_ddb = check_dynamo(DYNAMO_TABLE) if ENABLE_READY_DDB and DYNAMO_TABLE else True
    overall = ok_db and ok_s3 and ok_ddb
    return {"status": "ready" if overall else "degraded", "db": ok_db, "s3": ok_s3, "dynamo": ok_ddb}
