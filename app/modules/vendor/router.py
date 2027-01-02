from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user
from . import controller
from .models import ManufacturerIn, VendorIn


router = APIRouter(tags=["inventory masters"])


@router.get("/manufacturers")
def list_manufacturers(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.list_manufacturers(db, _)


@router.post("/manufacturers", status_code=201)
def add_manufacturer(b: ManufacturerIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_manufacturer(b, db, u)


@router.put("/manufacturers/{id}")
def edit_manufacturer(id: int, b: ManufacturerIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_manufacturer(id, b, db, u)


@router.get("/vendor-types")
def vendor_types(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.vendor_types(db, _)


@router.get("/vendors")
def list_vendors(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.list_vendors(db, _)


@router.get("/vendors/{id}")
def get_vendor(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.get_vendor(id, db, _)


@router.post("/vendors", status_code=201)
def add_vendor(b: VendorIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_vendor(b, db, u)


@router.put("/vendors/{id}")
def edit_vendor(id: int, b: VendorIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_vendor(id, b, db, u)
