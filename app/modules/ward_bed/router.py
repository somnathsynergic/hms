from typing import Literal

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, tenant_id
from . import controller, controller_board
from .models import BedActionIn, BedCategoryIn, BedIn, BedStatusIn, WardIn


router = APIRouter(tags=["masters"])
board_router = APIRouter(prefix="/bed-board")


@router.get("/bed-categories")
def bed_categories(active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.bed_categories(active_only, db, _)


@router.get("/bed-categories/{id}")
def get_bed_category(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.get_bed_category(id, db, _)


@router.post("/bed-categories", status_code=201)
def add_bed_category(b: BedCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_bed_category(b, db, u)


@router.put("/bed-categories/{id}")
def edit_bed_category(id: int, b: BedCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_bed_category(id, b, db, u)


@router.get("/bed-statuses")
def bed_statuses(active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.bed_statuses(active_only, db, _)


@router.get("/bed-statuses/{id}")
def get_bed_status(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.get_bed_status(id, db, _)


@router.post("/bed-statuses", status_code=201)
def add_bed_status(b: BedStatusIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_bed_status(b, db, u)


@router.put("/bed-statuses/{id}")
def edit_bed_status(id: int, b: BedStatusIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_bed_status(id, b, db, u)


@router.get("/wards")
def list_wards(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.list_wards(t, db)


@router.get("/wards/{id}")
def get_ward(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.get_ward(id, t, db)


@router.post("/wards", status_code=201)
def add_ward(b: WardIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    return controller.add_ward(b, t, db, u)


@router.put("/wards/{id}")
def edit_ward(id: int, b: WardIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
              u: CurrentUser = Depends(current_user)):
    return controller.edit_ward(id, b, t, db, u)


@router.get("/beds")
def list_beds(ward_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.list_beds(ward_id, t, db)


@router.get("/beds/{id}")
def get_bed(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.get_bed(id, t, db)


@router.post("/beds", status_code=201)
def add_bed(b: BedIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
            u: CurrentUser = Depends(current_user)):
    return controller.add_bed(b, t, db, u)


@router.put("/beds/{id}")
def edit_bed(id: int, b: BedIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    return controller.edit_bed(id, b, t, db, u)


@board_router.get("")
def board(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Every active bed with its state and patient, and the admitted patients who have no bed."""
    return controller_board.board(t, db)


@board_router.post("/{bed_id}/{action}")
def bed_action(bed_id: int, action: Literal["ready", "block", "unblock"], b: BedActionIn, t: int = Depends(tenant_id),
               db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    """Cleaning -> free (ready); free or cleaning -> blocked; blocked -> cleaning (unblock)."""
    return controller_board.bed_action(bed_id, action, b, t, db, u)
