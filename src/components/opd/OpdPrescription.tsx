import AllergyBanner from "@/components/AllergyBanner";
import { directions } from "@/components/opd/Medicines";

export type Prescription = {
  visit_id: number; visit_no: string; token_no: number; patient_id: number; doctor_id: number; doctor_name: string; patient_name: string;
  lsm_patient_id: string; hospital_uhid: string | null; gender: string; age: string | null; signed_at: string; issue_numbers: string[];
  known_allergies: string | null; allergy_details: { allergen: string; reaction?: string | null }[];
  items: { id: number; product_id: number; name: string; generic_name: string | null; strength: string | null; dose: string; route: string; frequency: string; duration_days: number | null; instructions: string | null; warning_reason: string | null; issued: number }[];
};

/** The signed prescription above the issue rows: who it is for and what the doctor wrote. */
export default function OpdPrescription({ rx, products }: { rx: Prescription; products: Record<string, unknown>[] | null }) {
  return (
    <section aria-label="Prescription" className="space-y-3">
      <div>
        <div className="break-words text-lg font-semibold text-ink">{rx.patient_name}</div>
        <div className="text-sm text-slate-600">{[rx.age, rx.gender, rx.hospital_uhid ? `UHID ${rx.hospital_uhid}` : rx.lsm_patient_id, `OPD visit ${rx.visit_no}`, `Token ${rx.token_no}`].filter(Boolean).join(" · ")}</div>
        <div className="text-sm text-slate-600">Prescriber: <b className="text-ink">{rx.doctor_name}</b></div>
      </div>
      {rx.known_allergies === "Yes" && <AllergyBanner allergies={rx.allergy_details} />}
      <ul className="divide-y divide-brand-100 rounded-2xl px-4 ring-1 ring-brand-100">{rx.items.map((i) => {
        const p = products?.find((x) => x.id === i.product_id) as { batches: unknown[] } | undefined;
        return (
          <li key={i.id} className="flex flex-wrap items-center justify-between gap-x-4 gap-y-1 py-2">
            <div className="min-w-48 flex-1">
              <div className="break-words text-sm font-semibold text-ink">{i.name}{i.strength ? ` ${i.strength}` : ""}</div>
              <div className="text-xs text-slate-600">{directions({ ...i, status: "Active", stop_reason: null })}</div>
              {i.warning_reason && <div className="text-xs font-medium text-red-700">Given despite a warning: {i.warning_reason}</div>}
            </div>
            {i.issued > 0 ? <span className="text-xs font-semibold text-emerald-700">Issued: {i.issued}</span>
              : products && !p?.batches.length && <span className="text-xs font-semibold text-red-700">Out of stock here</span>}
          </li>);
      })}</ul>
      <p className="text-xs text-slate-500">Give only what is written here. For a substitute, ask the doctor to change the medicine. Remove the rows you are not giving.</p>
    </section>
  );
}
