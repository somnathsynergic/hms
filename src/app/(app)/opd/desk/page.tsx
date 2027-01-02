"use client";
import { Suspense, useCallback, useEffect, useRef, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { UserPlus } from "lucide-react";
import { api, ApiError, plainError } from "@/lib/api";
import { useAuth } from "@/components/AuthProvider";
import { useToast } from "@/components/Toast";
import { patientChoice } from "@/components/PatientSearch";
import QuickRegister from "@/components/QuickRegister";
import type { Choice } from "@/components/SearchSelect";
import PatientPicker from "@/components/opd/PatientPicker";
import TokenModal from "@/components/opd/TokenModal";
import type { Booking, Doctor, Visit } from "@/components/opd/types";
import { Alert, Badge, Button, Checkbox, Drawer, EmptyRow, InputField, Modal, PageHeader, SelectField, TableWrap, TextareaField } from "@/components/ui";
import { cn } from "@/lib/cn";
import { clock, dmy, localDateTime, today } from "@/lib/format";
import { useLive } from "@/lib/useLive";
import { APPOINTMENT_TONE, DOCTOR_CHIPS_MAX, VISIT_TONE } from "@/config/constants";

type Walk = { patient: Choice | null; doctor: string; past: boolean; arrived: string };

export default function Page() {
  return <Suspense><Desk /></Suspense>; // the address is read with useSearchParams
}

function Desk() {
  const router = useRouter();
  const address = useSearchParams(); // filled in when coming back from a full registration
  const rights = useAuth().opd.APPOINTMENTS_DESK;
  const toast = useToast();
  const [doctors, setDoctors] = useState<Doctor[] | null>(null);
  const [due, setDue] = useState<Booking[] | null>(null); // today's bookings still to arrive
  const [queue, setQueue] = useState<Visit[] | null>(null);
  const [loadErr, setLoadErr] = useState("");
  const [walk, setWalk] = useState<Walk | null>(null);
  const [quick, setQuick] = useState(false);
  const [token, setToken] = useState<Visit | null>(null);
  const [cancelling, setCancelling] = useState<{ of: Visit; reason: string } | null>(null);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const latest = useRef(0);
  const listed = useRef(new Set<number>());

  /** `keep` is for the timed refresh: a booking already on the screen stays in its place, so no row moves under a finger. */
  const load = useCallback((keep = false) => {
    const n = ++latest.current;
    return Promise.all([api<Booking[]>(`/appointments?date=${today()}`), api<Visit[]>(`/opd/queue?date=${today()}`)])
      .then(([bookings, visits]) => {
        if (n !== latest.current) return;
        const shown = bookings.filter((b) => b.status === "Booked" || b.status === "No-show" || (keep && listed.current.has(b.id)));
        listed.current = new Set(shown.map((b) => b.id));
        setDue(shown); setQueue(visits); setLoadErr("");
      })
      .catch((e) => { if (n === latest.current) setLoadErr(plainError(e, "The desk could not be loaded.")); });
  }, []);
  const loadDoctors = useCallback(() => api<Doctor[]>("/doctors").then((all) => setDoctors(all.filter((d) => d.status === "Active")))
    .catch((e) => setLoadErr(plainError(e, "The doctors could not be loaded."))), []);
  useEffect(() => { load(); loadDoctors(); }, [load, loadDoctors]);
  useLive(() => load(true));

  const only = doctors?.length === 1 ? String(doctors[0].id) : "";
  const start = () => { setErr(""); setWalk({ patient: null, doctor: only, past: false, arrived: "" }); };

  // back from a full registration: reopen the walk-in with the new patient
  const [returned] = useState(() => address.get("patient"));
  useEffect(() => {
    if (!returned) return;
    window.history.replaceState(null, "", window.location.pathname);
    api(`/patients/${returned}`).then((p) => setWalk({ patient: patientChoice(p), doctor: "", past: false, arrived: "" }))
      .catch((e) => setLoadErr(plainError(e, "The new patient could not be opened.")));
  }, [returned]);

  const doctor = walk?.doctor || only;
  // once the patient and doctor are chosen, Enter checks in
  const ready = !!walk?.patient && !!doctor;
  useEffect(() => { if (ready) document.getElementById("check-in")?.focus(); }, [ready]);

  const checkIn = async (body: unknown) => {
    if (busy) return;
    setBusy(true); setErr("");
    try {
      setToken(await api<Visit>("/opd/visits", { method: "POST", body }));
      setWalk(null);
    } catch (x) {
      const message = plainError(x, "The patient could not be checked in. Try again.");
      setErr(message);
      if (!walk) toast(message, "error");
    }
    await load(); setBusy(false);
  };
  const walkIn = (e: React.FormEvent) => {
    e.preventDefault();
    if (!walk?.patient || !doctor) { setErr(!walk?.patient ? "Choose the patient first." : "Choose the doctor."); return; }
    checkIn({ patient_id: walk.patient.id, doctor_id: Number(doctor), arrived_at: walk.past ? walk.arrived : undefined });
  };
  const cancelVisit = async (e: React.FormEvent) => {
    e.preventDefault(); if (!cancelling || busy) return;
    setBusy(true); setErr("");
    try {
      await api(`/opd/visits/${cancelling.of.id}/cancel`, { method: "POST", body: { reason: cancelling.reason } });
      toast("Check-in cancelled"); setCancelling(null); await load();
    } catch (x) {
      setErr(plainError(x, "This could not be saved. Try again."));
      if (x instanceof ApiError && x.status < 500) await load();
    } finally { setBusy(false); }
  };

  // one list a doctor; a doctor who gets a first patient goes to the end
  const lists = [...new Set((queue ?? []).map((v) => v.doctor_id))]
    .map((id) => queue!.filter((v) => v.doctor_id === id))
    .sort((a, b) => Math.min(...a.map((v) => v.id)) - Math.min(...b.map((v) => v.id)));

  return (
    <div>
      <PageHeader title="OPD desk" eyebrow="OPD" subtitle={`Check patients in and watch the queue · ${dmy(today())}`}>
        {rights?.add && <Button icon={UserPlus} size="lg" onClick={start} disabled={!doctors}>New walk-in</Button>}
      </PageHeader>
      {loadErr && <Alert className="mb-4">{loadErr} <button type="button" className="touch ml-2 font-semibold underline" onClick={() => { setLoadErr(""); loadDoctors(); load(); }}>Try again</button></Alert>}
      {doctors && !doctors.length && <Alert kind="info" className="mb-4">No doctors yet. Add a doctor under HRMS, Employee first.</Alert>}

      <h2 className="mb-3 text-base font-semibold text-ink">Booked, still to arrive</h2>
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Time</th><th>Patient</th><th>Doctor</th><th>Status</th>{rights?.add && <th>Action</th>}</tr></thead>
          <tbody>
            {due?.map((b) => (
              <tr key={b.id}>
                <td className="whitespace-nowrap font-semibold text-brand-700">{clock(b.start_time)}</td>
                <td><div className="font-semibold text-ink">{b.patient_name}</div>
                  <div className="text-xs text-slate-500">{[b.lsm_patient_id, b.mobile].filter(Boolean).join(" · ")}</div>
                  {b.incomplete_registration && <Badge tone="amber">Incomplete registration</Badge>}</td>
                <td>{b.doctor_name}</td>
                <td><Badge tone={APPOINTMENT_TONE[b.status]}>{b.status}</Badge></td>
                {rights?.add && <td>{(b.status === "Booked" || b.status === "No-show") &&
                  <Button size="sm" className="whitespace-nowrap" disabled={busy} onClick={() => checkIn({ patient_id: b.patient_id, doctor_id: b.doctor_id, appointment_id: b.id })}>Check in</Button>}</td>}
              </tr>))}
            {!due?.length && (loadErr && !due ? <EmptyRow cols={rights?.add ? 5 : 4}>Nothing to show.</EmptyRow>
              : <EmptyRow cols={rights?.add ? 5 : 4} loading={!due}>No booked patients are waited for.</EmptyRow>)}
          </tbody>
        </table>
      </TableWrap>

      <h2 className="mb-3 mt-8 text-base font-semibold text-ink">Live list</h2>
      {!queue && !loadErr && <div className="skeleton h-24 w-full" />}
      {queue && !lists.length && <Alert kind="info">No patients waiting. Check in a patient to start.</Alert>}
      <div className="space-y-5">
        {lists.map((list) => (
          <section key={list[0].doctor_id} aria-label={list[0].doctor_name}>
            <h3 className="mb-2 text-sm font-semibold text-slate-700">{list[0].doctor_name} · {list.filter((v) => v.status === "Waiting").length} waiting</h3>
            <TableWrap>
              <table className="tbl min-w-[40rem] table-fixed">{/* narrower than this, it scrolls in its box instead of squeezing the name away */}
                <thead><tr><th className="w-24">Token</th><th>Patient</th><th className="w-28">Booked</th><th className="w-44">Status</th><th className="w-40">Action</th></tr></thead>
                <tbody>
                  {list.map((v) => (
                    <tr key={v.id}>
                      <td className="text-2xl font-bold text-brand-700">{v.token_no}</td>
                      <td className="break-words"><div className="font-semibold text-ink">{v.patient_name}</div>
                        <div className="text-xs text-slate-500">{[v.age, v.gender, v.lsm_patient_id].filter(Boolean).join(" · ")}</div>
                        {v.incomplete_registration && <Badge tone="amber">Incomplete registration</Badge>}</td>
                      <td className="whitespace-nowrap">{v.booked_time ? clock(v.booked_time) : "Walk-in"}</td>
                      <td><Badge tone={VISIT_TONE[v.status]}>{v.status}</Badge>{v.cancel_reason && <div className="mt-1 break-words text-xs text-slate-500">{v.cancel_reason}</div>}</td>
                      <td>{v.status === "Waiting" && rights?.edit && <Button variant="secondary" size="sm" onClick={() => { setErr(""); setCancelling({ of: v, reason: "" }); }}>Cancel</Button>}
                        {v.status === "Completed" && (v.ip_number ? <div className="text-xs font-semibold text-slate-600">Admitted<span className="block whitespace-nowrap">{v.ip_number}</span></div>
                          : rights?.add && <Button variant="secondary" size="sm" aria-label={`Admit ${v.patient_name}`} onClick={() => router.push(`/admissions?opd_visit=${v.id}`)}>Admit</Button>)}</td>
                    </tr>))}
                </tbody>
              </table>
            </TableWrap>
          </section>))}
      </div>

      <Drawer open={!!walk && !quick} onClose={() => setWalk(null)} as="form" onSubmit={walkIn} title="New walk-in" className="sm:max-w-lg"
        footer={<><Button variant="secondary" onClick={() => setWalk(null)}>Cancel</Button><Button id="check-in" type="submit" loading={busy} disabled={!ready}>Check in</Button></>}>
        {walk && <>
          <PatientPicker value={walk.patient} onError={setErr} onSelect={(patient) => { setErr(""); setWalk({ ...walk, patient }); }}
            onQuick={() => setQuick(true)} onRegister={() => router.push(`/patients/new?back=${encodeURIComponent("/opd/desk")}`)} />
          {doctors && doctors.length <= DOCTOR_CHIPS_MAX ? (
            <fieldset>
              <legend className="field-label">Doctor<span className="ml-0.5 text-red-500">*</span></legend>
              <div className="flex flex-wrap gap-2">
                {doctors.map((d) => (
                  <button key={d.id} type="button" aria-pressed={doctor === String(d.id)} onClick={() => { setErr(""); setWalk({ ...walk, doctor: String(d.id) }); }}
                    className={cn("touch cursor-pointer rounded-xl border px-3 py-2 text-sm font-semibold", doctor === String(d.id) ? "border-brand-600 bg-brand-600 text-white" : "border-brand-300 bg-white text-brand-700 hover:bg-brand-50")}>{d.name}</button>))}
              </div>
            </fieldset>
          ) : (
            <SelectField label="Doctor" req value={doctor} onChange={(e) => { setErr(""); setWalk({ ...walk, doctor: e.target.value }); }}>
              <option value="">Select…</option>
              {doctors?.map((d) => <option key={d.id} value={d.id}>{d.name}</option>)}
            </SelectField>)}
          <Checkbox label="Entering an earlier visit (after a system failure)" checked={walk.past} onChange={(e) => setWalk({ ...walk, past: e.target.checked })} />
          {walk.past && <InputField label="Actual arrival time" req type="datetime-local" max={localDateTime()} value={walk.arrived} onChange={(e) => setWalk({ ...walk, arrived: e.target.value })} />}
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>
      {quick && <QuickRegister onClose={() => setQuick(false)} onSaved={(p) => { setQuick(false); setWalk((w) => w && { ...w, patient: patientChoice(p) }); toast(`Patient registered: ${p.lsm_patient_id}`); }} />}

      <TokenModal visit={token} onClose={() => setToken(null)} />

      <Modal open={!!cancelling} onClose={() => { if (!cancelling?.reason) setCancelling(null); }} as="form" onSubmit={cancelVisit} title="Cancel this check-in?"
        footer={<><Button variant="secondary" onClick={() => setCancelling(null)}>Keep in queue</Button><Button type="submit" variant="danger" loading={busy}>Cancel check-in</Button></>}>
        {cancelling && <>
          <p className="text-sm text-slate-600"><b>{cancelling.of.patient_name}</b> (token {cancelling.of.token_no}) will leave the queue of {cancelling.of.doctor_name}. The token is not used again{cancelling.of.booked_time ? " and the booking goes back to Booked" : ""}. This cannot be undone.</p>
          <TextareaField label="Reason" req autoFocus maxLength={300} value={cancelling.reason} onChange={(e) => setCancelling({ ...cancelling, reason: e.target.value })} />
          {err && <Alert>{err}</Alert>}
        </>}
      </Modal>
    </div>
  );
}
