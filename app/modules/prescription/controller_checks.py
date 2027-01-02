"""The allergy and duplicate warnings (spec 6.1), and reading a visit's medicines. Imports nothing from OPD visits,
so signing can use it. The allergy check finds a direct match of words only: it does not know drug families."""
from datetime import timedelta

from ...shared.dates import now_india
from ...shared.db_helpers import one, rows

NO_MATCH = "No direct match found. Check the patient's allergies yourself."
PRODUCT_SQL = """SELECT p.id, p.name, p.short_name, p.attributes->>'generic_name' AS generic_name, g.name AS group_name
    FROM md_product p LEFT JOIN md_product_group g ON g.id=p.group_id WHERE p.id=:p"""


def _words(s: str | None) -> str:
    return " ".join((s or "").lower().split())


def _matches(allergen: str, value: str) -> bool:
    if not allergen or not value:
        return False
    if len(allergen) < 3:
        return allergen == value
    return allergen in value or (len(value) >= 4 and value in allergen)


def allergy_warnings(db, product: dict, patient_id: int) -> tuple[list[str], bool]:
    """The warnings for this medicine, and whether the patient has any recorded allergy at all."""
    p = one(db, "SELECT known_allergies, allergy_details FROM td_patient WHERE id=:i", i=patient_id)
    recorded = [a["allergen"] for a in p["allergy_details"] or []] if p["known_allergies"] == "Yes" else []
    values = [_words(product[k]) for k in ("name", "short_name", "generic_name", "group_name")]
    return [f"The patient is allergic to {a}." for a in recorded if any(_matches(_words(a), v) for v in values)], bool(recorded)


def _same(a: dict, b: dict) -> bool:
    return a["product_id"] == b["id"] or bool(_words(b["generic_name"])) and _words(a["generic_name"]) == _words(b["generic_name"])


def duplicate_warnings(db, product: dict, visit: dict, skip: int | None, before: int | None) -> list[str]:
    """`skip` is a line being replaced; `before` limits this prescription to the lines written ahead of an edited one."""
    mine = rows(db, """SELECT i.id, i.product_id, p.name, p.attributes->>'generic_name' AS generic_name
        FROM td_prescription_item i JOIN md_product p ON p.id=i.product_id
        WHERE i.visit_id=:v AND i.status='Active' ORDER BY i.id""", v=visit["id"])
    out = [f"{x['name']} is already on this prescription." for x in mine
           if x["id"] != skip and (before is None or x["id"] < before) and _same(x, product)]
    today = now_india().date()
    earlier = rows(db, """SELECT i.product_id, p.name, p.attributes->>'generic_name' AS generic_name, i.duration_days,
            (i.created_at AT TIME ZONE 'Asia/Kolkata')::date AS started
        FROM td_prescription_item i JOIN td_opd_visit v ON v.id=i.visit_id JOIN md_product p ON p.id=i.product_id
        WHERE v.tenant_id=:t AND v.patient_id=:patient AND v.id<>:v AND v.status='Completed' AND i.status='Active'
            AND i.duration_days IS NOT NULL ORDER BY i.id""", t=visit["tenant_id"], patient=visit["patient_id"], v=visit["id"])
    for x in earlier:
        last = x["started"] + timedelta(days=x["duration_days"] - 1)
        if last >= today and _same(x, product):
            out.append(f"{x['name']} from an earlier prescription runs until {last:%d-%m-%Y}.")
    return out


def warnings(db, product_id: int, visit: dict, skip: int | None = None, before: int | None = None) -> dict:
    product = one(db, PRODUCT_SQL, p=product_id)
    allergy, has_allergy = allergy_warnings(db, product, visit["patient_id"])
    return {"warnings": allergy + duplicate_warnings(db, product, visit, skip, before),
            "note": NO_MATCH if has_allergy and not allergy else None}


def unexplained_allergy(db, visit_id: int) -> str | None:
    """A medicine that matches an allergy and carries no reason, for example one recorded after the line was written."""
    for x in rows(db, """SELECT i.product_id, v.patient_id FROM td_prescription_item i JOIN td_opd_visit v ON v.id=i.visit_id
            WHERE i.visit_id=:v AND i.status='Active' AND i.warning_reason IS NULL ORDER BY i.id""", v=visit_id):
        product = one(db, PRODUCT_SQL, p=x["product_id"])
        if allergy_warnings(db, product, x["patient_id"])[0]:
            return product["name"]
    return None


def of_visit(db, visit_id: int) -> list[dict]:
    return rows(db, """SELECT i.id, i.product_id, p.name, p.attributes->>'generic_name' AS generic_name,
            p.attributes->>'strength' AS strength, i.dose, i.route, i.frequency, i.duration_days, i.instructions,
            i.warning_reason, i.status, i.stop_reason
        FROM td_prescription_item i JOIN md_product p ON p.id=i.product_id WHERE i.visit_id=:v ORDER BY i.id""", v=visit_id)
