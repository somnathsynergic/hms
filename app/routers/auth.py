import bcrypt
from fastapi import APIRouter, Depends, HTTPException, Request, Response
from pydantic import BaseModel
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..config.settings import settings
from ..shared import security as sec
from ..shared.database import get_auth_db


router = APIRouter(prefix="/auth", tags=["auth"])


class LoginIn(BaseModel):
    user_id: str
    password: str


def _ip(r: Request):
    return r.client.host if r.client else None


@router.post("/login")
def login(body: LoginIn, request: Request, response: Response, db: Session = Depends(get_auth_db)):
    uid = body.user_id.strip()
    ua = request.headers.get("user-agent")
    u = db.execute(text("SELECT user_id, password, user_status, is_approved, permission_version, department_scope "
                        "FROM td_user WHERE user_id=:u"), dict(u=uid)).first()
    ok = False
    if u:
        try:
            ok = bcrypt.checkpw(body.password.encode(), u.password.encode())
        except ValueError:
            ok = False
    if not ok or u.user_status != "A" or not u.is_approved:
        if u:
            sec.log_event(db, uid, "LOGIN_FAILED", None, _ip(request), ua)
            db.commit()
        raise HTTPException(401, "Invalid credentials or inactive account")
    token, csrf = sec.new_session(db, u.user_id, u.permission_version, u.department_scope, _ip(request), ua)
    sec.log_event(db, u.user_id, "LOGIN", sec.sha(token), _ip(request), ua)
    db.commit()
    response.set_cookie(sec.COOKIE, token, httponly=True, samesite="lax", secure=settings.cookie_secure,
                        max_age=settings.absolute_hours * 3600, path="/")
    return {"user_id": u.user_id, "csrf_token": csrf}


@router.get("/me")
def me(user: sec.CurrentUser = Depends(sec.current_user)):
    return {"user_id": user.user_id, "roles": user.roles, "csrf_token": user.csrf}


@router.get("/profile")
def profile(user: sec.CurrentUser = Depends(sec.current_user), db: Session = Depends(get_auth_db)):
    u = db.execute(text("""SELECT u.user_id, u.usertype, u.user_status, u.usermode, u.work_mode, u.created_at,
        e.first_name, e.middle_name, e.last_name, e.gender, e.date_of_birth, e.date_of_joining, e.personal_email, e.mobile_number, e.blood_group,
        d.department_name, g.designation_name
        FROM td_user u LEFT JOIN md_hrms_employee e ON e.emp_code = u.user_id
        LEFT JOIN md_hrms_department d ON d.dept_id = e.dept_id LEFT JOIN md_hrms_designation g ON g.desig_id = e.desig_id
        WHERE u.user_id = :u"""), dict(u=user.user_id)).first()
    if not u:
        raise HTTPException(404, "User not found")
    d = dict(u._mapping)
    d["full_name"] = " ".join(x for x in (d.pop("first_name"), d.pop("middle_name"), d.pop("last_name")) if x) or None
    d["roles"] = user.roles
    d["usertype_label"] = {"S": "Super admin", "A": "Administrator", "U": "User"}.get(d["usertype"], d["usertype"])
    d["recent_logins"] = [dict(r._mapping) for r in db.execute(text(
        """SELECT event_type, ip, occurred_at FROM td_user_login_history WHERE user_id=:u ORDER BY occurred_at DESC LIMIT 8"""), dict(u=user.user_id))]
    d["active_sessions"] = db.execute(text("SELECT count(*) FROM td_user_session WHERE user_id=:u AND revoked_at IS NULL AND idle_expires_at > now() AND absolute_expires_at > now()"), dict(u=user.user_id)).scalar()
    return d


@router.post("/logout")
def logout(request: Request, response: Response, user: sec.CurrentUser = Depends(sec.current_user),
           db: Session = Depends(get_auth_db)):
    db.execute(text("UPDATE td_user_session SET revoked_at=now() WHERE session_hash=:h"), dict(h=user.session_hash))
    sec.log_event(db, user.user_id, "LOGOUT", user.session_hash, _ip(request), request.headers.get("user-agent"))
    db.commit()
    response.delete_cookie(sec.COOKIE, path="/")
    return {"ok": True}
