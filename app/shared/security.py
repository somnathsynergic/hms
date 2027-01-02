"""Session auth against the usr schema of hms_db (td_user / td_user_session)."""
import hashlib
import secrets
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone

from fastapi import Depends, Header, HTTPException, Request
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..config import constants
from ..config.settings import settings
from .database import get_auth_db, get_hms

COOKIE = constants.SESSION_COOKIE
SAFE = {"GET", "HEAD", "OPTIONS"}


def sha(token: str) -> str:
    return hashlib.sha256(token.encode()).hexdigest()


def now():
    return datetime.now(timezone.utc)


def new_session(db: Session, user_id: str, perm_version: int, scope, ip, ua):
    token = secrets.token_urlsafe(48)
    csrf = secrets.token_urlsafe(32)
    import json
    db.execute(
        text("""INSERT INTO td_user_session(session_hash, tenant_id, user_id, permission_version,
                department_scope, csrf_token, ip, user_agent, idle_expires_at, absolute_expires_at)
                VALUES (:h,'DEFAULT',:u,:pv,CAST(:sc AS jsonb),:c,:ip,:ua,:idle,:abs)"""),
        dict(h=sha(token), u=user_id, pv=perm_version, sc=json.dumps(scope or []), c=csrf, ip=ip, ua=ua,
             idle=now() + timedelta(minutes=settings.idle_minutes),
             abs=now() + timedelta(hours=settings.absolute_hours)),
    )
    return token, csrf


def log_event(db: Session, user_id: str, event: str, h: str | None, ip, ua, meta="{}"):
    db.execute(
        text("""INSERT INTO td_user_login_history(user_id, session_hash, event_type, ip, user_agent, metadata)
                VALUES (:u,:h,:e,:ip,:ua,CAST(:m AS jsonb))"""),
        dict(u=user_id, h=h, e=event, ip=ip, ua=ua, m=meta),
    )


@dataclass
class CurrentUser:
    user_id: str
    session_hash: str
    csrf: str
    roles: list[str]
    is_super: bool = False
    view_role: str = ""  # the role a super admin is looking through, empty for their own roles


def current_user(request: Request, db: Session = Depends(get_auth_db)) -> CurrentUser:
    token = request.cookies.get(COOKIE)
    if not token:
        raise HTTPException(401, "Not authenticated")
    h = sha(token)
    row = db.execute(
        text("""SELECT s.user_id, s.csrf_token, s.idle_expires_at, s.absolute_expires_at, u.user_status, u.usertype
                FROM td_user_session s JOIN td_user u ON u.user_id = s.user_id
                WHERE s.session_hash=:h AND s.revoked_at IS NULL"""), dict(h=h)).first()
    if not row or row.user_status != "A" or row.idle_expires_at < now() or row.absolute_expires_at < now():
        raise HTTPException(401, "Session expired")
    if request.method not in SAFE and not secrets.compare_digest(
            request.headers.get("x-csrf-token", ""), row.csrf_token):
        raise HTTPException(403, "CSRF check failed")
    db.execute(text("UPDATE td_user_session SET last_seen_at=now(), idle_expires_at=:i WHERE session_hash=:h"),
               dict(h=h, i=now() + timedelta(minutes=settings.idle_minutes)))
    db.commit()
    roles = [r[0] for r in db.execute(text(
        """SELECT r.code FROM td_user_roles ur JOIN td_user u ON u.id=ur.user_id
           JOIN md_roles r ON r.id=ur.role_id WHERE u.user_id=:u"""), dict(u=row.user_id))]
    is_super = row.usertype == "S"
    view_role = request.headers.get("x-view-role", "") if is_super else ""  # ignored for everyone else
    return CurrentUser(row.user_id, h, row.csrf_token, roles, is_super, view_role)


def tenant_id(x_tenant_id: int | None = Header(default=None), hms: Session = Depends(get_hms),
              _: CurrentUser = Depends(current_user)) -> int:
    if x_tenant_id is None:
        raise HTTPException(400, "X-Tenant-Id header required")
    if not hms.execute(text("SELECT 1 FROM md_tenant WHERE id=:i AND is_active"), dict(i=x_tenant_id)).first():
        raise HTTPException(400, "Unknown or inactive tenant")
    return x_tenant_id


# ---- OPD menu rights. A role is given for one hospital: td_user_roles.tenant_id holds that hospital's id.

def opd_enabled(hms: Session, t: int) -> bool:
    return bool(hms.execute(text("SELECT opd_enabled FROM md_tenant WHERE id=:i"), dict(i=t)).scalar())


def opd_rights(auth: Session, u: CurrentUser, t: int) -> dict[str, dict[str, bool]]:
    """What the user may do on each OPD screen at this hospital: by their roles here,
    or by the one role a super admin is viewing as."""
    source, where = (("md_roles r", "r.code=:role AND r.is_active") if u.view_role else
                     ("td_user_roles ur JOIN td_user u ON u.id=ur.user_id JOIN md_roles r ON r.id=ur.role_id AND r.is_active",
                      "u.user_id=:u AND ur.tenant_id=:t"))
    found = auth.execute(text(f"""SELECT p.submenu, bool_or(p.can_view) AS "view", bool_or(p.can_add) AS "add", bool_or(p.can_edit) AS "edit"
        FROM {source} JOIN md_role_permissions p ON p.role_id=r.id
        WHERE {where} AND p.menu=:m GROUP BY p.submenu"""),
        dict(u=u.user_id, t=str(t), m=constants.OPD_MENU, role=u.view_role))
    return {r.submenu: {"view": r.view, "add": r.add, "edit": r.edit} for r in found}


def opd_view_roles(auth: Session) -> list[dict]:
    """The roles a super admin can view as: every active role with an OPD right."""
    return [dict(r._mapping) for r in auth.execute(text("""SELECT r.code, r.name FROM md_roles r WHERE r.is_active
        AND EXISTS (SELECT 1 FROM md_role_permissions p WHERE p.role_id=r.id AND p.menu=:m) ORDER BY r.name"""),
        dict(m=constants.OPD_MENU))]


def opd_right(screen: str | tuple[str, ...], action: str):
    """Dependency for an OPD endpoint, used in place of tenant_id: OPD is on here and the user may do this.
    With several screens, the right on any one of them is enough."""
    screens = (screen,) if isinstance(screen, str) else screen
    assert set(screens) <= set(constants.OPD_SCREENS) and action in ("view", "add", "edit")

    def check(t: int = Depends(tenant_id), u: CurrentUser = Depends(current_user),
              auth: Session = Depends(get_auth_db), hms: Session = Depends(get_hms)) -> int:
        if not opd_enabled(hms, t):
            raise HTTPException(403, "OPD is not switched on for this hospital")
        rights = opd_rights(auth, u, t)
        if not any(rights.get(s, {}).get(action) for s in screens):
            raise HTTPException(403, "You do not have the right to do this")
        return t

    return check
