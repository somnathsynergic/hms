from fastapi import APIRouter, Depends, File, Header, UploadFile
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user
from . import controller


router = APIRouter(prefix="/bulk", tags=["bulk upload"])


@router.get("/stock-in/template")
def stock_template(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.stock_template(db, _)


@router.post("/stock-in")
def stock_upload(file: UploadFile = File(...), x_tenant_id: int | None = Header(default=None),
                 db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.stock_upload(file, x_tenant_id, db, u)


@router.get("/{key}/template")
def template(key: str, x_tenant_id: int | None = Header(default=None), db: Session = Depends(get_hms),
             _: CurrentUser = Depends(current_user)):
    return controller.template(key, x_tenant_id, db, _)


@router.post("/{key}")
def upload(key: str, file: UploadFile = File(...), x_tenant_id: int | None = Header(default=None),
           db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.upload(key, file, x_tenant_id, db, u)
