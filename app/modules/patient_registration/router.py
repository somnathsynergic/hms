from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, tenant_id
from . import controller
from .models import MergeIn, PatientIn, QuickIn


router = APIRouter(prefix="/patients", tags=["patients"])


@router.get("")
def search(q: str | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Every word typed must match one of the fields, so "ram das" finds "Ram Kumar Das"."""
    return controller.search(q, t, db)


@router.get("/{id}")
def get(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.get(id, t, db)


@router.get("/{id}/audit")
def audit(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.audit(id, t, db)


@router.post("", status_code=201)
def register(b: PatientIn, force: bool = False, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    return controller.register(b, force, t, db, u)


@router.post("/quick", status_code=201)
def quick(b: QuickIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
          u: CurrentUser = Depends(current_user)):
    return controller.quick(b, t, db, u)


@router.put("/{id}")
def update(id: int, b: PatientIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
           u: CurrentUser = Depends(current_user)):
    return controller.update(id, b, t, db, u)


@router.post("/{id}/merge")
def merge(id: int, m: MergeIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
          u: CurrentUser = Depends(current_user)):
    """Merge duplicate (m.duplicate_id) INTO surviving patient (id). Admissions move to the surviving record."""
    return controller.merge(id, m, t, db, u)
