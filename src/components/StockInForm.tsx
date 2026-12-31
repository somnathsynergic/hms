"use client";
import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import { CheckCircle2, Plus, Trash2 } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { Alert, Badge, Button, IconButton, InputField, Modal, PageHeader, SelectField, TextareaField } from "@/components/ui";

type Data = Record<string, any>;
type Line = { key: number; product_id: string; batch_no: string; expiry_date: string; unit_id: string; quantity: string;
  pack_name: string; free_quantity: string; purchase_rate: string; mrp: string; mfg_date: string };

const today = () => new Date().toLocaleDateString("en-CA");
const line = (key: number): Line => ({ key, product_id: "", batch_no: "", expiry_date: "", unit_id: "", quantity: "",
  pack_name: "", free_quantity: "", purchase_rate: "", mrp: "", mfg_date: "" });
const num = (v: unknown) => (v == null || v === "" ? "" : String(Number(v)));

/** New, draft and finalized stock-in entry. `entry` is undefined for a new one. */
export default function StockInForm({ entry, onChange }: { entry?: Data; onChange?: (e: Data) => void }) {
  const router = useRouter();
  const toast = useToast();
  const ro = !!entry && entry.status !== "DRAFT";
  const [stores, setStores] = useState<Data[]>([]);
  const [reason, setReason] = useState<string | null>(null);
  const [products, setProducts] = useState<Data[] | null>(null);
  const [vendors, setVendors] = useState<Data[]>([]);
  const [units, setUnits] = useState<Data[]>([]);
  const [head, setHead] = useState({
    entry_date: entry?.entry_date ?? today(), store_id: String(entry?.store_id ?? ""), invoice_no: entry?.invoice_no ?? "", vendor_id: String(entry?.vendor_id ?? ""), remarks: entry?.remarks ?? "",
  });
  const [lines, setLines] = useState<Line[]>(() => entry?.items.map((i: Data, n: number) => ({
    key: n, product_id: String(i.product_id), batch_no: i.batch_no ?? "", expiry_date: i.expiry_date ?? "", unit_id: String(i.unit_id ?? ""), quantity: String(Number(i.quantity)),
    pack_name: i.pack_name ?? "", free_quantity: Number(i.free_quantity) ? num(i.free_quantity) : "", purchase_rate: num(i.purchase_rate), mrp: num(i.mrp), mfg_date: i.mfg_date ?? "",
  })) ?? [line(0)]);
  const nextKey = useRef(entry?.items.length ?? 1);
  const [dirty, setDirty] = useState(false);
  const [confirm, setConfirm] = useState<null | "finalize" | "delete">(null);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    Promise.all([api("/products"), api("/vendors"), api("/units"), api("/stores")]).then(([p, v, u, s]) => { setProducts(p); setVendors(v); setUnits(u); setStores(s); }).catch((e) => setErr(e.message));
  }, []);

  const setH = (k: string, v: string) => { setDirty(true); setHead((h) => ({ ...h, [k]: v })); };
  const setL = (key: number, k: keyof Line, v: string) => { setDirty(true); setLines((ls) => ls.map((l) => (l.key === key ? { ...l, [k]: v } : l))); };

  const run = async (fn: () => Promise<void>) => {
    setErr(""); setBusy(true);
    try { await fn(); } catch (x) { setErr((x as Error).message); } finally { setBusy(false); setConfirm(null); }
  };
  const save = (e: React.FormEvent) => {
    e.preventDefault(); if (ro) return;
    const body = {
      ...head, vendor_id: head.vendor_id ? Number(head.vendor_id) : null, store_id: head.store_id ? Number(head.store_id) : null,
      items: lines.map((l) => ({ product_id: Number(l.product_id), batch_no: l.batch_no || null, expiry_date: l.expiry_date || null, unit_id: l.unit_id ? Number(l.unit_id) : null, quantity: Number(l.quantity),
        pack_name: l.pack_name || null, free_quantity: Number(l.free_quantity || 0), mfg_date: l.mfg_date || null,
        purchase_rate: l.purchase_rate === "" ? null : Number(l.purchase_rate), mrp: l.mrp === "" ? null : Number(l.mrp) })),
    };
    run(async () => {
      const saved = await api(entry ? `/stock-in/${entry.id}` : "/stock-in", { method: entry ? "PUT" : "POST", body });
      toast(`Draft ${saved.entry_no} saved. Finalize it to add the stock.`);
      if (entry) { setDirty(false); onChange?.(saved); } else router.replace(`/stock-in/${saved.id}`);
    });
  };
  const finalize = () => run(async () => {
    const done = await api(`/stock-in/${entry!.id}/finalize`, { method: "POST" });
    toast(`${done.entry_no} finalized and stock added`);
    onChange?.(done);
  });
  const reverse = () => run(async () => {
    const done = await api(`/stock-in/${entry!.id}/reverse`, { method: "POST", body: { reason } });
    toast(`${done.entry_no} reversed and its stock taken out`);
    setReason(null); onChange?.(done);
  });
  const remove = () => run(async () => {
    await api(`/stock-in/${entry!.id}`, { method: "DELETE" });
    toast("Draft deleted");
    router.push("/stock-in");
  });

  return (
    <form onSubmit={save}>
      <PageHeader title={entry ? `Stock In ${entry.entry_no}` : "New Stock In"} eyebrow="Inventory" crumb={entry?.entry_no ?? "New"}
        subtitle={entry?.status === "REVERSED" ? `Reversed by ${entry.reversed_by}: ${entry.reverse_reason}` : ro ? "Finalized. The stock has been added. To correct a mistake, reverse the entry and enter it again." : "Save keeps a draft. Stock increases only when you finalize."}>
        {entry && <Badge tone={entry.status === "FINAL" ? "green" : entry.status === "REVERSED" ? "red" : "amber"}>{entry.status === "FINAL" ? "Finalized" : entry.status === "REVERSED" ? "Reversed" : "Draft"}</Badge>}
      </PageHeader>
      <div className="grid gap-4 sm:grid-cols-4">
        <SelectField label="Received into" disabled={ro} value={head.store_id} onChange={(e) => setH("store_id", e.target.value)}>
          {!head.store_id && <option value="">Main store</option>}{stores.filter((s) => s.is_active || String(s.id) === head.store_id).map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}
        </SelectField>
        <InputField label="Date" type="date" req={!ro} disabled={ro} max={today()} value={head.entry_date} onChange={(e) => setH("entry_date", e.target.value)} />
        <InputField label="Invoice no (optional)" disabled={ro} maxLength={50} value={head.invoice_no} onChange={(e) => setH("invoice_no", e.target.value)} />
        <SelectField label="Vendor (optional)" disabled={ro} value={head.vendor_id} onChange={(e) => setH("vendor_id", e.target.value)}>
          <option value="">Select…</option>{vendors.filter((v) => v.status === "Active" || String(v.id) === head.vendor_id).map((v) => <option key={v.id} value={v.id}>{v.name}</option>)}
        </SelectField>
      </div>

      <h3 className="mb-3 mt-7 text-sm font-semibold text-ink">Items</h3>
      {products && !products.some((p) => p.is_active) && <Alert className="mb-3">There are no active products to choose yet. <Link href="/products" className="font-semibold underline">Add a medicine or instrument in Product Master</Link> first.</Alert>}
      <div className="space-y-3">
        {lines.map((l) => {
          const p = products?.find((x) => String(x.id) === l.product_id);
          const medicine = p?.product_type === "medicine";
          return (
            <div key={l.key} className="rounded-2xl p-4 ring-1 ring-brand-100">
              <div className="grid items-end gap-3 md:grid-cols-[2fr_1fr_1fr_1fr_1fr_auto]">
              <SelectField label="Product" req={!ro} disabled={ro} value={l.product_id} onChange={(e) => { setL(l.key, "product_id", e.target.value); setL(l.key, "unit_id", ""); setL(l.key, "pack_name", ""); }}>
                <option value="">Select…</option>
                {[["medicine", "Medicines"], ["instrument", "Instruments"]].map(([type, label]) => (
                  <optgroup key={type} label={label}>{(products ?? []).filter((x) => x.product_type === type && (x.is_active || String(x.id) === l.product_id) && !lines.some((o) => o.key !== l.key && o.product_id === String(x.id))).map((x) => <option key={x.id} value={x.id}>{x.name} ({x.code})</option>)}</optgroup>))}
              </SelectField>
              <InputField label="Batch no" req={!ro && (medicine || !!l.expiry_date)} disabled={ro} maxLength={50} value={l.batch_no} onChange={(e) => setL(l.key, "batch_no", e.target.value)} />
              <InputField label="Expiry date" type="date" req={!ro && medicine} disabled={ro} min={head.entry_date} value={l.expiry_date} onChange={(e) => setL(l.key, "expiry_date", e.target.value)} />
              <SelectField label="Unit" disabled={ro || !!p?.unit_id} value={String(p?.unit_id ?? l.unit_id)} onChange={(e) => setL(l.key, "unit_id", e.target.value)}
                hint={p && !p.unit_id && !ro ? "Saved to the product on finalize" : undefined}>
                <option value="">Select…</option>{units.filter((u) => u.is_active || u.id === p?.unit_id || String(u.id) === l.unit_id).map((u) => <option key={u.id} value={u.id}>{u.name}</option>)}
              </SelectField>
              <InputField label="Quantity" type="number" req={!ro} disabled={ro} min={0.001} step="0.001" value={l.quantity} onChange={(e) => setL(l.key, "quantity", e.target.value)} />
              {!ro && <IconButton icon={Trash2} label="Remove item" disabled={lines.length === 1} onClick={() => { setDirty(true); setLines((ls) => ls.filter((x) => x.key !== l.key)); }} />}
              </div>
              <div className="mt-3 grid items-end gap-3 md:grid-cols-5">
                <SelectField label="Quantity is in" disabled={ro || !p?.packs?.length} value={l.pack_name} onChange={(e) => setL(l.key, "pack_name", e.target.value)}
                  hint={l.pack_name && l.quantity ? `= ${(Number(l.quantity) + Number(l.free_quantity || 0)) * Number(p?.packs.find((x: Data) => x.name === l.pack_name)?.qty ?? 1)} units` : undefined}>
                  <option value="">Single units</option>{((p?.packs ?? []) as Data[]).map((x) => <option key={x.name} value={x.name}>{x.name} of {x.qty}</option>)}
                </SelectField>
                <InputField label="Free quantity" type="number" disabled={ro} min={0} step="0.001" value={l.free_quantity} onChange={(e) => setL(l.key, "free_quantity", e.target.value)} />
                <InputField label={`Purchase rate per ${l.pack_name || "unit"}`} type="number" disabled={ro} min={0} step="0.0001" value={l.purchase_rate} onChange={(e) => setL(l.key, "purchase_rate", e.target.value)} />
                <InputField label={`MRP per ${l.pack_name || "unit"}`} type="number" disabled={ro} min={0.01} step="0.01" value={l.mrp} onChange={(e) => setL(l.key, "mrp", e.target.value)} />
                <InputField label="Mfg date" type="date" disabled={ro} max={head.entry_date} value={l.mfg_date} onChange={(e) => setL(l.key, "mfg_date", e.target.value)} />
              </div>
            </div>);
        })}
      </div>
      {!ro && <Button variant="secondary" icon={Plus} className="mt-3" onClick={() => { setDirty(true); setLines((ls) => [...ls, line(nextKey.current++)]); }}>Add item</Button>}

      <div className="mt-6"><TextareaField label="Remarks" disabled={ro} value={head.remarks} onChange={(e) => setH("remarks", e.target.value)} /></div>
      {err && <Alert className="mt-4">{err}</Alert>}
      <div className="mt-6 flex flex-wrap items-center justify-end gap-2">
        {entry?.status === "FINAL" && <Button variant="danger" className="mr-auto" onClick={() => { setErr(""); setReason(""); }}>Reverse entry</Button>}
        {entry && !ro && <Button variant="danger" className="mr-auto" onClick={() => setConfirm("delete")}>Delete draft</Button>}
        <Button variant="secondary" onClick={() => router.push("/stock-in")}>{ro ? "Back" : "Close"}</Button>
        {!ro && <Button type="submit" variant={entry && !dirty ? "secondary" : "primary"} loading={busy && !confirm}>Save</Button>}
        {entry && !ro && <Button icon={CheckCircle2} disabled={dirty} title={dirty ? "Save your changes first" : undefined} onClick={() => setConfirm("finalize")}>Finalize</Button>}
      </div>

      <Modal open={reason !== null} onClose={() => setReason(null)} title="Reverse this entry?"
        footer={<><Button variant="secondary" onClick={() => setReason(null)}>Cancel</Button><Button variant="danger" loading={busy} disabled={(reason ?? "").trim().length < 3} onClick={reverse}>Reverse</Button></>}>
        <p className="mb-3 text-sm text-slate-600">All quantities of this entry are taken out of stock. This works only while none of it has been used.</p>
        <InputField label="Reason" req value={reason ?? ""} onChange={(e) => setReason(e.target.value)} />
        {err && <Alert className="mt-3">{err}</Alert>}
      </Modal>

      <Modal open={!!confirm} onClose={() => setConfirm(null)} title={confirm === "delete" ? "Delete this draft?" : "Finalize this entry?"}
        footer={<><Button variant="secondary" onClick={() => setConfirm(null)}>Cancel</Button>
          <Button variant={confirm === "delete" ? "danger" : "primary"} loading={busy} onClick={confirm === "delete" ? remove : finalize}>{confirm === "delete" ? "Delete" : "Finalize"}</Button></>}>
        <p className="text-sm text-slate-600">{confirm === "delete" ? "The draft will be removed. No stock is affected." : "The quantities will be added to stock. A finalized entry cannot be edited or deleted."}</p>
      </Modal>
    </form>
  );
}
