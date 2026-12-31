"""Package master and rate card. Both are per hospital and dated; two entries for the same thing cannot overlap."""
from datetime import date

from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...shared.db_helpers import _nf, commit, one, rows
from ...shared.security import CurrentUser
from .models import PackageIn, RateIn


# what makes two entries "the same thing", so their dates must not overlap
SAME = {
    "md_package": "payer_type=:payer_type AND lower(code)=lower(:code)",
    "md_rate": "charge_type=:charge_type AND ward_type IS NOT DISTINCT FROM :ward_type AND lower(coalesce(name,''))=lower(coalesce(:name,''))",
}


STATUS = """CASE WHEN NOT is_active THEN 'Inactive' WHEN effective_from > :today THEN 'Upcoming'
    WHEN effective_to < :today THEN 'Ended' ELSE 'Current' END AS status"""


def _list(db, table, t, order):
    return rows(db, f"SELECT *, {STATUS} FROM {table} WHERE tenant_id=:t ORDER BY {order}", t=t, today=date.today())


def _get(db, table, row_id, t):
    return one(db, f"SELECT *, {STATUS} FROM {table} WHERE id=:i AND tenant_id=:t", i=row_id, t=t, today=date.today()) or _nf()


def _save(db, table, data: dict, t, user, row_id=None):
    if row_id:
        _get(db, table, row_id, t)
    if data["is_active"]:
        clash = one(db, f"""SELECT effective_from, effective_to FROM {table} WHERE tenant_id=:t AND is_active AND id<>:id
            AND {SAME[table]} AND effective_from <= COALESCE(CAST(:effective_to AS date), 'infinity')
            AND COALESCE(effective_to, 'infinity') >= :effective_from LIMIT 1""", **data, t=t, id=row_id or 0)
        if clash:
            until = clash["effective_to"].strftime("%d-%m-%Y") if clash["effective_to"] else "no end date"
            raise HTTPException(409, f"An entry already covers these dates ({clash['effective_from']:%d-%m-%Y} to {until}). "
                                     "Set its end date first")
    if row_id:
        sets = ",".join(f"{k}=:{k}" for k in data)
        one(db, f"UPDATE {table} SET {sets},updated_by=:u,updated_at=now() WHERE id=:id RETURNING id", **data, u=user, id=row_id)
    else:
        cols = ",".join(data)
        values = ",".join(f":{k}" for k in data)
        row_id = one(db, f"INSERT INTO {table}(tenant_id,{cols},created_by,updated_by) VALUES (:t,{values},:u,:u) RETURNING id",
                     **data, t=t, u=user)["id"]
    commit(db)
    return _get(db, table, row_id, t)


# ---------------- Package ----------------
def list_packages(t: int, db: Session):
    return _list(db, "md_package", t, "name, payer_type, effective_from DESC")


def get_package(id: int, t: int, db: Session):
    return _get(db, "md_package", id, t)


def _package(b: PackageIn) -> dict:
    return dict(b.model_dump(), code=b.code.upper())


def add_package(b: PackageIn, t: int, db: Session, u: CurrentUser):
    return _save(db, "md_package", _package(b), t, u.user_id)


def edit_package(id: int, b: PackageIn, t: int, db: Session, u: CurrentUser):
    return _save(db, "md_package", _package(b), t, u.user_id, id)


# ---------------- Rate card ----------------
def list_rates(t: int, db: Session):
    return _list(db, "md_rate", t, "charge_type, ward_type, name, effective_from DESC")


def get_rate(id: int, t: int, db: Session):
    return _get(db, "md_rate", id, t)


def add_rate(b: RateIn, t: int, db: Session, u: CurrentUser):
    return _save(db, "md_rate", b.model_dump(), t, u.user_id)


def edit_rate(id: int, b: RateIn, t: int, db: Session, u: CurrentUser):
    return _save(db, "md_rate", b.model_dump(), t, u.user_id, id)
