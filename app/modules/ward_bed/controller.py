"""Bed category, bed status, ward and bed masters."""
from datetime import datetime

from fastapi import HTTPException
from sqlalchemy import text
from sqlalchemy.orm import Session

from ...shared.db_helpers import _nf, commit, gen, one, rows
from ...shared.security import CurrentUser
from .models import BedCategoryIn, BedIn, BedStatusIn, WardIn


def bed_categories(active_only: bool, db: Session, _: CurrentUser = None):
    return rows(db, "SELECT c.*, (SELECT count(*) FROM md_bed b WHERE b.bed_category_id=c.id) AS beds_count FROM md_bed_category c "
                    + ("WHERE c.is_active " if active_only else "") + "ORDER BY c.sort_order, c.id")


def get_bed_category(id: int, db: Session, _: CurrentUser = None):
    return one(db, "SELECT * FROM md_bed_category WHERE id=:i", i=id) or _nf()


def add_bed_category(b: BedCategoryIn, db: Session, u: CurrentUser):
    r = one(db, """INSERT INTO md_bed_category(code,name,description,sort_order,is_active,created_by,updated_by)
        VALUES (""" + gen("BCT", "seq_bed_category_code") + """,trim(:name),:description,:sort_order,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


def edit_bed_category(id: int, b: BedCategoryIn, db: Session, u: CurrentUser):
    one(db, "SELECT 1 x FROM md_bed_category WHERE id=:i", i=id) or _nf()
    if not b.is_active and one(db, "SELECT 1 x FROM md_bed WHERE bed_category_id=:i AND is_active LIMIT 1", i=id):
        raise HTTPException(400, "Category is in use by beds and cannot be deactivated")
    r = one(db, """UPDATE md_bed_category SET name=trim(:name),description=:description,sort_order=:sort_order,
        is_active=:is_active,updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


def bed_statuses(active_only: bool, db: Session, _: CurrentUser = None):
    return rows(db, "SELECT s.*, (SELECT count(*) FROM md_bed b WHERE b.bed_status_id=s.id) AS beds_count FROM md_bed_status s "
                    + ("WHERE s.is_active " if active_only else "") + "ORDER BY s.id")


def get_bed_status(id: int, db: Session, _: CurrentUser = None):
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


def add_bed_status(b: BedStatusIn, db: Session, u: CurrentUser):
    _status_rules(db, b, None)
    if b.is_default:
        db.execute(text("UPDATE md_bed_status SET is_default=FALSE"))
    r = one(db, """INSERT INTO md_bed_status(code,name,description,color,is_default,is_active,created_by,updated_by)
        VALUES (""" + gen("BST", "seq_bed_status_code") + """,trim(:name),:description,:color,:is_default,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


def edit_bed_status(id: int, b: BedStatusIn, db: Session, u: CurrentUser):
    cur = one(db, "SELECT * FROM md_bed_status WHERE id=:i", i=id) or _nf()
    _status_rules(db, b, cur)
    if b.is_default:
        db.execute(text("UPDATE md_bed_status SET is_default=FALSE WHERE id<>:i"), dict(i=id))
    r = one(db, """UPDATE md_bed_status SET name=trim(:name),description=:description,color=:color,is_default=:is_default,
        is_active=:is_active,updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


WARD_SQL = """SELECT w.*, d.name AS department_name,
  (SELECT count(*) FROM md_bed b WHERE b.ward_id=w.id AND b.is_active) AS bed_count
  FROM md_ward w JOIN md_department d ON d.id=w.department_id WHERE w.tenant_id=:t"""


def _check_dept(db, t, dept_id):
    if not one(db, "SELECT 1 x FROM md_department WHERE id=:d AND tenant_id=:t AND is_active", d=dept_id, t=t):
        raise HTTPException(400, "Department does not belong to this tenant or is inactive")


def list_wards(t: int, db: Session):
    return rows(db, WARD_SQL + " ORDER BY w.name", t=t)


def get_ward(id: int, t: int, db: Session):
    return one(db, WARD_SQL + " AND w.id=:i", t=t, i=id) or _nf()


def add_ward(b: WardIn, t: int, db: Session, u: CurrentUser):
    _check_dept(db, t, b.department_id)
    r = one(db, """INSERT INTO md_ward(tenant_id,department_id,code,name,ward_type,is_active,created_by,updated_by)
        VALUES (:t,:department_id,""" + gen("WRD", "seq_ward_code") + """,:name,:ward_type,:is_active,:u,:u) RETURNING id""", t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return get_ward(r["id"], t, db)


def edit_ward(id: int, b: WardIn, t: int, db: Session, u: CurrentUser):
    _check_dept(db, t, b.department_id)
    r = one(db, """UPDATE md_ward SET department_id=:department_id,name=:name,ward_type=:ward_type,
        is_active=:is_active,updated_by=:u,updated_at=now() WHERE id=:id AND tenant_id=:t RETURNING id""",
            id=id, t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return get_ward(id, t, db) if r else _nf()


BED_SQL = """SELECT b.*, w.name AS ward_name, w.code AS ward_code, c.name AS category_name, s.name AS status_name, s.color AS status_color
  FROM md_bed b JOIN md_ward w ON w.id=b.ward_id JOIN md_bed_category c ON c.id=b.bed_category_id
  JOIN md_bed_status s ON s.id=b.bed_status_id WHERE b.tenant_id=:t"""


def list_beds(ward_id: int | None, t: int, db: Session):
    sql = BED_SQL + (" AND b.ward_id=:w" if ward_id else "") + " ORDER BY w.name, b.bed_no"
    return rows(db, sql, t=t, w=ward_id)


def get_bed(id: int, t: int, db: Session):
    return one(db, BED_SQL + " AND b.id=:i", t=t, i=id) or _nf()


def _bed_checks(db, t, b: BedIn):
    w = one(db, "SELECT 1 x FROM md_ward WHERE id=:w AND tenant_id=:t AND is_active", w=b.ward_id, t=t)
    if not w:
        raise HTTPException(400, "Ward not found for this tenant or inactive")


def _not_occupied(db, status_id: int):
    if one(db, "SELECT 1 x FROM md_bed_status WHERE id=:i AND name='Occupied'", i=status_id):
        raise HTTPException(400, "A bed becomes occupied only when it is allotted to an admission")


def add_bed(b: BedIn, t: int, db: Session, u: CurrentUser):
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


def edit_bed(id: int, b: BedIn, t: int, db: Session, u: CurrentUser):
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


def set_bed_status(db, bed_id: int, name: str, user: str, since: datetime | None = None, note: str | None = None):
    db.execute(text("""UPDATE md_bed SET bed_status_id=(SELECT id FROM md_bed_status WHERE name=:n LIMIT 1),
        status_since=COALESCE(:s, now()), status_note=:note, updated_by=:u, updated_at=now() WHERE id=:b"""),
               dict(n=name, u=user, b=bed_id, s=since, note=note))
