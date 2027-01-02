"""Copy units, categories and subcategories from lsm_hms (md_invt_*) into hms_db.

Re-runnable: rows whose id already exists in hms_db are skipped. lsm_hms is only read.
Run from the project root: python -m scripts.import_lsm_product_masters
"""
from pathlib import Path

from sqlalchemy import text

from app.shared.database import hms_engine, require_lsm_engine

MARK = "-- Product and product classification masters"

# source table, source id, source name, target table, code prefix, code sequence, parent column
TABLES = (
    ("md_invt_unit", "unit_id", "unit_name", "md_unit", "UNT", "seq_unit_code", None),
    ("md_invt_category", "category_id", "category_name", "md_category", "CAT", "seq_category_code", None),
    ("md_invt_subcategory", "subcategory_id", "subcategory_name", "md_subcategory", "SCT", "seq_subcategory_code", "category_id"),
)


def main():
    lsm_engine = require_lsm_engine()
    schema = Path("schema.sql").read_text(encoding="utf-8")
    with lsm_engine.connect() as src, hms_engine.begin() as dst:
        dst.exec_driver_sql(schema[schema.index(MARK):])
        for source, pk, name, target, prefix, seq, parent in TABLES:
            added = 0
            for r in src.execute(text(f"SELECT * FROM {source} ORDER BY {pk}")).mappings():
                row = dict(id=r[pk], code=f"{prefix}-{r[pk]:04d}", name=r[name].strip(), is_active=r["status"] == "A")
                if parent:
                    row[parent] = r[parent]
                added += dst.execute(text(f"INSERT INTO {target}({','.join(row)}) VALUES ({','.join(':' + c for c in row)}) "
                                          "ON CONFLICT (id) DO NOTHING"), row).rowcount
            # move the id and code sequences past the imported values
            dst.execute(text(f"SELECT setval(pg_get_serial_sequence('{target}','id'), COALESCE(max(id),0)+1, false) FROM {target}"))
            dst.execute(text(f"""SELECT setval('{seq}', COALESCE(max(substring(code from '^{prefix}-(\\d+)$')::int),0)+1, false) FROM {target}"""))
            print(target, "added", added)


if __name__ == "__main__":
    main()
