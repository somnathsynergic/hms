"use client";
import { useEffect, useState } from "react";
import { api } from "@/lib/api";
import { Alert, EmptyRow, PageHeader, Pager, SelectField, TableWrap } from "@/components/ui";

type Data = Record<string, any>;
const NAME: Record<string, string> = { IN: "Stock in", OUT: "Issue", RETURN: "Return", DAMAGE: "Damage", REVERSAL: "Stock in reversed", TRF_OUT: "Transfer out", TRF_IN: "Transfer in", COUNT: "Count" };
const when = (v: string) => new Date(v).toLocaleString("en-IN", { dateStyle: "medium", timeStyle: "short" });

export default function Page() {
  const [products, setProducts] = useState<Data[]>([]);
  const [stores, setStores] = useState<Data[]>([]);
  const [product, setProduct] = useState("");
  const [store, setStore] = useState("");
  const [rows, setRows] = useState<Data[] | null>(null);
  const [err, setErr] = useState("");
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);
  useEffect(() => { Promise.all([api("/products"), api("/stores")]).then(([p, s]) => { setProducts(p); setStores(s); }).catch((e) => setErr(e.message)); }, []);
  useEffect(() => {
    setRows(null); setPage(1);
    if (product) api(`/stock-ledger?product_id=${product}${store ? `&store_id=${store}` : ""}`).then(setRows).catch((e) => setErr(e.message));
  }, [product, store]);

  return (
    <div>
      <PageHeader title="Stock Ledger" subtitle="Every movement with its document and the balance after it" eyebrow="Inventory" />
      {err && <Alert className="mb-4">{err}</Alert>}
      <div className="mb-4 grid max-w-2xl gap-4 sm:grid-cols-2">
        <SelectField label="Product" req value={product} onChange={(e) => setProduct(e.target.value)}>
          <option value="">Select…</option>{products.map((p) => <option key={p.id} value={p.id}>{p.name} ({p.code})</option>)}</SelectField>
        <SelectField label="Stock point" value={store} onChange={(e) => setStore(e.target.value)}>
          <option value="">All stock points</option>{stores.map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}</SelectField>
      </div>
      {product && <>
        <TableWrap>
          <table className="tbl">
            <thead><tr><th>Date and time</th><th>Movement</th><th>Document</th><th>Stock point</th><th>Batch</th><th className="text-right">In / out</th><th className="text-right">Balance</th><th>By</th></tr></thead>
            <tbody>
              {(rows ?? []).slice((page - 1) * size, page * size).map((r) => (
                <tr key={r.id}><td>{when(r.created_at)}</td><td>{NAME[r.txn_type] ?? r.txn_type}</td><td className="font-semibold text-brand-700">{r.document}</td><td>{r.store_name}</td><td>{r.batch_no || "—"}</td>
                  <td className={`text-right ${Number(r.delta) < 0 ? "text-red-600" : "text-emerald-700"}`}>{Number(r.delta) > 0 ? "+" : ""}{Number(r.delta)}</td><td className="text-right font-semibold">{Number(r.balance)}</td><td>{r.created_by}</td></tr>))}
              {!rows?.length && <EmptyRow cols={8} loading={!rows && !err} />}
            </tbody>
          </table>
        </TableWrap>
        <Pager total={rows?.length ?? 0} page={page} size={size} setPage={setPage} setSize={setSize} />
      </>}
    </div>
  );
}
