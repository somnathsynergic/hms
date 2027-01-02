import { directions, type Item } from "@/components/opd/Medicines";
import type { TestOrder } from "@/components/opd/TestOrders";
import { vitalsText, type VitalsEntry } from "@/components/opd/vitalsText";
import { dateTime, dmy } from "@/lib/format";

export type Slip = {
  hospital: { name: string; address: string | null; phone: string | null; email: string | null };
  doctor: { name: string; specialty: string | null; registration_no: string | null };
};
type Props = {
  slip: Slip;
  visit: { patient_name: string; age: string | null; gender: string | null; hospital_uhid?: string | null; lsm_patient_id?: string | null; visit_no: string; visit_date: string; known_allergies: string | null; allergy_details: { allergen: string; reaction?: string | null }[] };
  vitals?: VitalsEntry; consultation: { diagnosis: string | null; advice: string | null; follow_up_date: string | null; signed_at: string | null };
  medicines: Item[]; tests: TestOrder[];
};

function Part({ title, children }: { title: string; children: React.ReactNode }) {
  return <section className="mt-3"><h3 className="text-xs font-bold uppercase">{title}</h3><div className="text-sm">{children}</div></section>;
}

/** The paper prescription. Hidden on screen. */
export default function PrescriptionPrint({ slip: { hospital: h, doctor: d }, visit: v, vitals, consultation: c, medicines, tests }: Props) {
  const given = medicines.filter((m) => m.status === "Active");
  const ordered = tests.filter((t) => t.status === "Ordered");
  const allergies = v.known_allergies === "Yes" ? v.allergy_details.map((a) => (a.reaction ? `${a.allergen} (${a.reaction})` : a.allergen)).join(", ") : v.known_allergies === "No" ? "None known" : "Not recorded";
  return (
    <div className="hidden text-black print:block">
      <header className="text-center">
        <h1 className="text-xl font-bold">{h.name}</h1>
        <p className="text-xs">{[h.address, h.phone, h.email].filter(Boolean).join(" · ")}</p>
        <h2 className="mt-2 border-y py-1 text-base font-semibold uppercase">Prescription</h2>
      </header>
      <div className="mt-2 grid grid-cols-2 gap-x-6 text-sm">
        <div><b>{v.patient_name}</b><br />{[v.age, v.gender].filter(Boolean).join(" · ")}<br />{v.hospital_uhid ? `UHID ${v.hospital_uhid}` : v.lsm_patient_id}</div>
        <div className="text-right"><b>{d.name}</b><br />{d.specialty}{d.specialty && <br />}{d.registration_no && <>Reg. no. {d.registration_no}<br /></>}Visit {v.visit_no} · {dmy(v.visit_date)}</div>
      </div>
      <Part title="Allergies"><b>{allergies}</b></Part>
      {vitals && <Part title="Vitals">{vitalsText(vitals)}</Part>}
      <Part title="Diagnosis"><p className="whitespace-pre-wrap">{c.diagnosis}</p></Part>
      {!!given.length && <Part title="Medicines">
        <ol className="list-decimal pl-5">{given.map((m) => <li key={m.id} className="break-inside-avoid py-1"><b>{m.name}{m.strength ? ` ${m.strength}` : ""}</b>{m.generic_name && ` (${m.generic_name})`}<br />{directions(m)}</li>)}</ol>
      </Part>}
      {!!ordered.length && <Part title="Tests">{ordered.map((t) => t.name).join(", ")}</Part>}
      {c.advice && <Part title="Advice"><p className="whitespace-pre-wrap">{c.advice}</p></Part>}
      {c.follow_up_date && <Part title="Follow-up">{dmy(c.follow_up_date)}</Part>}
      <div className="break-inside-avoid pt-16 text-right text-sm">{d.name}<br /><span className="text-xs">Signature · consultation signed {c.signed_at && dateTime(c.signed_at)}</span></div>
    </div>
  );
}
