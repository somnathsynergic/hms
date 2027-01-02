"""Small database helpers used by every module."""
from fastapi import HTTPException
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError


def rows(db, sql, **p):
    return [dict(r._mapping) for r in db.execute(text(sql), p)]


def one(db, sql, **p):
    r = db.execute(text(sql), p).first()
    return dict(r._mapping) if r else None


def commit(db):
    try:
        db.commit()
    except IntegrityError as e:
        db.rollback()
        msg = str(e.orig)
        if "unique" in msg.lower() or "duplicate" in msg.lower():
            raise HTTPException(409, "A record with this code / number already exists")
        raise HTTPException(400, "Invalid reference or value")


def gen(prefix: str, seq: str, width: int = 4) -> str:
    """SQL expression producing the next auto-generated code, e.g. TNT-0002."""
    return f"'{prefix}-' || lpad(nextval('{seq}')::text, {width}, '0')"


def _nf():
    raise HTTPException(404, "Not found")
