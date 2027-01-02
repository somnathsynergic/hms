"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { ChevronRight, Home } from "lucide-react";
import { cn } from "@/lib/cn";

const LABELS: Record<string, string> = { dashboard: "Dashboard", patients: "Patients", new: "Register", tenants: "Tenant", departments: "Department", wards: "Ward", beds: "Bed", "bed-statuses": "Bed Status", "bed-categories": "Bed Category", "payment-categories": "Payment Category", schemes: "Scheme", "staff-categories": "Staff Category", designations: "Designation", employees: "Employee", profile: "Profile", vendors: "Vendor", manufacturers: "Manufacturer", products: "Product", categories: "Category", subcategories: "Subcategory", "product-groups": "Group", units: "Unit", opd: "OPD", visits: "Consultation", appointments: "Appointments", desk: "OPD desk", vitals: "Vitals", doctor: "My patients", "doctor-schedule": "Doctor schedule", tests: "Test list", "stock-in": "Stock In", stock: "Current Stock", "sale-rates": "Item Sale Rate", issues: "Issue Items", damage: "Damage", returns: "Return" };
const GROUP: Record<string, string> = { patients: "Clinical", tenants: "Masters", departments: "Masters", wards: "Masters", beds: "Masters", "bed-statuses": "Masters", "bed-categories": "Masters", "payment-categories": "Masters", schemes: "Masters", "staff-categories": "HRMS", designations: "HRMS", employees: "HRMS", vendors: "Masters", manufacturers: "Masters", products: "Masters", categories: "Masters", subcategories: "Masters", "product-groups": "Masters", units: "Masters", "stock-in": "Inventory", stock: "Inventory", "sale-rates": "Inventory", issues: "Inventory", damage: "Inventory", returns: "Inventory", "doctor-schedule": "OPD", tests: "OPD" };

export function Breadcrumb({ last }: { last?: string }) {
  const parts = usePathname().split("/").filter(Boolean);
  const crumbs: { label: string; href?: string }[] = [];
  if (GROUP[parts[0]]) crumbs.push({ label: GROUP[parts[0]] });
  parts.forEach((p, i) => crumbs.push({ label: i === parts.length - 1 && last ? last : LABELS[p] ?? p, href: i < parts.length - 1 && p !== "opd" && p !== "visits" ? "/" + parts.slice(0, i + 1).join("/") : undefined }));
  return (
    <nav className="flex min-w-0 flex-wrap items-center gap-x-2 gap-y-1 text-[13px] text-slate-500">
      <Link href="/dashboard" className="flex items-center gap-1.5 hover:text-brand-700"><Home className="size-3.5" />Home</Link>
      {crumbs.map((c, i) => (
        <span key={i} className="flex items-center gap-2"><ChevronRight className="size-3.5 text-slate-300" />
          {c.href ? <Link href={c.href} className="hover:text-brand-700">{c.label}</Link> : <span className={i === crumbs.length - 1 ? "font-semibold text-ink" : ""}>{c.label}</span>}</span>))}
    </nav>
  );
}

export function PageHeader({ title, subtitle, eyebrow, crumb, children }: { title: string; subtitle?: string; eyebrow?: string; crumb?: string; children?: React.ReactNode }) {
  return (
    <div className="mb-6">
      <div className="flex flex-wrap items-center justify-between gap-3"><Breadcrumb last={crumb} /><div className="flex flex-wrap items-center gap-2">{children}</div></div>
      <div className="mt-5">{eyebrow && <div className="eyebrow mb-1">{eyebrow}</div>}<h1 className="page-title">{title}</h1>{subtitle && <p className="mt-1 text-sm text-slate-500">{subtitle}</p>}</div>
    </div>
  );
}

export const Card = ({ className, ...p }: React.ComponentProps<"div">) => <div className={cn("card", className)} {...p} />;

export function CardHeader({ icon: Icon, title, subtitle, tone = "amber" }: { icon: React.ElementType; title: string; subtitle?: string; tone?: "amber" | "brand" }) {
  return (
    <div className={cn("flex items-center gap-3 border-b px-5 py-4", tone === "amber" ? "border-amber-100 bg-amber-50/60" : "border-brand-100 bg-brand-50/60")}>
      <span className={cn("grid size-9 place-items-center rounded-lg text-white", tone === "amber" ? "bg-amber-400" : "bg-brand-500")}><Icon className="size-4" /></span>
      <div><div className="text-sm font-semibold text-ink">{title}</div>{subtitle && <div className="text-xs text-slate-500">{subtitle}</div>}</div>
    </div>
  );
}

export function StatCard({ label, value, icon: Icon, tone }: { label: string; value: React.ReactNode; icon: React.ElementType; tone: string }) {
  return (
    <Card className="animate-slide-up flex items-center gap-4 p-5 transition hover:-translate-y-0.5 hover:shadow-lg">
      <div className={cn("grid size-11 place-items-center rounded-xl", tone)}><Icon className="size-5" /></div>
      <div><div className="text-2xl font-semibold text-ink">{value}</div><div className="text-xs text-slate-500">{label}</div></div>
    </Card>
  );
}

/** Rounded bordered wrapper for `.tbl` tables. */
export const TableWrap = ({ children }: { children: React.ReactNode }) => <div className="overflow-hidden rounded-2xl bg-white ring-1 ring-brand-100"><div className="overflow-x-auto">{children}</div></div>;

export function Pager({ total, page, size, setPage, setSize }: { total: number; page: number; size: number; setPage: (n: number) => void; setSize: (n: number) => void }) {
  const pages = Math.max(1, Math.ceil(total / size));
  const nums = Array.from({ length: pages }, (_, i) => i + 1).filter((n) => n === 1 || n === pages || Math.abs(n - page) <= 1);
  const from = total ? (page - 1) * size + 1 : 0, to = Math.min(total, page * size);
  const bx = "touch grid size-9 place-items-center rounded-lg text-sm transition disabled:opacity-40";
  return (
    <div className="flex flex-wrap items-center justify-between gap-3 px-1 pt-4 text-sm text-slate-500">
      <label className="flex items-center gap-2">Show
        <select className="touch rounded-lg border border-brand-200 bg-white px-2 py-1.5 text-slate-700 outline-none" value={size} onChange={(e) => { setSize(Number(e.target.value)); setPage(1); }}>
          {PAGE_SIZES.map((n) => <option key={n}>{n}</option>)}</select>entries</label>
      <div className="flex items-center gap-1">
        <button className={`${bx} ring-1 ring-brand-100 hover:bg-brand-50`} disabled={page <= 1} onClick={() => setPage(page - 1)}>‹</button>
        {nums.map((n, i) => (<span key={n} className="flex items-center gap-1">{i > 0 && n - nums[i - 1] > 1 && <span>…</span>}
          <button className={`${bx} font-semibold ${n === page ? "bg-brand-600 text-white shadow" : "hover:bg-brand-50"}`} onClick={() => setPage(n)}>{n}</button></span>))}
        <button className={`${bx} ring-1 ring-brand-100 hover:bg-brand-50`} disabled={page >= pages} onClick={() => setPage(page + 1)}>›</button>
      </div>
      <span>Showing {from} to {to} of {total} entries</span>
    </div>
  );
}

export function SearchBox({ value, onChange, placeholder }: { value: string; onChange: (v: string) => void; placeholder?: string }) {
  return <div className="mb-5 max-w-sm"><SearchInput value={value} onChange={onChange} placeholder={placeholder} /></div>;
}
import { Search } from "lucide-react";
import { Input } from "./Fields";
import { PAGE_SIZES } from "@/config/constants";
const SearchInput = ({ value, onChange, placeholder }: { value: string; onChange: (v: string) => void; placeholder?: string }) =>
  <Input leftIcon={Search} placeholder={placeholder} value={value} onChange={(e) => onChange(e.target.value)} />;
