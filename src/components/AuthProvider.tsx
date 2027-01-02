"use client";
import { createContext, useCallback, useContext, useEffect, useState } from "react";
import { usePathname, useRouter } from "next/navigation";
import { api, setCsrf, setTenantHeader, setViewRoleHeader } from "@/lib/api";
import { PageLoader } from "@/components/PageLoader";
import type { OpdRights } from "@/config/constants";

export type Tenant = { id: number; code: string; name: string; is_active: boolean; opd_enabled: boolean };
type Ctx = {
  user: string; tenant: Tenant | null; tenants: Tenant[];
  opd: OpdRights; // what the user may do on the OPD screens of this hospital
  viewRoles: { code: string; name: string }[]; // roles a super admin can view as; empty for others
  viewRole: string; selectViewRole: (code: string) => void;
  selectTenant: (id: number) => void; reloadTenants: () => Promise<void>; logout: () => Promise<void>;
};
const AuthCtx = createContext<Ctx>(null as unknown as Ctx);
export const useAuth = () => useContext(AuthCtx);

export default function AuthProvider({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const path = usePathname();
  const [user, setUser] = useState<string | null>(null);
  const [tenants, setTenants] = useState<Tenant[]>([]);
  const [tenant, setTenant] = useState<Tenant | null>(null);

  const [viewRole, setViewRole] = useState("");
  const [rights, setRights] = useState<{ of: Tenant; as: string; opd: OpdRights; roles: Ctx["viewRoles"] } | null>(null);
  const here = rights && rights.of === tenant ? rights : null;
  const opd = here && here.as === viewRole ? here.opd : {}; // never another hospital's or role's rights
  useEffect(() => {
    if (!tenant?.opd_enabled) return;
    let current = true;
    api("/auth/rights").then((r) => { if (current) setRights({ of: tenant, as: viewRole, opd: r.opd, roles: r.view_roles }); }).catch(() => {});
    return () => { current = false; };
  }, [tenant, viewRole]);

  const selectViewRole = useCallback((code: string) => {
    setViewRole(code); setViewRoleHeader(code);
    localStorage.setItem("hms_view_role", code);
  }, []);

  const apply = useCallback((list: Tenant[]) => {
    const active = list.filter((t) => t.is_active);
    setTenants(list);
    const saved = Number(localStorage.getItem("hms_tenant"));
    const pick = active.find((t) => t.id === saved) ?? active[0] ?? null;
    setTenant(pick);
    setTenantHeader(pick ? String(pick.id) : "");
  }, []);

  const reloadTenants = useCallback(async () => { apply(await api<Tenant[]>("/tenants")); }, [apply]);

  useEffect(() => {
    (async () => {
      try {
        const me = await api("/auth/me");
        setCsrf(me.csrf_token);
        setUser(me.user_id);
        selectViewRole(localStorage.getItem("hms_view_role") ?? "");
        apply(await api<Tenant[]>("/tenants"));
      } catch {
        router.replace(`/login?next=${encodeURIComponent(path)}`);
      }
    })();
  }, [router, path, apply, selectViewRole]);

  if (!user) return <PageLoader full label="Loading your workspace…" />;

  const selectTenant = (id: number) => {
    const t = tenants.find((x) => x.id === id) ?? null;
    setTenant(t); setTenantHeader(t ? String(t.id) : "");
    if (t) localStorage.setItem("hms_tenant", String(t.id));
  };
  const logout = async () => {
    try { await api("/auth/logout", { method: "POST" }); } catch { /* already expired */ }
    setCsrf(""); selectViewRole(""); router.replace("/login");
  };
  return <AuthCtx.Provider value={{ user, tenant, tenants, opd, viewRoles: here?.roles ?? [], viewRole, selectViewRole, selectTenant, reloadTenants, logout }}>{children}</AuthCtx.Provider>;
}
