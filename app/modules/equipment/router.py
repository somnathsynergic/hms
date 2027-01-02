from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, tenant_id
from . import controller
from .models import AllotIn, EquipmentIn, StopIn


router = APIRouter(prefix="/equipment", tags=["equipment"])


@router.get("")
def list_equipment(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.list_equipment(t, db)


@router.get("/options")
def options(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.options(t, db)


@router.get("/{id}/usage")
def usage(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.usage(id, t, db)


@router.post("", status_code=201)
def add(b: EquipmentIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add(b, t, db, u)


@router.put("/{id}")
def edit(id: int, b: EquipmentIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
         u: CurrentUser = Depends(current_user)):
    return controller.edit(id, b, t, db, u)


@router.post("/{id}/allot")
def allot(id: int, b: AllotIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.allot(id, b, t, db, u)


@router.post("/{id}/stop")
def stop(id: int, b: StopIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.stop(id, b, t, db, u)
