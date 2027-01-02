"use client";
import { useCallback, useEffect, useState } from "react";
import { api, plainError } from "@/lib/api";
import { useToast } from "@/components/Toast";
import AllergyBanner from "@/components/AllergyBanner";
import ConfirmModal from "@/components/ConfirmModal";
import { Alert, Button, Drawer, InputField, Modal, Skeleton, TextareaField } from "@/components/ui";
import { dateTime } from "@/lib/format";
import { VITALS, type VitalKey } from "@/config/constants";
import type { Visit } from "./types";

type Entry = Record<VitalKey, number | null> & { id: number; recorded_at: string; created_by: string | null; is_cancelled: boolean; cancel_reason: string | null };
type Detail = { allergy_details: { allergen: string; reaction?: string | null }[]; known_allergies: string | null; vitals: Entry[] };
type Typed = Partial<Record<VitalKey, string>>;

const reading = (v: Entry) => [
  v.bp_systolic != null && `BP ${v.bp_systolic}/${v.bp_diastolic}`,
  ...VITALS.filter((f) => !f.key.startsWith("bp_") && v[f.key] != null).map((f) => `${f.label} ${v[f.key]}${f.key === "pain_score" ? "/10" : f.unit === "%" ? "%" : ` ${f.unit}`}`),
].filter(Boolean).join(" · ");

/** Vitals of one visit: a form for a new entry and the entries already made. Mount it to open it. */
export default function VitalsDrawer({ visit, canAdd, onClose, onSaved }: { visit: Visit; canAdd: boolean; onClose: () => void; onSaved: () => void }) {
  const toast = useToast();
  const [detail, setDetail] = useState<Detail | null>(null);
  const [typed, setTyped] = useState<Typed>({});
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [discard, setDiscard] = useState(false);
  const [wrong, setWrong] = useState<{ id: number; reason: string } | null>(null);
  const dirty = Object.values(typed).some(Boolean);

  const load = useCallback(() => api<Detail>(`/opd/visits/${visit.id}`).then(setDetail)
    .catch((e) => setErr(plainError(e, "This patient's record could not be loaded. Close this and try again."))), [visit.id]);
  useEffect(() => { load(); }, [load]);
  useEffect(() => {
    if (!dirty) return;
    const warn = (e: BeforeUnloadEvent) => e.preventDefault();
    window.addEventListener("beforeunload", warn);
    return () => window.removeEventListener("beforeunload", warn);
  }, [dirty]);
  const close = useCallback(() => { if (dirty) setDiscard(true); else onClose(); }, [dirty, onClose]);

  const upper = typed.bp_systolic, lower = typed.bp_diastolic;
  const bpErr = upper && lower && Number(upper) < Number(lower) ? "Smaller than the lower number. Check both." : "";

  const save = async (e: React.FormEvent) => {
    e.preventDefault(); if (busy || bpErr) return;
    if (!dirty) { setErr("Enter at least one reading."); return; }
    if (!upper !== !lower) { setErr("Enter both blood pressure numbers, or leave both empty."); return; }
    setBusy(true); setErr("");
    try {
      await api(`/opd/visits/${visit.id}/vitals`, { method: "POST", body: Object.fromEntries(VITALS.map((f) => [f.key, typed[f.key] ? Number(typed[f.key]) : null])) });
      toast(`Vitals saved for ${visit.patient_name}`);
      onSaved(); onClose();
    } catch (x) { setErr(plainError(x, "The vitals could not be saved. Your readings are still here. Try again.")); setBusy(false); }
  };
  const cancelEntry = async (e: React.FormEvent) => {
    e.preventDefault(); if (!wrong || busy) return;
    setBusy(true); setErr("");
    try {
      await api(`/vitals/${wrong.id}/cancel`, { method: "POST", body: { reason: wrong.reason } });
      toast("Entry cancelled"); setWrong(null); await load(); onSaved();
    } catch (x) { setErr(plainError(x, "The entry could not be cancelled. Try again.")); }
    setBusy(false);
  };

  const field = (f: (typeof VITALS)[number], i: number) => (
    <InputField key={f.key} label={`${f.label} (${f.unit})`} type="number" inputMode={"decimal" in f ? "decimal" : "numeric"} step={"decimal" in f ? "0.1" : "1"} min={f.min} max={f.max}
      autoFocus={i === 0} error={f.key === "bp_systolic" ? bpErr : ""} value={typed[f.key] ?? ""} onChange={(e) => { setErr(""); setTyped((x) => ({ ...x, [f.key]: e.target.value })); }} />
  );

  return (
    <>
      <Drawer open={!wrong} onClose={close} as="form" onSubmit={save} className="sm:max-w-md"
        title={visit.patient_name} subtitle={[visit.age, visit.gender, visit.hospital_uhid ? `UHID ${visit.hospital_uhid}` : visit.lsm_patient_id, `Token ${visit.token_no}`].filter(Boolean).join(" · ")}
        footer={<><Button variant="secondary" onClick={close}>{canAdd ? "Cancel" : "Close"}</Button>{canAdd && <Button type="submit" loading={busy}>Save vitals</Button>}</>}>
        {!!detail?.allergy_details.length && detail.known_allergies === "Yes" && <div className="sticky -top-6 z-10 -mx-2 bg-white py-1"><AllergyBanner allergies={detail.allergy_details} /></div>}
        {canAdd && VITALS.map(field)}
        {err && <Alert>{err}</Alert>}
        {!detail ? !err && <Skeleton className="!h-16" /> : detail.vitals.length > 0 && (
          <section aria-label="Entries already made">
            <h3 className="mb-2 text-sm font-semibold text-ink">Taken earlier in this visit</h3>
            <ul className="divide-y divide-brand-100 text-sm">
              {detail.vitals.map((v) => (
                <li key={v.id} className="py-3">
                  <div className={v.is_cancelled ? "text-slate-500 line-through" : "text-ink"}>{reading(v)}</div>
                  <div className="text-xs text-slate-500">{dateTime(v.recorded_at)}{v.created_by && ` by ${v.created_by}`}</div>
                  {v.is_cancelled ? <div className="text-xs text-slate-600">Cancelled: {v.cancel_reason}</div>
                    : canAdd && <Button variant="secondary" size="sm" className="mt-2" onClick={() => { setErr(""); setWrong({ id: v.id, reason: "" }); }}>Cancel this entry</Button>}
                </li>))}
            </ul>
          </section>)}
      </Drawer>

      <Modal open={!!wrong} onClose={() => { if (!wrong?.reason) setWrong(null); }} as="form" onSubmit={cancelEntry} title="Cancel this entry?"
        footer={<><Button variant="secondary" onClick={() => setWrong(null)}>Keep entry</Button><Button type="submit" variant="danger" loading={busy}>Cancel entry</Button></>}>
        {wrong && <>
          <p className="text-sm text-slate-600">This reading of <b>{visit.patient_name}</b> will be marked wrong and stays on record. Enter the correct one afterwards. This cannot be undone.</p>
          <TextareaField label="Reason" req autoFocus maxLength={300} value={wrong.reason} onChange={(e) => setWrong({ ...wrong, reason: e.target.value })} />
          {err && <Alert>{err}</Alert>}
        </>}
      </Modal>
      <ConfirmModal open={discard} onClose={() => setDiscard(false)} onConfirm={onClose} title="Discard changes?" confirmLabel="Discard" cancelLabel="Keep editing" danger>
        The readings you typed for {visit.patient_name} have not been saved.
      </ConfirmModal>
    </>
  );
}
