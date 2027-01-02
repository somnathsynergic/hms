"""Number series screens. Taking the next number is in shared/numbering.py."""
from datetime import date

from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...config import constants
from ...shared.db_helpers import _nf, commit, one
from ...shared.numbering import _format, _series, fin_year
from ...shared.security import CurrentUser, opd_enabled
from .models import SeriesIn


def _view(db, s: dict) -> dict:
    year = fin_year(date.today())
    used = one(db, "SELECT last_no FROM td_number_counter WHERE series_id=:s AND fin_year=:y", s=s["id"], y=year)
    issued = used["last_no"] if used else 0
    return dict(s, document=constants.DOC_TYPES[s["doc_type"]][0], fin_year=f"20{year[:2]}-{year[2:]}", issued=issued,
                next_number=_format(s["prefix"], year, issued + 1, s["digits"]))


def list_series(t: int, db: Session):
    opd = opd_enabled(db, t)
    data = [_view(db, _series(db, t, d)) for d in constants.DOC_TYPES if opd or d != "OPD_VISIT"]
    commit(db)
    return data


def edit_series(id: int, b: SeriesIn, t: int, db: Session, u: CurrentUser):
    s = one(db, "SELECT * FROM md_number_series WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    prefix = b.prefix.upper()
    if (prefix, b.digits) != (s["prefix"], s["digits"]) and _view(db, s)["issued"]:
        raise HTTPException(409, "Numbers have already been issued this financial year, so this series cannot be changed until April")
    if len(_format(prefix, "0000", 1, b.digits)) > constants.MAX_DOCUMENT_NO_LENGTH:
        raise HTTPException(400, f"Prefix and digits together can be at most {constants.MAX_DOCUMENT_NO_LENGTH - 6} characters")
    if one(db, "SELECT 1 x FROM md_number_series WHERE upper(prefix)=:p AND id<>:i", p=prefix, i=id):
        raise HTTPException(409, "Another series already uses this prefix")
    r = one(db, "UPDATE md_number_series SET prefix=:p,digits=:d,updated_by=:u,updated_at=now() WHERE id=:i RETURNING *",
            p=prefix, d=b.digits, u=u.user_id, i=id)
    commit(db)
    return _view(db, r)
