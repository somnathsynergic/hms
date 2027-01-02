from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from sqlalchemy.exc import IntegrityError
from fastapi.middleware.cors import CORSMiddleware

from .config.settings import settings
from .modules.users_access import main as users_access
from .modules.hospital_setup import main as hospital_setup
from .modules.tariff import main as tariff
from .modules.staff import main as staff
from .modules.ward_bed import main as ward_bed
from .modules.patient_registration import main as patient_registration
from .modules.vendor import main as vendor
from .modules.inventory import main as inventory
from .modules.bulk_upload import main as bulk_upload
from .modules.pharmacy import main as pharmacy
from .modules.admission import main as admission
from .modules.equipment import main as equipment
from .modules.appointment_scheduling import main as appointment_scheduling
from .modules.opd_management import main as opd_management
from .modules.vital_signs import main as vital_signs
from .modules.test_orders import main as test_orders
from .modules.prescription import main as prescription

app = FastAPI(title="HMS API")
app.add_middleware(CORSMiddleware, allow_origins=settings.cors_origins.split(","), allow_credentials=True,
                   allow_methods=["*"], allow_headers=["*"])
for r in (users_access.router, hospital_setup.router, tariff.scheme_router, staff.staff_category_router,
          ward_bed.router, staff.router, patient_registration.router, vendor.router,
          inventory.product_router, inventory.stock_router, bulk_upload.router, pharmacy.issue_router,
          pharmacy.return_router, tariff.rate_router, hospital_setup.number_series_router, admission.router,
          ward_bed.board_router, admission.summary_router, inventory.point_router, pharmacy.register_router,
          admission.statement_router, equipment.router, appointment_scheduling.router,
          opd_management.router, vital_signs.router,
          test_orders.router, prescription.router):
    app.include_router(r, prefix="/api")


@app.exception_handler(IntegrityError)
async def integrity_handler(_: Request, e: IntegrityError):
    msg = str(e.orig).lower()
    if "unique" in msg or "duplicate" in msg:
        return JSONResponse({"detail": "A record with this name / code already exists"}, status_code=409)
    return JSONResponse({"detail": "Invalid reference or value"}, status_code=400)


@app.get("/api/health")
def health():
    return {"ok": True}
