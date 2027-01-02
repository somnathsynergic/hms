"use client";
import { useEffect, useState } from "react";
import { api, plainError } from "@/lib/api";
import SearchSelect, { type Choice } from "@/components/SearchSelect";
import { Alert, InputField, SelectField } from "@/components/ui";
import { DURATION_DAYS_MAX, FREQUENCIES, PRESCRIPTION_ROUTES } from "@/config/constants";

export type Medicine = { id: number; name: string; generic_name: string | null; strength: string | null; dosage_form: string; route: string; is_active: boolean };
export type Line = { product: Choice | null; dose: string; route: string; frequency: string; other: string; duration_days: string; instructions: string; warning_reason: string };
export type Check = { warnings: string[]; note: string | null };

const OTHER = "Other";
export const emptyLine: Line = { product: null, dose: "", route: "Oral", frequency: "", other: "", duration_days: "", instructions: "", warning_reason: "" };
export const started = (l: Line) => !!(l.product || l.dose || l.instructions || l.duration_days);

export const choiceOf = (m: Medicine): Choice => ({ id: m.id, label: m.name, sub: [m.generic_name, m.strength, m.dosage_form].filter(Boolean).join(" · "), search: m.generic_name ?? "" });

/** What the line still needs, or "" when it can be saved. */
export function missing(l: Line, check: Check | null) {
  if (!l.product) return "Choose a medicine.";
  if (!l.dose.trim()) return "Enter the dose.";
  if (!(l.frequency === OTHER ? l.other : l.frequency).trim()) return "Choose how often.";
  if (l.duration_days && !(Number(l.duration_days) >= 1 && Number(l.duration_days) <= DURATION_DAYS_MAX && Number.isInteger(Number(l.duration_days)))) return `Days must be a whole number from 1 to ${DURATION_DAYS_MAX}.`;
  if (check?.warnings.length && !l.warning_reason.trim()) return "Give a reason for prescribing despite the warning.";
  return "";
}

export const bodyOf = (l: Line) => ({
  product_id: l.product!.id, dose: l.dose, route: l.route, frequency: l.frequency === OTHER ? l.other : l.frequency,
  duration_days: l.duration_days ? Number(l.duration_days) : null, instructions: l.instructions || null, warning_reason: l.warning_reason || null,
});

/** The warnings for the chosen medicine. `again` asks the server anew. */
export function useWarnings(visitId: number, productId: number | undefined, itemId: number | undefined, again: number) {
  const key = productId ? `${productId}:${itemId ?? ""}:${again}` : "";
  const [got, setGot] = useState<{ key: string; check: Check | null; error: string }>({ key: "", check: null, error: "" });
  useEffect(() => {
    if (!key) return;
    api<Check>(`/opd/visits/${visitId}/prescription-check`, { method: "POST", body: { product_id: productId, item_id: itemId ?? null } })
      .then((check) => setGot({ key, check, error: "" }))
      .catch((e) => setGot({ key, check: null, error: plainError(e, "The allergy check could not run. Check the allergies yourself.") }));
  }, [key, visitId, productId, itemId]);
  return got.key === key ? got : { check: null, error: "" };
}

/** One medicine line: used to add a line, and to edit or replace one. */
export default function MedicineFields({ line, medicines, onChange, check, checkError, autoFocus }: {
  line: Line; medicines: Medicine[]; onChange: (l: Line) => void; check: Check | null; checkError: string; autoFocus?: boolean;
}) {
  const set = (p: Partial<Line>) => onChange({ ...line, ...p });
  const choose = (c: Choice | null) => {
    const m = medicines.find((x) => x.id === c?.id);
    set({ product: c, warning_reason: "", route: m && (PRESCRIPTION_ROUTES as readonly string[]).includes(m.route) ? m.route : "Oral" });
  };
  return (
    <div className="space-y-3">
      <SearchSelect label="Medicine" required={false} autoFocus={autoFocus} placeholder="Type a medicine or generic name" value={line.product}
        options={medicines.filter((m) => m.is_active).map(choiceOf)} onSelect={choose} />
      {!!check?.warnings.length && <div role="alert" className="space-y-2 rounded-lg bg-red-600 px-4 py-3 text-sm font-medium text-white">
        {check.warnings.map((w) => <div key={w}>{w}</div>)}
      </div>}
      {check?.note && <Alert kind="warn">{check.note}</Alert>}
      {checkError && <Alert>{checkError}</Alert>}
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        <InputField label="Dose" maxLength={50} placeholder="1 tablet" value={line.dose} onChange={(e) => set({ dose: e.target.value })} />
        <SelectField label="Route" value={line.route} onChange={(e) => set({ route: e.target.value })}>
          {PRESCRIPTION_ROUTES.map((r) => <option key={r}>{r}</option>)}</SelectField>
        <SelectField label="How often" value={line.frequency} onChange={(e) => set({ frequency: e.target.value })}>
          <option value="">Select…</option>{FREQUENCIES.map((f) => <option key={f}>{f}</option>)}<option value={OTHER}>Other (type it)</option></SelectField>
        <InputField label="Days" type="number" inputMode="numeric" min={1} max={DURATION_DAYS_MAX} value={line.duration_days} onChange={(e) => set({ duration_days: e.target.value })} />
      </div>
      {line.frequency === OTHER && <InputField label="How often (typed)" maxLength={50} value={line.other} onChange={(e) => set({ other: e.target.value })} />}
      <InputField label="Instructions" maxLength={300} placeholder="After food" value={line.instructions} onChange={(e) => set({ instructions: e.target.value })} />
      {!!check?.warnings.length && <InputField label="Reason for prescribing despite the warning" req maxLength={300} value={line.warning_reason} onChange={(e) => set({ warning_reason: e.target.value })} />}
    </div>
  );
}
