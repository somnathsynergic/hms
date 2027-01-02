from fastapi import APIRouter, Depends, Request, Response
from sqlalchemy.orm import Session

from ...shared import security as sec
from ...shared.database import get_auth_db, get_hms
from . import controller
from .models import LoginIn


router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/login")
def login(body: LoginIn, request: Request, response: Response, db: Session = Depends(get_auth_db)):
    return controller.login(body, request, response, db)


@router.get("/me")
def me(user: sec.CurrentUser = Depends(sec.current_user)):
    return controller.me(user)


@router.get("/rights")
def rights(t: int = Depends(sec.tenant_id), user: sec.CurrentUser = Depends(sec.current_user),
           db: Session = Depends(get_auth_db), hms: Session = Depends(get_hms)):
    return controller.rights(t, user, db, hms)


@router.get("/profile")
def profile(user: sec.CurrentUser = Depends(sec.current_user), db: Session = Depends(get_auth_db)):
    return controller.profile(user, db)


@router.post("/logout")
def logout(request: Request, response: Response, user: sec.CurrentUser = Depends(sec.current_user),
           db: Session = Depends(get_auth_db)):
    return controller.logout(request, response, user, db)
