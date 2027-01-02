"use client";
import { useCallback, useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import { api, plainError } from "@/lib/api";
import { useToast } from "@/components/Toast";
import VitalsDone from "@/components/opd/VitalsDone";
import type { Doctor, Visit } from "@/components/opd/types";
import { Alert, Badge, Button, EmptyRow, InputField, PageHeader, TableWrap } from "@/components/ui";
import { clock, today } from "@/lib/format";
import { useLive } from "@/lib/useLive";
import { VISIT_TONE } from "@/config/constants";

export default function Page() {
  const [me, setMe] = useState<Doctor | null | undefined>(); // undefined while loading, null if this login is no doctor's
  const [date, setDate] = useState(today());
  const [visits, setVisits] = useState<Visit[] | null>(null);
  const [loadErr, setLoadErr] = useState("");
  const latest = useRef(0);
  const router = useRouter();
  const toast = useToast();
  const [opening, setOpening] = useState(0);

  const findMe = useCallback(() => api<Doctor[]>("/doctors").then((all) => { setMe(all.find((d) => d.is_me) ?? null); setLoadErr(""); })
    .catch((e) => setLoadErr(plainError(e, "Your patient list could not be loaded."))), []);
  useEffect(() => { findMe(); }, [findMe]);

  const load = useCallback(() => {
    if (!me) return;
    const n = ++latest.current;
    return api<Visit[]>(`/opd/queue?date=${date}&doctor_id=${me.id}`)
      .then((v) => { if (n === latest.current) { setVisits(v); setLoadErr(""); } })
      .catch((e) => { if (n === latest.current) setLoadErr(plainError(e, "Your patient list could not be loaded.")); });
  }, [me, date]);
  useEffect(() => { load(); }, [load]);
  useLive(load, !!me); // token order, so new patients are added at the bottom

  /** Opening a waiting patient starts the consultation. */
  const open = async (v: Visit) => {
    setOpening(v.id);
    try {
      if (v.status === "Waiting") await api(`/opd/visits/${v.id}/start`, { method: "POST" });
      router.push(`/opd/visits/${v.id}`);
    } catch (x) { toast(plainError(x, "The patient could not be opened. Try again."), "error"); setOpening(0); await load(); }
  };

  return (
    <div>
      <PageHeader title="My patients" eyebrow="OPD" subtitle={me ? `${me.name} · in token order` : "Your live list"} />
      {loadErr && <Alert className="mb-4">{loadErr} <button type="button" className="touch ml-2 font-semibold underline" onClick={() => { setLoadErr(""); if (me) load(); else findMe(); }}>Try again</button></Alert>}
      {me === null ? <Alert kind="warn">Your login is not linked to a staff record. Ask the administrator to link it.</Alert> : <>
        <InputField label="Date" type="date" className="mb-5 max-w-48" max={today()} value={date} onChange={(e) => { if (e.target.value && e.target.value !== date) { setVisits(null); setDate(e.target.value); } }} />
        <TableWrap>
          <table className="tbl min-w-[40rem]">
            <thead><tr><th className="w-20">Token</th><th>Patient</th><th>Booked</th><th>Status</th><th>Vitals</th><th>Action</th></tr></thead>
            <tbody>
              {visits?.map((v) => (
                <tr key={v.id}>
                  <td className="text-2xl font-bold text-brand-700">{v.token_no}</td>
                  <td><div className="font-semibold text-ink">{v.patient_name}</div><div className="text-xs text-slate-500">{[v.age, v.gender, v.lsm_patient_id].filter(Boolean).join(" · ")}</div></td>
                  <td className="whitespace-nowrap">{v.booked_time ? clock(v.booked_time) : "Walk-in"}</td>
                  <td><Badge tone={VISIT_TONE[v.status]}>{v.status}</Badge></td>
                  <td className="whitespace-nowrap">{v.status === "Cancelled" ? "—" : <VitalsDone done={v.vitals_done} />}</td>
                  <td>{v.status !== "Cancelled" && <Button size="sm" variant={v.status === "Completed" ? "secondary" : "primary"} loading={opening === v.id} disabled={!!opening} aria-label={`Open ${v.patient_name}, token ${v.token_no}`} onClick={() => open(v)}>Open</Button>}</td>
                </tr>))}
              {!visits?.length && (loadErr && !visits ? <EmptyRow cols={6}>Nothing to show.</EmptyRow> : <EmptyRow cols={6} loading={!visits}>No patients on this day.</EmptyRow>)}
            </tbody>
          </table>
        </TableWrap>
      </>}
    </div>
  );
}
