"use client";
import { useCallback, useEffect, useRef, useState } from "react";
import { ChevronRight } from "lucide-react";
import { api, plainError } from "@/lib/api";
import { useAuth } from "@/components/AuthProvider";
import VitalsDone from "@/components/opd/VitalsDone";
import VitalsDrawer from "@/components/opd/VitalsDrawer";
import type { Visit } from "@/components/opd/types";
import { Alert, Badge, PageHeader, Skeleton } from "@/components/ui";
import { dmy, today } from "@/lib/format";
import { useLive } from "@/lib/useLive";
import { VISIT_TONE } from "@/config/constants";

export default function Page() {
  const rights = useAuth().opd.VITALS;
  const [visits, setVisits] = useState<Visit[] | null>(null);
  const [loadErr, setLoadErr] = useState("");
  const [open, setOpen] = useState<Visit | null>(null);
  const latest = useRef(0);
  const order = useRef<number[]>([]);

  /** "Vitals not done" come first. `keep` is for the timed refresh: rows stay where they are and new patients are added below. */
  const load = useCallback((keep = false) => {
    const n = ++latest.current;
    return api<Visit[]>(`/opd/queue?date=${today()}`).then((all) => {
      if (n !== latest.current) return;
      const here = all.filter((v) => v.status === "Waiting" || v.status === "In consultation");
      const place = (v: Visit) => { const i = order.current.indexOf(v.id); return keep && i >= 0 ? i : order.current.length + (v.vitals_done ? 1e9 : 0) + v.id; };
      here.sort((a, b) => place(a) - place(b));
      order.current = here.map((v) => v.id);
      setVisits(here); setLoadErr("");
    }).catch((e) => { if (n === latest.current) setLoadErr(plainError(e, "The patient list could not be loaded.")); });
  }, []);
  useEffect(() => { load(); }, [load]);
  useLive(() => load(true));

  return (
    <div className="max-w-2xl">
      <PageHeader title="Vitals" eyebrow="OPD" subtitle={`Patients waiting today, ${dmy(today())}`} />
      {loadErr && <Alert className="mb-4">{loadErr} <button type="button" className="touch ml-2 font-semibold underline" onClick={() => load()}>Try again</button></Alert>}
      {!visits && !loadErr && <div className="space-y-3">{[0, 1, 2].map((i) => <Skeleton key={i} className="!h-20 w-full" />)}</div>}
      {visits && !visits.length && <Alert kind="info">No patients waiting. They appear here after the desk checks them in.</Alert>}
      <ul className="space-y-3">
        {visits?.map((v) => (
          <li key={v.id}>
            <button type="button" onClick={() => setOpen(v)} className="flex w-full cursor-pointer items-center gap-4 rounded-2xl bg-white p-4 text-left ring-1 ring-brand-100 hover:bg-brand-50">
              <span className="w-12 shrink-0 text-center"><span className="block text-2xl font-bold text-brand-700">{v.token_no}</span><span className="block text-[11px] text-slate-500">Token</span></span>
              <span className="min-w-0 flex-1 break-words">
                <span className="block font-semibold text-ink">{v.patient_name}</span>
                <span className="block text-xs text-slate-500">{[v.age, v.gender].filter(Boolean).join(" · ")} · {v.doctor_name}</span>
                <span className="mt-1.5 flex flex-wrap gap-1.5"><VitalsDone done={v.vitals_done} />{v.status !== "Waiting" && <Badge tone={VISIT_TONE[v.status]}>{v.status}</Badge>}</span>
              </span>
              <ChevronRight className="size-5 shrink-0 text-slate-400" />
            </button>
          </li>))}
      </ul>
      {open && <VitalsDrawer key={open.id} visit={open} canAdd={!!rights?.add} onClose={() => setOpen(null)} onSaved={() => load()} />}
    </div>
  );
}
