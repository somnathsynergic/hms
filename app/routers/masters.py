from typing import Literal

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..security import CurrentUser, current_user, tenant_id

router = APIRouter(tags=["masters"])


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


# ---------------- Tenant ----------------
class TenantIn(BaseModel):
    name: str = Field(min_length=2, max_length=150)
    tenant_type: str = "HOSPITAL"
    address: str | None = None
    phone: str | None = None
    email: str | None = None
    is_active: bool = True
    issues_ip_number: bool = False      # we run the whole hospital, so IP numbers are ours


@router.get("/tenants")
def list_tenants(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return rows(db, "SELECT * FROM md_tenant ORDER BY name")


@router.get("/tenants/{id}")
def get_tenant(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return one(db, "SELECT * FROM md_tenant WHERE id=:i", i=id) or _nf()


@router.post("/tenants", status_code=201)
def add_tenant(b: TenantIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    r = one(db, """INSERT INTO md_tenant(code,name,tenant_type,address,phone,email,is_active,issues_ip_number,created_by,updated_by)
        VALUES (""" + gen("TNT", "seq_tenant_code") + """,:name,:tenant_type,:address,:phone,:email,:is_active,:issues_ip_number,:u,:u) RETURNING *""",
            u=u.user_id, **b.model_dump())
    commit(db)
    return r


@router.put("/tenants/{id}")
def edit_tenant(id: int, b: TenantIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    r = one(db, """UPDATE md_tenant SET name=:name,tenant_type=:tenant_type,address=:address,
        phone=:phone,email=:email,is_active=:is_active,issues_ip_number=:issues_ip_number,updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""",
            id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r or _nf()


def _nf():
    raise HTTPException(404, "Not found")


# ---------------- Department ----------------
class DeptIn(BaseModel):
    name: str = Field(min_length=2, max_length=150)
    description: str | None = None
    is_active: bool = True


@router.get("/departments")
def list_depts(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, "SELECT * FROM md_department WHERE tenant_id=:t ORDER BY name", t=t)


@router.get("/departments/{id}")
def get_dept(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return one(db, "SELECT * FROM md_department WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()


@router.post("/departments", status_code=201)
def add_dept(b: DeptIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    r = one(db, """INSERT INTO md_department(tenant_id,code,name,description,is_active,created_by,updated_by)
        VALUES (:t,""" + gen("DEP", "seq_department_code") + """,:name,:description,:is_active,:u,:u) RETURNING *""", t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return r


@router.put("/departments/{id}")
def edit_dept(id: int, b: DeptIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
              u: CurrentUser = Depends(current_user)):
    r = one(db, """UPDATE md_department SET name=:name,description=:description,is_active=:is_active,
        updated_by=:u,updated_at=now() WHERE id=:id AND tenant_id=:t RETURNING *""", id=id, t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return r or _nf()


# ---------------- Lookups ----------------
# ---------------- Payment Category master ----------------
class PaymentCategoryIn(BaseModel):
    name: str = Field(min_length=2, max_length=60)
    description: str | None = None
    sort_order: int = Field(default=0, ge=0, le=999)
    is_active: bool = True


@router.get("/payment-categories")
def payment_categories(active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return rows(db, "SELECT c.*, (SELECT count(*) FROM md_scheme s WHERE s.payment_category_id=c.id) AS schemes_count FROM md_payment_category c "
                    + ("WHERE c.is_active " if active_only else "") + "ORDER BY c.sort_order, c.id")


@router.get("/payment-categories/{id}")
def get_payment_category(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return one(db, "SELECT * FROM md_payment_category WHERE id=:i", i=id) or _nf()


@router.post("/payment-categories", status_code=201)
def add_payment_category(b: PaymentCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    r = one(db, """INSERT INTO md_payment_category(code,name,description,sort_order,is_active,created_by,updated_by)
        VALUES (""" + gen("PCT", "seq_payment_category_code") + """,trim(:name),:description,:sort_order,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


@router.put("/payment-categories/{id}")
def edit_payment_category(id: int, b: PaymentCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    one(db, "SELECT 1 x FROM md_payment_category WHERE id=:i", i=id) or _nf()
    if not b.is_active and one(db, "SELECT 1 x FROM md_scheme WHERE payment_category_id=:i AND is_active LIMIT 1", i=id):
        raise HTTPException(400, "Deactivate this category's schemes first")
    r = one(db, """UPDATE md_payment_category SET name=trim(:name),description=:description,sort_order=:sort_order,is_active=:is_active,
        updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


# ---------------- Scheme master ----------------
class SchemeIn(BaseModel):
    payment_category_id: int
    name: str = Field(min_length=2, max_length=100)
    description: str | None = None
    is_active: bool = True


SCHEME_SQL = """SELECT s.*, c.name AS payment_category_name FROM md_scheme s
  JOIN md_payment_category c ON c.id=s.payment_category_id"""


@router.get("/schemes")
def schemes(payment_category_id: int | None = None, active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    w = [x for x in ("s.payment_category_id=:c" if payment_category_id else "", "s.is_active" if active_only else "") if x]
    return rows(db, SCHEME_SQL + (" WHERE " + " AND ".join(w) if w else "") + " ORDER BY c.sort_order, s.name", c=payment_category_id)


@router.get("/schemes/{id}")
def get_scheme(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return one(db, SCHEME_SQL + " WHERE s.id=:i", i=id) or _nf()


def _scheme_cat_ok(db, cat_id):
    if not one(db, "SELECT 1 x FROM md_payment_category WHERE id=:i AND is_active", i=cat_id):
        raise HTTPException(400, "Payment category is inactive or invalid")


@router.post("/schemes", status_code=201)
def add_scheme(b: SchemeIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    _scheme_cat_ok(db, b.payment_category_id)
    r = one(db, """INSERT INTO md_scheme(code,payment_category_id,name,description,is_active,created_by,updated_by)
        VALUES (""" + gen("SCH", "seq_scheme_code") + """,:payment_category_id,trim(:name),:description,:is_active,:u,:u) RETURNING id""", u=u.user_id, **b.model_dump())
    commit(db)
    return get_scheme(r["id"], db)


@router.put("/schemes/{id}")
def edit_scheme(id: int, b: SchemeIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    cur = one(db, "SELECT payment_category_id FROM md_scheme WHERE id=:i", i=id) or _nf()
    if b.payment_category_id != cur["payment_category_id"]:
        if one(db, "SELECT 1 x FROM td_patient_insurance WHERE scheme_id=:i LIMIT 1", i=id):
            raise HTTPException(400, "Scheme is used by patients; its category cannot be changed")
        _scheme_cat_ok(db, b.payment_category_id)
    one(db, """UPDATE md_scheme SET payment_category_id=:payment_category_id,name=trim(:name),description=:description,is_active=:is_active,
        updated_by=:u,updated_at=now() WHERE id=:id RETURNING id""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return get_scheme(id, db)


# ---------------- Medical Staff Category master ----------------
class StaffCategoryIn(BaseModel):
    name: str = Field(min_length=2, max_length=60)
    code_prefix: str = Field(pattern=r"^[A-Za-z]{2,4}$", description="Prefix for staff codes, e.g. DR")
    description: str | None = None
    sort_order: int = Field(default=0, ge=0, le=999)
    is_active: bool = True


@router.get("/staff-categories")
def staff_categories(active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return rows(db, "SELECT c.*, (SELECT count(*) FROM md_designation d WHERE d.staff_category_id=c.id) AS designations_count, "
                    "(SELECT count(*) FROM md_employee e WHERE e.staff_category_id=c.id) AS employees_count FROM md_staff_category c "
                    + ("WHERE c.is_active " if active_only else "") + "ORDER BY c.sort_order, c.id")


@router.get("/staff-categories/{id}")
def get_staff_category(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return one(db, "SELECT * FROM md_staff_category WHERE id=:i", i=id) or _nf()


@router.post("/staff-categories", status_code=201)
def add_staff_category(b: StaffCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    r = one(db, """INSERT INTO md_staff_category(code,name,code_prefix,description,sort_order,is_active,created_by,updated_by)
        VALUES (""" + gen("MSC", "seq_staff_category_code") + """,trim(:name),upper(:code_prefix),:description,:sort_order,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


@router.put("/staff-categories/{id}")
def edit_staff_category(id: int, b: StaffCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    cur = one(db, "SELECT code_prefix FROM md_staff_category WHERE id=:i", i=id) or _nf()
    if b.code_prefix.upper() != cur["code_prefix"] and one(db, "SELECT 1 x FROM md_employee WHERE staff_category_id=:i LIMIT 1", i=id):
        raise HTTPException(400, "Staff code prefix cannot be changed once employees exist in this category")
    if not b.is_active and one(db, "SELECT 1 x FROM md_designation WHERE staff_category_id=:i AND is_active LIMIT 1", i=id):
        raise HTTPException(400, "Deactivate this category's designations first")
    r = one(db, """UPDATE md_staff_category SET name=trim(:name),code_prefix=upper(:code_prefix),description=:description,sort_order=:sort_order,is_active=:is_active,
        updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


# ---------------- Bed Category master ----------------
class BedCategoryIn(BaseModel):
    name: str = Field(min_length=2, max_length=50)
    description: str | None = None
    sort_order: int = Field(default=0, ge=0, le=999)
    is_active: bool = True


@router.get("/bed-categories")
def bed_categories(active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return rows(db, "SELECT c.*, (SELECT count(*) FROM md_bed b WHERE b.bed_category_id=c.id) AS beds_count FROM md_bed_category c "
                    + ("WHERE c.is_active " if active_only else "") + "ORDER BY c.sort_order, c.id")


@router.get("/bed-categories/{id}")
def get_bed_category(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return one(db, "SELECT * FROM md_bed_category WHERE id=:i", i=id) or _nf()


@router.post("/bed-categories", status_code=201)
def add_bed_category(b: BedCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    r = one(db, """INSERT INTO md_bed_category(code,name,description,sort_order,is_active,created_by,updated_by)
        VALUES (""" + gen("BCT", "seq_bed_category_code") + """,trim(:name),:description,:sort_order,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


@router.put("/bed-categories/{id}")
def edit_bed_category(id: int, b: BedCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    one(db, "SELECT 1 x FROM md_bed_category WHERE id=:i", i=id) or _nf()
    if not b.is_active and one(db, "SELECT 1 x FROM md_bed WHERE bed_category_id=:i AND is_active LIMIT 1", i=id):
        raise HTTPException(400, "Category is in use by beds and cannot be deactivated")
    r = one(db, """UPDATE md_bed_category SET name=trim(:name),description=:description,sort_order=:sort_order,
        is_active=:is_active,updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


# ---------------- Bed Status master ----------------
class BedStatusIn(BaseModel):
    name: str = Field(min_length=2, max_length=30)
    description: str | None = None
    color: str = Field(default="slate", pattern=r"^(green|red|amber|blue|slate)$")
    is_default: bool = False
    is_active: bool = True


@router.get("/bed-statuses")
def bed_statuses(active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return rows(db, "SELECT s.*, (SELECT count(*) FROM md_bed b WHERE b.bed_status_id=s.id) AS beds_count FROM md_bed_status s "
                    + ("WHERE s.is_active " if active_only else "") + "ORDER BY s.id")


@router.get("/bed-statuses/{id}")
def get_bed_status(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return one(db, "SELECT * FROM md_bed_status WHERE id=:i", i=id) or _nf()


def _status_rules(db, b: BedStatusIn, cur: dict | None):
    if b.is_default and b.name.strip().lower() == "occupied":
        raise HTTPException(400, "Occupied cannot be the default status")
    if b.is_default and not b.is_active:
        raise HTTPException(400, "The default status must be active")
    if cur:
        if cur["is_system"] and (b.name.strip().lower() != cur["name"].lower() or not b.is_active):
            raise HTTPException(400, f"'{cur['name']}' is a system status and cannot be renamed or deactivated")
        if cur["is_default"] and not b.is_default:
            raise HTTPException(400, "Pick another status as default instead of unsetting this one")
        if not b.is_active and one(db, "SELECT 1 x FROM md_bed WHERE bed_status_id=:i AND is_active LIMIT 1", i=cur["id"]):
            raise HTTPException(400, "Status is in use by beds and cannot be deactivated")


@router.post("/bed-statuses", status_code=201)
def add_bed_status(b: BedStatusIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    _status_rules(db, b, None)
    if b.is_default:
        db.execute(text("UPDATE md_bed_status SET is_default=FALSE"))
    r = one(db, """INSERT INTO md_bed_status(code,name,description,color,is_default,is_active,created_by,updated_by)
        VALUES (""" + gen("BST", "seq_bed_status_code") + """,trim(:name),:description,:color,:is_default,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


@router.put("/bed-statuses/{id}")
def edit_bed_status(id: int, b: BedStatusIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    cur = one(db, "SELECT * FROM md_bed_status WHERE id=:i", i=id) or _nf()
    _status_rules(db, b, cur)
    if b.is_default:
        db.execute(text("UPDATE md_bed_status SET is_default=FALSE WHERE id<>:i"), dict(i=id))
    r = one(db, """UPDATE md_bed_status SET name=trim(:name),description=:description,color=:color,is_default=:is_default,
        is_active=:is_active,updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


# ---------------- Ward ----------------
class WardIn(BaseModel):
    department_id: int
    name: str = Field(min_length=2, max_length=150)
    ward_type: Literal["ITU", "General", "Executive"]
    is_active: bool = True


WARD_SQL = """SELECT w.*, d.name AS department_name,
  (SELECT count(*) FROM md_bed b WHERE b.ward_id=w.id AND b.is_active) AS bed_count
  FROM md_ward w JOIN md_department d ON d.id=w.department_id WHERE w.tenant_id=:t"""


def _check_dept(db, t, dept_id):
    if not one(db, "SELECT 1 x FROM md_department WHERE id=:d AND tenant_id=:t AND is_active", d=dept_id, t=t):
        raise HTTPException(400, "Department does not belong to this tenant or is inactive")


@router.get("/wards")
def list_wards(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, WARD_SQL + " ORDER BY w.name", t=t)


@router.get("/wards/{id}")
def get_ward(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return one(db, WARD_SQL + " AND w.id=:i", t=t, i=id) or _nf()


@router.post("/wards", status_code=201)
def add_ward(b: WardIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    _check_dept(db, t, b.department_id)
    r = one(db, """INSERT INTO md_ward(tenant_id,department_id,code,name,ward_type,is_active,created_by,updated_by)
        VALUES (:t,:department_id,""" + gen("WRD", "seq_ward_code") + """,:name,:ward_type,:is_active,:u,:u) RETURNING id""", t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return get_ward(r["id"], t, db)


@router.put("/wards/{id}")
def edit_ward(id: int, b: WardIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
              u: CurrentUser = Depends(current_user)):
    _check_dept(db, t, b.department_id)
    r = one(db, """UPDATE md_ward SET department_id=:department_id,name=:name,ward_type=:ward_type,
        is_active=:is_active,updated_by=:u,updated_at=now() WHERE id=:id AND tenant_id=:t RETURNING id""",
            id=id, t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return get_ward(id, t, db) if r else _nf()


# ---------------- Bed ----------------
class BedIn(BaseModel):
    ward_id: int
    bed_no: str = Field(min_length=1, max_length=20, pattern=r"^[A-Za-z0-9\-/ ]+$")
    bed_category_id: int
    bed_status_id: int | None = None   # defaults to Vacant
    remarks: str | None = None
    is_active: bool = True


BED_SQL = """SELECT b.*, w.name AS ward_name, w.code AS ward_code, c.name AS category_name, s.name AS status_name, s.color AS status_color
  FROM md_bed b JOIN md_ward w ON w.id=b.ward_id JOIN md_bed_category c ON c.id=b.bed_category_id
  JOIN md_bed_status s ON s.id=b.bed_status_id WHERE b.tenant_id=:t"""


@router.get("/beds")
def list_beds(ward_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    sql = BED_SQL + (" AND b.ward_id=:w" if ward_id else "") + " ORDER BY w.name, b.bed_no"
    return rows(db, sql, t=t, w=ward_id)


@router.get("/beds/{id}")
def get_bed(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return one(db, BED_SQL + " AND b.id=:i", t=t, i=id) or _nf()


def _bed_checks(db, t, b: BedIn):
    w = one(db, "SELECT 1 x FROM md_ward WHERE id=:w AND tenant_id=:t AND is_active", w=b.ward_id, t=t)
    if not w:
        raise HTTPException(400, "Ward not found for this tenant or inactive")


def _not_occupied(db, status_id: int):
    if one(db, "SELECT 1 x FROM md_bed_status WHERE id=:i AND name='Occupied'", i=status_id):
        raise HTTPException(400, "A bed becomes occupied only when it is allotted to an admission")


@router.post("/beds", status_code=201)
def add_bed(b: BedIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
            u: CurrentUser = Depends(current_user)):
    _bed_checks(db, t, b)
    sid = b.bed_status_id or one(db, "SELECT id FROM md_bed_status WHERE is_default AND is_active")["id"]
    _not_occupied(db, sid)
    if not one(db, "SELECT 1 x FROM md_bed_status WHERE id=:i AND is_active", i=sid):
        raise HTTPException(400, "Bed status is inactive or invalid")
    if not one(db, "SELECT 1 x FROM md_bed_category WHERE id=:i AND is_active", i=b.bed_category_id):
        raise HTTPException(400, "Bed category is inactive or invalid")
    r = one(db, """INSERT INTO md_bed(tenant_id,ward_id,bed_no,bed_category_id,bed_status_id,remarks,is_active,created_by,updated_by)
        VALUES (:t,:ward_id,upper(trim(:bed_no)),:bed_category_id,:sid,:remarks,:is_active,:u,:u) RETURNING id""",
            t=t, sid=sid, u=u.user_id, **b.model_dump(exclude={"bed_status_id"}))
    commit(db)
    return get_bed(r["id"], t, db)


@router.put("/beds/{id}")
def edit_bed(id: int, b: BedIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    cur = one(db, "SELECT bed_status_id FROM md_bed WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    _bed_checks(db, t, b)
    held = one(db, "SELECT b.ward_id, b.bed_status_id FROM md_bed b JOIN td_bed_history h ON h.bed_id=b.id AND h.to_at IS NULL WHERE b.id=:i", i=id)
    if held and (not b.is_active or b.ward_id != held["ward_id"] or (b.bed_status_id or held["bed_status_id"]) != held["bed_status_id"]):
        raise HTTPException(409, "A patient is in this bed. Transfer or discharge them under Admissions first")
    if b.bed_status_id and b.bed_status_id != cur["bed_status_id"] and not one(db, "SELECT 1 x FROM md_bed_status WHERE id=:i AND is_active", i=b.bed_status_id):
        raise HTTPException(400, "Bed status is inactive or invalid")
    changed = bool(b.bed_status_id) and b.bed_status_id != cur["bed_status_id"]
    if changed:
        _not_occupied(db, b.bed_status_id)
        db.execute(text("UPDATE md_bed SET status_since=now(), status_note=NULL WHERE id=:i"), dict(i=id))
    r = one(db, """UPDATE md_bed SET ward_id=:ward_id,bed_no=upper(trim(:bed_no)),bed_category_id=:bed_category_id,
        bed_status_id=:sid,remarks=:remarks,is_active=:is_active,updated_by=:u,updated_at=now()
        WHERE id=:id AND tenant_id=:t RETURNING id""",
            id=id, t=t, sid=b.bed_status_id or cur["bed_status_id"], u=u.user_id,
            **b.model_dump(exclude={"bed_status_id"}))
    commit(db)
    return get_bed(id, t, db)
