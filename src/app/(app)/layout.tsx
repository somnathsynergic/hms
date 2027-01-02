"use client";
import { useEffect, useState, useSyncExternalStore } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { BadgeCheck, BedDouble, BriefcaseMedical, IdCard, Building2, ChevronDown, ChevronLeft, ChevronRight, Database, HeartPulse, Hospital, Layers, LayoutDashboard, LogOut, Network, PanelLeftClose, PanelLeftOpen, ShieldPlus, Stethoscope, Tags, UserCog, UserRound, Wallet, Users, Truck, Factory, Package, FolderTree, Folder, Boxes, Ruler, Warehouse, PackagePlus, PackageMinus, PackageX, Undo2, ClipboardList, IndianRupee, Gift, ReceiptIndianRupee, Hash, BellRing, ArrowLeftRight, ClipboardCheck, ScrollText, Store, BookOpen, MonitorSpeaker, CalendarCheck, CalendarClock, ConciergeBell, Activity, Menu, FlaskConical, UsersRound, Eye } from "lucide-react";
import AuthProvider, { useAuth } from "@/components/AuthProvider";
import NavProgress from "@/components/NavProgress";
import { MenuItem, Popover, Select } from "@/components/ui";
import { NARROW_SCREEN, type OpdScreen } from "@/config/constants";

type Item = { href: string; label: string; icon: React.ElementType };
const TOP: Item = { href: "/dashboard", label: "Dashboard", icon: LayoutDashboard };
const MASTERS = { key: "masters", label: "Masters", icon: Database, items: [
  { href: "/tenants", label: "Tenant", icon: Building2 }, { href: "/departments", label: "Department", icon: Network },
  { href: "/wards", label: "Ward", icon: Hospital }, { href: "/payment-categories", label: "Payment Category", icon: Wallet }, { href: "/schemes", label: "Scheme", icon: ShieldPlus }, { href: "/bed-categories", label: "Bed Category", icon: Layers }, { href: "/bed-statuses", label: "Bed Status", icon: Tags }, { href: "/beds", label: "Bed", icon: BedDouble },
  { href: "/packages", label: "Package", icon: Gift }, { href: "/rates", label: "Rate Card", icon: ReceiptIndianRupee },
  { href: "/number-series", label: "Number Series", icon: Hash },
  { href: "/vendors", label: "Vendor", icon: Truck }, { href: "/manufacturers", label: "Manufacturer", icon: Factory },
  { href: "/categories", label: "Category", icon: FolderTree }, { href: "/subcategories", label: "Subcategory", icon: Folder }, { href: "/product-groups", label: "Group", icon: Boxes }, { href: "/products", label: "Product", icon: Package }, { href: "/units", label: "Unit", icon: Ruler }] };
const CLINICAL = { key: "clinical", label: "Clinical", icon: Stethoscope, items: [
  { href: "/patients", label: "Patients", icon: Users }, { href: "/admissions", label: "Admissions", icon: ClipboardList },
  { href: "/bed-board", label: "Bed board", icon: BedDouble }] };
const HRMS = { key: "hrms", label: "HRMS", icon: BriefcaseMedical, items: [
  { href: "/staff-categories", label: "Staff Category", icon: UserCog }, { href: "/designations", label: "Designation", icon: BadgeCheck },
  { href: "/employees", label: "Employee", icon: IdCard }] };
const INVENTORY = { key: "inventory", label: "Inventory", icon: Warehouse, items: [
  { href: "/stock-in", label: "Stock In", icon: PackagePlus }, { href: "/stock", label: "Current Stock", icon: ClipboardList }, { href: "/stock-alerts", label: "Stock Alerts", icon: BellRing }, { href: "/requisitions", label: "Requisitions", icon: ArrowLeftRight }, { href: "/stock-count", label: "Stock Count", icon: ClipboardCheck }, { href: "/stock-ledger", label: "Stock Ledger", icon: ScrollText }, { href: "/stores", label: "Stock Points", icon: Store }, { href: "/sale-rates", label: "Item Sale Rate", icon: IndianRupee }, { href: "/damage", label: "Damage", icon: PackageX }, { href: "/returns", label: "Return", icon: Undo2 }, { href: "/issues", label: "Issue Items", icon: PackageMinus }, { href: "/registers", label: "Registers", icon: BookOpen }, { href: "/equipment", label: "Equipment", icon: MonitorSpeaker }] };
type Group = { key: string; label: string; icon: React.ElementType; items: Item[] };
/** Shown only where OPD is on, and only the screens the user may view. */
const OPD: (Item & { screen: OpdScreen })[] = [
  { href: "/opd/appointments", label: "Appointments", icon: CalendarCheck, screen: "APPOINTMENTS_DESK" }, { href: "/opd/desk", label: "OPD desk", icon: ConciergeBell, screen: "APPOINTMENTS_DESK" },
  { href: "/opd/vitals", label: "Vitals", icon: Activity, screen: "VITALS" }, { href: "/opd/doctor", label: "My patients", icon: UsersRound, screen: "CONSULTATION" },
  { href: "/doctor-schedule", label: "Doctor schedule", icon: CalendarClock, screen: "DOCTOR_SCHEDULE" }, { href: "/tests", label: "Test list", icon: FlaskConical, screen: "TEST_LIST" }];

const watchNarrow = (changed: () => void) => {
  const m = window.matchMedia(NARROW_SCREEN);
  m.addEventListener("change", changed);
  return () => m.removeEventListener("change", changed);
};
const isOn = (path: string, href: string, all: Item[]) =>
  path === href || (path.startsWith(href + "/") && !all.some((o) => o.href !== href && o.href.startsWith(href + "/") && path.startsWith(o.href)));

function Shell({ children }: { children: React.ReactNode }) {
  const { user, tenant, tenants, opd, viewRoles, viewRole, selectViewRole, selectTenant, logout } = useAuth();
  const path = usePathname();
  const router = useRouter();
  const [saved, setCollapsed] = useState(false);
  const narrow = useSyncExternalStore(watchNarrow, () => window.matchMedia(NARROW_SCREEN).matches, () => false);
  const collapsed = saved && !narrow; // the drawer of a narrow screen is always full width
  const [drawer, setDrawer] = useState(false);
  useEffect(() => {
    const k = (e: KeyboardEvent) => e.key === "Escape" && setDrawer(false);
    document.addEventListener("keydown", k); return () => document.removeEventListener("keydown", k);
  }, []);
  useEffect(() => { setCollapsed(localStorage.getItem("hms_sidebar") === "1"); }, []);
  const toggle = () => setCollapsed((c) => { localStorage.setItem("hms_sidebar", c ? "0" : "1"); return !c; });
  useEffect(() => {
    const k = (e: KeyboardEvent) => { if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "b") { e.preventDefault(); toggle(); } };
    document.addEventListener("keydown", k); return () => document.removeEventListener("keydown", k);
  }, []);
  const [open, setOpen] = useState<string | null>("masters"); // one group open at a time
  const opdItems = OPD.filter((i) => opd[i.screen]?.view);
  const groups: Group[] = [MASTERS, INVENTORY, HRMS, CLINICAL, ...(opdItems.length ? [{ key: "opd", label: "OPD", icon: Stethoscope, items: opdItems }] : [])];
  const all = groups.flatMap((g) => g.items);

  useEffect(() => { const g = groups.find((g) => g.items.some((i) => isOn(path, i.href, all))); if (g) setOpen(g.key); }, [path, opdItems.length]); // eslint-disable-line react-hooks/exhaustive-deps

  const link = (i: Item, sub = false) => {
    const on = isOn(path, i.href, all) || path === i.href;
    return (
      <Link key={i.href} href={i.href} title={collapsed ? i.label : undefined}
        className={`touch group flex items-center gap-3 rounded-xl px-3 py-2.5 text-[13px] font-medium transition-all duration-200 ${sub ? "ml-3" : ""} ${on ? "bg-white text-brand-800 shadow-md" : "text-white/85 hover:bg-white/10 hover:text-white"}`}>
        <i.icon className="size-[18px] shrink-0" />
        {!collapsed && <><span className="flex-1">{i.label}</span><ChevronRight className={`size-3.5 transition ${on ? "opacity-100" : "opacity-40 group-hover:translate-x-0.5"}`} /></>}
      </Link>);
  };

  const group = (g: Group) => {
    const active = g.items.some((i) => isOn(path, i.href, all));
    return (
      <div key={g.key} className="group/fly relative">
        {collapsed && (
          <div className="invisible absolute left-full top-0 z-50 pl-3 opacity-0 transition duration-150 group-hover/fly:visible group-hover/fly:opacity-100">
            <div className="w-52 rounded-2xl bg-brand-800 p-2 shadow-2xl ring-1 ring-white/10">
              <div className="px-3 pb-1.5 pt-1 text-[11px] font-semibold uppercase tracking-wider text-white/50">{g.label}</div>
              {g.items.map((i) => (
                <Link key={i.href} href={i.href} className={`flex items-center gap-3 rounded-xl px-3 py-2 text-[13px] font-medium transition ${isOn(path, i.href, all) ? "bg-white text-brand-800" : "text-white/85 hover:bg-white/10"}`}><i.icon className="size-4" />{i.label}</Link>))}
            </div>
          </div>)}
        <button onClick={() => (collapsed ? toggle() : setOpen((o) => (o === g.key ? null : g.key)))}
          className={`touch flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-[13px] font-medium transition hover:bg-white/10 ${active ? "text-white" : "text-white/85"}`}>
          <g.icon className="size-[18px] shrink-0" />
          {!collapsed && <><span className="flex-1 text-left">{g.label}</span><ChevronDown className={`size-4 opacity-70 transition-transform duration-300 ${open === g.key ? "rotate-180" : ""}`} /></>}
        </button>
        {!collapsed && (
          <div className={`grid transition-all duration-300 ${open === g.key ? "grid-rows-[1fr] opacity-100" : "grid-rows-[0fr] opacity-0"}`}>
            <div className="overflow-hidden"><div className="ml-5 mt-1 space-y-1 border-l border-white/15 pl-2">{g.items.map((i) => link(i, false))}</div></div>
          </div>)}
      </div>);
  };

  return (
    <div className="relative min-h-screen">
      <NavProgress />
      {drawer && <div aria-hidden onClick={() => setDrawer(false)} className="fixed inset-0 z-30 bg-brand-900/40 lg:hidden" />}
      <aside onClick={(e) => (e.target as HTMLElement).closest("a") && setDrawer(false)}
        className={`print:hidden fixed inset-y-0 left-0 z-40 flex flex-col bg-brand-700 text-white transition-[width,transform,visibility] duration-300 lg:z-20 ${collapsed ? "w-[76px]" : "w-[248px]"} ${drawer ? "" : "max-lg:invisible max-lg:-translate-x-full"}`}>
        <button onClick={toggle} aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"}
          className="absolute -right-3.5 top-[54px] z-30 grid max-lg:hidden size-7 place-items-center rounded-full bg-white text-brand-700 shadow-lg ring-1 ring-brand-100 transition hover:scale-110 hover:bg-brand-50">
          <ChevronLeft className={`size-4 transition-transform duration-300 ${collapsed ? "rotate-180" : ""}`} /></button>
        <div className="flex h-[70px] items-center gap-3 px-5">
          <div className="grid size-10 shrink-0 place-items-center rounded-xl bg-white/15"><HeartPulse className="size-5 text-coral" /></div>
          {!collapsed && <div className="animate-fade-in leading-tight"><div className="text-sm font-bold tracking-wide">LIFE SAFE <span className="text-coral">HMS</span></div><div className="text-[10px] text-white/60">Hospital Management</div></div>}
        </div>
        <nav className={`flex-1 space-y-1.5 border-t border-white/10 px-2.5 pt-3 ${collapsed ? "overflow-visible" : "overflow-y-auto"}`}>
          {link(TOP)}
          {group(MASTERS)}
          {group(INVENTORY)}
          {group(HRMS)}
          {group(CLINICAL)}
          {groups.slice(4).map(group)}
        </nav>
        <svg viewBox="0 0 200 40" className="mx-5 mb-3 h-8 opacity-30" fill="none" stroke="white" strokeWidth="1.5"><polyline points="0,22 50,22 60,8 70,34 80,22 120,22 130,4 142,36 152,22 200,22" strokeDasharray="1000" className="animate-pulse-line" /></svg>
        <button onClick={toggle} title="Toggle sidebar (Ctrl+B)" className="touch m-2.5 flex items-center max-lg:hidden gap-3 rounded-xl border-t border-white/10 px-3 py-3 text-[13px] font-medium text-white/85 transition hover:bg-white/10">
          {collapsed ? <PanelLeftOpen className="size-[18px]" /> : <PanelLeftClose className="size-[18px]" />}{!collapsed && <>Collapse<kbd className="ml-auto rounded bg-white/10 px-1.5 py-0.5 text-[10px] text-white/60">Ctrl B</kbd></>}
        </button>
      </aside>

      <div className={`relative z-10 transition-[padding] duration-300 print:!pl-0 ${collapsed ? "lg:pl-[76px]" : "lg:pl-[248px]"}`}>
        <header className="flex h-[68px] items-center justify-between gap-2 px-2 sm:px-6 print:hidden">
          <button type="button" aria-label="Open menu" aria-expanded={drawer} onClick={() => setDrawer(true)} className="icon-btn shrink-0 lg:hidden"><Menu className="size-5" /></button>
          <div className="relative mr-auto min-w-0">
            <Building2 className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-brand-600" />
            <Select variant="pill" className="touch max-w-full truncate" aria-label="Tenant" value={tenant?.id ?? ""} onChange={(e) => selectTenant(Number(e.target.value))}>
              {tenants.filter((t) => t.is_active).map((t) => <option key={t.id} value={t.id}>{t.name}</option>)}
            </Select>
            <ChevronDown className="pointer-events-none absolute right-3 top-1/2 size-4 -translate-y-1/2 text-slate-500" />
          </div>
          {viewRoles.length > 0 && (
            <div className="relative min-w-0">
              <Eye className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-brand-600" />
              <Select variant="pill" className={`touch max-w-full truncate ${viewRole ? "!bg-amber-50 !ring-amber-300" : ""}`} aria-label="View as role"
                value={viewRole} onChange={(e) => selectViewRole(e.target.value)}>
                <option value="">My own roles</option>
                {viewRoles.map((r) => <option key={r.code} value={r.code}>As {r.name}</option>)}
              </Select>
              <ChevronDown className="pointer-events-none absolute right-3 top-1/2 size-4 -translate-y-1/2 text-slate-500" />
            </div>)}
          <Popover trigger={() => (
            <button className="touch flex items-center gap-2.5 rounded-full bg-white py-1.5 pl-1.5 pr-4 shadow-sm ring-1 ring-brand-100 transition hover:shadow-md">
              <span className="grid size-8 place-items-center rounded-full bg-brand-600 text-sm font-semibold text-white">{user[0]?.toUpperCase()}</span>
              <span className="text-sm font-semibold text-ink max-sm:hidden">{user}</span>
            </button>)}>
            {(close) => (<>
              <MenuItem icon={UserRound} onClick={() => { close(); router.push("/profile"); }}>View Profile</MenuItem>
              <div className="my-1 h-px bg-brand-100" />
              <MenuItem icon={LogOut} danger onClick={() => { close(); logout(); }}>Logout</MenuItem></>)}
          </Popover>
        </header>
        <main key={`${tenant?.id}:${viewRole}`} className="px-2 pb-4 sm:px-5 sm:pb-8 print:p-0">
          <div className="min-h-[calc(100vh-100px)] animate-fade-in rounded-[28px] bg-white p-4 shadow-sm sm:p-7 ring-1 ring-brand-100/60 print:p-0 print:shadow-none print:ring-0">
            {tenant ? children : <div className="py-20 text-center text-slate-500">No active tenant. Create one in Tenant Master.</div>}
          </div>
        </main>
      </div>
    </div>
  );
}

export default function Layout({ children }: { children: React.ReactNode }) {
  return <AuthProvider><Shell>{children}</Shell></AuthProvider>;
}
