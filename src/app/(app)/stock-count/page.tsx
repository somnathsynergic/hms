"use client";
import { useCallback, useEffect, useState } from "react";
import { Eye, Plus, Trash2 } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { repeated } from "@/lib/repeated";
import { Alert, Badge, Button, Drawer, EmptyRow, IconButton, InputField, PageHeader, Pager, SelectField, TableWrap, TextareaField } from "@/components/ui";

type Data = Record<string, any>;
type Line = { product_id: string; batch_no: string; expiry_date: string; counted_qty: string; system?: number };
const TYPES = ["Physical count", "Opening stock", "Adjustment"];
const blank: Line = { product_id: "", batch_no: "", expiry_date: "", counted_qty: "" };
const day = (v?: string) => (v ? new Date(v).toLocaleDateString("en-GB").replaceAll("/", "-") : "—");

export default function Page() {
  const toast = useToast();
  const [rows, setRows] = useState<Data[] | null>(null);
  const [stores, setStores] = useState<Data[]>([]);
  const [products, setProducts] = useState<Data[]>([]);
  const [draft, setDraft] = useState<null | { store: string; type: string; remarks: string; items: Line[] }>(null);
  const [view, setView] = useState<Data | null>(null);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);

  const load = useCallback(() => api("/stock-counts").then(setRows), []);
  useEffect(() => {
    Promise.all([load(), api("/stores").then(setStores), api("/products").then(setProducts)]).catch((e) => setErr(e.message));
  }, [load]);

  /** The count sheet: what the system says is at this stock point, ready for the counted figures. */
  const sheet = async () => {
    if (!draft?.store) return setErr("Select the stock point first");
    setErr("");
    try {
      const stock: Data[] = await api(`/stock?store_id=${draft.store}`);
      setDraft({ ...draft, items: stock.map((s) => ({ product_id: String(products.find((p) => p.code === s.code)?.id ?? ""), batch_no: s.batch_no ?? "", expiry_date: s.expiry_date ?? "", counted_qty: "", system: Number(s.quantity) })) });
    } catch (e) { setErr((e as Error).message); }
  };
  const save = async (e: React.FormEvent) => {
    e.preventDefault(); if (!draft) return;
    const counted = draft.items.filter((i) => i.counted_qty !== "");
    if (!counted.length) return setErr("Enter at least one counted quantity");
    if (repeated(counted.map((i) => `${i.product_id}|${i.batch_no}`))) return setErr("The same product and batch is entered in two rows");
    setErr(""); setBusy(true);
    try {
      const r = await api("/stock-counts", { method: "POST", body: { store_id: Number(draft.store), count_type: draft.type, remarks: draft.remarks || null,
        items: counted.map((i) => ({ product_id: Number(i.product_id), batch_no: i.batch_no || null, expiry_date: i.expiry_date || null, counted_qty: Number(i.counted_qty) })) } });
      toast(`${r.count_no} saved. Stock changes when it is approved`); setDraft(null); await load();
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };
  const open = async (id: number) => { setErr(""); try { setView(await api(`/stock-counts/${id}`)); } catch (e) { setErr((e as Error).message); } };
  const decide = async (action: "approve" | "cancel") => {
    setErr(""); setBusy(true);
    try { const r = await api(`/stock-counts/${view!.id}/${action}`, { method: "POST" }); toast(`${r.count_no} ${r.status.toLowerCase()}`); setView(null); await load(); }
    catch (e) { setErr((e as Error).message); } finally { setBusy(false); }
  };

  return (
    <div>
      <PageHeader title="Stock Count" subtitle="Opening stock, physical count and adjustment. The difference posts on approval" eyebrow="Inventory">
        <Button icon={Plus} onClick={() => { setErr(""); setDraft({ store: "", type: TYPES[0], remarks: "", items: [{ ...blank }] }); }}>New count</Button>
      </PageHeader>
      {!view && !draft && err && <Alert className="mb-4">{err}</Alert>}
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Number</th><th>Date</th><th>Stock point</th><th>Type</th><th>Items</th><th>Status</th><th className="text-right">Action</th></tr></thead>
          <tbody>
            {(rows ?? []).slice((page - 1) * size, page * size).map((r) => (
              <tr key={r.id}><td className="font-semibold text-brand-700">{r.count_no}</td><td>{day(r.created_at)}</td><td>{r.store_name}</td><td>{r.count_type}</td><td>{r.items_count}</td>
                <td><Badge tone={r.status === "Approved" ? "green" : r.status === "Draft" ? "amber" : "slate"}>{r.status}</Badge></td>
                <td className="text-right"><IconButton icon={Eye} label="Open" onClick={() => open(r.id)} /></td></tr>))}
            {!rows?.length && <EmptyRow cols={7} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={rows?.length ?? 0} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Drawer open={!!draft} onClose={() => setDraft(null)} title="New count" as="form" onSubmit={save}
        footer={<><Button variant="secondary" onClick={() => setDraft(null)}>Cancel</Button><Button type="submit" loading={busy}>Save</Button></>}>
        {draft && <>
          <SelectField label="Stock point" req value={draft.store} onChange={(e) => setDraft({ ...draft, store: e.target.value, items: [{ ...blank }] })}>
            <option value="">Select…</option>{stores.filter((s) => s.is_active).map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}</SelectField>
          <SelectField label="Type" req value={draft.type} onChange={(e) => setDraft({ ...draft, type: e.target.value })}>{TYPES.map((t) => <option key={t}>{t}</option>)}</SelectField>
          {draft.type !== "Opening stock" && <Button variant="secondary" size="sm" onClick={sheet}>Load count sheet</Button>}
          {draft.items.map((it, n) => {
            const put = (k: keyof Line, v: string) => setDraft({ ...draft, items: draft.items.map((x, i) => (i === n ? { ...x, [k]: v } : x)) });
            return (
              <div key={n} className="rounded-xl border border-brand-100 p-3">
                <div className="grid grid-cols-[1fr_auto] items-end gap-3">
                  <SelectField label="Product" value={it.product_id} onChange={(e) => put("product_id", e.target.value)}>
                    <option value="">Select…</option>{products.filter((p) => p.is_active && (String(p.id) === it.product_id || !draft.items.some((x, i) => i !== n && x.product_id === String(p.id) && !x.batch_no.trim())))
                      .map((p) => <option key={p.id} value={p.id}>{p.name} ({p.code})</option>)}</SelectField>
                  <IconButton icon={Trash2} label="Remove row" disabled={draft.items.length === 1} onClick={() => setDraft({ ...draft, items: draft.items.filter((_, i) => i !== n) })} />
                </div>
                <div className="mt-2 grid grid-cols-3 gap-3">
                  <InputField label="Batch no" value={it.batch_no} maxLength={50} onChange={(e) => put("batch_no", e.target.value)} />
                  <InputField label="Expiry" type="date" value={it.expiry_date} onChange={(e) => put("expiry_date", e.target.value)} />
                  <InputField label="Counted" type="number" min={0} step="0.001" value={it.counted_qty} hint={it.system == null ? undefined : `System: ${it.system}`} onChange={(e) => put("counted_qty", e.target.value)} />
                </div>
              </div>);
          })}
          <Button variant="secondary" size="sm" icon={Plus} onClick={() => setDraft({ ...draft, items: [...draft.items, { ...blank }] })}>Add row</Button>
          <p className="text-xs text-slate-500">Rows without a counted quantity are left out.</p>
          <TextareaField label={draft.type === "Adjustment" ? "Reason" : "Remarks"} req={draft.type === "Adjustment"} value={draft.remarks} onChange={(e) => setDraft({ ...draft, remarks: e.target.value })} />
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>

      <Drawer open={!!view} onClose={() => setView(null)} title={view?.count_no ?? ""} subtitle={view ? `${view.store_name} · ${view.count_type} · ${view.status}` : ""}
        footer={<><Button variant="secondary" onClick={() => setView(null)}>Close</Button>
          {view?.status === "Draft" && <><Button variant="danger" loading={busy} onClick={() => decide("cancel")}>Cancel count</Button><Button loading={busy} onClick={() => decide("approve")}>Approve and post</Button></>}</>}>
        {view && <>
          <TableWrap>
            <table className="tbl">
              <thead><tr><th>Product</th><th>Batch</th><th className="text-right">System</th><th className="text-right">Counted</th><th className="text-right">Difference</th></tr></thead>
              <tbody>{(view.items as Data[]).map((i) => (
                <tr key={i.id}><td>{i.product_name}</td><td>{i.batch_no || "—"}</td><td className="text-right">{Number(i.system_qty)}</td><td className="text-right">{Number(i.counted_qty)}</td>
                  <td className={`text-right font-semibold ${Number(i.difference) < 0 ? "text-red-600" : "text-ink"}`}>{Number(i.difference) > 0 ? "+" : ""}{Number(i.difference)}</td></tr>))}</tbody>
            </table>
          </TableWrap>
          {view.remarks && <p className="text-sm text-slate-500">{view.remarks}</p>}
          <p className="text-sm text-slate-500">Entered by {view.created_by}{view.approved_by ? `, ${view.status.toLowerCase()} by ${view.approved_by}` : ""}.</p>
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>
    </div>
  );
}
