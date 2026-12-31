"""Document numbers such as ISS1/2627/00001: prefix / financial year / running number."""
from datetime import date

from fastapi import HTTPException

from .db_helpers import one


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
