"use client";
import { useCallback, useEffect, useState } from "react";
import { Pencil, Plus } from "lucide-react";
import { api, plainError } from "@/lib/api";
import { useAuth } from "@/components/AuthProvider";
import { useToast } from "@/components/Toast";
import ConfirmModal from "@/components/ConfirmModal";
import { ActiveBadge, Alert, Button, Checkbox, Drawer, EmptyRow, IconButton, InputField, Modal, PageHeader, Pager, SelectField, TableWrap } from "@/components/ui";
import { useList } from "@/lib/useList";
import { clock, dmy } from "@/lib/format";
import { SLOT_MINUTES, WEEKDAYS } from "@/config/constants";

type Doctor = { id: number; name: string; status: string };
type Session = { id: number; doctor_id: number; doctor_name: string; weekday: number; start_time: string; end_time: string; slot_minutes: number; is_active: boolean };
type Affected = { id: number; appointment_date: string; start_time: string; patient_name: string; lsm_patient_id: string };
type Form = { id?: number; doctor_id: string; weekday: string; start_time: string; end_time: string; slot_minutes: string; is_active: boolean };

export default function Page() {
  const rights = useAuth().opd.DOCTOR_SCHEDULE;
  const toast = useToast();
  const [rows, setRows] = useState<Session[] | null>(null);
  const [doctors, setDoctors] = useState<Doctor[]>([]);
  const [filter, setFilter] = useState("");
  const [loadErr, setLoadErr] = useState("");
  const [form, setForm] = useState<Form | null>(null);
  const [opened, setOpened] = useState(""); // the form as it was opened, to know if anything was typed
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [discard, setDiscard] = useState(false);
  const [affected, setAffected] = useState<Affected[]>([]);
  const { shown, setPage, pager } = useList(rows && rows.filter((r) => !filter || r.doctor_id === Number(filter)));

  const load = useCallback(() => Promise.all([api<Session[]>("/doctor-schedules"), api<Doctor[]>("/doctors")])
    .then(([s, d]) => { setRows(s); setDoctors(d); setLoadErr(""); })
    .catch((e) => setLoadErr(plainError(e, "The schedule could not be loaded."))), []);
  useEffect(() => { load(); }, [load]);

  const dirty = !!form && JSON.stringify(form) !== opened;
  useEffect(() => {
    if (!dirty) return;
    const warn = (e: BeforeUnloadEvent) => e.preventDefault();
    window.addEventListener("beforeunload", warn);
    return () => window.removeEventListener("beforeunload", warn);
  }, [dirty]);

  const open = (f: Form) => { setErr(""); setOpened(JSON.stringify(f)); setForm(f); };
  const add = () => open({ doctor_id: filter, weekday: "", start_time: "", end_time: "", slot_minutes: String(SLOT_MINUTES.default), is_active: true });
  const edit = (s: Session) => open({ id: s.id, doctor_id: String(s.doctor_id), weekday: String(s.weekday), start_time: s.start_time.slice(0, 5), end_time: s.end_time.slice(0, 5), slot_minutes: String(s.slot_minutes), is_active: s.is_active });
  const close = useCallback(() => { if (dirty) setDiscard(true); else setForm(null); }, [dirty]);
  const set = (change: Partial<Form>) => setForm((f) => f && { ...f, ...change });
  const timeErr = form?.start_time && form.end_time && form.end_time <= form.start_time ? "Choose a time after the start time." : "";

  const save = async (e: React.FormEvent) => {
    e.preventDefault(); if (!form || busy || timeErr) return;
    setErr(""); setBusy(true);
    const { id, ...f } = form;
    const body = { ...f, doctor_id: Number(f.doctor_id), weekday: Number(f.weekday), slot_minutes: Number(f.slot_minutes) };
    try {
      const saved = await api<{ affected: Affected[] }>(id ? `/doctor-schedules/${id}` : "/doctor-schedules", { method: id ? "PUT" : "POST", body });
      toast(id ? "Session updated" : "Session added");
      setForm(null); setAffected(saved.affected); await load();
    } catch (x) { setErr(plainError(x, "The session could not be saved. Try again.")); } finally { setBusy(false); }
  };

  const choices = doctors.filter((d) => d.status === "Active" || String(d.id) === form?.doctor_id);
  const columns = rights?.edit ? 5 : 4;

  return (
    <div>
      <PageHeader title="Doctor schedule" eyebrow="OPD" subtitle="The days and times each doctor sees OPD patients">
        {rights?.add && <Button icon={Plus} onClick={add} disabled={!rows}>Add session</Button>}
      </PageHeader>
      {loadErr && <Alert className="mb-4">{loadErr} <button type="button" className="touch ml-2 font-semibold underline" onClick={load}>Try again</button></Alert>}
      <SelectField label="Doctor" className="mb-5 max-w-sm" value={filter} onChange={(e) => { setFilter(e.target.value); setPage(1); }}>
        <option value="">All doctors</option>
        {doctors.map((d) => <option key={d.id} value={d.id}>{d.name}{d.status === "Active" ? "" : " (inactive)"}</option>)}
      </SelectField>
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Doctor</th><th>Day</th><th>Time</th><th>Status</th>{rights?.edit && <th className="w-20 text-right">Action</th>}</tr></thead>
          <tbody>
            {shown.map((s) => (
              <tr key={s.id}>
                <td className="font-semibold text-brand-700">{s.doctor_name}</td>
                <td>{WEEKDAYS[s.weekday - 1]}</td>
                <td className="whitespace-nowrap">{clock(s.start_time)} to {clock(s.end_time)}<div className="text-xs text-slate-500">{s.slot_minutes} min slots</div></td>
                <td><ActiveBadge on={s.is_active} /></td>
                {rights?.edit && <td className="text-right"><IconButton icon={Pencil} label={`Edit ${s.doctor_name}, ${WEEKDAYS[s.weekday - 1]} ${clock(s.start_time)}`} onClick={() => edit(s)} /></td>}
              </tr>))}
            {(!rows || !shown.length) && (loadErr && !rows ? <EmptyRow cols={columns}>Nothing to show.</EmptyRow> : <EmptyRow cols={columns} loading={!rows}>
              {!doctors.length ? "No doctors yet. Add a doctor under HRMS, Employee first." : "No sessions yet. Add a session to open slots for booking."}</EmptyRow>)}
          </tbody>
        </table>
      </TableWrap>
      <Pager {...pager} />

      <Drawer open={!!form} onClose={close} as="form" onSubmit={save} title={form?.id ? "Edit session" : "Add session"} className="sm:max-w-lg"
        footer={<><Button variant="secondary" onClick={close}>Cancel</Button><Button type="submit" loading={busy}>Save</Button></>}>
        {form && <>
          <SelectField label="Doctor" req autoFocus value={form.doctor_id} onChange={(e) => set({ doctor_id: e.target.value })}>
            <option value="">Select…</option>
            {choices.map((d) => <option key={d.id} value={d.id}>{d.name}</option>)}
          </SelectField>
          <SelectField label="Day" req value={form.weekday} onChange={(e) => set({ weekday: e.target.value })}>
            <option value="">Select…</option>
            {WEEKDAYS.map((d, i) => <option key={d} value={i + 1}>{d}</option>)}
          </SelectField>
          <div className="grid grid-cols-2 gap-3">
            <InputField label="From" req type="time" value={form.start_time} onChange={(e) => set({ start_time: e.target.value })} />
            <InputField label="To" req type="time" value={form.end_time} error={timeErr} onChange={(e) => set({ end_time: e.target.value })} />
          </div>
          <InputField label="Slot length (minutes)" req type="number" inputMode="numeric" min={SLOT_MINUTES.min} max={SLOT_MINUTES.max} value={form.slot_minutes} onChange={(e) => set({ slot_minutes: e.target.value })} />
          <Checkbox label="Active" checked={form.is_active} onChange={(e) => set({ is_active: e.target.checked })} />
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>

      <ConfirmModal open={discard} onClose={() => setDiscard(false)} onConfirm={() => { setDiscard(false); setForm(null); }} title="Discard changes?" confirmLabel="Discard" cancelLabel="Keep editing" danger>
        What you typed for this session has not been saved.
      </ConfirmModal>

      <Modal open={affected.length > 0} onClose={() => setAffected([])} title="Bookings affected by this change" footer={<Button onClick={() => setAffected([])}>OK</Button>}>
        <p className="text-sm text-slate-600">These bookings no longer fit the schedule. They stay booked until the desk reschedules or cancels them.</p>
        <ul className="divide-y divide-brand-100 text-sm">
          {affected.map((a) => <li key={a.id} className="py-2"><span className="font-semibold text-ink">{dmy(a.appointment_date)}, {clock(a.start_time)}</span><br />{a.patient_name} · {a.lsm_patient_id}</li>)}
        </ul>
      </Modal>
    </div>
  );
}
