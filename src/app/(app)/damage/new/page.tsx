"use client";
import { useCallback, useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import { Plus, Trash2 } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import SearchSelect, { type Choice } from "@/components/SearchSelect";
import { Alert, Button, FileInput, IconButton, InputField, Modal, PageHeader, SelectField, TextareaField } from "@/components/ui";

type Data = Record<string, any>;
type Line = { key: number; product_id: number | null; batch: string; quantity: string };

const REASONS = ["Expired", "Broken or physically damaged", "Leakage or spillage", "Contaminated or sterility lost", "Storage or cold-chain failure", "Recalled by manufacturer", "Lost or missing", "Others"];
const line = (key: number): Line => ({ key, product_id: null, batch: "", quantity: "" });
const day = (v?: string) => (v ? v.split("-").reverse().join("-") : "—");
const batchKey = (b: Data) => String(b.batch_id ?? "none");

export default function Page() {
  const router = useRouter();
  const toast = useToast();
  const [products, setProducts] = useState<Data[] | null>(null);
  const [reason, setReason] = useState("");
  const [remarks, setRemarks] = useState("");
  const [lines, setLines] = useState<Line[]>([line(0)]);
  const [stores, setStores] = useState<Data[]>([]);
  const [store, setStore] = useState("");
  const [note, setNote] = useState("");
  const [photo, setPhoto] = useState("");
  useEffect(() => { api("/stores").then(setStores).catch((e) => setErr(e.message)); }, []);
  const [confirm, setConfirm] = useState(false);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const nextKey = useRef(1);

  const load = useCallback(() => api(`/issue-products?include_expired=true${store ? `&store_id=${store}` : ""}`).then(setProducts).catch((e) => setErr(e.message)), [store]);
  useEffect(() => { load(); }, [load]);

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
  // only products that have stock can be damaged
  const options: Choice[] = (products ?? []).filter((p) => p.batches.length).map((p) => ({
    id: p.id, label: [p.name, p.strength, p.size_spec].filter(Boolean).join(" "), search: `${p.code} ${p.generic_name ?? ""} ${p.model_number ?? ""}`,
    sub: `${p.code} · ${p.product_type === "medicine" ? "Medicine" : "Instrument"}`,
  }));

  const review = (e: React.FormEvent) => {
    e.preventDefault(); setErr("");
    const n = lines.findIndex((l) => !l.product_id || !l.batch || !(Number(l.quantity) > 0));
    if (n >= 0) return setErr(`Item ${n + 1}: choose the product, batch and quantity`);
    const over = lines.findIndex((l) => Number(l.quantity) > free(l));
    if (over >= 0) return setErr(`Item ${over + 1}: only ${free(lines[over])} in stock in this batch`);
    setConfirm(true);
  };
  const save = async () => {
    setBusy(true); setErr("");
    try {
      const saved = await api("/damages", { method: "POST", body: {
        reason, remarks: reason === "Others" ? remarks : null, store_id: store ? Number(store) : null, note: note || null, photo: photo || null,
        items: lines.map((l) => ({ product_id: l.product_id, batch_id: l.batch === "none" ? null : Number(l.batch), quantity: Number(l.quantity) })),
      } });
      toast(`${saved.damage_no} saved. Stock is reduced when it is approved`);
      router.push("/damage");
    } catch (x) { setErr((x as Error).message); setBusy(false); setConfirm(false); load(); }
  };

  return (
    <form onSubmit={review}>
      <PageHeader title="New Damage Entry" subtitle="Write off stock that cannot be used. Stock is reduced when you save." eyebrow="Inventory" crumb="New" />
      <div className="max-w-xl space-y-4">
        <SelectField label="Reason" req value={reason} onChange={(e) => setReason(e.target.value)}>
          <option value="">Select…</option>{REASONS.map((r) => <option key={r}>{r}</option>)}
        </SelectField>
        {reason === "Others" && <TextareaField label="Remarks" req maxLength={2000} value={remarks} onChange={(e) => setRemarks(e.target.value)} />}
      </div>

      <h3 className="mb-3 mt-7 text-sm font-semibold text-ink">Items</h3>
      {products && !options.length && <Alert className="mb-3">There is no stock to write off yet.</Alert>}
      <div className="space-y-3">
        {lines.map((l) => {
          const p = productOf(l);
          const b = batchOf(l);
          return (
            <div key={l.key} className="grid items-end gap-3 rounded-2xl p-4 ring-1 ring-brand-100 md:grid-cols-[2fr_1.5fr_1.5fr_auto]">
              <SearchSelect label="Medicine / instrument" value={options.find((o) => o.id === l.product_id) ?? null} options={options.filter((o) => !lines.some((x) => x.key !== l.key && x.product_id === o.id))} placeholder="Search by name or code…"
                onSelect={(c) => { const x = products?.find((y) => y.id === c?.id); set(l.key, { product_id: c?.id ?? null, batch: x?.batches.length === 1 ? batchKey(x.batches[0]) : "", quantity: "" }); }} />
              <SelectField label="Batch no" req value={l.batch} disabled={!p} onChange={(e) => set(l.key, { batch: e.target.value })}>
                <option value="">Select…</option>
                {p?.batches.map((x: Data) => <option key={batchKey(x)} value={batchKey(x)}>{x.batch_no ?? "No batch"}{x.expiry_date ? ` · exp ${day(x.expiry_date)}` : ""} · {Number(x.quantity)} in stock</option>)}
              </SelectField>
              <InputField label={p?.unit_name ? `Quantity (${p.unit_name})` : "Quantity"} req type="number" min={0.001} step="0.001" max={b ? free(l) : undefined} disabled={!b}
                className={b ? "!pr-24" : ""}
                  right={b && <span className="pointer-events-none block whitespace-nowrap rounded-md bg-white px-1.5 py-0.5 text-[11px] font-semibold text-brand-700 ring-1 ring-brand-200">of {free(l)}</span>} value={l.quantity} onChange={(e) => set(l.key, { quantity: e.target.value })} />
              <IconButton icon={Trash2} label="Remove item" disabled={lines.length === 1} onClick={() => setLines((ls) => ls.filter((x) => x.key !== l.key))} />
            </div>);
        })}
      </div>
      <Button variant="secondary" icon={Plus} className="mt-3" onClick={() => setLines((ls) => [...ls, line(nextKey.current++)])}>Add item</Button>

      <div className="mt-6 grid gap-4 sm:grid-cols-2">
        <SelectField label="Stock point" value={store} onChange={(e) => { setStore(e.target.value); setLines([line(nextKey.current++)]); }}>
          {stores.filter((x) => x.is_active).map((x) => <option key={x.id} value={x.is_default ? "" : x.id}>{x.name}</option>)}
        </SelectField>
        <TextareaField label="Note" value={note} onChange={(e) => setNote(e.target.value)} />
        <div><span className="field-label">Photo (optional)</span><FileInput value={photo} onChange={setPhoto} accept="image/*,application/pdf" /></div>
      </div>
      {err && <Alert className="mt-4">{err}</Alert>}
      <div className="mt-6 flex justify-end gap-2">
        <Button variant="secondary" onClick={() => router.push("/damage")}>Cancel</Button>
        <Button type="submit">Save</Button>
      </div>

      <Modal open={confirm} onClose={() => setConfirm(false)} title="Write off these items?"
        footer={<><Button variant="secondary" onClick={() => setConfirm(false)}>Back</Button><Button loading={busy} onClick={save}>Confirm</Button></>}>
        <p className="text-sm text-slate-600">Stock will be reduced for {lines.length} item{lines.length === 1 ? "" : "s"}. This entry cannot be edited afterwards.</p>
      </Modal>
    </form>
  );
}
