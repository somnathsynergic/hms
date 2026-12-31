"""Document numbers such as ISS1/2627/00001: prefix / financial year / running number."""
from datetime import date

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..security import CurrentUser, current_user, tenant_id
from .inventory import Trimmed
from .masters import _nf, commit, one, rows

router = APIRouter(tags=["number series"])

MAX_LENGTH = 16      # GST limit for invoice numbers; used for every document
# document type: (name on screen, start of the default prefix)
DOC_TYPES = {
    "STOCK_IN": ("Stock in", "SIN"), "ISSUE": ("Issue", "ISS"), "DAMAGE": ("Damage", "DMG"), "RETURN": ("Return", "RET"),
    "INVOICE": ("Invoice", "INV"), "CREDIT_NOTE": ("Credit note", "CRN"), "DEBIT_NOTE": ("Debit note", "DBN"),
    "IP_ADMISSION": ("IP number", "IP"), "REQUISITION": ("Requisition", "REQ"), "COUNT": ("Stock count", "CNT"),
}


def fin_year(d: date) -> str:
    """April to March, e.g. 2627 for 1 April 2026 to 31 March 2027."""
    start = d.year if d.month >= 4 else d.year - 1
    return f"{start % 100:02d}{(start + 1) % 100:02d}"


def _series(db, t: int, doc_type: str) -> dict:
    """The hospital's series for a document type, created with a default prefix on first use."""
    find = "SELECT * FROM md_number_series WHERE tenant_id=:t AND doc_type=:d"
    found = one(db, find, t=t, d=doc_type)
    if found:
        return found
    base = f"{DOC_TYPES[doc_type][1]}{t}"
    for prefix in (base, *(f"{base}{c}" for c in "ABCDEFGH")):  # in case another series was renamed to the default
        one(db, """INSERT INTO md_number_series(tenant_id,doc_type,prefix) VALUES (:t,:d,:p)
            ON CONFLICT DO NOTHING RETURNING id""", t=t, d=doc_type, p=prefix[:8])
        found = one(db, find, t=t, d=doc_type)
        if found:
            return found
    raise HTTPException(409, f"Set a prefix for the {DOC_TYPES[doc_type][0].lower()} number series")


def _format(prefix: str, year: str, number: int, digits: int) -> str:
    return f"{prefix}/{year}/{number:0{digits}d}"


def next_number(db, t: int, doc_type: str, on: date | None = None) -> str:
    """Take the next number. It is part of the caller's transaction, so a failed save leaves no gap."""
    s, year = _series(db, t, doc_type), fin_year(on or date.today())
    n = one(db, """INSERT INTO td_number_counter(series_id,fin_year,last_no) VALUES (:s,:y,1)
        ON CONFLICT (series_id,fin_year) DO UPDATE SET last_no=td_number_counter.last_no+1 RETURNING last_no""",
            s=s["id"], y=year)["last_no"]
    number = _format(s["prefix"], year, n, s["digits"])
    if len(number) > MAX_LENGTH:
        raise HTTPException(409, f"The {DOC_TYPES[doc_type][0].lower()} number series has run out of digits for this year")
    return number


class SeriesIn(Trimmed):
    prefix: str = Field(min_length=1, max_length=8, pattern=r"^[A-Za-z0-9\-]+$")
    digits: int = Field(ge=3, le=8)


def _view(db, s: dict) -> dict:
    year = fin_year(date.today())
    used = one(db, "SELECT last_no FROM td_number_counter WHERE series_id=:s AND fin_year=:y", s=s["id"], y=year)
    issued = used["last_no"] if used else 0
    return dict(s, document=DOC_TYPES[s["doc_type"]][0], fin_year=f"20{year[:2]}-{year[2:]}", issued=issued,
                next_number=_format(s["prefix"], year, issued + 1, s["digits"]))


@router.get("/number-series")
def list_series(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    data = [_view(db, _series(db, t, d)) for d in DOC_TYPES]
    commit(db)
    return data


@router.put("/number-series/{id}")
def edit_series(id: int, b: SeriesIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                u: CurrentUser = Depends(current_user)):
    s = one(db, "SELECT * FROM md_number_series WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    prefix = b.prefix.upper()
    if (prefix, b.digits) != (s["prefix"], s["digits"]) and _view(db, s)["issued"]:
        raise HTTPException(409, "Numbers have already been issued this financial year, so this series cannot be changed until April")
    if len(_format(prefix, "0000", 1, b.digits)) > MAX_LENGTH:
        raise HTTPException(400, f"Prefix and digits together can be at most {MAX_LENGTH - 6} characters")
    if one(db, "SELECT 1 x FROM md_number_series WHERE upper(prefix)=:p AND id<>:i", p=prefix, i=id):
        raise HTTPException(409, "Another series already uses this prefix")
    r = one(db, "UPDATE md_number_series SET prefix=:p,digits=:d,updated_by=:u,updated_at=now() WHERE id=:i RETURNING *",
            p=prefix, d=b.digits, u=u.user_id, i=id)
    commit(db)
    return _view(db, r)
