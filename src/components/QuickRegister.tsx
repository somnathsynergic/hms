"use client";
import { useState } from "react";
import { api, plainError } from "@/lib/api";
import ConfirmModal from "@/components/ConfirmModal";
import { Alert, Button, InputField, Modal, SelectField } from "@/components/ui";
import { GENDERS } from "@/config/constants";

const BLANK = { hospital_uhid: "", first_name: "Unknown", gender: "Male", age_years: "", mobile: "" };

/** Quick registration: name (or "Unknown"), gender and approximate age are enough. Mount it to open it. */
export default function QuickRegister({ onClose, onSaved }: { onClose: () => void; onSaved: (patient: { id: number; lsm_patient_id: string } & Record<string, unknown>) => void }) {
  const [f, setF] = useState(BLANK);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [discard, setDiscard] = useState(false);
  const set = (k: keyof typeof BLANK, v: string) => setF((x) => ({ ...x, [k]: v }));
  const close = () => { if (JSON.stringify(f) !== JSON.stringify(BLANK)) setDiscard(true); else onClose(); };
  const save = async (e: React.FormEvent) => {
    e.preventDefault(); e.stopPropagation(); // may sit on top of another form
    if (busy) return;
    setBusy(true); setErr("");
    try {
      onSaved(await api("/patients/quick", { method: "POST", body: { ...f, age_years: Number(f.age_years), mobile: f.mobile || null, hospital_uhid: f.hospital_uhid || null } }));
    } catch (x) { setErr(plainError(x, "The patient could not be saved. Try again.")); setBusy(false); }
  };
  return (
    <>
      <Modal open onClose={close} as="form" onSubmit={save} title="Quick register" subtitle="Emergency patient — complete the record later."
        footer={<><Button variant="secondary" onClick={close}>Cancel</Button><Button type="submit" loading={busy}>Save</Button></>}>
        <InputField label="Hospital UHID (optional)" value={f.hospital_uhid} onChange={(e) => set("hospital_uhid", e.target.value)} />
        <InputField label="Name" autoFocus onFocus={(e) => e.target.select()} value={f.first_name} onChange={(e) => set("first_name", e.target.value)} />
        <div className="grid grid-cols-2 gap-4">
          <SelectField label="Gender" req value={f.gender} onChange={(e) => set("gender", e.target.value)}>{GENDERS.map((g) => <option key={g}>{g}</option>)}</SelectField>
          <InputField label="Approx. age (yrs)" req type="number" inputMode="numeric" min={0} value={f.age_years} onChange={(e) => set("age_years", e.target.value)} /></div>
        <InputField label="Mobile (optional)" maxLength={10} pattern="\d{10}" title="10 digits" inputMode="numeric" value={f.mobile} onChange={(e) => set("mobile", e.target.value)} />
        {err && <Alert>{err}</Alert>}
      </Modal>
      <ConfirmModal open={discard} onClose={() => setDiscard(false)} onConfirm={onClose} title="Discard changes?" confirmLabel="Discard" cancelLabel="Keep editing" danger>
        What you typed for this patient has not been saved.
      </ConfirmModal>
    </>
  );
}
