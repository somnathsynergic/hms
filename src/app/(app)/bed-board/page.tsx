"use client";
import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { BedDouble, CheckCircle2, Lock, RefreshCw, Sparkles, UserRound } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { useAuth } from "@/components/AuthProvider";
import { Alert, Badge, Button, InputField, Modal, PageHeader, SelectField, StatCard, TextareaField } from "@/components/ui";
import { localDateTime } from "@/lib/format";
import { BED_BOARD_REFRESH_MS } from "@/config/constants";

type Data = Record<string, any>;
type Act = { kind: "allot" | "transfer" | "block"; bed: Data; pick: string; at: string; reason: string };

const STATES = [
  { key: "Free", tone: "green", card: "ring-emerald-200", icon: CheckCircle2, stat: "bg-emerald-50 text-emerald-600" },
  { key: "Occupied", tone: "red", card: "ring-red-200", icon: UserRound, stat: "bg-red-50 text-red-600" },
  { key: "Cleaning", tone: "amber", card: "ring-amber-200", icon: Sparkles, stat: "bg-amber-50 text-amber-600" },
  { key: "Blocked", tone: "slate", card: "ring-slate-300", icon: Lock, stat: "bg-slate-100 text-slate-600" },
];
const when = (v?: string | null) => (v ? new Date(v).toLocaleString("en-IN", { day: "2-digit", month: "short", hour: "2-digit", minute: "2-digit" }) : "");

export default function BedBoard() {
  const { tenant } = useAuth();
  const toast = useToast();
  const [data, setData] = useState<{ beds: Data[]; waiting: Data[] } | null>(null);
  const [filter, setFilter] = useState("");
  const [act, setAct] = useState<Act | null>(null);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);

  const load = useCallback(() => api("/bed-board").then(setData), []);
  useEffect(() => {
    load().catch((e) => setErr(e.message));
    const timer = setInterval(() => { load().catch(() => {}); }, BED_BOARD_REFRESH_MS); // other wards change it too
    return () => clearInterval(timer);
  }, [load]);

  const beds = data?.beds ?? [];
  const waiting = data?.waiting ?? [];
  const free = beds.filter((b) => b.state === "Free");
  const wards = [...new Map(beds.map((b) => [b.ward_id, b])).values()];

  const run = async (fn: () => Promise<unknown>, done: string) => {
    setErr(""); setBusy(true);
    try { await fn(); toast(done); setAct(null); } catch (e) { setErr((e as Error).message); }
    finally { await load().catch(() => {}); setBusy(false); }
  };
  const simple = (bed: Data, action: "ready" | "unblock") =>
    run(() => api(`/bed-board/${bed.id}/${action}`, { method: "POST", body: {} }), action === "ready" ? `Bed ${bed.bed_no} is free` : `Bed ${bed.bed_no} unblocked. Mark it ready when it is`);
  const start = (kind: Act["kind"], bed: Data) => { setErr(""); setAct({ kind, bed, pick: "", at: localDateTime(new Date()), reason: "" }); };
  const submit = (e: React.FormEvent) => {
    e.preventDefault(); if (!act) return;
    if (act.kind === "block") run(() => api(`/bed-board/${act.bed.id}/block`, { method: "POST", body: { reason: act.reason } }), `Bed ${act.bed.bed_no} blocked`);
    else if (act.kind === "allot") run(() => api(`/admissions/${act.pick}/bed`, { method: "POST", body: { bed_id: act.bed.id, at: act.at } }), "Bed allotted");
    else run(() => api(`/admissions/${act.bed.admission_id}/bed`, { method: "POST", body: { bed_id: Number(act.pick), at: act.at } }), "Patient transferred");
  };

  return (
    <div>
      <PageHeader title="Bed board" subtitle={`Beds of ${tenant?.name ?? "this hospital"}, refreshed every ${BED_BOARD_REFRESH_MS / 1000} seconds`} eyebrow="Clinical">
        <Button variant="secondary" icon={RefreshCw} onClick={() => { setErr(""); load().catch((e) => setErr(e.message)); }}>Refresh</Button>
      </PageHeader>
      {!act && err && <Alert className="mb-4">{err}</Alert>}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        {STATES.map((s) => (
          <button key={s.key} type="button" aria-pressed={filter === s.key} onClick={() => setFilter(filter === s.key ? "" : s.key)}
            className={`rounded-2xl text-left ${filter === s.key ? "ring-2 ring-brand-500" : ""}`}>
            <StatCard label={s.key} value={data ? beds.filter((b) => b.state === s.key).length : "…"} icon={s.icon} tone={s.stat} />
          </button>))}
      </div>
      {!!waiting.length && <Alert kind="warn" className="mt-4">
        {waiting.length} admitted {waiting.length === 1 ? "patient has" : "patients have"} no bed: {waiting.map((w) => `${w.patient_name} (IP ${w.ip_number})`).join(", ")}. Use Allot on a free bed.
      </Alert>}
      {data && !beds.length && <Alert kind="info" className="mt-4">No beds yet. Add a <Link href="/wards" className="underline">ward</Link>, then its <Link href="/beds" className="underline">beds</Link>.</Alert>}

      {wards.map((w) => {
        const all = beds.filter((b) => b.ward_id === w.ward_id);
        const shown = all.filter((b) => !filter || b.state === filter);
        return (
          <section key={w.ward_id} className="mt-6">
            <h2 className="mb-3 flex flex-wrap items-baseline gap-2 text-sm font-semibold text-ink">{w.ward_name}
              <span className="text-xs font-normal text-slate-500">{w.ward_type} · {all.filter((b) => b.state === "Free").length} free of {all.length}</span></h2>
            {!shown.length && <p className="text-sm text-slate-500">No {filter.toLowerCase()} beds in this ward.</p>}
            <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
              {shown.map((b) => {
                const s = STATES.find((x) => x.key === b.state)!;
                return (
                  <div key={b.id} className={`flex flex-col rounded-2xl bg-white p-4 ring-1 ${s.card}`}>
                    <div className="flex items-center justify-between gap-2">
                      <span className="flex items-center gap-2 font-semibold text-ink"><BedDouble className="size-4" />{b.bed_no}</span>
                      <Badge tone={s.tone}>{b.state}</Badge>
                    </div>
                    <div className="mt-1 text-xs text-slate-500">{b.category_name}</div>
                    <div className="mt-3 flex-1 text-sm">
                      {b.state === "Occupied" ? <>
                        <div className="font-medium text-ink">{b.patient_name}</div>
                        <div className="text-xs text-slate-500">IP {b.ip_number} · {b.doctor_name}</div>
                        <div className="text-xs text-slate-500">In this bed since {when(b.from_at)}</div></>
                        : <div className="text-xs text-slate-500">
                          {b.state === "Blocked" && b.status_name !== "Blocked" && <div>{b.status_name}</div>}
                          {b.status_note && <div>{b.status_note}</div>}
                          {b.status_since && <div>Since {when(b.status_since)}</div>}</div>}
                    </div>
                    <div className="mt-3 flex flex-wrap gap-2">
                      {b.state === "Free" && <><Button size="sm" disabled={!waiting.length} title={waiting.length ? undefined : "Every admitted patient has a bed"} onClick={() => start("allot", b)}>Allot</Button>
                        <Button size="sm" variant="secondary" onClick={() => start("block", b)}>Block</Button></>}
                      {b.state === "Occupied" && <><Button size="sm" variant="secondary" onClick={() => start("transfer", b)}>Transfer</Button>
                        <Link href="/admissions" className="btn-ghost btn-sm">Discharge</Link></>}
                      {b.state === "Cleaning" && <><Button size="sm" disabled={busy} onClick={() => simple(b, "ready")}>Mark ready</Button>
                        <Button size="sm" variant="secondary" onClick={() => start("block", b)}>Block</Button></>}
                      {b.state === "Blocked" && <Button size="sm" variant="secondary" disabled={busy} onClick={() => simple(b, "unblock")}>Unblock</Button>}
                    </div>
                  </div>);
              })}
            </div>
          </section>);
      })}

      <Modal open={!!act} onClose={() => setAct(null)} as="form" onSubmit={submit}
        title={act?.kind === "block" ? "Block bed" : act?.kind === "allot" ? "Allot bed" : "Transfer patient"}
        subtitle={act ? `${act.bed.ward_name} / ${act.bed.bed_no}${act.kind === "transfer" ? ` · ${act.bed.patient_name} (IP ${act.bed.ip_number})` : ""}` : ""}
        footer={<><Button variant="secondary" onClick={() => setAct(null)}>Cancel</Button><Button type="submit" loading={busy}>Save</Button></>}>
        {act && <>
          {act.kind === "allot" && <SelectField label="Patient without a bed" req value={act.pick} onChange={(e) => setAct({ ...act, pick: e.target.value })}>
            <option value="">Select…</option>{waiting.map((w) => <option key={w.id} value={w.id}>{w.patient_name} · IP {w.ip_number}</option>)}</SelectField>}
          {act.kind === "transfer" && <SelectField label="Move to free bed" req value={act.pick} onChange={(e) => setAct({ ...act, pick: e.target.value })} hint={free.length ? undefined : "No free bed"}>
            <option value="">Select…</option>{free.map((b) => <option key={b.id} value={b.id}>{b.ward_name} ({b.ward_type}) / {b.bed_no}</option>)}</SelectField>}
          {act.kind === "block"
            ? <TextareaField label="Reason" req value={act.reason} onChange={(e) => setAct({ ...act, reason: e.target.value })} />
            : <InputField label="From date and time" type="datetime-local" req max={localDateTime(new Date())} value={act.at} onChange={(e) => setAct({ ...act, at: e.target.value })} />}
          {err && <Alert>{err}</Alert>}
        </>}
      </Modal>
    </div>
  );
}
