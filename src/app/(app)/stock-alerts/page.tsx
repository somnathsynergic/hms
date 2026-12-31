"use client";
import { useCallback, useEffect, useState } from "react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { Alert, Badge, Button, EmptyRow, InputField, PageHeader, SelectField, TableWrap } from "@/components/ui";

type Data = Record<string, any>;
const day = (v?: string) => (v ? v.split("-").reverse().join("-") : "—");

export default function Page() {
  const toast = useToast();
  const [data, setData] = useState<{ low: Data[]; expiry: Data[] } | null>(null);
  const [stores, setStores] = useState<Data[]>([]);
  const [products, setProducts] = useState<Data[]>([]);
  const [set, setSet] = useState({ store: "", product: "", level: "" });
  const [err, setErr] = useState("");
  const load = useCallback(() => api("/stock-alerts").then(setData), []);
  useEffect(() => { Promise.all([load(), api("/stores").then(setStores), api("/products").then(setProducts)]).catch((e) => setErr(e.message)); }, [load]);

  const save = async (e: React.FormEvent) => {
    e.preventDefault(); setErr("");
    try {
      await api("/reorder-levels", { method: "POST", body: { store_id: Number(set.store), product_id: Number(set.product), reorder_level: set.level === "" ? null : Number(set.level) } });
      toast(set.level === "" ? "Reorder level removed" : "Reorder level saved"); setSet({ ...set, product: "", level: "" }); await load();
    } catch (x) { setErr((x as Error).message); }
  };

  return (
    <div>
      <PageHeader title="Stock Alerts" subtitle="Low stock, near expiry and expired" eyebrow="Inventory" />
      {err && <Alert className="mb-4">{err}</Alert>}
      <h3 className="mb-2 text-sm font-semibold text-ink">Low stock</h3>
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Stock point</th><th>Code</th><th>Product</th><th className="text-right">In stock</th><th className="text-right">Reorder level</th></tr></thead>
          <tbody>
            {data?.low.map((r) => <tr key={`${r.store_id}-${r.product_id}`}><td>{r.store_name}</td><td>{r.code}</td><td>{r.product_name}</td><td className="text-right font-semibold text-red-600">{Number(r.quantity)} {r.unit_name}</td><td className="text-right">{Number(r.reorder_level)}</td></tr>)}
            {!data?.low.length && <EmptyRow cols={5} loading={!data && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <form onSubmit={save} className="mt-3 grid items-end gap-3 md:grid-cols-[1fr_2fr_1fr_auto]">
        <SelectField label="Stock point" req value={set.store} onChange={(e) => setSet({ ...set, store: e.target.value })}>
          <option value="">Select…</option>{stores.filter((s) => s.is_active).map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}</SelectField>
        <SelectField label="Product" req value={set.product} onChange={(e) => setSet({ ...set, product: e.target.value })}>
          <option value="">Select…</option>{products.filter((p) => p.is_active).map((p) => <option key={p.id} value={p.id}>{p.name} ({p.code})</option>)}</SelectField>
        <InputField label="Reorder level" type="number" min={0} step="0.001" value={set.level} onChange={(e) => setSet({ ...set, level: e.target.value })} hint="Empty removes it" />
        <Button type="submit">Set level</Button>
      </form>

      <h3 className="mb-2 mt-8 text-sm font-semibold text-ink">Expired and expiring within 90 days</h3>
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Status</th><th>Stock point</th><th>Product</th><th>Batch</th><th>Expiry</th><th className="text-right">Quantity</th></tr></thead>
          <tbody>
            {data?.expiry.map((r, i) => <tr key={i}><td><Badge tone={r.band === "Expired" || r.days <= 30 ? "red" : "amber"}>{r.band}</Badge></td><td>{r.store_name}</td><td>{r.product_name}</td><td>{r.batch_no}</td><td>{day(r.expiry_date)}</td><td className="text-right">{Number(r.quantity)} {r.unit_name}</td></tr>)}
            {!data?.expiry.length && <EmptyRow cols={6} loading={!data && !err} />}
          </tbody>
        </table>
      </TableWrap>
    </div>
  );
}
