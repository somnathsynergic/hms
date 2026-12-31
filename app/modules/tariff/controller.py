"""Payment category and scheme masters (shared by all tenants)."""
from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...shared.db_helpers import _nf, commit, gen, one, rows
from ...shared.security import CurrentUser
from .models import PaymentCategoryIn, SchemeIn


def payment_categories(active_only: bool, db: Session, _: CurrentUser = None):
    return rows(db, "SELECT c.*, (SELECT count(*) FROM md_scheme s WHERE s.payment_category_id=c.id) AS schemes_count FROM md_payment_category c "
                    + ("WHERE c.is_active " if active_only else "") + "ORDER BY c.sort_order, c.id")


def get_payment_category(id: int, db: Session, _: CurrentUser = None):
    return one(db, "SELECT * FROM md_payment_category WHERE id=:i", i=id) or _nf()


def add_payment_category(b: PaymentCategoryIn, db: Session, u: CurrentUser):
    r = one(db, """INSERT INTO md_payment_category(code,name,description,sort_order,is_active,created_by,updated_by)
        VALUES (""" + gen("PCT", "seq_payment_category_code") + """,trim(:name),:description,:sort_order,:is_active,:u,:u) RETURNING *""", u=u.user_id, **b.model_dump())
    commit(db)
    return r


def edit_payment_category(id: int, b: PaymentCategoryIn, db: Session, u: CurrentUser):
    one(db, "SELECT 1 x FROM md_payment_category WHERE id=:i", i=id) or _nf()
    if not b.is_active and one(db, "SELECT 1 x FROM md_scheme WHERE payment_category_id=:i AND is_active LIMIT 1", i=id):
        raise HTTPException(400, "Deactivate this category's schemes first")
    r = one(db, """UPDATE md_payment_category SET name=trim(:name),description=:description,sort_order=:sort_order,is_active=:is_active,
        updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


SCHEME_SQL = """SELECT s.*, c.name AS payment_category_name FROM md_scheme s
  JOIN md_payment_category c ON c.id=s.payment_category_id"""


def schemes(payment_category_id: int | None, active_only: bool, db: Session, _: CurrentUser = None):
    w = [x for x in ("s.payment_category_id=:c" if payment_category_id else "", "s.is_active" if active_only else "") if x]
    return rows(db, SCHEME_SQL + (" WHERE " + " AND ".join(w) if w else "") + " ORDER BY c.sort_order, s.name", c=payment_category_id)


def get_scheme(id: int, db: Session, _: CurrentUser = None):
    return one(db, SCHEME_SQL + " WHERE s.id=:i", i=id) or _nf()


def _scheme_cat_ok(db, cat_id):
    if not one(db, "SELECT 1 x FROM md_payment_category WHERE id=:i AND is_active", i=cat_id):
        raise HTTPException(400, "Payment category is inactive or invalid")


def add_scheme(b: SchemeIn, db: Session, u: CurrentUser):
    _scheme_cat_ok(db, b.payment_category_id)
    r = one(db, """INSERT INTO md_scheme(code,payment_category_id,name,description,is_active,created_by,updated_by)
        VALUES (""" + gen("SCH", "seq_scheme_code") + """,:payment_category_id,trim(:name),:description,:is_active,:u,:u) RETURNING id""", u=u.user_id, **b.model_dump())
    commit(db)
    return get_scheme(r["id"], db)


def edit_scheme(id: int, b: SchemeIn, db: Session, u: CurrentUser):
    cur = one(db, "SELECT payment_category_id FROM md_scheme WHERE id=:i", i=id) or _nf()
    if b.payment_category_id != cur["payment_category_id"]:
        if one(db, "SELECT 1 x FROM td_patient_insurance WHERE scheme_id=:i LIMIT 1", i=id):
            raise HTTPException(400, "Scheme is used by patients; its category cannot be changed")
        _scheme_cat_ok(db, b.payment_category_id)
    one(db, """UPDATE md_scheme SET payment_category_id=:payment_category_id,name=trim(:name),description=:description,is_active=:is_active,
        updated_by=:u,updated_at=now() WHERE id=:id RETURNING id""", id=id, u=u.user_id, **b.model_dump())
    commit(db)
    return get_scheme(id, db)
