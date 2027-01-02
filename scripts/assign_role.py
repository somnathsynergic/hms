"""Give a user a role at one hospital, take it away, or list who has what.

  python -m scripts.assign_role <user_id> <ROLE> <hospital code>            e.g. EMP001 OPD_DOCTOR TNT-0001
  python -m scripts.assign_role <user_id> <ROLE> <hospital code> --remove
  python -m scripts.assign_role --list
"""
import sys

from sqlalchemy import text

from app.shared.database import auth_engine, hms_engine


def main(args: list[str]):
    with hms_engine.connect() as hms:
        tenants = {r.code: r.id for r in hms.execute(text("SELECT id, code FROM md_tenant"))}
    codes = {str(i): c for c, i in tenants.items()}
    with auth_engine.begin() as db:
        if args == ["--list"]:
            for r in db.execute(text("""SELECT u.user_id, r.code, ur.tenant_id FROM td_user_roles ur
                    JOIN td_user u ON u.id=ur.user_id JOIN md_roles r ON r.id=ur.role_id ORDER BY 1, 2""")):
                print(r.user_id, r.code, codes.get(r.tenant_id, r.tenant_id))
            return
        remove = args[-1:] == ["--remove"]
        if len(args) != 3 + remove:
            raise SystemExit(__doc__)
        user_id, role_code, hospital = args[:3]
        user = db.execute(text("SELECT id FROM td_user WHERE user_id=:u"), dict(u=user_id)).scalar()
        role = db.execute(text("SELECT id FROM md_roles WHERE code=:c"), dict(c=role_code)).scalar()
        if user is None:
            raise SystemExit(f"No user {user_id}")
        if role is None:
            raise SystemExit(f"No role {role_code}. Run python -m scripts.add_opd_menus first")
        if hospital not in tenants:
            raise SystemExit(f"No hospital {hospital}. Hospital codes: {', '.join(tenants)}")
        key = dict(t=str(tenants[hospital]), u=user, r=role)
        if remove:
            n = db.execute(text("DELETE FROM td_user_roles WHERE tenant_id=:t AND user_id=:u AND role_id=:r"), key).rowcount
            print("Removed" if n else "The user did not have this role")
        else:
            db.execute(text("""INSERT INTO td_user_roles(tenant_id,user_id,role_id) VALUES (:t,:u,:r)
                ON CONFLICT (tenant_id,user_id,role_id) DO NOTHING"""), key)
            print(f"{user_id} now has {role_code} at {hospital}")


if __name__ == "__main__":
    main(sys.argv[1:])
