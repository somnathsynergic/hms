"use client";
import { Suspense, useCallback, useEffect, useRef, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { Plus, Trash2 } from "lucide-react";
import { api, plainError } from "@/lib/api";
import { priceLine } from "@/lib/price";
import { useToast } from "@/components/Toast";
import SearchSelect, { type Choice } from "@/components/SearchSelect";
import PatientSearch from "@/components/PatientSearch";
import IssueItemDetails from "@/components/IssueItemDetails";
import { Alert, Button, IconButton, InputField, PageHeader, SelectField, TextareaField } from "@/components/ui";
import ConfirmModal from "@/components/ConfirmModal";
import OpdPrescription, { type Prescription } from "@/components/opd/OpdPrescription";
import { batchKey, batchLabel, FreeOf, freeStock, productChoice } from "@/components/stockLine";
import { rupees } from "@/lib/format";
import { CONTROLLED_SCHEDULES } from "@/config/constants";

type Data = Record<string, any>;
type Line = { key: number; product_id: number | null; batch: string; quantity: string; serial_no: string; batch_reason: string };

const line = (key: number): Line => ({ key, product_id: null, batch: "", quantity: "", serial_no: "", batch_reason: "" });
export default function Page() {
  return <Suspense><NewIssue /></Suspense>; // the address is read with useSearchParams
}

function NewIssue() {
  const opdVisit = useSearchParams().get("opd_visit"); // set by opening a prescription on the OPD tab
  const [rx, setRx] = useState<Prescription | null>(null);
  const filled = useRef(false);
  const router = useRouter();
  const toast = useToast();
  const [products, setProducts] = useState<Data[] | null>(null);
  const [patient, setPatient] = useState<Choice | null>(null);
  const [stay, setStay] = useState<Data | null | undefined>(undefined); // the open admission; null = not admitted
  useEffect(() => {
    setStay(undefined);
    if (!patient || opdVisit) return;
    let current = true;
    api(`/admissions?patient_id=${patient.id}`).then((r) => { if (current) setStay(r.find((a: Data) => a.status === "Admitted") ?? null); }).catch((e) => setErr(e.message));
    return () => { current = false; };
  }, [patient, opdVisit]);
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

  useEffect(() => {
    if (!opdVisit) return;
    api<Prescription>(`/opd/prescriptions/${opdVisit}`).then((r) => { setRx(r); setPatient({ id: r.patient_id, label: r.patient_name }); })
      .catch((e) => setErr(plainError(e, "The prescription could not be opened.")));
  }, [opdVisit]);

  const set = (key: number, patch: Partial<Line>) => setLines((ls) => ls.map((l) => (l.key === key ? { ...l, ...patch } : l)));
  const productOf = (l: Line) => products?.find((p) => p.id === l.product_id);
  const batchOf = (l: Line) => productOf(l)?.batches.find((b: Data) => batchKey(b) === l.batch);
  const free = (l: Line) => freeStock(batchOf(l), l, lines);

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
  const controlled = lines.some((l) => CONTROLLED_SCHEDULES.includes(productOf(l)?.drug_schedule));
  const implant = lines.some((l) => productOf(l)?.implant);

  const priced = lines.map(amounts).filter((a) => a !== null);
  const total = (k: "taxable" | "gst" | "net") => priced.reduce((s, a) => s + a[k], 0);

  // against a prescription only its medicines can be chosen
  const prescribed = rx && new Set(rx.items.map((i) => i.product_id));
  const options: Choice[] = (products ?? []).filter((p) => !opdVisit || prescribed?.has(p.id)).map((p) => ({
    ...productChoice(p),
    sub: [p.code, p.product_type === "medicine" ? "Medicine" : "Instrument", p.batches.length ? "In stock" : "Out of stock"].join(" · "),
  }));

  useEffect(() => {
    if (!rx || !products || filled.current) return;
    filled.current = true;
    const rows = [...new Set(rx.items.filter((i) => !i.issued).map((i) => i.product_id))]
      .map((id) => products.find((p) => p.id === id)).filter((p): p is Data => !!p?.batches.length)
      .map((p) => ({ ...line(nextKey.current++), product_id: p.id as number, batch: batchKey(firstBatch(p)!) }));
    if (rows.length) setLines(rows);
  }, [rx, products]);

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
    if (controlled && !rx && !prescriber) return setErr("Select the prescriber for the controlled medicine");
    if (implant && !surgeon) return setErr("Select the surgeon for the implant");
    setConfirm(true);
  };
  const issue = async () => {
    setBusy(true); setErr("");
    try {
      const saved = await api("/issues", { method: "POST", body: {
        patient_id: patient!.id, opd_visit_id: rx?.visit_id ?? null, remarks: remarks || null, store_id: store ? Number(store) : null,
        prescriber_id: rx ? rx.doctor_id : prescriber ? Number(prescriber) : null, surgeon_id: surgeon ? Number(surgeon) : null,
        items: lines.map((l) => ({ product_id: l.product_id, batch_id: l.batch === "none" ? null : Number(l.batch), quantity: Number(l.quantity),
          serial_no: l.serial_no || null, batch_reason: skipped(l) ? l.batch_reason : null })),
      } });
      toast(`${saved.issue_no}: items issued`);
      router.push(opdVisit ? "/issues?tab=opd" : "/issues");
    } catch (x) { setErr((x as Error).message); setBusy(false); setConfirm(false); loadProducts(); }
  };

  return (
    <form onSubmit={review}>
      <PageHeader title="Issue Items" subtitle="Issue medicines and instruments to a patient. Stock is reduced when you confirm." eyebrow="Inventory" crumb="New" />
      {opdVisit ? rx && <OpdPrescription rx={rx} products={products} /> : <PatientSearch value={patient} onSelect={setPatient} onError={setErr} />}
      {stay && <p className="mt-2 text-sm font-medium text-ink">Admission: IP {stay.ip_number}{stay.bed_name ? ` · ${stay.bed_name}` : ""} · {stay.doctor_name}</p>}
      {stay === null && <Alert kind="warn" className="mt-2 max-w-xl">This patient has no open admission. Items can be issued only to an admitted patient, or to a quick registration whose first admission is not entered yet.</Alert>}

      <div className="mt-5 grid max-w-3xl gap-4 sm:grid-cols-3">
        <SelectField label="Issue from" value={store} onChange={(e) => { setStore(e.target.value); setLines([line(nextKey.current++)]); }}>
          {stores.filter((s) => s.is_active).map((s) => <option key={s.id} value={s.is_default ? "" : s.id}>{s.name}</option>)}
        </SelectField>
        {controlled && !opdVisit && <SelectField label="Prescriber" req value={prescriber} onChange={(e) => setPrescriber(e.target.value)} hint="Entered in the drug register">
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
                  {p?.batches.map((x: Data) => <option key={batchKey(x)} value={batchKey(x)}>{batchLabel(x)}</option>)}
                </SelectField>
                <InputField autoFocus={!!opdVisit && l.key === lines[0].key} label={p?.unit_name ? `Quantity (${p.unit_name})` : "Quantity"} req type="number" min={0.001} step="0.001" max={b ? free(l) : undefined} disabled={!b}
                  className={b ? "!pr-24" : ""}
                  right={b && <FreeOf free={free(l)} />} value={l.quantity} onChange={(e) => set(l.key, { quantity: e.target.value })} />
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
        <Button variant="secondary" icon={Plus} disabled={!!opdVisit && lines.length >= options.length} onClick={() => setLines((ls) => [...ls, line(nextKey.current++)])}>Add item</Button>
      </div>

      {priced.length > 0 && <p className="mt-4 text-right text-sm text-slate-600">
        Taxable {rupees(total("taxable"))} · GST {rupees(total("gst"))} · <b className="text-base text-ink">Total {rupees(total("net"))}</b>
        {priced.length < lines.length && <span className="block text-xs">Rows without a rate or quantity are not included.</span>}
      </p>}

      <div className="mt-6"><TextareaField label="Remarks" value={remarks} onChange={(e) => setRemarks(e.target.value)} /></div>
      {err && <Alert className="mt-4">{err}</Alert>}
      <div className="mt-6 flex justify-end gap-2">
        <Button variant="secondary" onClick={() => router.push(opdVisit ? "/issues?tab=opd" : "/issues")}>Cancel</Button>
        <Button type="submit" disabled={!!opdVisit && !rx}>Issue items</Button>
      </div>

      <ConfirmModal open={confirm} onClose={() => setConfirm(false)} onConfirm={issue} busy={busy} title="Issue these items?" confirmLabel="Confirm issue">
        {lines.length} item{lines.length === 1 ? "" : "s"} for <b>{patient?.label}</b>. Stock will be reduced and the issue cannot be edited afterwards.
        {rx && lines.some((l) => rx.items.some((i) => i.product_id === l.product_id && i.issued > 0)) && <b className="mt-2 block text-red-700">Some of this was already issued for this visit.</b>}
      </ConfirmModal>
    </form>
  );
}
