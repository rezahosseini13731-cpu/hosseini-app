import os
import secrets
from fastapi import Depends, FastAPI, Header, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.orm import Session
from .database import Base, engine, get_db
from .models import SmokeRecord

TOKEN = os.environ.get("HOSSEINI_LAB_TOKEN", "")
if len(TOKEN) < 32:
    raise RuntimeError("Set HOSSEINI_LAB_TOKEN to a random value of at least 32 characters")

app = FastAPI(title="HOSSEINI Backend Lab", version="0.1.0", docs_url="/docs", redoc_url=None)

def require_lab_token(authorization: str | None = Header(default=None)):
    scheme, _, supplied = (authorization or "").partition(" ")
    if scheme.lower() != "bearer" or not secrets.compare_digest(supplied, TOKEN):
        raise HTTPException(status_code=401, detail="Valid lab bearer token required")

class SmokeCreate(BaseModel):
    label: str = Field(min_length=1, max_length=120)

@app.get("/health")
def health():
    return {"ok": True, "service": "hosseini-backend-lab", "mode": "isolated"}

@app.get("/lab/status", dependencies=[Depends(require_lab_token)])
def status(db: Session = Depends(get_db)):
    return {"database": "isolated-test", "records": len(db.scalars(select(SmokeRecord)).all())}

@app.post("/lab/smoke-records", dependencies=[Depends(require_lab_token)])
def create_smoke_record(payload: SmokeCreate, db: Session = Depends(get_db)):
    item = SmokeRecord(label=payload.label)
    db.add(item)
    db.commit()
    db.refresh(item)
    return {"id": item.id, "label": item.label}

@app.get("/lab/smoke-records", dependencies=[Depends(require_lab_token)])
def list_smoke_records(db: Session = Depends(get_db)):
    return [{"id": x.id, "label": x.label} for x in db.scalars(select(SmokeRecord).order_by(SmokeRecord.id)).all()]
