"""Signed prescriptions as the pharmacy sees them: medicines and allergies, never the consultation notes.
Imports nothing from the other OPD code, so issuing can use it."""
from datetime import date

from fastapi import HTTPException

from ...shared.dates import age_text
from ...shared.db_helpers import _nf, one, rows

# what was given against a visit and not returned, by medicine
ISSUED = """SELECT x.product_id, sum(x.quantity - COALESCE((SELECT sum(r.quantity) FROM td_return_item r WHERE r.issue_item_id=x.id), 0)) AS quantity
    FROM td_issue i JOIN td_issue_item x ON x.issue_id=i.id WHERE i.opd_visit_id=:v GROUP BY x.product_id"""

SQL = """SELECT v.id AS visit_id, v.visit_no, v.visit_date, v.token_no, v.patient_id, v.doctor_id, e.title || ' ' || e.full_name AS doctor_name,
        concat_ws(' ', p.title, p.first_name, p.middle_name, p.last_name) AS patient_name, p.lsm_patient_id, p.hospital_uhid, p.mobile,
        p.gender, p.date_of_birth, p.known_allergies, p.allergy_details, c.signed_at
    FROM td_opd_visit v JOIN td_opd_consultation c ON c.visit_id=v.id JOIN td_patient p ON p.id=v.patient_id
    JOIN md_employee e ON e.id=v.doctor_id
    WHERE v.tenant_id=:t AND v.status='Completed'
        AND EXISTS (SELECT 1 FROM td_prescription_item i WHERE i.visit_id=v.id AND i.status='Active')"""


def _fill(db, v: dict) -> dict:
    v["age"] = age_text(v.pop("date_of_birth"))
    given = {r["product_id"]: float(r["quantity"]) for r in rows(db, ISSUED, v=v["visit_id"])}
    v["items"] = rows(db, """SELECT i.id, i.product_id, p.name, p.attributes->>'generic_name' AS generic_name,
            p.attributes->>'strength' AS strength, i.dose, i.route, i.frequency, i.duration_days, i.instructions, i.warning_reason
        FROM td_prescription_item i JOIN md_product p ON p.id=i.product_id WHERE i.visit_id=:v AND i.status='Active' ORDER BY i.id""",
                      v=v["visit_id"])
    for i in v["items"]:
        i["issued"] = given.get(i["product_id"], 0)
    v["issue_numbers"] = [r["issue_no"] for r in rows(db, "SELECT issue_no FROM td_issue WHERE opd_visit_id=:v ORDER BY id", v=v["visit_id"])]
    return v


def signed_on(on: date, t: int, db):
    found = rows(db, SQL + " AND (c.signed_at AT TIME ZONE 'Asia/Kolkata')::date=:on ORDER BY c.signed_at", t=t, on=on)
    return [_fill(db, v) for v in found]


def one_signed(visit_id: int, t: int, db):
    return _fill(db, one(db, SQL + " AND v.id=:v", t=t, v=visit_id) or _nf())


def check_issue(db, visit_id: int, patient_id: int, product_ids: list[int], t: int) -> int:
    """Holds the visit until commit, so a medicine cannot be stopped meanwhile, and returns the prescriber."""
    v = one(db, "SELECT patient_id, doctor_id, status FROM td_opd_visit WHERE id=:i AND tenant_id=:t FOR UPDATE", i=visit_id, t=t)
    if not v or v["patient_id"] != patient_id:
        raise HTTPException(400, "This OPD visit is not a visit of this patient")
    if v["status"] != "Completed":
        raise HTTPException(400, "Medicines are issued only after the doctor signs")
    prescribed = {r["product_id"] for r in rows(db, "SELECT product_id FROM td_prescription_item WHERE visit_id=:v AND status='Active'", v=visit_id)}
    for n, product_id in enumerate(product_ids, 1):
        if product_id not in prescribed:
            raise HTTPException(400, f"Item {n}: this is not on the prescription. Ask the doctor to change the medicine first")
    return v["doctor_id"]
