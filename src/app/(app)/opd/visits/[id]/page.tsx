"use client";
import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { Printer } from "lucide-react";
import { api, ApiError, plainError } from "@/lib/api";
import { useAuth } from "@/components/AuthProvider";
import { useToast } from "@/components/Toast";
import AllergyBanner from "@/components/AllergyBanner";
import ConfirmModal from "@/components/ConfirmModal";
import VitalsDone from "@/components/opd/VitalsDone";
import TestOrders, { type TestOrder } from "@/components/opd/TestOrders";
import Medicines, { type Item } from "@/components/opd/Medicines";
import PrescriptionPrint, { type Slip } from "@/components/opd/PrescriptionPrint";
import { vitalsText, type VitalsEntry } from "@/components/opd/vitalsText";
import type { Visit } from "@/components/opd/types";
import { Alert, Badge, Button, InputField, PageHeader, Skeleton, TextareaField } from "@/components/ui";
import { useLeaveWarning } from "@/lib/useLeaveWarning";
import { dateTime, dmy } from "@/lib/format";
import { CONSULTATION_TEXT_MAX, DIAGNOSIS_MAX, VISIT_TONE } from "@/config/constants";

type Consultation = { complaint: string | null; diagnosis: string | null; advice: string | null; follow_up_date: string | null; signed_at: string | null; signed_by_name: string | null; updated_at: string };
type Detail = Visit & {
  visit_date: string; known_allergies: string | null; allergy_details: { allergen: string; reaction?: string | null }[]; vitals: VitalsEntry[];
  mine: boolean; notes_hidden: boolean; nothing_recorded?: boolean; consultation?: Consultation | null;
  addenda?: { id: number; note: string; created_by: string; created_at: string }[];
  tests?: TestOrder[]; medicines?: Item[]; slip?: Slip; medical_history?: { condition: string; since_year: number | null; remarks: string | null }[]; current_medications?: string | null; smoking_alcohol?: string | null;
};
type Form = { complaint: string; diagnosis: string; advice: string; follow_up_date: string };

const formOf = (c?: Consultation | null): Form => ({ complaint: c?.complaint ?? "", diagnosis: c?.diagnosis ?? "", advice: c?.advice ?? "", follow_up_date: c?.follow_up_date ?? "" });

export default function Page() {
  const { id } = useParams<{ id: string }>();
  return <ConsultationScreen key={id} id={Number(id)} />;
}

function ConsultationScreen({ id }: { id: number }) {
  const rights = useAuth().opd.CONSULTATION;
  const toast = useToast();
  const [v, setV] = useState<Detail | null>(null);
  const [form, setForm] = useState<Form>(formOf());
  const [saved, setSaved] = useState<{ form: Form; at: string | null }>({ form: formOf(), at: null }); // as the server has it
  const [note, setNote] = useState("");
  const [loadErr, setLoadErr] = useState("");
  const [err, setErr] = useState("");
  const [fieldErr, setFieldErr] = useState(false); // sign was tried with a required field empty
  const [busy, setBusy] = useState("");
  const [confirm, setConfirm] = useState(false);
  const [picked, setPicked] = useState(false); // a test is chosen but not ordered yet
  const [typing, setTyping] = useState(false); // a medicine line is filled in but not added yet

  const load = useCallback(() => api<Detail>(`/opd/visits/${id}`).then((d) => {
    setV(d); setForm(formOf(d.consultation)); setSaved({ form: formOf(d.consultation), at: d.consultation?.updated_at ?? null }); setLoadErr(""); setErr("");
  }).catch((e) => setLoadErr(plainError(e, "This visit could not be loaded."))), [id]);
  useEffect(() => { load(); }, [load]);

  const dirty = JSON.stringify(form) !== JSON.stringify(saved.form);
  const leaving = useLeaveWarning(dirty || picked || typing || !!note.trim());

  const writing = !!v?.mine && v.status === "In consultation" && !!rights?.edit;
  const body = () => ({ ...form, follow_up_date: form.follow_up_date || null, updated_at: saved.at });

  /** Typed text stays on the screen whatever happens. */
  const send = async (what: string, call: () => Promise<void>, failed: string) => {
    if (busy) return;
    setBusy(what); setErr("");
    try { await call(); }
    catch (x) { setErr(plainError(x, failed) + (x instanceof ApiError && x.status === 409 ? " What you typed is still here." : "")); }
    setBusy("");
  };
  const save = () => send("save", async () => {
    const sent = form;
    const r = await api<{ updated_at: string }>(`/opd/visits/${id}/consultation`, { method: "PUT", body: body() });
    setSaved({ form: sent, at: r.updated_at });
    setV((x) => x && { ...x, nothing_recorded: !Object.values(sent).some((s) => s.trim()) });
    toast("Draft saved");
  }, "The draft could not be saved. What you typed is still here. Try again.");
  const askToSign = (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.complaint.trim() || !form.diagnosis.trim()) { setFieldErr(true); setErr("Enter the complaint and the diagnosis before signing."); return; }
    if (typing) { setErr("A medicine is filled in but not added. Press Add medicine, or Clear."); return; }
    if (picked) { setErr("A test is chosen but not ordered. Press Order test, or clear it."); return; }
    setErr(""); setConfirm(true);
  };
  const sign = async () => {
    await send("sign", async () => {
      await api(`/opd/visits/${id}/sign`, { method: "POST", body: body() });
      toast(`Signed: ${v?.patient_name}`);
      await load();
    }, "The consultation could not be signed. What you typed is still here. Try again.");
    setConfirm(false);
  };
  const act = (what: string, path: string, done: string) => send(what, async () => { await api(path, { method: "POST" }); toast(done); await load(); }, "This could not be done. Try again.");
  const addNote = (e: React.FormEvent) => {
    e.preventDefault(); if (!note.trim()) return;
    send("note", async () => { await api(`/opd/visits/${id}/addenda`, { method: "POST", body: { note } }); setNote(""); toast("Note added"); await load(); }, "The note could not be added. It is still here. Try again.");
  };

  if (!v) return (
    <div>
      <PageHeader title="Consultation" eyebrow="OPD" />
      {loadErr ? <Alert>{loadErr} <button type="button" className="touch ml-2 font-semibold underline" onClick={() => { setLoadErr(""); load(); }}>Try again</button></Alert> : <Skeleton className="!h-64 w-full" />}
    </div>
  );

  // only the orders change on screen, so typed notes stay as they are
  const testsChanged = (tests: TestOrder[]) => { setErr(""); setV((x) => x && { ...x, tests, nothing_recorded: x.nothing_recorded && !tests.length }); };
  const tests = v.tests && <TestOrders visitId={id} patient={v.patient_name} orders={v.tests} canOrder={writing} onChange={testsChanged} onPicked={setPicked} />;

  const medicinesChanged = (medicines: Item[]) => { setErr(""); setV((x) => x && { ...x, medicines, nothing_recorded: x.nothing_recorded && !medicines.length }); };
  const medicines = v.medicines && <Medicines visitId={id} patient={v.patient_name} items={v.medicines} writing={writing} signed={v.mine && v.status === "Completed"} onChange={medicinesChanged} onStarted={setTyping} />;

  const readings = v.vitals.filter((x) => !x.is_cancelled);
  const text = (key: "complaint" | "diagnosis" | "advice", label: string, max: number, req?: boolean) => (
    <TextareaField label={label} req={req} rows={key === "diagnosis" ? 2 : 4} maxLength={max} autoFocus={key === "complaint"} required={false}
      error={req && fieldErr && !form[key].trim() ? `Enter the ${label.toLowerCase()}.` : ""} value={form[key]} onChange={(e) => { setErr(""); setForm((f) => ({ ...f, [key]: e.target.value })); }} />
  );
  const shownText = (label: string, value?: string | null) => (
    <div><div className="field-label">{label}</div><p className="whitespace-pre-wrap break-words text-sm text-ink">{value || "—"}</p></div>
  );
  const c = v.consultation;

  const signed = !!c?.signed_at;
  return (
    <div>
      {signed && v.slip && <PrescriptionPrint slip={v.slip} visit={v} vitals={readings.at(-1)} consultation={c!} medicines={v.medicines ?? []} tests={v.tests ?? []} />}
      {!signed && <p className="hidden print:block">This prescription is not signed, so it cannot be printed.</p>}
      <div className="print:hidden">
      <PageHeader title="Consultation" eyebrow="OPD" crumb={v.visit_no}>
        {signed && v.medicines && <Button variant="secondary" icon={Printer} onClick={() => window.print()}>Print prescription</Button>}
        <Link href="/opd/doctor" className="btn-secondary">My patients</Link>
      </PageHeader>

      {/* stays on screen while the form scrolls */}
      <div className="sticky top-0 z-20 -mx-1 mb-5 space-y-2 bg-white px-1 py-2" aria-label="Patient">
        <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
          <span className="break-words text-lg font-semibold text-ink">{v.patient_name}</span>
          <span className="text-sm text-slate-600">{[v.age, v.gender, v.hospital_uhid ? `UHID ${v.hospital_uhid}` : v.lsm_patient_id, `Visit ${v.visit_no}`, `Token ${v.token_no}`].filter(Boolean).join(" · ")}</span>
          <Badge tone={VISIT_TONE[v.status]}>{v.status}</Badge>
          {v.status !== "Cancelled" && <VitalsDone done={readings.length > 0} />}
        </div>
        {v.known_allergies === "Yes" && <AllergyBanner allergies={v.allergy_details} />}
      </div>

      {loadErr && <Alert className="mb-4">{loadErr}</Alert>}
      <div className="grid items-start gap-6 md:grid-cols-[minmax(0,1fr)_16rem] xl:grid-cols-[minmax(0,1fr)_20rem]">
        <div className="min-w-0 space-y-5">
          {v.notes_hidden ? <Alert kind="warn">This patient is with {v.doctor_name}. Only that doctor can open the consultation.</Alert> : <>
            {v.status === "Cancelled" && <Alert kind="warn">This visit was cancelled.</Alert>}
            {v.status === "Waiting" && (v.mine
              ? <Alert kind="info">The patient is still waiting. <Button className="ml-2" size="sm" loading={busy === "start"} onClick={() => act("start", `/opd/visits/${id}/start`, "Consultation started")}>Start consultation</Button></Alert>
              : <Alert kind="info">{v.doctor_name} has not seen this patient yet.</Alert>)}
            {v.status === "In consultation" && !writing && <Alert kind="info">{v.doctor_name} is writing this consultation. You can read it.</Alert>}

            {writing ? (
              <form onSubmit={askToSign} className="space-y-5">
                {text("complaint", "Complaint", CONSULTATION_TEXT_MAX, true)}
                {text("diagnosis", "Diagnosis", DIAGNOSIS_MAX, true)}
                {text("advice", "Advice", CONSULTATION_TEXT_MAX)}
                <InputField label="Follow-up date" type="date" className="max-w-56" min={v.visit_date} value={form.follow_up_date} onChange={(e) => setForm((f) => ({ ...f, follow_up_date: e.target.value }))} />
                {medicines}
                {tests}
                {err && <Alert>{err} {err.includes("someone else") && <button type="button" className="touch ml-2 font-semibold underline" onClick={load}>Drop mine and load the saved version</button>}</Alert>}
                <div className="flex flex-wrap items-center gap-3 border-t border-brand-100 pt-4">
                  {v.nothing_recorded && !dirty && <Button variant="ghost" loading={busy === "undo"} onClick={() => act("undo", `/opd/visits/${id}/undo-start`, "Back to waiting")}>Opened by mistake: back to waiting</Button>}
                  <span className="ml-auto text-xs text-slate-500" role="status">{dirty ? "Not saved yet" : saved.at ? "Saved" : ""}</span>
                  <Button variant="secondary" loading={busy === "save"} disabled={!dirty} onClick={save}>Save draft</Button>
                  <Button type="submit">Sign and complete</Button>
                </div>
              </form>
            ) : c && <div className="space-y-4">
              {c.signed_at && <Alert kind="info">Signed by {c.signed_by_name} on {dateTime(c.signed_at)}. It cannot be changed.</Alert>}
              {shownText("Complaint", c.complaint)}
              {shownText("Diagnosis", c.diagnosis)}
              {shownText("Advice", c.advice)}
              {shownText("Follow-up date", c.follow_up_date && dmy(c.follow_up_date))}
            </div>}
            {!writing && (!!v.medicines?.length || !!c) && medicines}
            {!writing && (!!v.tests?.length || !!c) && tests}

            {!!v.addenda?.length && <section aria-label="Added notes">
              <h2 className="mb-2 text-sm font-semibold text-ink">Notes added after signing</h2>
              <ul className="divide-y divide-brand-100">{v.addenda.map((a) => (
                <li key={a.id} className="py-2"><p className="whitespace-pre-wrap break-words text-sm text-ink">{a.note}</p><div className="text-xs text-slate-500">{dateTime(a.created_at)} by {a.created_by}</div></li>))}</ul>
            </section>}
            {v.status === "Completed" && v.mine && rights?.add && <form onSubmit={addNote} className="space-y-3 border-t border-brand-100 pt-4">
              <TextareaField label="Add note" maxLength={CONSULTATION_TEXT_MAX} value={note} onChange={(e) => setNote(e.target.value)} />
              {err && <Alert>{err}</Alert>}
              <Button type="submit" loading={busy === "note"} disabled={!note.trim()}>Add note</Button>
            </form>}
            {!writing && v.status !== "Completed" && err && <Alert>{err}</Alert>}
          </>}
        </div>

        <aside className="space-y-4 max-md:order-first">
          <section className="rounded-2xl p-4 ring-1 ring-brand-100" aria-label="Vitals">
            <h2 className="mb-2 text-sm font-semibold text-ink">Vitals of this visit</h2>
            {readings.length ? <ul className="space-y-2 text-sm">{readings.map((x) => <li key={x.id}><div className="text-ink">{vitalsText(x)}</div><div className="text-xs text-slate-500">{dateTime(x.recorded_at)}</div></li>)}</ul>
              : <p className="text-sm text-slate-500">Not taken yet.</p>}
          </section>
          {!v.notes_hidden && <section className="rounded-2xl p-4 ring-1 ring-brand-100" aria-label="Medical history">
            <h2 className="mb-2 text-sm font-semibold text-ink">Medical history</h2>
            {v.medical_history?.length ? <ul className="space-y-1 text-sm text-ink">{v.medical_history.map((h, i) => <li key={i}>{h.condition}{h.since_year ? ` (since ${h.since_year})` : ""}{h.remarks && <span className="block text-xs text-slate-500">{h.remarks}</span>}</li>)}</ul>
              : <p className="text-sm text-slate-500">None recorded.</p>}
            {v.current_medications && <div className="mt-3"><div className="field-label">Current medicines</div><p className="whitespace-pre-wrap break-words text-sm text-ink">{v.current_medications}</p></div>}
            {v.smoking_alcohol && <div className="mt-3"><div className="field-label">Smoking / alcohol</div><p className="text-sm text-ink">{v.smoking_alcohol}</p></div>}
          </section>}
        </aside>
      </div>

      <ConfirmModal open={confirm} onClose={() => setConfirm(false)} onConfirm={sign} busy={busy === "sign"} title="Sign and complete?" confirmLabel="Sign and complete">
        The consultation of {v.patient_name} will be locked and the visit completed. After signing it cannot be changed; you can only add notes.
      </ConfirmModal>
      <ConfirmModal open={leaving.asking} onClose={leaving.stay} onConfirm={leaving.leave} title="Leave without saving?" confirmLabel="Leave" cancelLabel="Stay here" danger>
        What you typed for {v.patient_name} has not been saved.
      </ConfirmModal>
      </div>
    </div>
  );
}
