"""Hospitals (tenants) and their departments."""
from sqlalchemy.orm import Session

from ...shared.db_helpers import _nf, commit, gen, one, rows
from ...shared.numbering import _series
from ...shared.security import CurrentUser
from .models import DeptIn, TenantIn


def list_tenants(db: Session, _: CurrentUser = None):
    return rows(db, "SELECT * FROM md_tenant ORDER BY name")


def get_tenant(id: int, db: Session, _: CurrentUser = None):
    return one(db, "SELECT * FROM md_tenant WHERE id=:i", i=id) or _nf()


def _opd_series(db, tenant: dict):
    """A hospital with OPD on has its "OPD visit" number series from the start, so the prefix can be set."""
    if tenant["opd_enabled"]:
        _series(db, tenant["id"], "OPD_VISIT")


def add_tenant(b: TenantIn, db: Session, u: CurrentUser):
    r = one(db, """INSERT INTO md_tenant(code,name,tenant_type,address,phone,email,is_active,issues_ip_number,opd_enabled,created_by,updated_by)
        VALUES (""" + gen("TNT", "seq_tenant_code") + """,:name,:tenant_type,:address,:phone,:email,:is_active,:issues_ip_number,:opd_enabled,:u,:u) RETURNING *""",
            u=u.user_id, **b.model_dump())
    _opd_series(db, r)
    commit(db)
    return r


def edit_tenant(id: int, b: TenantIn, db: Session, u: CurrentUser):
    r = one(db, """UPDATE md_tenant SET name=:name,tenant_type=:tenant_type,address=:address,
        phone=:phone,email=:email,is_active=:is_active,issues_ip_number=:issues_ip_number,opd_enabled=:opd_enabled,updated_by=:u,updated_at=now() WHERE id=:id RETURNING *""",
            id=id, u=u.user_id, **b.model_dump())
    _opd_series(db, r or _nf())
    commit(db)
    return r


def list_depts(t: int, db: Session):
    return rows(db, "SELECT * FROM md_department WHERE tenant_id=:t ORDER BY name", t=t)


def get_dept(id: int, t: int, db: Session):
    return one(db, "SELECT * FROM md_department WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()


def add_dept(b: DeptIn, t: int, db: Session, u: CurrentUser):
    r = one(db, """INSERT INTO md_department(tenant_id,code,name,description,is_active,created_by,updated_by)
        VALUES (:t,""" + gen("DEP", "seq_department_code") + """,:name,:description,:is_active,:u,:u) RETURNING *""", t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return r


def edit_dept(id: int, b: DeptIn, t: int, db: Session, u: CurrentUser):
    r = one(db, """UPDATE md_department SET name=:name,description=:description,is_active=:is_active,
        updated_by=:u,updated_at=now() WHERE id=:id AND tenant_id=:t RETURNING *""", id=id, t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return r or _nf()
