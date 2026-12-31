"use client";
import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { Printer } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { Alert, Badge, Button, InputField, Modal, PageHeader, TextareaField } from "@/components/ui";

type Data = Record<string, any>;
const FIELDS = [
  ["diagnosis", "Diagnosis", true], ["procedure_done", "Procedure", false], ["course", "Course in hospital", true],
  ["medicines", "Medicines", false], ["advice", "Advice", true], ["follow_up", "Follow-up", false],
] as const;
const when = (v?: string | null) => (v ? new Date(v).toLocaleString("en-IN", { dateStyle: "medium", timeStyle: "short" }) : "—");

export default function SummaryPage() {
  const { id } = useParams<{ id: string }>();
  const toast = useToast();
  const [data, setData] = useState<Data | null>(null);
  const [d, setD] = useState<Data>({});
  const [dirty, setDirty] = useState(false);
  const [amend, setAmend] = useState<string | null>(null);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);

  const show = useCallback((r: Data) => { setData(r); setD(r.summary); setDirty(false); }, []);
  useEffect(() => { api(`/admissions/${id}/summary`).then(show).catch((e) => setErr(e.message)); }, [id, show]);

  const set = (k: string, v: string) => { setD({ ...d, [k]: v }); setDirty(true); };
  const body = () => Object.fromEntries(FIELDS.map(([k]) => [k, d[k] || null]));
  const run = async (fn: () => Promise<Data>, done: string) => {
    setErr(""); setBusy(true);
    try { show(await fn()); setAmend(null); toast(done); } catch (e) { setErr((e as Error).message); } finally { setBusy(false); }
  };
  const save = () => run(() => api(`/admissions/${id}/summary`, { method: "PUT", body: body() }), "Draft saved");
  const finalise = () => run(async () => {
    show(await api(`/admissions/${id}/summary`, { method: "PUT", body: body() }));
    return api(`/admissions/${id}/summary/finalise`, { method: "POST", body: {} });
  }, "Summary finalised");

  if (!data) return err ? <Alert>{err}</Alert> : <p className="text-sm text-slate-500">Loading…</p>;
  const a = data.admission, h = data.hospital, final = !!data.summary.is_final;
  const facts = [
    ["Patient", a.patient_name], ["Age / gender", `${a.age ?? "—"} / ${a.gender ?? "—"}`], ["Patient ID", a.lsm_patient_id], ["UHID", a.hospital_uhid ?? "—"],
    ["IP number", a.ip_number], ["Consultant", a.doctor_name], ["Admitted", when(a.admitted_at)], ["Discharged", when(a.discharged_at)],
    ["Discharge type", a.discharge_type ?? "—"],
  ];

  return (
    <div>
      <div className="print:hidden">
        <PageHeader title="Discharge summary" subtitle={`${a.patient_name} · IP ${a.ip_number}`} eyebrow="Clinical" crumb={a.ip_number}>
          <Link href="/admissions" className="btn-secondary">Back</Link>
          <Button variant="secondary" icon={Printer} disabled={dirty} title={dirty ? "Save before printing" : undefined} onClick={() => window.print()}>Print</Button>
        </PageHeader>
        {a.known_allergies === "Yes" && <div className="mb-4 rounded-lg bg-red-600 px-4 py-3 text-sm font-medium text-white">ALLERGY: {(a.allergy_details as Data[]).map((x) => x.allergen).join(", ")}</div>}
        <div className="mb-4 flex items-center gap-3 text-sm text-slate-500">
          <Badge tone={final ? "green" : "amber"}>{final ? "Final" : "Draft"}</Badge>
          {final && <span>Finalised {when(data.summary.finalised_at)} by {data.summary.finalised_by}</span>}
        </div>
      </div>

      <div className="hidden text-center print:block">
        <h1 className="text-xl font-bold">{h.name}</h1>
        <p className="text-xs">{[h.address, h.phone, h.email].filter(Boolean).join(" · ")}</p>
        <h2 className="mt-3 border-y py-1 text-base font-semibold uppercase">Discharge summary{final ? "" : " — draft, not signed"}</h2>
      </div>

      <dl className="my-4 grid grid-cols-2 gap-x-6 gap-y-2 rounded-xl border border-brand-100 p-4 text-sm sm:grid-cols-3">
        {facts.map(([k, v]) => <div key={k}><dt className="text-xs text-slate-500">{k}</dt><dd className="font-medium text-ink">{v}</dd></div>)}
      </dl>

      {!final && <form className="max-w-3xl space-y-4 print:hidden" onSubmit={(e) => { e.preventDefault(); save(); }}>
        {FIELDS.map(([k, label, req]) => (
          <div key={k}>
            <TextareaField label={req ? `${label} (needed to finalise)` : label} rows={k === "course" ? 6 : 3} value={d[k] ?? ""} onChange={(e) => set(k, e.target.value)} />
            {k === "medicines" && data.issued_medicines && <Button variant="ghost" size="sm" onClick={() => set("medicines", [d.medicines, data.issued_medicines].filter(Boolean).join("\n"))}>Copy medicines issued during the stay</Button>}
          </div>))}
        {err && <Alert>{err}</Alert>}
        <div className="flex gap-2"><Button type="submit" variant="secondary" loading={busy}>Save draft</Button><Button disabled={busy} onClick={finalise}>Finalise</Button></div>
      </form>}

      <div className={final ? "max-w-3xl space-y-4" : "hidden print:block print:space-y-4"}>
        {FIELDS.map(([k, label]) => data.summary[k] && <section key={k}><h3 className="text-sm font-semibold text-ink">{label}</h3><p className="whitespace-pre-wrap text-sm">{data.summary[k]}</p></section>)}
        <div className="hidden pt-16 text-right text-sm print:block">{a.doctor_name}<br /><span className="text-xs">Signature</span></div>
        {final && <div className="print:hidden"><Button variant="secondary" onClick={() => { setErr(""); setAmend(""); }}>Amend</Button></div>}
      </div>

      {!!data.history.length && <div className="mt-8 max-w-3xl print:hidden">
        <h3 className="mb-2 text-sm font-semibold text-ink">Earlier versions</h3>
        {(data.history as Data[]).map((v) => <details key={v.id} className="border-t border-brand-100 py-2 text-sm">
          <summary className="cursor-pointer">Amended {when(v.reopened_at)} by {v.reopened_by}: {v.reason}</summary>
          {FIELDS.map(([k, label]) => v.content[k] && <div key={k} className="mt-2"><b className="text-xs">{label}</b><p className="whitespace-pre-wrap">{v.content[k]}</p></div>)}
        </details>)}
      </div>}

      <Modal open={amend !== null} onClose={() => setAmend(null)} title="Amend final summary" subtitle="The present version is kept" as="form"
        onSubmit={(e: React.FormEvent) => { e.preventDefault(); run(() => api(`/admissions/${id}/summary/amend`, { method: "POST", body: { reason: amend } }), "Summary opened for amendment"); }}
        footer={<><Button variant="secondary" onClick={() => setAmend(null)}>Cancel</Button><Button type="submit" loading={busy}>Amend</Button></>}>
        <InputField label="Reason" req value={amend ?? ""} onChange={(e) => setAmend(e.target.value)} />
        {err && <Alert>{err}</Alert>}
      </Modal>
    </div>
  );
}
