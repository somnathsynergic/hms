"""Copy users, roles, permissions, sessions, login history and HR employee details from lsm_hms into the usr schema of hms_db.

Tables already in usr are left as they are; the rest are copied in one transaction. lsm_hms is only read.
Needs pg_dump and psql (set PG_BIN if they are not on PATH). Run from the project root:
python -m scripts.copy_users_to_usr
"""
import os
import subprocess

from sqlalchemy import text

from app.shared.database import hms_engine, require_lsm_engine

TABLES = ["md_roles", "md_menus", "md_role_permissions", "td_user", "td_user_roles", "td_user_session", "td_user_login_history",
          "md_hrms_department", "md_hrms_designation", "md_hrms_employee"]


def run(tool: str, engine, args: list[str], data: bytes | None = None) -> bytes:
    u = engine.url
    env = dict(os.environ, PGPASSWORD=u.password or "")
    cmd = [os.path.join(os.environ.get("PG_BIN", ""), tool), "-h", u.host, "-p", str(u.port or 5432), "-U", u.username,
           "-d", u.database, *args]
    return subprocess.run(cmd, input=data, env=env, check=True, capture_output=True).stdout


def into_usr(dump: bytes) -> bytes:
    """Rename the schema in the SQL statements, leaving the copied rows as they are."""
    out, in_data = [], False
    for line in dump.split(b"\n"):
        if in_data:
            in_data = line.rstrip(b"\r") != b"\\."
        else:
            line = line.replace(b"public.", b"usr.")
            in_data = line.startswith(b"COPY ")
        out.append(line)
    return b"\n".join(out)


def main():
    lsm_engine = require_lsm_engine()
    with hms_engine.connect() as c:
        new = [t for t in TABLES if not c.execute(text("SELECT to_regclass(:n)"), dict(n=f"usr.{t}")).scalar()]
    if not new:
        raise SystemExit("usr already has every table; nothing copied")
    dump = run("pg_dump", lsm_engine, ["--no-owner", "--no-privileges", *[f"--table=public.{t}" for t in new]])
    with hms_engine.begin() as c:
        c.execute(text("CREATE SCHEMA IF NOT EXISTS usr"))
    run("psql", hms_engine, ["-q", "-v", "ON_ERROR_STOP=1", "--single-transaction"], into_usr(dump))
    # compare every table row by row
    for t in new:
        sql = "SELECT count(*), md5(coalesce(string_agg(x::text, '' ORDER BY x::text), '')) FROM {}.{} x"
        with lsm_engine.connect() as a, hms_engine.connect() as b:
            src, dst = a.execute(text(sql.format("public", t))).one(), b.execute(text(sql.format("usr", t))).one()
        print(f"{t}: {dst[0]} of {src[0]} rows, {'identical' if tuple(src) == tuple(dst) else 'DIFFERENT'}")


if __name__ == "__main__":
    main()
