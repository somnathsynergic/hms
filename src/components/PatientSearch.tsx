"use client";
import { useCallback, useRef, useState } from "react";
import { api } from "@/lib/api";
import SearchSelect, { type Choice } from "@/components/SearchSelect";

export const patientChoice = (p: Record<string, any>): Choice => ({
  id: p.id, label: [p.title, p.first_name, p.middle_name, p.last_name].filter(Boolean).join(" "),
  sub: [p.lsm_patient_id, p.hospital_uhid && `UHID ${p.hospital_uhid}`, p.gender, p.age, p.mobile, p.incomplete_registration && "Incomplete registration"].filter(Boolean).join(" · "),
});

/** Search dropdown over the registered patients of the selected hospital. */
export default function PatientSearch({ value, onSelect, onError, autoFocus }: { value: Choice | null; onSelect: (c: Choice | null) => void; onError: (m: string) => void; autoFocus?: boolean }) {
  const [options, setOptions] = useState<Choice[]>([]);
  const latest = useRef(0);
  // search on the server; an older, slower reply must not replace a newer one
  const search = useCallback((q: string) => {
    const n = ++latest.current;
    api(`/patients?q=${encodeURIComponent(q)}`).then((r) => { if (n === latest.current) setOptions(r.map(patientChoice)); }).catch((e) => onError(e.message));
  }, [onError]);
  return (
    <div className="max-w-xl">
      <SearchSelect label="Patient" value={value} options={options} onQuery={search} onSelect={onSelect} autoFocus={autoFocus} placeholder="Search by name, mobile, UHID, patient ID or ID number…" />
      {value && <p className="mt-1.5 text-xs text-slate-500">{value.sub}</p>}
    </div>
  );
}
