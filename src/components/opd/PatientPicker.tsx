"use client";
import { UserPlus, Zap } from "lucide-react";
import PatientSearch from "@/components/PatientSearch";
import type { Choice } from "@/components/SearchSelect";
import { Button } from "@/components/ui";

/** Find the patient, or register a new one. The buttons are above, because the list of patients opens over whatever is below. */
export default function PatientPicker({ value, onSelect, onError, onQuick, onRegister }: {
  value: Choice | null; onSelect: (c: Choice | null) => void; onError: (m: string) => void; onQuick: () => void; onRegister: () => void;
}) {
  return (
    <>
      {!value && <div className="flex flex-wrap items-center gap-2">
        <span className="mr-1 text-sm text-slate-600">New patient?</span>
        <Button variant="secondary" icon={Zap} onClick={onQuick}>Quick register</Button>
        <Button variant="secondary" icon={UserPlus} onClick={onRegister}>Register patient</Button>
      </div>}
      <PatientSearch autoFocus={!value} value={value} onError={onError} onSelect={onSelect} />
    </>
  );
}
