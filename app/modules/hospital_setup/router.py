from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, tenant_id
from . import controller, controller_numbering
from .models import DeptIn, SeriesIn, TenantIn


router = APIRouter(tags=["masters"])
number_series_router = APIRouter(tags=["number series"])


@router.get("/tenants")
def list_tenants(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.list_tenants(db, _)


@router.get("/tenants/{id}")
def get_tenant(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.get_tenant(id, db, _)


@router.post("/tenants", status_code=201)
def add_tenant(b: TenantIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_tenant(b, db, u)


@router.put("/tenants/{id}")
def edit_tenant(id: int, b: TenantIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_tenant(id, b, db, u)


@router.get("/departments")
def list_depts(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.list_depts(t, db)


@router.get("/departments/{id}")
def get_dept(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.get_dept(id, t, db)


@router.post("/departments", status_code=201)
def add_dept(b: DeptIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    return controller.add_dept(b, t, db, u)


@router.put("/departments/{id}")
def edit_dept(id: int, b: DeptIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
              u: CurrentUser = Depends(current_user)):
    return controller.edit_dept(id, b, t, db, u)


@number_series_router.get("/number-series")
def list_series(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_numbering.list_series(t, db)


@number_series_router.put("/number-series/{id}")
def edit_series(id: int, b: SeriesIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                u: CurrentUser = Depends(current_user)):
    return controller_numbering.edit_series(id, b, t, db, u)
