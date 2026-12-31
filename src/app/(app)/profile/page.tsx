"use client";
import { useEffect, useState } from "react";
import { Briefcase, CalendarDays, Clock, Droplet, LogIn, Mail, MonitorSmartphone, Phone, ShieldCheck, User } from "lucide-react";
import { api } from "@/lib/api";
import { Alert, Badge, Card, CardHeader, PageHeader, Skeleton } from "@/components/ui";

const fmt = (d?: string | null) => (d ? new Date(d).toLocaleDateString(undefined, { day: "2-digit", month: "short", year: "numeric" }) : "—");
const fmtT = (d: string) => new Date(d).toLocaleString();
const EVENT: Record<string, [string, "green" | "red" | "slate"]> = { LOGIN: ["Signed in", "green"], LOGOUT: ["Signed out", "slate"], LOGIN_FAILED: ["Failed attempt", "red"], ROLE_CHANGED: ["Role changed", "slate"] };

function Row({ icon: Icon, label, value }: { icon: React.ElementType; label: string; value?: React.ReactNode }) {
  return (
    <div className="flex items-start gap-3 py-3">
      <span className="grid size-8 shrink-0 place-items-center rounded-lg bg-brand-50 text-brand-600"><Icon className="size-4" /></span>
      <div className="min-w-0"><div className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">{label}</div><div className="truncate text-sm text-slate-800">{value || "—"}</div></div>
    </div>
  );
}

export default function Profile() {
  const [p, setP] = useState<any>(null);
  const [err, setErr] = useState("");
  useEffect(() => { api("/auth/profile").then(setP).catch((e) => setErr(e.message)); }, []);
  const name = p?.full_name ?? p?.user_id;
  return (
    <div>
      <PageHeader title="My Profile" eyebrow="Account" subtitle="Your account details and recent sign-in activity" crumb="Profile" />
      {err && <Alert>{err}</Alert>}
      {!p && !err && <Skeleton className="h-64 w-full rounded-2xl" />}
      {p && (
        <div className="grid gap-6 lg:grid-cols-3">
          <Card className="animate-slide-up overflow-hidden lg:col-span-1">
            <div className="h-24 bg-gradient-to-br from-brand-700 to-brand-400" />
            <div className="-mt-10 px-6 pb-6">
              <div className="grid size-20 place-items-center rounded-2xl bg-white text-3xl font-semibold text-brand-700 shadow-lg ring-4 ring-white">{name[0]?.toUpperCase()}</div>
              <h2 className="mt-3 text-xl font-semibold text-ink">{name}</h2>
              <p className="text-sm text-slate-500">{p.designation_name ?? p.usertype_label} · {p.user_id}</p>
              <div className="mt-3 flex flex-wrap gap-2">
                <Badge tone={p.user_status === "A" ? "green" : "slate"}>{p.user_status === "A" ? "Active" : "Inactive"}</Badge>
                <Badge tone="blue">{p.usertype_label}</Badge>
                {p.roles.map((r: string) => <Badge key={r}>{r}</Badge>)}
              </div>
              <div className="mt-5 flex items-center gap-2 rounded-xl bg-brand-50 px-4 py-3 text-sm text-brand-800"><MonitorSmartphone className="size-4" />{p.active_sessions} active session{p.active_sessions === 1 ? "" : "s"}</div>
            </div>
          </Card>

          <div className="space-y-6 lg:col-span-2">
            <Card className="animate-slide-up overflow-hidden">
              <CardHeader icon={User} tone="brand" title="Personal & work details" subtitle="From the HR record linked to this account" />
              <div className="grid gap-x-8 px-6 py-2 md:grid-cols-2">
                <Row icon={User} label="User ID" value={p.user_id} />
                <Row icon={Briefcase} label="Department" value={p.department_name} />
                <Row icon={Mail} label="Email" value={p.personal_email} />
                <Row icon={Phone} label="Mobile" value={p.mobile_number} />
                <Row icon={CalendarDays} label="Date of birth" value={fmt(p.date_of_birth)} />
                <Row icon={CalendarDays} label="Date of joining" value={fmt(p.date_of_joining)} />
                <Row icon={Droplet} label="Blood group" value={p.blood_group} />
                <Row icon={ShieldCheck} label="Account created" value={fmt(p.created_at)} />
              </div>
              {!p.full_name && <p className="px-6 pb-4 text-xs text-slate-500">No HR record is linked to this user ID, so only account details are shown.</p>}
            </Card>

            <Card className="animate-slide-up overflow-hidden">
              <CardHeader icon={Clock} tone="brand" title="Recent activity" subtitle="Your last sign-ins and sign-outs" />
              <div className="divide-y divide-brand-100">
                {p.recent_logins.map((l: any, i: number) => {
                  const [label, tone] = EVENT[l.event_type] ?? [l.event_type, "slate"];
                  return (<div key={i} className="flex items-center gap-4 px-6 py-3 text-sm"><LogIn className="size-4 text-slate-400" /><Badge tone={tone}>{label}</Badge>
                    <span className="flex-1 text-slate-600">{fmtT(l.occurred_at)}</span><span className="text-xs text-slate-400">{l.ip ?? ""}</span></div>);
                })}
                {!p.recent_logins.length && <div className="px-6 py-8 text-center text-sm text-slate-500">No activity recorded</div>}
              </div>
            </Card>
          </div>
        </div>)}
    </div>
  );
}
