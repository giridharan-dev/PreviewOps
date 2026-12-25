import os
from contextlib import asynccontextmanager

import psycopg
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

def db():
    return psycopg.connect(os.environ["DATABASE_URL"], connect_timeout=3)

@asynccontextmanager
async def lifespan(app):
    with db() as conn:
        conn.execute("CREATE TABLE IF NOT EXISTS notes (id SERIAL PRIMARY KEY, text TEXT NOT NULL)")
    yield

app = FastAPI(lifespan=lifespan, title="My Preview")

class Note(BaseModel):
    text: str

@app.get("/health")
def health():
    try:
        with db() as conn:
            conn.execute("SELECT 1")
    except Exception:
        raise HTTPException(503, "database unavailable")
    return {"status": "ok"}

@app.get("/notes")
def list_notes():
    with db() as conn:
        rows = conn.execute("SELECT id, text FROM notes ORDER BY id").fetchall()
    return [{"id": r[0], "text": r[1]} for r in rows]

@app.post("/notes", status_code=201)
def add_note(note: Note):
    with db() as conn:
        row = conn.execute("INSERT INTO notes (text) VALUES (%s) RETURNING id", (note.text,)).fetchone()
    return {"id": row[0], "text": note.text}
