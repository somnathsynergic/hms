"""Vendor and manufacturer masters (shared by all tenants)."""
from datetime import date
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..security import CurrentUser, current_user
from .masters import _nf, commit, gen, one, rows

router = APIRouter(tags=["inventory masters"])


class Trimmed(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)


def _unique_name(db, table, name, row_id=None):
    """Reject a duplicate name. An unchanged name is allowed, as imported data already has duplicates."""
    if row_id and one(db, f"SELECT 1 x FROM {table} WHERE id=:i AND lower(name)=lower(:n)", i=row_id, n=name):
        return
    if one(db, f"SELECT 1 x FROM {table} WHERE lower(name)=lower(:n) AND id<>:i", n=name, i=row_id or 0):
        raise HTTPException(409, "A record with this name already exists")


# ---------------- Manufacturer ----------------
class ManufacturerIn(Trimmed):
    name: str = Field(min_length=2, max_length=100)
    is_active: bool = True


@router.get("/manufacturers")
def list_manufacturers(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return rows(db, "SELECT * FROM md_manufacturer ORDER BY name, id")


@router.post("/manufacturers", status_code=201)
def add_manufacturer(b: ManufacturerIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    _unique_name(db, "md_manufacturer", b.name)
    r = one(db, """INSERT INTO md_manufacturer(code,name,is_active,created_by,updated_by)
        VALUES (""" + gen("MFR", "seq_manufacturer_code") + """,:name,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


@router.put("/manufacturers/{id}")
def edit_manufacturer(id: int, b: ManufacturerIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    _unique_name(db, "md_manufacturer", b.name, id)
    r = one(db, """UPDATE md_manufacturer SET name=:name,is_active=:is_active,updated_by=:u,updated_at=now()
        WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r or _nf()


# ---------------- Vendor ----------------
class ContactIn(Trimmed):
    contact_person: str = Field(min_length=1, max_length=100)
    designation: str | None = Field(default=None, max_length=100)
    phone_no: str = Field(min_length=6, max_length=20)
    email: str = Field(max_length=100, pattern=r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
    website: str | None = Field(default=None, max_length=150)
    is_primary: bool = False


class BankingIn(Trimmed):
    bank_name: str = Field(min_length=1, max_length=100)
    account_no: str = Field(min_length=1, max_length=30)
    ifsc_code: str = Field(min_length=1, max_length=11)
    branch_name: str | None = Field(default=None, max_length=100)
    payment_mode_pref: Literal["NEFT", "RTGS", "IMPS", "UPI", "Cheque"] = "NEFT"
    is_primary: bool = False


class VendorIn(Trimmed):
    name: str = Field(min_length=2, max_length=150)
    vendor_type_id: int
    status: Literal["Active", "Inactive"] = "Active"
    onboarding_date: date = Field(default_factory=date.today)
    reg_address_line1: str = Field(min_length=1, max_length=255)
    reg_address_line2: str | None = Field(default=None, max_length=255)
    reg_city: str = Field(min_length=1, max_length=100)
    reg_state: str = Field(min_length=1, max_length=100)
    reg_pincode: str = Field(min_length=1, max_length=10)
    reg_country: str = Field(default="India", min_length=1, max_length=100)
    billing_address_line1: str | None = Field(default=None, max_length=255)
    billing_city: str | None = Field(default=None, max_length=100)
    billing_state: str | None = Field(default=None, max_length=100)
    billing_pincode: str | None = Field(default=None, max_length=10)
    shipping_address_line1: str | None = Field(default=None, max_length=255)
    shipping_city: str | None = Field(default=None, max_length=100)
    shipping_state: str | None = Field(default=None, max_length=100)
    shipping_pincode: str | None = Field(default=None, max_length=10)
    gstin: str | None = Field(default=None, max_length=15)
    pan: str = Field(min_length=1, max_length=10)
    tan: str | None = Field(default=None, max_length=10)
    contacts: list[ContactIn] = []
    banking: list[BankingIn] = []


VENDOR_SQL = """SELECT v.*, t.name AS vendor_type_name FROM md_vendor v
  JOIN md_vendor_type t ON t.id=v.vendor_type_id"""


@router.get("/vendor-types")
def vendor_types(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return rows(db, "SELECT * FROM md_vendor_type ORDER BY id")


@router.get("/vendors")
def list_vendors(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return rows(db, VENDOR_SQL + " ORDER BY v.name, v.id")


@router.get("/vendors/{id}")
def get_vendor(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    v = one(db, VENDOR_SQL + " WHERE v.id=:i", i=id) or _nf()
    v["contacts"] = rows(db, "SELECT * FROM md_vendor_contact WHERE vendor_id=:i ORDER BY id", i=id)
    v["banking"] = rows(db, "SELECT * FROM md_vendor_banking WHERE vendor_id=:i ORDER BY id", i=id)
    return v


def _save_children(db, vendor_id, b: VendorIn):
    for table, items in (("md_vendor_contact", b.contacts), ("md_vendor_banking", b.banking)):
        db.execute(text(f"DELETE FROM {table} WHERE vendor_id=:v"), dict(v=vendor_id))
        for item in items:
            d = {**item.model_dump(), "vendor_id": vendor_id}
            db.execute(text(f"INSERT INTO {table}({','.join(d)}) VALUES ({','.join(':' + k for k in d)})"), d)


def _check_type(db, type_id):
    if not one(db, "SELECT 1 x FROM md_vendor_type WHERE id=:i AND is_active", i=type_id):
        raise HTTPException(400, "Vendor type is inactive or invalid")


def _values(b: VendorIn):
    # empty optional fields are stored as NULL
    return {k: (None if v == "" else v) for k, v in b.model_dump(exclude={"contacts", "banking"}).items()}


@router.post("/vendors", status_code=201)
def add_vendor(b: VendorIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    _check_type(db, b.vendor_type_id)
    _unique_name(db, "md_vendor", b.name)
    d = _values(b)
    r = one(db, f"""INSERT INTO md_vendor(code,{','.join(d)},created_by,updated_by)
        VALUES ({gen("VEN", "seq_vendor_code")},{','.join(':' + k for k in d)},:u,:u) RETURNING id""", u=u.user_id, **d)
    _save_children(db, r["id"], b)
    commit(db)
    return get_vendor(r["id"], db)


@router.put("/vendors/{id}")
def edit_vendor(id: int, b: VendorIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    cur = one(db, "SELECT vendor_type_id FROM md_vendor WHERE id=:i", i=id) or _nf()
    if b.vendor_type_id != cur["vendor_type_id"]:
        _check_type(db, b.vendor_type_id)
    _unique_name(db, "md_vendor", b.name, id)
    d = _values(b)
    one(db, f"""UPDATE md_vendor SET {','.join(f'{k}=:{k}' for k in d)},updated_by=:u,updated_at=now()
        WHERE id=:id RETURNING id""", id=id, u=u.user_id, **d)
    _save_children(db, id, b)
    commit(db)
    return get_vendor(id, db)
