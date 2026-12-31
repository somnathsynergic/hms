import re

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field, field_validator
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..security import CurrentUser, current_user, tenant_id
from .masters import _nf, commit, gen, one, rows

router = APIRouter(tags=["hrms"])


# ---------------- Designation master ----------------
class DesignationIn(BaseModel):
    staff_category_id: int
    name: str = Field(min_length=2, max_length=100)
    is_active: bool = True


DSG_SQL = """SELECT d.*, c.name AS staff_category_name,
  (SELECT count(*) FROM md_employee e WHERE e.designation_id=d.id) AS employees_count
  FROM md_designation d JOIN md_staff_category c ON c.id=d.staff_category_id"""


@router.get("/designations")
def designations(staff_category_id: int | None = None, active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    w = [x for x in ("d.staff_category_id=:c" if staff_category_id else "", "d.is_active" if active_only else "") if x]
    return rows(db, DSG_SQL + (" WHERE " + " AND ".join(w) if w else "") + " ORDER BY c.sort_order, d.id", c=staff_category_id)


@router.get("/designations/{id}")
def get_designation(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return one(db, DSG_SQL + " WHERE d.id=:i", i=id) or _nf()


def _cat_ok(db, cid):
    if not one(db, "SELECT 1 x FROM md_staff_category WHERE id=:i AND is_active", i=cid):
        raise HTTPException(400, "Staff category is inactive or invalid")


@router.post("/designations", status_code=201)
def add_designation(b: DesignationIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    _cat_ok(db, b.staff_category_id)
    r = one(db, """INSERT INTO md_designation(code,staff_category_id,name,is_active,created_by,updated_by)
        VALUES (""" + gen("DSG", "seq_designation_code") + """,:staff_category_id,trim(:name),:is_active,:u,:u) RETURNING id""", u=u.user_id, **b.model_dump())
    commit(db)
    return get_designation(r["id"], db)


@router.put("/designations/{id}")
def edit_designation(id: int, b: DesignationIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    cur = one(db, "SELECT staff_category_id FROM md_designation WHERE id=:i", i=id) or _nf()
    used = one(db, "SELECT 1 x FROM md_employee WHERE designation_id=:i LIMIT 1", i=id)
    if b.staff_category_id != cur["staff_category_id"]:
        if used:
            raise HTTPException(400, "Designation is assigned to employees; its category cannot be changed")
        _cat_ok(db, b.staff_category_id)
    if not b.is_active and one(db, "SELECT 1 x FROM md_employee WHERE designation_id=:i AND status='Active' LIMIT 1", i=id):
        raise HTTPException(400, "Active employees hold this designation; it cannot be deactivated")
    one(db, """UPDATE md_designation SET staff_category_id=:staff_category_id,name=trim(:name),is_active=:is_active,updated_by=:u,updated_at=now()
        WHERE id=:id RETURNING id""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return get_designation(id, db)


# ---------------- Employee master ----------------
TITLES = ("Dr.", "Mr.", "Ms.", "Mrs.", "Sr.")


class EmployeeIn(BaseModel):
    staff_category_id: int
    title: str
    full_name: str = Field(min_length=2, max_length=150)
    designation_id: int
    mobile: str | None = None
    registration_no: str | None = Field(default=None, max_length=50)
    status: str = "Active"

    @field_validator("title")
    @classmethod
    def _t(cls, v):
        if v not in TITLES:
            raise ValueError("Title must be one of " + " / ".join(TITLES))
        return v

    @field_validator("status")
    @classmethod
    def _s(cls, v):
        if v not in ("Active", "Inactive"):
            raise ValueError("Status must be Active or Inactive")
        return v

    @field_validator("mobile")
    @classmethod
    def _m(cls, v):
        if v and not re.fullmatch(r"\d{10}", v):
            raise ValueError("Mobile must be 10 digits")
        return v or None

    @field_validator("registration_no")
    @classmethod
    def _r(cls, v):
        return (v or "").strip() or None


EMP_SQL = """SELECT e.*, c.name AS staff_category_name, d.name AS designation_name
  FROM md_employee e JOIN md_staff_category c ON c.id=e.staff_category_id JOIN md_designation d ON d.id=e.designation_id
  WHERE e.tenant_id=:t"""


@router.get("/employees")
def employees(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, EMP_SQL + " ORDER BY e.id DESC", t=t)


@router.get("/employees/{id}")
def get_employee(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return one(db, EMP_SQL + " AND e.id=:i", t=t, i=id) or _nf()


def _emp_checks(db, b: EmployeeIn, new: bool):
    if new and not one(db, "SELECT 1 x FROM md_staff_category WHERE id=:i AND is_active", i=b.staff_category_id):
        raise HTTPException(400, "Staff category is inactive or invalid")
    d = one(db, "SELECT staff_category_id, is_active FROM md_designation WHERE id=:i", i=b.designation_id)
    if not d or d["staff_category_id"] != b.staff_category_id:
        raise HTTPException(400, "Designation does not belong to the chosen staff category")
    return d


@router.post("/employees", status_code=201)
def add_employee(b: EmployeeIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    d = _emp_checks(db, b, True)
    if not d["is_active"]:
        raise HTTPException(400, "Designation is inactive")
    prefix = one(db, "SELECT code_prefix FROM md_staff_category WHERE id=:i", i=b.staff_category_id)["code_prefix"]
    n = one(db, """INSERT INTO md_staff_code_counter(prefix,last_no) VALUES (:p,1)
        ON CONFLICT (prefix) DO UPDATE SET last_no = md_staff_code_counter.last_no + 1 RETURNING last_no""", p=prefix)["last_no"]
    r = one(db, """INSERT INTO md_employee(tenant_id,staff_code,staff_category_id,title,full_name,designation_id,mobile,registration_no,status,created_by,modified_by)
        VALUES (:t,:code,:staff_category_id,:title,trim(:full_name),:designation_id,:mobile,:registration_no,:status,:u,:u) RETURNING id""",
            t=t, code=f"{prefix}-{n:04d}", u=u.user_id, **b.model_dump())
    commit(db)
    return get_employee(r["id"], t, db)


@router.put("/employees/{id}")
def edit_employee(id: int, b: EmployeeIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    cur = one(db, "SELECT staff_category_id, designation_id FROM md_employee WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    if b.staff_category_id != cur["staff_category_id"]:
        raise HTTPException(400, "Staff category cannot be changed because it is part of the staff code")
    d = _emp_checks(db, b, False)
    if not d["is_active"] and b.designation_id != cur["designation_id"]:
        raise HTTPException(400, "Designation is inactive")
    one(db, """UPDATE md_employee SET title=:title,full_name=trim(:full_name),designation_id=:designation_id,mobile=:mobile,
        registration_no=:registration_no,status=:status,modified_by=:u,modified_at=now() WHERE id=:id AND tenant_id=:t RETURNING id""",
        id=id, t=t, u=u.user_id, **b.model_dump(exclude={"staff_category_id"}))
    commit(db)
    return get_employee(id, t, db)
