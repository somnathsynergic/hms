"""Product master and its classification masters: unit, category, subcategory, group."""
import json
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field, ValidationError
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..security import CurrentUser, current_user
from .inventory import Trimmed
from .masters import _nf, commit, gen, one, rows

router = APIRouter(tags=["product masters"])


def _ref(db, table, ref_id, current, label):
    """A referenced row must exist, and must be active unless the record already points to it."""
    r = one(db, f"SELECT is_active FROM {table} WHERE id=:i", i=ref_id)
    if not r or (not r["is_active"] and ref_id != current):
        raise HTTPException(400, f"{label} is inactive or invalid")


def _unique(db, table, name, row_id=0, parent=None, parent_id=None):
    where = f" AND {parent}=:p" if parent else ""
    if one(db, f"SELECT 1 x FROM {table} WHERE lower(name)=lower(:n) AND id<>:i{where}", n=name, i=row_id, p=parent_id):
        raise HTTPException(409, "A record with this name already exists")


def _insert(db, table, code_sql, data, user):
    r = one(db, f"INSERT INTO {table}(code,{','.join(data)},created_by,updated_by) "
                f"VALUES ({code_sql},{','.join(':' + k for k in data)},:u,:u) RETURNING id", u=user, **data)
    return r["id"]


def _update(db, table, row_id, data, user):
    one(db, f"UPDATE {table} SET {','.join(f'{k}=:{k}' for k in data)},updated_by=:u,updated_at=now() "
            "WHERE id=:id RETURNING id", id=row_id, u=user, **data)


# ---------------- Unit, Category, Subcategory, Group ----------------
class NameIn(Trimmed):
    name: str = Field(min_length=1, max_length=100)
    is_active: bool = True


class SubcategoryIn(NameIn):
    category_id: int


class GroupIn(NameIn):
    subcategory_id: int


def _simple_master(path, table, model, prefix, seq, list_sql, parent=None, child=None):
    """Register list / add / edit routes. parent = (column, table, label), child = (table, column)."""
    def save(db, b, user, row_id=0):
        cur = (one(db, f"SELECT * FROM {table} WHERE id=:i", i=row_id) or _nf()) if row_id else {}
        data = b.model_dump()
        if parent:
            col, parent_table, label = parent
            _ref(db, parent_table, data[col], cur.get(col), label)
            if cur and data[col] != cur[col]:
                used = [t for t in (child, ("md_product", "group_id" if table == "md_product_group" else "subcategory_id")) if t]
                if any(one(db, f"SELECT 1 x FROM {t} WHERE {c}=:i LIMIT 1", i=row_id) for t, c in used):
                    raise HTTPException(400, f"This record is in use, so its {label.lower()} cannot be changed")
        _unique(db, table, b.name, row_id, parent and parent[0], parent and data[parent[0]])
        if row_id:
            _update(db, table, row_id, data, user)
        else:
            row_id = _insert(db, table, gen(prefix, seq), data, user)
        commit(db)
        return one(db, f"SELECT * FROM {table} WHERE id=:i", i=row_id)

    def list_(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
        return rows(db, list_sql)

    def add(b: model, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
        return save(db, b, u.user_id)

    def edit(id: int, b: model, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
        return save(db, b, u.user_id, id)

    router.add_api_route(path, list_, methods=["GET"], name=f"list {table}")
    router.add_api_route(path, add, methods=["POST"], status_code=201, name=f"add {table}")
    router.add_api_route(path + "/{id}", edit, methods=["PUT"], name=f"edit {table}")


_simple_master("/units", "md_unit", NameIn, "UNT", "seq_unit_code", "SELECT * FROM md_unit ORDER BY name")
_simple_master("/categories", "md_category", NameIn, "CAT", "seq_category_code", "SELECT * FROM md_category ORDER BY name")
_simple_master("/subcategories", "md_subcategory", SubcategoryIn, "SCT", "seq_subcategory_code",
               "SELECT s.*, c.name AS category_name FROM md_subcategory s JOIN md_category c ON c.id=s.category_id ORDER BY c.name, s.name",
               parent=("category_id", "md_category", "Category"), child=("md_product_group", "subcategory_id"))
_simple_master("/product-groups", "md_product_group", GroupIn, "GRP", "seq_group_code",
               """SELECT g.*, s.name AS subcategory_name, s.category_id, c.name AS category_name FROM md_product_group g
                  JOIN md_subcategory s ON s.id=g.subcategory_id JOIN md_category c ON c.id=s.category_id ORDER BY c.name, s.name, g.name""",
               parent=("subcategory_id", "md_subcategory", "Subcategory"))


# ---------------- Product ----------------
class MedicineAttrs(Trimmed):
    generic_name: str | None = Field(default=None, max_length=255)
    strength: str = Field(min_length=1, max_length=50)
    dosage_form: Literal["", "Tablet", "Capsule", "Syrup", "Suspension", "Injection", "IV fluid", "Ointment", "Cream", "Drops", "Inhaler", "Powder", "Other"] = ""
    route: Literal["Oral", "IV", "IM", "SC", "Topical", "Inhalation", "Other", ""] = ""
    drug_schedule: Literal["None", "H", "H1", "X", "G", "Narcotic"] = "None"
    storage: Literal["Room temperature", "Cool place", "2-8 °C", "Frozen"] = "Room temperature"
    prescription_required: bool = False
    high_alert: bool = False


class InstrumentAttrs(Trimmed):
    model_number: str | None = Field(default=None, max_length=100)
    catalogue_number: str | None = Field(default=None, max_length=100)
    size_spec: str | None = Field(default=None, max_length=100)
    material: str | None = Field(default=None, max_length=100)
    usage: Literal["Reusable", "Single-use"] = "Reusable"
    sterilisation: Literal["Autoclave", "ETO", "Gamma", "Plasma", "Not applicable"] = "Not applicable"
    risk_class: Literal["A", "B", "C", "D", ""] = ""
    warranty_months: int | None = Field(default=None, ge=0, le=240)
    calibration_months: int | None = Field(default=None, ge=1, le=120)  # empty = no calibration
    serial_tracked: bool = False
    batch_tracked: bool = False
    implant: bool = False


ATTRS = {"medicine": MedicineAttrs, "instrument": InstrumentAttrs}


class Pack(Trimmed):
    name: str = Field(min_length=1, max_length=50)     # Strip, Box
    qty: float = Field(gt=1, le=1_000_000)             # base units in one pack


class ProductIn(Trimmed):
    product_type: Literal["medicine", "instrument"]
    name: str = Field(min_length=2, max_length=255)
    short_name: str | None = Field(default=None, max_length=100)
    manufacturer_id: int | None = None
    vendor_id: int | None = None
    category_id: int | None = None
    subcategory_id: int | None = None
    group_id: int | None = None
    unit_id: int | None = None
    pack_size: str = Field(min_length=1, max_length=50)
    hsn_code: str | None = Field(default=None, max_length=20)
    gst_rate: float = Field(ge=0, le=100)
    mrp: float | None = Field(default=None, ge=0, lt=1e12)
    reorder_level: int | None = Field(default=None, ge=0, le=1_000_000_000)
    barcode: str | None = Field(default=None, max_length=50)
    description: str | None = None
    attributes: dict = {}
    is_active: bool = True
    packs: list[Pack] = Field(default=[], max_length=5)


PRODUCT_SQL = """SELECT p.*, m.name AS manufacturer_name, v.name AS vendor_name, c.name AS category_name,
    s.name AS subcategory_name, g.name AS group_name, u.name AS unit_name
  FROM md_product p LEFT JOIN md_manufacturer m ON m.id=p.manufacturer_id LEFT JOIN md_vendor v ON v.id=p.vendor_id
  LEFT JOIN md_category c ON c.id=p.category_id LEFT JOIN md_subcategory s ON s.id=p.subcategory_id
  LEFT JOIN md_product_group g ON g.id=p.group_id LEFT JOIN md_unit u ON u.id=p.unit_id"""


@router.get("/products")
def list_products(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return rows(db, PRODUCT_SQL + " ORDER BY p.name, p.id")


def _save_product(db, b: ProductIn, user, row_id=0):
    cur = (one(db, "SELECT * FROM md_product WHERE id=:i", i=row_id) or _nf()) if row_id else {}
    if cur and b.product_type != cur["product_type"]:
        raise HTTPException(400, "Product type cannot be changed")
    try:
        attrs = ATTRS[b.product_type](**b.attributes)
    except ValidationError as e:
        raise HTTPException(400, "; ".join(f"{x['loc'][0]}: {x['msg']}" for x in e.errors()))
    d = {k: (None if v == "" else v) for k, v in b.model_dump(exclude={"attributes"}).items()}
    for table, key, label in (("md_manufacturer", "manufacturer_id", "Manufacturer"), ("md_category", "category_id", "Category"),
                              ("md_unit", "unit_id", "Unit")):
        if d[key]:
            _ref(db, table, d[key], cur.get(key), label)
    if b.vendor_id and b.vendor_id != cur.get("vendor_id") and not one(db, "SELECT 1 x FROM md_vendor WHERE id=:i AND status='Active'", i=b.vendor_id):
        raise HTTPException(400, "Vendor is inactive or invalid")
    if b.subcategory_id:
        _ref(db, "md_subcategory", b.subcategory_id, cur.get("subcategory_id"), "Subcategory")
        if not one(db, "SELECT 1 x FROM md_subcategory WHERE id=:i AND category_id=:c", i=b.subcategory_id, c=b.category_id):
            raise HTTPException(400, "Subcategory does not belong to the category")
    if b.group_id:
        _ref(db, "md_product_group", b.group_id, cur.get("group_id"), "Group")
        if not one(db, "SELECT 1 x FROM md_product_group WHERE id=:i AND subcategory_id=:s", i=b.group_id, s=b.subcategory_id):
            raise HTTPException(400, "Group does not belong to the subcategory")
    if d["barcode"] and one(db, "SELECT 1 x FROM md_product WHERE barcode=:b AND id<>:i", b=d["barcode"], i=row_id):
        raise HTTPException(409, "Another product has this barcode")
    d["attributes"] = json.dumps(attrs.model_dump())
    if len({p.name.lower() for p in b.packs}) != len(b.packs):
        raise HTTPException(400, "Two packs have the same name")
    d["packs"] = json.dumps([p.model_dump() for p in b.packs])
    if row_id:
        _update(db, "md_product", row_id, d, user)
    else:
        row_id = _insert(db, "md_product", gen("PRD", "seq_product_code"), d, user)
    commit(db)
    return one(db, PRODUCT_SQL + " WHERE p.id=:i", i=row_id)


@router.post("/products", status_code=201)
def add_product(b: ProductIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return _save_product(db, b, u.user_id)


@router.put("/products/{id}")
def edit_product(id: int, b: ProductIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return _save_product(db, b, u.user_id, id)
