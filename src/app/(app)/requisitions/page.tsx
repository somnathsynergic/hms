"use client";
import { useCallback, useEffect, useState } from "react";
import { Eye, Plus, Trash2 } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { Alert, Badge, Button, Drawer, EmptyRow, IconButton, InputField, PageHeader, Pager, SelectField, TableWrap, TextareaField } from "@/components/ui";

type Data = Record<string, any>;
const TONE: Record<string, string> = { Raised: "amber", "Part sent": "amber", Sent: "blue", Received: "green", Rejected: "red", Cancelled: "slate" };
const day = (v?: string) => (v ? new Date(v).toLocaleDateString("en-GB").replaceAll("/", "-") : "—");

export default function Page() {
  const toast = useToast();
  const [rows, setRows] = useState<Data[] | null>(null);
  const [stores, setStores] = useState<Data[]>([]);
  const [products, setProducts] = useState<Data[]>([]);
  const [stock, setStock] = useState<Data[]>([]);
  const [draft, setDraft] = useState<null | { from: string; to: string; remarks: string; items: { product_id: string; quantity: string }[] }>(null);
  const [view, setView] = useState<Data | null>(null);
  const [send, setSend] = useState<Record<string, string>>({});
  const [got, setGot] = useState<Record<number, string>>({});
  const [reason, setReason] = useState("");
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);

  const load = useCallback(() => api("/requisitions").then(setRows), []);
  useEffect(() => {
    Promise.all([load(), api("/stores").then(setStores), api("/products").then(setProducts)]).catch((e) => setErr(e.message));
  }, [load]);

  const show = async (r: Data) => {
    setView(r); setSend({}); setReason("");
    setGot(Object.fromEntries(r.transfers.filter((x: Data) => x.received == null).map((x: Data) => [x.id, String(Number(x.sent))])));
    setStock(await api(`/stock?store_id=${r.from_store_id}`));
  };
  const open = async (id: number) => { setErr(""); try { await show(await api(`/requisitions/${id}`)); } catch (e) { setErr((e as Error).message); } };
  const run = async (fn: () => Promise<Data>, done: string) => {
    setErr(""); setBusy(true);
    try { const r = await fn(); toast(done); await load(); await show(r); } catch (e) { setErr((e as Error).message); } finally { setBusy(false); }
  };
  const raise = async (e: React.FormEvent) => {
    e.preventDefault(); if (!draft) return; setErr(""); setBusy(true);
    try {
      const r = await api("/requisitions", { method: "POST", body: { from_store_id: Number(draft.from), to_store_id: Number(draft.to), remarks: draft.remarks || null,
        items: draft.items.map((i) => ({ product_id: Number(i.product_id), quantity: Number(i.quantity) })) } });
      toast(`${r.req_no} raised`); setDraft(null); await load();
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };
  const doSend = () => {
    const lines = Object.entries(send).filter(([, q]) => Number(q) > 0).map(([k, q]) => {
      const [item, batch] = k.split(":");
      return { item_id: Number(item), batch_id: batch === "none" ? null : Number(batch), quantity: Number(q) };
    });
    if (!lines.length) return setErr("Enter the quantity to send against a batch");
    run(() => api(`/requisitions/${view!.id}/send`, { method: "POST", body: { lines } }), "Sent");
  };
  const doReceive = () => run(() => api(`/requisitions/${view!.id}/receive`, { method: "POST", body: {
    lines: Object.entries(got).map(([id, q]) => ({ transfer_id: Number(id), received: Number(q || 0) })) } }), "Receipt confirmed");

  const canSend = view && ["Raised", "Part sent"].includes(view.status);
  const waiting = (view?.transfers ?? []).filter((x: Data) => x.received == null);
  const today = new Date().toLocaleDateString("en-CA");
  const batches = (productId: number) => stock.filter((s) => Number(s.quantity) > 0 && !s.is_blocked && !(s.expiry_date && s.expiry_date < today) && products.find((p) => p.id === productId)?.code === s.code);

  return (
    <div>
      <PageHeader title="Requisitions" subtitle="One stock point asks, another sends, and the receiver confirms" eyebrow="Inventory">
        <Button icon={Plus} onClick={() => { setErr(""); setDraft({ from: "", to: "", remarks: "", items: [{ product_id: "", quantity: "" }] }); }}>New requisition</Button>
      </PageHeader>
      {!view && !draft && err && <Alert className="mb-4">{err}</Alert>}
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Number</th><th>Date</th><th>Asked by</th><th>Asked from</th><th>Items</th><th>Shortfall</th><th>Status</th><th className="text-right">Action</th></tr></thead>
          <tbody>
            {(rows ?? []).slice((page - 1) * size, page * size).map((r) => (
              <tr key={r.id}><td className="font-semibold text-brand-700">{r.req_no}</td><td>{day(r.created_at)}</td><td>{r.to_store}</td><td>{r.from_store}</td><td>{r.items_count}</td>
                <td>{Number(r.shortfall) ? <Badge tone="red">{Number(r.shortfall)}</Badge> : "—"}</td><td><Badge tone={TONE[r.status]}>{r.status}</Badge></td>
                <td className="text-right"><IconButton icon={Eye} label="Open" onClick={() => open(r.id)} /></td></tr>))}
            {!rows?.length && <EmptyRow cols={8} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={rows?.length ?? 0} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Drawer open={!!draft} onClose={() => setDraft(null)} title="New requisition" as="form" onSubmit={raise}
        footer={<><Button variant="secondary" onClick={() => setDraft(null)}>Cancel</Button><Button type="submit" loading={busy}>Raise</Button></>}>
        {draft && <>
          <SelectField label="Stock point asking" req value={draft.to} onChange={(e) => setDraft({ ...draft, to: e.target.value })}>
            <option value="">Select…</option>{stores.filter((s) => s.is_active).map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}</SelectField>
          <SelectField label="Ask from" req value={draft.from} onChange={(e) => setDraft({ ...draft, from: e.target.value })}
            hint={stores.length < 2 ? "Add a second stock point first" : undefined}>
            <option value="">Select…</option>{stores.filter((s) => s.is_active && String(s.id) !== draft.to).map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}</SelectField>
          {draft.items.map((it, n) => {
            const put = (k: "product_id" | "quantity", v: string) => setDraft({ ...draft, items: draft.items.map((x, i) => (i === n ? { ...x, [k]: v } : x)) });
            return (
              <div key={n} className="grid grid-cols-[2fr_1fr_auto] items-end gap-3">
                <SelectField label="Product" req value={it.product_id} onChange={(e) => put("product_id", e.target.value)}>
                  <option value="">Select…</option>{products.filter((p) => p.is_active && !draft.items.some((x, i) => i !== n && x.product_id === String(p.id))).map((p) => <option key={p.id} value={p.id}>{p.name} ({p.code})</option>)}</SelectField>
                <InputField label="Quantity" req type="number" min={0.001} step="0.001" value={it.quantity} onChange={(e) => put("quantity", e.target.value)} />
                <IconButton icon={Trash2} label="Remove item" disabled={draft.items.length === 1} onClick={() => setDraft({ ...draft, items: draft.items.filter((_, i) => i !== n) })} />
              </div>);
          })}
          <Button variant="secondary" size="sm" icon={Plus} onClick={() => setDraft({ ...draft, items: [...draft.items, { product_id: "", quantity: "" }] })}>Add item</Button>
          <TextareaField label="Remarks" value={draft.remarks} onChange={(e) => setDraft({ ...draft, remarks: e.target.value })} />
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>

      <Drawer open={!!view} onClose={() => setView(null)} title={view?.req_no ?? ""} subtitle={view ? `${view.from_store} → ${view.to_store} · ${view.status}` : ""}
        footer={<Button variant="secondary" onClick={() => setView(null)}>Close</Button>}>
        {view && <>
          {(view.items as Data[]).map((i) => {
            const pending = Number(i.quantity) - Number(i.sent);
            return (
              <div key={i.id} className="rounded-xl border border-brand-100 p-3 text-sm">
                <div className="font-semibold text-ink">{i.product_name}</div>
                <div className="text-xs text-slate-500">Asked {Number(i.quantity)} · sent {Number(i.sent)} · received {Number(i.received)} {i.unit_name}</div>
                {canSend && pending > 0 && <div className="mt-2 space-y-2">
                  {batches(i.product_id).map((s) => {
                    const key = `${i.id}:${s.batch_id ?? "none"}`;
                    return (
                      <label key={s.id} className="flex items-center justify-between gap-3">
                        <span>{s.batch_no ?? "No batch"}{s.expiry_date ? ` · exp ${day(s.expiry_date)}` : ""} · {Number(s.quantity)} in stock</span>
                        <input className="input !w-28" type="number" min={0} max={Math.min(pending, Number(s.quantity))} step="0.001" value={send[key] ?? ""} onChange={(e) => setSend({ ...send, [key]: e.target.value })} />
                      </label>);
                  })}
                  {!batches(i.product_id).length && <p className="text-xs text-red-600">No stock of this item at {view.from_store}</p>}
                </div>}
              </div>);
          })}
          {canSend && <Button loading={busy} onClick={doSend}>Send</Button>}
          {!!waiting.length && <div className="rounded-xl border border-amber-200 bg-amber-50/50 p-3 text-sm">
            <h3 className="mb-2 font-semibold text-ink">Waiting to be received</h3>
            {(waiting as Data[]).map((x) => (
              <label key={x.id} className="mb-2 flex items-center justify-between gap-3"><span>{x.product_name} {x.batch_no ?? ""} · sent {Number(x.sent)}</span>
                <input className="input !w-28" type="number" min={0} max={Number(x.sent)} step="0.001" value={got[x.id] ?? ""} onChange={(e) => setGot({ ...got, [x.id]: e.target.value })} /></label>))}
            <Button loading={busy} onClick={doReceive}>Confirm receipt</Button>
          </div>}
          {["Raised", "Part sent"].includes(view.status) && !waiting.length && <div className="flex items-end gap-3">
            <InputField label={view.status === "Raised" ? "Reason to cancel or reject" : "Reason to close without sending the rest"} value={reason} onChange={(e) => setReason(e.target.value)} className="flex-1" />
            <Button variant="danger" disabled={reason.trim().length < 3} onClick={() => run(() => api(`/requisitions/${view.id}/close`, { method: "POST", body: { reason } }), "Closed")}>Close request</Button>
          </div>}
          {view.closed_reason && <p className="text-sm text-slate-500">Closed: {view.closed_reason}</p>}
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>
    </div>
  );
}
