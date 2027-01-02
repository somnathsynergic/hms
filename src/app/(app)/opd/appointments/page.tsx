"use client";
import { Suspense, useCallback, useEffect, useRef, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { UserPlus, Zap } from "lucide-react";
import { api, ApiError, plainError } from "@/lib/api";
import { useAuth } from "@/components/AuthProvider";
import { useToast } from "@/components/Toast";
import ConfirmModal from "@/components/ConfirmModal";
import PatientSearch, { patientChoice } from "@/components/PatientSearch";
import QuickRegister from "@/components/QuickRegister";
import type { Choice } from "@/components/SearchSelect";
import SlotPicker, { type Slot } from "@/components/opd/SlotPicker";
import { Alert, Badge, Button, Drawer, EmptyRow, InputField, Modal, PageHeader, SelectField, TableWrap, TextareaField } from "@/components/ui";
import { clock, dmy, today } from "@/lib/format";
import { APPOINTMENT_TONE, WEEKDAYS } from "@/config/constants";

type Doctor = { id: number; name: string; status: string; is_me: boolean };
type Booking = { id: number; doctor_id: number; doctor_name: string; appointment_date: string; start_time: string; status: string; cancel_reason: string | null; patient_name: string; lsm_patient_id: string; mobile: string | null; incomplete_registration: boolean };

const weekday = (d: string) => WEEKDAYS[(new Date(`${d}T00:00`).getDay() + 6) % 7];
const slotPath = (doctor: string, date: string) => `/doctor-slots?doctor_id=${doctor}&date=${date}`;
const noSession = (date: string) => `This doctor has no session on ${weekday(date)}. Choose another day.`;
export default function Page() {
  return <Suspense><Appointments /></Suspense>; // the address is read with useSearchParams
}

function Appointments() {
  const address = useSearchParams(); // filled in when coming back from a full registration
  const router = useRouter();
  const rights = useAuth().opd.APPOINTMENTS_DESK;
  const toast = useToast();
  const [doctors, setDoctors] = useState<Doctor[] | null>(null);
  const [doctor, setDoctor] = useState(() => address.get("doctor") ?? "");
  const [date, setDate] = useState(() => address.get("date") ?? today());
  const [slots, setSlots] = useState<Slot[] | null>(null);
  const [rows, setRows] = useState<Booking[] | null>(null);
  const [loadErr, setLoadErr] = useState("");
  const [booking, setBooking] = useState<{ slot: Slot; patient: Choice | null } | null>(null);
  const [quick, setQuick] = useState(false);
  const [moving, setMoving] = useState<{ of: Booking; doctor: string; date: string; start: string; slots: Slot[] | null } | null>(null);
  const [cancelling, setCancelling] = useState<{ of: Booking; reason: string } | null>(null);
  const [absent, setAbsent] = useState<Booking | null>(null);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const latest = useRef(0);
  const [now, setNow] = useState(0); // when the list was read, to know which bookings have started

  const load = useCallback(() => {
    const n = ++latest.current; // an older, slower reply must not replace a newer one
    return Promise.all([api<Booking[]>(`/appointments?date=${date}${doctor ? `&doctor_id=${doctor}` : ""}`), doctor ? api<Slot[]>(slotPath(doctor, date)) : Promise.resolve(null)])
      .then(([b, s]) => { if (n === latest.current) { setNow(Date.now()); setRows(b); setSlots(s); setLoadErr(""); } })
      .catch((e) => { if (n === latest.current) setLoadErr(plainError(e, "The appointments could not be loaded.")); });
  }, [date, doctor]);
  useEffect(() => { if (date) load(); }, [date, load]);
  useEffect(() => { // a tab left open shows old slots
    const back = () => { if (document.visibilityState === "visible") load(); };
    document.addEventListener("visibilitychange", back);
    return () => document.removeEventListener("visibilitychange", back);
  }, [load]);

  const loadDoctors = useCallback(() => api<Doctor[]>("/doctors").then((all) => {
    const active = all.filter((d) => d.status === "Active");
    setDoctors(active);
    const mine = active.find((d) => d.is_me) ?? (active.length === 1 ? active[0] : null);
    setDoctor((d) => (active.some((x) => String(x.id) === d) ? d : mine ? String(mine.id) : ""));
  }).catch((e) => setLoadErr(plainError(e, "The doctors could not be loaded."))), []);
  useEffect(() => { loadDoctors(); }, [loadDoctors]);

  // back from a full registration: reopen the booking with the new patient
  const [returned] = useState(() => ({ patient: address.get("patient"), time: address.get("time") }));
  useEffect(() => {
    if (!returned.time) return;
    window.history.replaceState(null, "", window.location.pathname);
    if (!returned.patient) return;
    const slot: Slot = { start_time: returned.time, end_time: "", state: "free" };
    api(`/patients/${returned.patient}`).then((p) => setBooking({ slot, patient: patientChoice(p) })).catch((e) => setLoadErr(plainError(e, "The new patient could not be opened.")));
  }, [returned]);

  // once the patient is chosen, Enter books
  const chosen = booking?.patient?.id;
  useEffect(() => { if (chosen) document.getElementById("book-save")?.focus(); }, [chosen]);

  const pick = (change: { doctor?: string; date?: string }) => {
    setRows(null); setSlots(null);
    if (change.doctor !== undefined) setDoctor(change.doctor);
    if (change.date !== undefined) setDate(change.date);
  };

  /** Sends one change, then shows the day as it now is, even when it was refused. */
  const send = async (path: string, body: unknown, done: string, close: () => void) => {
    if (busy) return;
    setBusy(true); setErr("");
    try {
      await api(path, { method: "POST", body });
      toast(done); close(); await load();
    } catch (x) {
      setErr(plainError(x, "This could not be saved. Try again."));
      if (x instanceof ApiError && x.status < 500) await load();
    } finally { setBusy(false); }
  };

  const book = (e: React.FormEvent) => {
    e.preventDefault(); if (!booking?.patient) { setErr("Choose the patient first."); return; }
    send("/appointments", { patient_id: booking.patient.id, doctor_id: Number(doctor), date, start_time: booking.slot.start_time }, `Booked ${booking.patient.label} at ${clock(booking.slot.start_time)}`, () => setBooking(null));
  };
  const register = () => {
    const back = `/opd/appointments?doctor=${doctor}&date=${date}&time=${booking!.slot.start_time}`;
    router.push(`/patients/new?back=${encodeURIComponent(back)}`);
  };

  const moveTo = (of: Booking, doctorId: string, day: string) => {
    setErr(""); setMoving({ of, doctor: doctorId, date: day, start: "", slots: null });
    if (!day) return;
    api<Slot[]>(slotPath(doctorId, day))
      .then((s) => setMoving((m) => (m && m.doctor === doctorId && m.date === day ? { ...m, slots: s } : m)))
      .catch((e) => { setErr(plainError(e, "The slots could not be loaded.")); setMoving((m) => m && { ...m, slots: [] }); });
  };
  const move = (e: React.FormEvent) => {
    e.preventDefault(); if (!moving?.start) { setErr("Choose a free slot."); return; }
    send(`/appointments/${moving.of.id}/reschedule`, { doctor_id: Number(moving.doctor), date: moving.date, start_time: moving.start }, "Booking rescheduled", () => setMoving(null));
  };

  const doctorName = doctors?.find((d) => String(d.id) === doctor)?.name;
  const started = (b: Booking) => new Date(`${b.appointment_date}T${b.start_time}+05:30`).getTime() <= now;
  const when = (b: Booking) => `${dmy(b.appointment_date)} at ${clock(b.start_time)}`;
  const columns = doctor ? 4 : 5;

  return (
    <div>
      <PageHeader title="Appointments" eyebrow="OPD" subtitle="Book a doctor's slot and manage the day's bookings" />
      {loadErr && <Alert className="mb-4">{loadErr} <button type="button" className="touch ml-2 font-semibold underline" onClick={() => { setLoadErr(""); loadDoctors(); load(); }}>Try again</button></Alert>}
      <div className="mb-5 grid gap-3 sm:max-w-xl sm:grid-cols-[2fr_1fr]">
        <SelectField label="Doctor" autoFocus value={doctor} onChange={(e) => pick({ doctor: e.target.value })}>
          <option value="">All doctors</option>
          {doctors?.map((d) => <option key={d.id} value={d.id}>{d.name}</option>)}
        </SelectField>
        <InputField label="Date" type="date" value={date} onChange={(e) => e.target.value && pick({ date: e.target.value })} />
      </div>

      <section className="mb-8" aria-label="Slots">
        <h2 className="mb-3 text-base font-semibold text-ink">Slots · {weekday(date)}, {dmy(date)}</h2>
        {doctors && !doctors.length ? <Alert kind="info">No doctors yet. Add a doctor under HRMS, Employee first.</Alert>
          : !doctor ? <Alert kind="info">Choose a doctor to see free slots.</Alert>
          : loadErr && !slots ? null
          : <SlotPicker slots={slots} empty={noSession(date)} canPick={!!rights?.add} onPick={(slot) => { setErr(""); setBooking({ slot, patient: null }); }} />}
      </section>

      <h2 className="mb-3 text-base font-semibold text-ink">Bookings</h2>
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Time</th><th>Patient</th>{!doctor && <th>Doctor</th>}<th>Status</th><th>Action</th></tr></thead>
          <tbody>
            {rows?.map((b) => (
              <tr key={b.id}>
                <td className="whitespace-nowrap font-semibold text-brand-700">{clock(b.start_time)}</td>
                <td><div className="font-semibold text-ink">{b.patient_name}</div>
                  <div className="text-xs text-slate-500">{[b.lsm_patient_id, b.mobile].filter(Boolean).join(" · ")}</div>
                  {b.incomplete_registration && <Badge tone="amber">Incomplete registration</Badge>}</td>
                {!doctor && <td>{b.doctor_name}</td>}
                <td><Badge tone={APPOINTMENT_TONE[b.status]}>{b.status}</Badge>{b.cancel_reason && <div className="mt-1 text-xs text-slate-500">{b.cancel_reason}</div>}</td>
                <td>{b.status === "Booked" && rights?.edit && <div className="flex flex-wrap gap-2">
                  <Button variant="secondary" size="sm" onClick={() => moveTo(b, String(b.doctor_id), b.appointment_date)}>Reschedule</Button>
                  <Button variant="secondary" size="sm" onClick={() => { setErr(""); setCancelling({ of: b, reason: "" }); }}>Cancel</Button>
                  {started(b) && <Button variant="secondary" size="sm" onClick={() => { setErr(""); setAbsent(b); }}>No-show</Button>}
                </div>}</td>
              </tr>))}
            {!rows?.length && (loadErr && !rows ? <EmptyRow cols={columns}>Nothing to show.</EmptyRow>
              : <EmptyRow cols={columns} loading={!rows}>No bookings on this day. Click a free slot to book one.</EmptyRow>)}
          </tbody>
        </table>
      </TableWrap>

      <Drawer open={!!booking && !quick} onClose={() => setBooking(null)} as="form" onSubmit={book} title="Book appointment" className="sm:max-w-lg"
        subtitle={booking ? `${doctorName ?? ""} · ${weekday(date)} ${dmy(date)} · ${clock(booking.slot.start_time)}` : ""}
        footer={<><Button variant="secondary" onClick={() => setBooking(null)}>Cancel</Button><Button id="book-save" type="submit" loading={busy} disabled={!booking?.patient}>Book</Button></>}>
        {booking && <>
          {!booking.patient && <div className="flex flex-wrap items-center gap-2">
            <span className="mr-1 text-sm text-slate-600">New patient?</span>
            <Button variant="secondary" icon={Zap} onClick={() => setQuick(true)}>Quick register</Button>
            <Button variant="secondary" icon={UserPlus} onClick={register}>Register patient</Button>
          </div>}
          {/* the buttons are above, because the list of patients opens over whatever is below */}
          <PatientSearch autoFocus={!booking.patient} value={booking.patient} onError={setErr} onSelect={(patient) => { setErr(""); setBooking({ ...booking, patient }); }} />
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>
      {quick && <QuickRegister onClose={() => setQuick(false)} onSaved={(p) => { setQuick(false); setBooking((b) => b && { ...b, patient: patientChoice(p) }); toast(`Patient registered: ${p.lsm_patient_id}`); }} />}

      <Drawer open={!!moving} onClose={() => setMoving(null)} as="form" onSubmit={move} title="Reschedule booking" className="sm:max-w-lg"
        subtitle={moving ? `${moving.of.patient_name} · now ${when(moving.of)}` : ""}
        footer={<><Button variant="secondary" onClick={() => setMoving(null)}>Keep as it is</Button><Button type="submit" loading={busy} disabled={!moving?.start}>Reschedule</Button></>}>
        {moving && <>
          <SelectField label="Doctor" autoFocus value={moving.doctor} onChange={(e) => moveTo(moving.of, e.target.value, moving.date)}>
            {doctors?.map((d) => <option key={d.id} value={d.id}>{d.name}</option>)}
          </SelectField>
          <InputField label="Date" type="date" min={today()} value={moving.date} onChange={(e) => moveTo(moving.of, moving.doctor, e.target.value)} />
          {moving.date && <SlotPicker slots={moving.slots} selected={moving.start} empty={noSession(moving.date)} onPick={(s) => { setErr(""); setMoving({ ...moving, start: s.start_time }); }} />}
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>

      <Modal open={!!cancelling} onClose={() => { if (!cancelling?.reason) setCancelling(null); }} as="form" title="Cancel this booking?"
        onSubmit={(e) => { e.preventDefault(); if (cancelling) send(`/appointments/${cancelling.of.id}/cancel`, { reason: cancelling.reason }, "Booking cancelled", () => setCancelling(null)); }}
        footer={<><Button variant="secondary" onClick={() => setCancelling(null)}>Keep booking</Button><Button type="submit" variant="danger" loading={busy}>Cancel booking</Button></>}>
        {cancelling && <>
          <p className="text-sm text-slate-600">The booking of <b>{cancelling.of.patient_name}</b> on {when(cancelling.of)} will be cancelled and the slot becomes free. This cannot be undone.</p>
          <TextareaField label="Reason" req autoFocus maxLength={300} value={cancelling.reason} onChange={(e) => setCancelling({ ...cancelling, reason: e.target.value })} />
          {err && <Alert>{err}</Alert>}
        </>}
      </Modal>

      <ConfirmModal open={!!absent} onClose={() => setAbsent(null)} busy={busy} title="Mark as No-show?" confirmLabel="Mark No-show"
        onConfirm={() => absent && send(`/appointments/${absent.id}/no-show`, undefined, "Marked as No-show", () => setAbsent(null))}>
        {absent && <>{absent.patient_name} did not come for the booking on {when(absent)}. The slot becomes free.{err && <span className="mt-2 block text-red-700">{err}</span>}</>}
      </ConfirmModal>
    </div>
  );
}
