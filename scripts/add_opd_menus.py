"""Add the OPD menus, the six roles of the OPD spec (section 8.11) and their rights to the usr tables.

Safe to run again: rows that exist are left as they are, so rights changed later are kept.
Run from the project root:  python -m scripts.add_opd_menus
"""
from sqlalchemy import text

from app.config import constants
from app.shared.database import auth_engine

# screen: (label, page)
SCREENS = {
    "DOCTOR_SCHEDULE": ("Doctor schedule", "/doctor-schedule"), "APPOINTMENTS_DESK": ("Appointments and OPD desk", "/opd/desk"),
    "VITALS": ("Vitals", "/opd/vitals"), "CONSULTATION": ("My patients and consultation", "/opd/doctor"),
    "PRESCRIPTION": ("Prescription", None), "TEST_ORDERS": ("Test orders", None), "OPD_ISSUE": ("OPD issue", "/issues"),
    "TEST_LIST": ("Test list", "/tests"),
}
# V = view, A = add, E = edit; screens in the order of SCREENS
ROLES = {
    "OPD_DESK": ("OPD desk", ["V", "VAE", "", "", "", "", "", ""]),
    "OPD_DOCTOR": ("Doctor", ["V", "V", "VA", "VAE", "VAE", "VAE", "", "V"]),
    "OPD_NURSE": ("Nurse", ["", "V", "VA", "V", "V", "V", "", "V"]),
    "OPD_PHARMACIST": ("Pharmacist", ["", "", "", "", "V", "", "VA", ""]),
    "UNIT_MANAGER": ("Unit manager", ["VAE", "V", "V", "V", "V", "V", "V", "V"]),
    "SYSTEM_ADMIN": ("System admin", ["VAE", "", "", "", "", "", "", "VAE"]),
}
assert tuple(SCREENS) == constants.OPD_SCREENS


def main():
    menu = constants.OPD_MENU
    with auth_engine.begin() as db:
        for n, (screen, (label, path)) in enumerate(SCREENS.items(), 1):
            db.execute(text("""INSERT INTO md_menus(menu,submenu,menu_label,submenu_label,route_path,sort_order)
                VALUES (:m,:s,:m,:l,:p,:n) ON CONFLICT (menu,submenu) DO NOTHING"""),
                       dict(m=menu, s=screen, l=label, p=path, n=900 + n))
        for code, (name, rights) in ROLES.items():
            find = text("SELECT id FROM md_roles WHERE code=:c AND tenant_id='DEFAULT'")
            if not db.execute(find, dict(c=code)).first():
                db.execute(text("INSERT INTO md_roles(code,name,description) VALUES (:c,:n,'OPD role')"), dict(c=code, n=name))
            role = db.execute(find, dict(c=code)).scalar()
            for screen, r in zip(SCREENS, rights):
                if r:
                    db.execute(text("""INSERT INTO md_role_permissions(role_id,menu,submenu,can_view,can_add,can_edit)
                        VALUES (:r,:m,:s,:v,:a,:e) ON CONFLICT (role_id,menu,submenu) DO NOTHING"""),
                               dict(r=role, m=menu, s=screen, v="V" in r, a="A" in r, e="E" in r))
    print(f"OPD menus and roles are in place: {', '.join(ROLES)}")


if __name__ == "__main__":
    main()
