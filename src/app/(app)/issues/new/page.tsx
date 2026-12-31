"use client";
import { useCallback, useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import { Plus, Trash2 } from "lucide-react";
import { api } from "@/lib/api";
import { priceLine } from "@/lib/price";
import { useToast } from "@/components/Toast";
import SearchSelect, { type Choice } from "@/components/SearchSelect";
import PatientSearch from "@/components/PatientSearch";
import IssueItemDetails from "@/components/IssueItemDetails";
import { Alert, Button, IconButton, InputField, Modal, PageHeader, SelectField, TextareaField } from "@/components/ui";

type Data = Record<string, any>;
type Line = { key: number; product_id: number | null; batch: string; quantity: string; serial_no: string; batch_reason: string };

const line = (key: number): Line => ({ key, product_id: null, batch: "", quantity: "", serial_no: "", batch_reason: "" });
const CONTROLLED = ["H1", "X", "Narcotic"];
const day = (v?: string) => (v ? v.split("-").reverse().join("-") : "—");
const money = (v: unknown) => (v == null ? "—" : `₹${Number(v).toFixed(2)}`);
const batchKey = (b: Data) => String(b.batch_id ?? "none");
export default function Page() {
  const router = useRouter();
  const toast = useToast();
  const [products, setProducts] = useState<Data[] | null>(null);
  const [patient, setPatient] = useState<Choice | null>(null);
  const [stay, setStay] = useState<Data | null | undefined>(undefined); // the open admission; null = not admitted
  useEffect(() => {
    setStay(undefined);
    if (!patient) return;
    let current = true;
    api(`/admissions?patient_id=${patient.id}`).then((r) => { if (current) setStay(r.find((a: Data) => a.status === "Admitted") ?? null); }).catch((e) => setErr(e.message));
    return () => { current = false; };
  }, [patient]);
  const [lines, setLines] = useState<Line[]>([line(0)]);
  const [stores, setStores] = useState<Data[]>([]);
  const [doctors, setDoctors] = useState<Data[]>([]);
  const [store, setStore] = useState("");
  const [prescriber, setPrescriber] = useState("");
  const [surgeon, setSurgeon] = useState("");
  const [remarks, setRemarks] = useState("");
  const [confirm, setConfirm] = useState(false);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const nextKey = useRef(1);

  const loadProducts = useCallback(() => api(`/issue-products${store ? `?store_id=${store}` : ""}`).then(setProducts).catch((e) => setErr(e.message)), [store]);
  useEffect(() => { loadProducts(); }, [loadProducts]);
  useEffect(() => { Promise.all([api("/stores"), api("/admissions/options")]).then(([s, o]) => { setStores(s); setDoctors(o.doctors); }).catch((e) => setErr(e.message)); }, []);

  const set = (key: number, patch: Partial<Line>) => setLines((ls) => ls.map((l) => (l.key === key ? { ...l, ...patch } : l)));
  const productOf = (l: Line) => products?.find((p) => p.id === l.product_id);
  const batchOf = (l: Line) => productOf(l)?.batches.find((b: Data) => batchKey(b) === l.batch);
  /** Stock of the chosen batch that the other rows have not already taken. */
  const free = (l: Line) => {
    const b = batchOf(l);
    if (!b) return 0;
    const taken = lines.filter((x) => x.key !== l.key && x.product_id === l.product_id && x.batch === l.batch).reduce((s, x) => s + Number(x.quantity || 0), 0);
    return Math.max(0, Number((Number(b.quantity) - taken).toFixed(3)));
  };

  /** Price of a row, once its batch has a rate and a quantity is typed. */
  const amounts = (l: Line) => {
    const b = batchOf(l);
    if (b?.sale_rate == null || !(Number(l.quantity) > 0)) return null;
    return priceLine(Number(l.quantity), Number(b.sale_rate), Number(b.discount_percent), Number(productOf(l)!.gst_rate), b.gst_inclusive);
  };
  /** The batch that expires first is the one to use; batches come sorted, those without expiry excluded. */
  const firstBatch = (p?: Data) => p?.batches.find((b: Data) => b.expiry_date) ?? p?.batches[0];
  const skipped = (l: Line) => {
    const b = batchOf(l), first = firstBatch(productOf(l));
    return !!b?.expiry_date && !!first?.expiry_date && first.expiry_date < b.expiry_date && free({ ...l, batch: batchKey(first) }) > 0;
  };
  const needsSerial = (p?: Data) => !!p && (p.serial_tracked || p.implant);
  const controlled = lines.some((l) => CONTROLLED.includes(productOf(l)?.drug_schedule));
  const implant = lines.some((l) => productOf(l)?.implant);

  const priced = lines.map(amounts).filter((a) => a !== null);
  const total = (k: "taxable" | "gst" | "net") => priced.reduce((s, a) => s + a[k], 0);

  const options: Choice[] = (products ?? []).map((p) => ({
    id: p.id, label: [p.name, p.strength, p.size_spec].filter(Boolean).join(" "), search: `${p.code} ${p.generic_name ?? ""} ${p.model_number ?? ""}`,
    sub: [p.code, p.product_type === "medicine" ? "Medicine" : "Instrument", p.batches.length ? "In stock" : "Out of stock"].join(" · "),
  }));

  const review = (e: React.FormEvent) => {
    e.preventDefault(); setErr("");
    if (!patient) return setErr("Select the patient");
    const n = lines.findIndex((l) => !l.product_id || !l.batch || !(Number(l.quantity) > 0));
    if (n >= 0) return setErr(`Item ${n + 1}: choose the product, batch and quantity`);
    const over = lines.findIndex((l) => Number(l.quantity) > free(l));
    if (over >= 0) return setErr(`Item ${over + 1}: only ${free(lines[over])} available in this batch`);
    const s = lines.findIndex((l) => needsSerial(productOf(l)) && (!l.serial_no.trim() || Number(l.quantity) !== 1));
    if (s >= 0) return setErr(`Item ${s + 1}: issue one at a time, with its serial number`);
    const f = lines.findIndex((l) => skipped(l) && l.batch_reason.trim().length < 3);
    if (f >= 0) return setErr(`Item ${f + 1}: an earlier batch expires first. Choose it, or give a reason`);
    if (controlled && !prescriber) return setErr("Select the prescriber for the controlled medicine");
    if (implant && !surgeon) return setErr("Select the surgeon for the implant");
    setConfirm(true);
  };
  const issue = async () => {
    setBusy(true); setErr("");
    try {
      const saved = await api("/issues", { method: "POST", body: {
        patient_id: patient!.id, remarks: remarks || null, store_id: store ? Number(store) : null,
        prescriber_id: prescriber ? Number(prescriber) : null, surgeon_id: surgeon ? Number(surgeon) : null,
        items: lines.map((l) => ({ product_id: l.product_id, batch_id: l.batch === "none" ? null : Number(l.batch), quantity: Number(l.quantity),
          serial_no: l.serial_no || null, batch_reason: skipped(l) ? l.batch_reason : null })),
      } });
      toast(`${saved.issue_no}: items issued`);
      router.push("/issues");
    } catch (x) { setErr((x as Error).message); setBusy(false); setConfirm(false); loadProducts(); }
  };

  return (
    <form onSubmit={review}>
      <PageHeader title="Issue Items" subtitle="Issue medicines and instruments to a patient. Stock is reduced when you confirm." eyebrow="Inventory" crumb="New" />
      <PatientSearch value={patient} onSelect={setPatient} onError={setErr} />
      {stay && <p className="mt-2 text-sm font-medium text-ink">Admission: IP {stay.ip_number}{stay.bed_name ? ` · ${stay.bed_name}` : ""} · {stay.doctor_name}</p>}
      {stay === null && <Alert kind="warn" className="mt-2 max-w-xl">This patient has no open admission. Items can be issued only to an admitted patient, or to a quick registration whose first admission is not entered yet.</Alert>}

      <div className="mt-5 grid max-w-3xl gap-4 sm:grid-cols-3">
        <SelectField label="Issue from" value={store} onChange={(e) => { setStore(e.target.value); setLines([line(nextKey.current++)]); }}>
          {stores.filter((s) => s.is_active).map((s) => <option key={s.id} value={s.is_default ? "" : s.id}>{s.name}</option>)}
        </SelectField>
        {controlled && <SelectField label="Prescriber" req value={prescriber} onChange={(e) => setPrescriber(e.target.value)} hint="Entered in the drug register">
          <option value="">Select…</option>{doctors.map((x) => <option key={x.id} value={x.id}>{x.full_name}</option>)}</SelectField>}
        {implant && <SelectField label="Surgeon" req value={surgeon} onChange={(e) => setSurgeon(e.target.value)}>
          <option value="">Select…</option>{doctors.map((x) => <option key={x.id} value={x.id}>{x.full_name}</option>)}</SelectField>}
      </div>

      <h3 className="mb-3 mt-7 text-sm font-semibold text-ink">Items</h3>
      <div className="space-y-3">
        {lines.map((l) => {
          const p = productOf(l);
          const b = batchOf(l);
          const a = amounts(l);
          return (
            <div key={l.key} className="rounded-2xl p-4 ring-1 ring-brand-100">
              <div className="grid items-end gap-3 md:grid-cols-[2fr_1.5fr_1.5fr_auto]">
                <SearchSelect label="Medicine / instrument" value={options.find((o) => o.id === l.product_id) ?? null} options={options.filter((o) => !lines.some((x) => x.key !== l.key && x.product_id === o.id))} placeholder="Search by name or code…"
                  onSelect={(c) => { const x = products?.find((y) => y.id === c?.id); set(l.key, { product_id: c?.id ?? null, batch: x?.batches.length ? batchKey(firstBatch(x)) : "", quantity: "", serial_no: "", batch_reason: "" }); }} />
                <SelectField label="Batch no" req value={l.batch} disabled={!p?.batches.length} onChange={(e) => set(l.key, { batch: e.target.value })}>
                  <option value="">{p && !p.batches.length ? "Out of stock" : "Select…"}</option>
                  {p?.batches.map((x: Data) => <option key={batchKey(x)} value={batchKey(x)}>{x.batch_no ?? "No batch"}{x.expiry_date ? ` · exp ${day(x.expiry_date)}` : ""} · {Number(x.quantity)} in stock</option>)}
                </SelectField>
                <InputField label={p?.unit_name ? `Quantity (${p.unit_name})` : "Quantity"} req type="number" min={0.001} step="0.001" max={b ? free(l) : undefined} disabled={!b}
                  className={b ? "!pr-24" : ""}
                  right={b && <span className="pointer-events-none block whitespace-nowrap rounded-md bg-white px-1.5 py-0.5 text-[11px] font-semibold text-brand-700 ring-1 ring-brand-200">of {free(l)}</span>} value={l.quantity} onChange={(e) => set(l.key, { quantity: e.target.value })} />
                <IconButton icon={Trash2} label="Remove item" disabled={lines.length === 1} onClick={() => setLines((ls) => ls.filter((x) => x.key !== l.key))} />
              </div>
              {(skipped(l) || needsSerial(p)) && <div className="mt-3 grid gap-3 md:grid-cols-2">
                {skipped(l) && <InputField label="Reason for not using the earliest-expiry batch" req value={l.batch_reason} maxLength={300} onChange={(e) => set(l.key, { batch_reason: e.target.value })} />}
                {needsSerial(p) && <InputField label="Serial number" req value={l.serial_no} maxLength={80} onChange={(e) => set(l.key, { serial_no: e.target.value })} />}
              </div>}
              {p && <IssueItemDetails product={p} batch={b} amounts={a} />}
            </div>);
        })}
      </div>
      <div className="mt-3">
        <Button variant="secondary" icon={Plus} onClick={() => setLines((ls) => [...ls, line(nextKey.current++)])}>Add item</Button>
      </div>

      {priced.length > 0 && <p className="mt-4 text-right text-sm text-slate-600">
        Taxable {money(total("taxable"))} · GST {money(total("gst"))} · <b className="text-base text-ink">Total {money(total("net"))}</b>
        {priced.length < lines.length && <span className="block text-xs">Rows without a rate or quantity are not included.</span>}
      </p>}

      <div className="mt-6"><TextareaField label="Remarks" value={remarks} onChange={(e) => setRemarks(e.target.value)} /></div>
      {err && <Alert className="mt-4">{err}</Alert>}
      <div className="mt-6 flex justify-end gap-2">
        <Button variant="secondary" onClick={() => router.push("/issues")}>Cancel</Button>
        <Button type="submit">Issue items</Button>
      </div>

      <Modal open={confirm} onClose={() => setConfirm(false)} title="Issue these items?"
        footer={<><Button variant="secondary" onClick={() => setConfirm(false)}>Back</Button><Button loading={busy} onClick={issue}>Confirm issue</Button></>}>
        <p className="text-sm text-slate-600">{lines.length} item{lines.length === 1 ? "" : "s"} for <b>{patient?.label}</b>. Stock will be reduced and the issue cannot be edited afterwards.</p>
      </Modal>
    </form>
  );
}
