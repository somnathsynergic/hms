"""Package master and rate card. Both are per hospital and dated; two entries for the same thing cannot overlap."""
from datetime import date
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException
from pydantic import model_validator, Field
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..shared.db_helpers import _nf, commit, one, rows
from ..shared.models import Trimmed
from ..shared.security import CurrentUser, current_user, tenant_id


router = APIRouter(tags=["packages and rates"])


class Dated(Trimmed):
    amount: float = Field(gt=0, lt=1e12)
    effective_from: date
    effective_to: date | None = None          # empty = until further notice
    is_active: bool = True

    @model_validator(mode="after")
    def _dates(self):
        if self.effective_to and self.effective_to < self.effective_from:
            raise ValueError("Effective to cannot be before effective from")
        return self


class PackageIn(Dated):
    payer_type: Literal["Ayushman Bharat", "Medical insurance", "Direct cash"]
    code: str = Field(min_length=1, max_length=30)
    name: str = Field(min_length=2, max_length=200)
    upper_limit: float = Field(gt=0, lt=1e12)


class RateIn(Dated):
    charge_type: Literal["Day rate", "Test", "Procedure", "Equipment"]
    ward_type: Literal["ITU", "General", "Executive"] | None = None
    name: str | None = Field(default=None, max_length=200)
    unit: Literal["Per day", "Per hour", "Per test", "Per procedure"] | None = None

    @model_validator(mode="after")
    def _by_type(self):
        """A day rate is for a ward type; the others are for a named item. The unit follows the type."""
        if self.charge_type == "Day rate":
            if not self.ward_type:
                raise ValueError("Select the ward type for a day rate")
            self.name, self.unit = None, "Per day"
            return self
        self.ward_type = None
        if not self.name or len(self.name) < 2:
            raise ValueError("Enter the name of the test, procedure or equipment")
        if self.charge_type == "Equipment":
            if self.unit not in ("Per day", "Per hour"):
                raise ValueError("Equipment is charged per day or per hour")
        else:
            self.unit = "Per test" if self.charge_type == "Test" else "Per procedure"
        return self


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
@router.get("/packages")
def list_packages(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return _list(db, "md_package", t, "name, payer_type, effective_from DESC")


@router.get("/packages/{id}")
def get_package(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return _get(db, "md_package", id, t)


def _package(b: PackageIn) -> dict:
    return dict(b.model_dump(), code=b.code.upper())


@router.post("/packages", status_code=201)
def add_package(b: PackageIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return _save(db, "md_package", _package(b), t, u.user_id)


@router.put("/packages/{id}")
def edit_package(id: int, b: PackageIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return _save(db, "md_package", _package(b), t, u.user_id, id)


# ---------------- Rate card ----------------
@router.get("/rates")
def list_rates(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return _list(db, "md_rate", t, "charge_type, ward_type, name, effective_from DESC")


@router.get("/rates/{id}")
def get_rate(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return _get(db, "md_rate", id, t)


@router.post("/rates", status_code=201)
def add_rate(b: RateIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return _save(db, "md_rate", b.model_dump(), t, u.user_id)


@router.put("/rates/{id}")
def edit_rate(id: int, b: RateIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return _save(db, "md_rate", b.model_dump(), t, u.user_id, id)
