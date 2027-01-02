"""Staff category, designation and employee masters."""
from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...shared.db_helpers import _nf, commit, gen, one, rows
from ...shared.security import CurrentUser
from .models import DesignationIn, EmployeeIn, StaffCategoryIn


def staff_categories(active_only: bool, db: Session, _: CurrentUser = None):
    return rows(db, "SELECT c.*, (SELECT count(*) FROM md_designation d WHERE d.staff_category_id=c.id) AS designations_count, "
                    "(SELECT count(*) FROM md_employee e WHERE e.staff_category_id=c.id) AS employees_count FROM md_staff_category c "
                    + ("WHERE c.is_active " if active_only else "") + "ORDER BY c.sort_order, c.id")


def get_staff_category(id: int, db: Session, _: CurrentUser = None):
    return one(db, "SELECT * FROM md_staff_category WHERE id=:i", i=id) or _nf()


def add_staff_category(b: StaffCategoryIn, db: Session, u: CurrentUser):
    r = one(db, """INSERT INTO md_staff_category(code,name,code_prefix,description,sort_order,is_active,created_by,updated_by)
        VALUES (""" + gen("MSC", "seq_staff_category_code") + """,trim(:name),upper(:code_prefix),:description,:sort_order,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


def edit_staff_category(id: int, b: StaffCategoryIn, db: Session, u: CurrentUser):
    cur = one(db, "SELECT code_prefix FROM md_staff_category WHERE id=:i", i=id) or _nf()
    if b.code_prefix.upper() != cur["code_prefix"] and one(db, "SELECT 1 x FROM md_employee WHERE staff_category_id=:i LIMIT 1", i=id):
        raise HTTPException(400, "Staff code prefix cannot be changed once employees exist in this category")
    if not b.is_active and one(db, "SELECT 1 x FROM md_designation WHERE staff_category_id=:i AND is_active LIMIT 1", i=id):
        raise HTTPException(400, "Deactivate this category's designations first")
    r = one(db, """UPDATE md_staff_category SET name=trim(:name),code_prefix=upper(:code_prefix),description=:description,sort_order=:sort_order,is_active=:is_active,
        updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


DSG_SQL = """SELECT d.*, c.name AS staff_category_name,
  (SELECT count(*) FROM md_employee e WHERE e.designation_id=d.id) AS employees_count
  FROM md_designation d JOIN md_staff_category c ON c.id=d.staff_category_id"""


def designations(staff_category_id: int | None, active_only: bool, db: Session, _: CurrentUser = None):
    w = [x for x in ("d.staff_category_id=:c" if staff_category_id else "", "d.is_active" if active_only else "") if x]
    return rows(db, DSG_SQL + (" WHERE " + " AND ".join(w) if w else "") + " ORDER BY c.sort_order, d.id", c=staff_category_id)


def get_designation(id: int, db: Session, _: CurrentUser = None):
    return one(db, DSG_SQL + " WHERE d.id=:i", i=id) or _nf()


def _cat_ok(db, cid):
    if not one(db, "SELECT 1 x FROM md_staff_category WHERE id=:i AND is_active", i=cid):
        raise HTTPException(400, "Staff category is inactive or invalid")


def add_designation(b: DesignationIn, db: Session, u: CurrentUser):
    _cat_ok(db, b.staff_category_id)
    r = one(db, """INSERT INTO md_designation(code,staff_category_id,name,is_active,created_by,updated_by)
        VALUES (""" + gen("DSG", "seq_designation_code") + """,:staff_category_id,trim(:name),:is_active,:u,:u) RETURNING id""", u=u.user_id, **b.model_dump())
    commit(db)
    return get_designation(r["id"], db)


def edit_designation(id: int, b: DesignationIn, db: Session, u: CurrentUser):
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


EMP_SQL = """SELECT e.*, c.name AS staff_category_name, d.name AS designation_name, dp.name AS department_name
  FROM md_employee e JOIN md_staff_category c ON c.id=e.staff_category_id JOIN md_designation d ON d.id=e.designation_id
  LEFT JOIN md_department dp ON dp.id=e.department_id WHERE e.tenant_id=:t"""


def employees(t: int, db: Session):
    return rows(db, EMP_SQL + " ORDER BY e.id DESC", t=t)


def get_employee(id: int, t: int, db: Session):
    return one(db, EMP_SQL + " AND e.id=:i", t=t, i=id) or _nf()


def logins(db: Session):
    """Active user logins, to link one to a staff record."""
    return rows(db, """SELECT u.user_id, NULLIF(concat_ws(' ', h.first_name, h.middle_name, h.last_name), '') AS name
        FROM usr.td_user u LEFT JOIN usr.md_hrms_employee h ON h.emp_code=u.user_id
        WHERE u.user_status='A' AND u.is_approved ORDER BY u.user_id""")


def _link_checks(db, b: EmployeeIn, t: int, old: dict):
    """Department and login. Only a changed value is checked, so an old record stays editable."""
    if b.department_id and b.department_id != old.get("department_id") and not one(
            db, "SELECT 1 x FROM md_department WHERE id=:i AND tenant_id=:t AND is_active", i=b.department_id, t=t):
        raise HTTPException(400, "Select an active department of this hospital")
    if b.login_user_id and b.login_user_id != old.get("login_user_id"):
        if not one(db, "SELECT 1 x FROM usr.td_user WHERE user_id=:u AND user_status='A' AND is_approved", u=b.login_user_id):
            raise HTTPException(400, "Select an active user login")
        other = one(db, "SELECT full_name FROM md_employee WHERE tenant_id=:t AND login_user_id=:u", t=t, u=b.login_user_id)
        if other:
            raise HTTPException(409, f"This login is already linked to {other['full_name']}")


def _emp_checks(db, b: EmployeeIn, new: bool):
    if new and not one(db, "SELECT 1 x FROM md_staff_category WHERE id=:i AND is_active", i=b.staff_category_id):
        raise HTTPException(400, "Staff category is inactive or invalid")
    d = one(db, "SELECT staff_category_id, is_active FROM md_designation WHERE id=:i", i=b.designation_id)
    if not d or d["staff_category_id"] != b.staff_category_id:
        raise HTTPException(400, "Designation does not belong to the chosen staff category")
    return d


def add_employee(b: EmployeeIn, t: int, db: Session, u: CurrentUser):
    d = _emp_checks(db, b, True)
    if not d["is_active"]:
        raise HTTPException(400, "Designation is inactive")
    _link_checks(db, b, t, {})
    prefix = one(db, "SELECT code_prefix FROM md_staff_category WHERE id=:i", i=b.staff_category_id)["code_prefix"]
    n = one(db, """INSERT INTO md_staff_code_counter(prefix,last_no) VALUES (:p,1)
        ON CONFLICT (prefix) DO UPDATE SET last_no = md_staff_code_counter.last_no + 1 RETURNING last_no""", p=prefix)["last_no"]
    r = one(db, """INSERT INTO md_employee(tenant_id,staff_code,staff_category_id,title,full_name,designation_id,mobile,registration_no,status,department_id,specialty,login_user_id,created_by,modified_by)
        VALUES (:t,:code,:staff_category_id,:title,trim(:full_name),:designation_id,:mobile,:registration_no,:status,:department_id,:specialty,:login_user_id,:u,:u) RETURNING id""",
            t=t, code=f"{prefix}-{n:04d}", u=u.user_id, **b.model_dump())
    commit(db)
    return get_employee(r["id"], t, db)


def edit_employee(id: int, b: EmployeeIn, t: int, db: Session, u: CurrentUser):
    cur = one(db, "SELECT staff_category_id, designation_id, department_id, login_user_id FROM md_employee WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    if b.staff_category_id != cur["staff_category_id"]:
        raise HTTPException(400, "Staff category cannot be changed because it is part of the staff code")
    d = _emp_checks(db, b, False)
    if not d["is_active"] and b.designation_id != cur["designation_id"]:
        raise HTTPException(400, "Designation is inactive")
    _link_checks(db, b, t, cur)
    one(db, """UPDATE md_employee SET title=:title,full_name=trim(:full_name),designation_id=:designation_id,mobile=:mobile,
        registration_no=:registration_no,status=:status,
        department_id=:department_id,specialty=:specialty,login_user_id=:login_user_id,modified_by=:u,modified_at=now() WHERE id=:id AND tenant_id=:t RETURNING id""",
        id=id, t=t, u=u.user_id, **b.model_dump(exclude={"staff_category_id"}))
    commit(db)
    return get_employee(id, t, db)
