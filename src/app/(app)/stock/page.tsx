"use client";
import { useCallback, useEffect, useState } from "react";
import { Ban, CircleCheck } from "lucide-react";
import { api } from "@/lib/api";
import { Alert, Badge, Button, EmptyRow, IconButton, InputField, Modal, PageHeader, Pager, SearchBox, SelectField, TableWrap } from "@/components/ui";

type Data = Record<string, any>;
const day = (v?: string) => (v ? v.split("-").reverse().join("-") : "—");

export default function Page() {
  const [rows, setRows] = useState<Data[] | null>(null);
  const [err, setErr] = useState("");
  const [q, setQ] = useState("");
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);
  const [stores, setStores] = useState<Data[]>([]);
  const [store, setStore] = useState("");
  const load = useCallback(() => api(`/stock${store ? `?store_id=${store}` : ""}`).then(setRows).catch((e) => setErr(e.message)), [store]);
  useEffect(() => { load(); }, [load]);
  useEffect(() => { api("/stores").then(setStores).catch((e) => setErr(e.message)); }, []);
  const [block, setBlock] = useState<null | { row: Data; reason: string }>(null);
  const setBlocked = async (row: Data, blocked: boolean, reason?: string) => {
    setErr("");
    try { await api(`/batches/${row.batch_id}/block`, { method: "POST", body: { blocked, reason: reason ?? null } }); setBlock(null); await load(); }
    catch (x) { setErr((x as Error).message); }
  };

  const filtered = (rows ?? []).filter((r) => [r.code, r.product_name, r.batch_no, r.product_type].join(" ").toLowerCase().includes(q.toLowerCase()));
  const shown = filtered.slice((page - 1) * size, page * size);
  const today = new Date().toLocaleDateString("en-CA");

  return (
    <div>
      <PageHeader title="Current Stock" subtitle="Quantity on hand, batch by batch" eyebrow="Inventory" />
      <div className="mb-4 max-w-xs"><SelectField label="Stock point" value={store} onChange={(e) => { setStore(e.target.value); setPage(1); }}>
        <option value="">All stock points</option>{stores.map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}</SelectField></div>
      {err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder="Search product or batch…" />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Code</th><th>Product</th><th>Stock point</th><th>Batch</th><th>Expiry</th><th className="text-right">MRP</th><th className="text-right">Quantity</th><th className="w-20 text-right">Recall</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={r.id}>
                <td className="font-semibold text-brand-700">{r.code}</td><td>{r.product_name}</td><td>{r.store_name}</td><td>{r.batch_no || "—"} {r.is_blocked && <Badge tone="red">Blocked</Badge>}</td>
                <td>{day(r.expiry_date)} {r.expiry_date && r.expiry_date < today && <Badge tone="red">Expired</Badge>}</td>
                <td className="text-right">{r.mrp == null ? "—" : `₹${Number(r.mrp).toFixed(2)}`}</td>
                <td className="text-right">{Number(r.quantity)} {r.unit_name}</td>
                <td className="text-right">{r.batch_id && (r.is_blocked
                  ? <IconButton icon={CircleCheck} label={`Release batch (${r.block_reason})`} onClick={() => setBlocked(r, false)} />
                  : <IconButton icon={Ban} label="Block batch" onClick={() => setBlock({ row: r, reason: "" })} />)}</td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={8} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={filtered.length} page={page} size={size} setPage={setPage} setSize={setSize} />
      <Modal open={!!block} onClose={() => setBlock(null)} title="Block this batch?" subtitle={block ? `${block.row.product_name} · ${block.row.batch_no}` : ""}
        footer={<><Button variant="secondary" onClick={() => setBlock(null)}>Cancel</Button><Button variant="danger" disabled={(block?.reason.trim().length ?? 0) < 3} onClick={() => block && setBlocked(block.row, true, block.reason)}>Block</Button></>}>
        <p className="mb-3 text-sm text-slate-600">It cannot be issued or transferred from any stock point until released.</p>
        <InputField label="Reason" req value={block?.reason ?? ""} onChange={(e) => block && setBlock({ ...block, reason: e.target.value })} />
      </Modal>
    </div>
  );
}
