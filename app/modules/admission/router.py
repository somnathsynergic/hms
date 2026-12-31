from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, tenant_id
from . import controller, controller_statement, controller_summary
from .models import AdmissionIn, AmendIn, BedMoveIn, CancelIn, DischargeIn, SummaryIn


router = APIRouter(prefix="/admissions", tags=["admissions"])
summary_router = APIRouter(prefix="/admissions/{id}/summary", tags=["discharge summary"])
statement_router = APIRouter(tags=["registers"])


@router.get("/options")
def options(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """What the admission form chooses from."""
    return controller.options(t, db)


@router.get("")
def list_admissions(patient_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.list_admissions(patient_id, t, db)


@router.get("/{id}")
def get_admission(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.get_admission(id, t, db)


@router.post("", status_code=201)
def admit(b: AdmissionIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.admit(b, t, db, u)


@router.put("/{id}")
def edit_admission(id: int, b: AdmissionIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                   u: CurrentUser = Depends(current_user)):
    return controller.edit_admission(id, b, t, db, u)


@router.post("/{id}/cancel")
def cancel_admission(id: int, b: CancelIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                     u: CurrentUser = Depends(current_user)):
    """An admission entered by mistake is cancelled with a reason, never deleted."""
    return controller.cancel_admission(id, b, t, db, u)


@router.post("/{id}/bed")
def move_bed(id: int, b: BedMoveIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    """Allot the first bed, or transfer to another. The old bed is freed at the same moment."""
    return controller.move_bed(id, b, t, db, u)


@router.get("/{id}/clearance")
def clearance(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.clearance(id, t, db)


@router.post("/{id}/discharge")
def discharge(id: int, b: DischargeIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
              u: CurrentUser = Depends(current_user)):
    """Close the stay and free the bed. Nothing more can be issued on it."""
    return controller.discharge(id, b, t, db, u)


@summary_router.get("")
def get_summary(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_summary.get_summary(id, t, db)


@summary_router.put("")
def save_summary(id: int, b: SummaryIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                 u: CurrentUser = Depends(current_user)):
    return controller_summary.save_summary(id, b, t, db, u)


@summary_router.post("/finalise")
def finalise(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_summary.finalise(id, t, db, u)


@summary_router.post("/amend")
def amend(id: int, b: AmendIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
          u: CurrentUser = Depends(current_user)):
    """Keep a copy of the final text, then open the summary for editing."""
    return controller_summary.amend(id, b, t, db, u)


@statement_router.get("/admissions/{id}/consumption")
def statement(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_statement.statement(id, t, db)
