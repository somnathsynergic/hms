"""Controlled drug registers (PHA-5), implant tracking (PHA-6) and the patient consumption statement (PHA-7)."""
from datetime import date, timedelta

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..shared.db_helpers import rows
from ..shared.security import tenant_id
from .issues import PATIENT


router = APIRouter(tags=["registers"])
SCHEDULE = "p.attributes->>'drug_schedule'"


@router.get("/registers/controlled")
def controlled(schedule: str = "H1", date_from: date | None = None, date_to: date | None = None,
               t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Every movement of a Schedule H1, X or narcotic medicine: who prescribed, who received, and the balance held."""
    d1, d2 = date_from or date.today() - timedelta(days=30), date_to or date.today()
    return rows(db, f"""SELECT * FROM (
        SELECT x.id, x.created_at, x.created_by, x.txn_type, x.delta, p.name AS product_name, u.name AS unit_name, b.batch_no,
          COALESCE(i.issue_no, rt.return_no, si.entry_no, d.damage_no, rq.req_no, c.count_no) AS document,
          {PATIENT}, pt.address_line1, pt.city, e.full_name AS prescriber, e.registration_no AS prescriber_reg,
          h.address AS prescriber_address,
          -- balance of the hospital as a whole, across stock points
          sum(x.delta) OVER (PARTITION BY x.product_id ORDER BY x.id) AS balance
        FROM td_stock_txn x JOIN md_product p ON p.id=x.product_id JOIN md_tenant h ON h.id=x.tenant_id
        LEFT JOIN md_unit u ON u.id=p.unit_id LEFT JOIN td_batch b ON b.id=x.batch_id
        LEFT JOIN td_return rt ON rt.id=x.return_id LEFT JOIN td_issue i ON i.id=COALESCE(x.issue_id, rt.issue_id)
        LEFT JOIN td_patient pt ON pt.id=i.patient_id LEFT JOIN md_employee e ON e.id=i.prescriber_id
        LEFT JOIN td_stock_in si ON si.id=x.stock_in_id LEFT JOIN td_damage d ON d.id=x.damage_id
        LEFT JOIN td_requisition rq ON rq.id=x.requisition_id LEFT JOIN td_count c ON c.id=x.count_id
        WHERE x.tenant_id=:t AND {SCHEDULE}=:s) q
        WHERE created_at >= :d1 AND created_at < :d2 ORDER BY product_name, id""",
                t=t, s=schedule, d1=d1, d2=d2 + timedelta(days=1))


@router.get("/registers/implants")
def implants(q: str = "", t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Where each implant went, by serial or batch, for a recall."""
    return rows(db, f"""SELECT x.id, i.issue_date, i.issue_no, p.name AS product_name, x.serial_no, b.batch_no, {PATIENT},
          a.ip_number, e.full_name AS surgeon,
          COALESCE((SELECT sum(r.quantity) FROM td_return_item r WHERE r.issue_item_id=x.id), 0) AS returned
        FROM td_issue_item x JOIN td_issue i ON i.id=x.issue_id JOIN md_product p ON p.id=x.product_id
        JOIN td_patient pt ON pt.id=i.patient_id LEFT JOIN td_batch b ON b.id=x.batch_id
        LEFT JOIN td_admission a ON a.id=i.admission_id LEFT JOIN md_employee e ON e.id=i.surgeon_id
        WHERE i.tenant_id=:t AND x.is_implant
          AND (:q='' OR concat_ws(' ', p.name, x.serial_no, b.batch_no, a.ip_number) ILIKE '%' || :q || '%')
        ORDER BY i.id DESC, x.id""", t=t, q=q.strip())
