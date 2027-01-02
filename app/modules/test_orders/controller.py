"""The hospital's test list, and the tests a doctor orders for a visit. Ordering only: no results."""
from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...shared.db_helpers import _nf, commit, gen, one, rows
from ...shared.security import CurrentUser
from ..appointment_scheduling.controller_appointments import CHANGED
from ..opd_management.controller_consultation import SIGNED, own_visit
from .models import TestCancelIn, TestIn, TestOrderIn


def list_tests(t: int, db: Session):
    return rows(db, "SELECT id, code, name, test_type, is_active FROM md_test WHERE tenant_id=:t ORDER BY lower(name)", t=t)


def add_test(b: TestIn, t: int, db: Session, u: CurrentUser):
    r = one(db, """INSERT INTO md_test(tenant_id,code,name,test_type,is_active,created_by,updated_by)
        VALUES (:t,""" + gen("TST", "seq_test_code") + """,:name,:test_type,:is_active,:u,:u) RETURNING *""", t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return r


def edit_test(id: int, b: TestIn, t: int, db: Session, u: CurrentUser):
    r = one(db, """UPDATE md_test SET name=:name,test_type=:test_type,is_active=:is_active,updated_by=:u,updated_at=now()
        WHERE id=:id AND tenant_id=:t RETURNING *""", id=id, t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return r or _nf()


def of_visit(db, visit_id: int) -> list[dict]:
    return rows(db, """SELECT o.id, o.test_id, m.name, m.test_type, o.status, o.cancel_reason, o.created_at
        FROM td_test_order o JOIN md_test m ON m.id=o.test_id WHERE o.visit_id=:v ORDER BY o.id""", v=visit_id)


def _open_visit(db, visit_id: int, t: int, u: CurrentUser):
    """The visit, held until commit, while its doctor may still change the orders."""
    v = own_visit(db, visit_id, t, u)
    if v["status"] == "Completed":
        raise HTTPException(409, SIGNED)
    if v["status"] != "In consultation":
        raise HTTPException(409, CHANGED)


def order(id: int, b: TestOrderIn, t: int, db: Session, u: CurrentUser):
    """Takes effect at once, without waiting for the signature. Returns all orders of the visit."""
    _open_visit(db, id, t, u)
    if not one(db, "SELECT 1 x FROM md_test WHERE id=:i AND tenant_id=:t AND is_active", i=b.test_id, t=t):
        raise HTTPException(400, "Select a test from the list")
    if one(db, "SELECT 1 x FROM td_test_order WHERE visit_id=:v AND test_id=:i AND status='Ordered'", v=id, i=b.test_id):
        raise HTTPException(409, "This test is already ordered for this visit")
    one(db, "INSERT INTO td_test_order(tenant_id,visit_id,test_id,created_by,updated_by) VALUES (:t,:v,:i,:u,:u) RETURNING id",
        t=t, v=id, i=b.test_id, u=u.user_id)
    commit(db)
    return of_visit(db, id)


def cancel(id: int, b: TestCancelIn, t: int, db: Session, u: CurrentUser):
    o = one(db, "SELECT visit_id FROM td_test_order WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    _open_visit(db, o["visit_id"], t, u)
    if not one(db, """UPDATE td_test_order SET status='Cancelled',cancel_reason=:r,updated_by=:u,updated_at=now()
            WHERE id=:i AND status='Ordered' RETURNING id""", i=id, r=b.reason, u=u.user_id):
        raise HTTPException(409, CHANGED)
    commit(db)
    return of_visit(db, o["visit_id"])
