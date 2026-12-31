"""Copy vendor and manufacturer masters from lsm_hms (md_invt_*) into hms_db.

Re-runnable: rows whose id already exists in hms_db are skipped, so edits made in HMS are kept.
lsm_hms is only read. Run from the project root: python -m scripts.import_lsm_vendors
"""
from pathlib import Path

from sqlalchemy import text

from app.shared.database import hms_engine, require_lsm_engine

MARK = "-- Vendor & manufacturer masters"


def fetch(src, table, order):
    return [dict(r) for r in src.execute(text(f"SELECT * FROM {table} ORDER BY {order}")).mappings()]


def insert(dst, table, row):
    cols = ",".join(row)
    vals = ",".join(f":{c}" for c in row)
    return dst.execute(text(f"INSERT INTO {table}({cols}) VALUES ({vals}) ON CONFLICT (id) DO NOTHING"), row).rowcount


def main():
    lsm_engine = require_lsm_engine()
    schema = Path("schema.sql").read_text(encoding="utf-8")
    ddl = schema[schema.index(MARK):]
    with lsm_engine.connect() as src, hms_engine.begin() as dst:
        dst.exec_driver_sql(ddl)
        n = dict.fromkeys(("manufacturer", "vendor_type", "vendor", "vendor_contact", "vendor_banking"), 0)
        for r in fetch(src, "md_invt_manufacturer", "manufacturer_id"):
            i = r["manufacturer_id"]
            n["manufacturer"] += insert(dst, "md_manufacturer", dict(
                id=i, code=f"MFR-{i:04d}", name=r["manufacturer_name"].strip(), is_active=r["status"] == "A",
                created_at=r["created_at"], updated_at=r["updated_at"]))
        for r in fetch(src, "md_invt_vendor_type", "vendor_type_id"):
            n["vendor_type"] += insert(dst, "md_vendor_type", dict(
                id=r["vendor_type_id"], name=r["vendor_type_name"], is_active=r["is_active"]))
        for r in fetch(src, "md_invt_vendor", "vendor_id"):
            row = {k: v for k, v in r.items() if k.startswith(("reg_", "billing_", "shipping_"))}
            row.update(id=r["vendor_id"], code=r["vendor_code"], name=r["vendor_name"].strip(),
                       vendor_type_id=r["vendor_type_id"], gstin=r["gstin"], pan=r["pan"], tan=r["tan"],
                       status=r["status"], onboarding_date=r["onboarding_date"],
                       created_by=r["created_by"], created_at=r["created_date"],
                       updated_by=r["modified_by"], updated_at=r["modified_date"] or r["created_date"])
            n["vendor"] += insert(dst, "md_vendor", row)
        for kind, pk, fields in (
            ("vendor_contact", "contact_id", ("contact_person", "designation", "phone_no", "email", "website", "is_primary")),
            ("vendor_banking", "banking_id", ("bank_name", "account_no", "ifsc_code", "branch_name", "payment_mode_pref", "is_primary")),
        ):
            for r in fetch(src, f"md_invt_{kind}", pk):
                if r["vendor_id"] is not None:
                    n[kind] += insert(dst, f"md_{kind}", dict(id=r[pk], vendor_id=r["vendor_id"], **{f: r[f] for f in fields}))
        # move the id / code sequences past the imported values
        for table in ("md_manufacturer", "md_vendor_type", "md_vendor", "md_vendor_contact", "md_vendor_banking"):
            dst.execute(text(f"SELECT setval(pg_get_serial_sequence('{table}','id'), COALESCE(max(id),0)+1, false) FROM {table}"))
        dst.execute(text("""SELECT setval('seq_manufacturer_code', COALESCE(max(substring(code from '^MFR-(\\d+)$')::int),0)+1, false)
                            FROM md_manufacturer"""))
    print("imported:", n)


if __name__ == "__main__":
    main()
