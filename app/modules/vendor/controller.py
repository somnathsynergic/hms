"""Vendor and manufacturer masters (shared by all tenants)."""
from fastapi import HTTPException
from sqlalchemy import text
from sqlalchemy.orm import Session

from ...shared.db_helpers import _nf, commit, gen, one, rows
from ...shared.security import CurrentUser
from .models import ManufacturerIn, VendorIn


def _unique_name(db, table, name, row_id=None):
    """Reject a duplicate name. An unchanged name is allowed, as imported data already has duplicates."""
    if row_id and one(db, f"SELECT 1 x FROM {table} WHERE id=:i AND lower(name)=lower(:n)", i=row_id, n=name):
        return
    if one(db, f"SELECT 1 x FROM {table} WHERE lower(name)=lower(:n) AND id<>:i", n=name, i=row_id or 0):
        raise HTTPException(409, "A record with this name already exists")


def list_manufacturers(db: Session, _: CurrentUser = None):
    return rows(db, "SELECT * FROM md_manufacturer ORDER BY name, id")


def add_manufacturer(b: ManufacturerIn, db: Session, u: CurrentUser):
    _unique_name(db, "md_manufacturer", b.name)
    r = one(db, """INSERT INTO md_manufacturer(code,name,is_active,created_by,updated_by)
        VALUES (""" + gen("MFR", "seq_manufacturer_code") + """,:name,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


def edit_manufacturer(id: int, b: ManufacturerIn, db: Session, u: CurrentUser):
    _unique_name(db, "md_manufacturer", b.name, id)
    r = one(db, """UPDATE md_manufacturer SET name=:name,is_active=:is_active,updated_by=:u,updated_at=now()
        WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r or _nf()


VENDOR_SQL = """SELECT v.*, t.name AS vendor_type_name FROM md_vendor v
  JOIN md_vendor_type t ON t.id=v.vendor_type_id"""


def vendor_types(db: Session, _: CurrentUser = None):
    return rows(db, "SELECT * FROM md_vendor_type ORDER BY id")


def list_vendors(db: Session, _: CurrentUser = None):
    return rows(db, VENDOR_SQL + " ORDER BY v.name, v.id")


def get_vendor(id: int, db: Session, _: CurrentUser = None):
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


def add_vendor(b: VendorIn, db: Session, u: CurrentUser):
    _check_type(db, b.vendor_type_id)
    _unique_name(db, "md_vendor", b.name)
    d = _values(b)
    r = one(db, f"""INSERT INTO md_vendor(code,{','.join(d)},created_by,updated_by)
        VALUES ({gen("VEN", "seq_vendor_code")},{','.join(':' + k for k in d)},:u,:u) RETURNING id""", u=u.user_id, **d)
    _save_children(db, r["id"], b)
    commit(db)
    return get_vendor(r["id"], db)


def edit_vendor(id: int, b: VendorIn, db: Session, u: CurrentUser):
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
