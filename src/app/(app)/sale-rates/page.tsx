"use client";
import { useCallback, useEffect, useState } from "react";
import { Pencil } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { pct, priceLine } from "@/lib/price";
import { Alert, Button, Drawer, EmptyRow, IconButton, InputField, PageHeader, Pager, SearchBox, SelectField, TableWrap } from "@/components/ui";

type Data = Record<string, any>;
const day = (v?: string) => (v ? v.split("-").reverse().join("-") : "—");
const money = (v: unknown) => (v == null ? "—" : `₹${Number(v).toFixed(2)}`);

export default function Page() {
  const toast = useToast();
  const [rows, setRows] = useState<Data[] | null>(null);
  const [item, setItem] = useState<Data | null>(null);
  const [history, setHistory] = useState<Data[]>([]);
  const [rate, setRate] = useState("");
  const [discount, setDiscount] = useState<{ by: "percent" | "amount"; value: string }>({ by: "percent", value: "" });
  const [inclusive, setInclusive] = useState(true);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [q, setQ] = useState("");
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);

  const load = useCallback(async () => setRows(await api("/sale-rates")), []);
  useEffect(() => { load().catch((e) => setErr(e.message)); }, [load]);

  const open = async (r: Data) => {
    setErr(""); setRate(r.sale_rate == null ? "" : String(Number(r.sale_rate))); setDiscount({ by: "percent", value: r.sale_rate == null ? "" : String(Number(r.discount_percent)) }); setInclusive(r.gst_inclusive ?? true);
    try { setHistory(await api(`/sale-rates/${r.id}${r.batch_id ? `?batch_id=${r.batch_id}` : ""}`)); setItem(r); } catch (x) { setErr((x as Error).message); }
  };
  // Whichever discount box was typed in last is kept; the other one is worked out from it and the unit price.
  const price = Number(rate);
  const percent = discount.by === "percent" ? discount.value
    : discount.value === "" || !(price > 0) ? "" : String(Number(((Number(discount.value) / price) * 100).toFixed(6)));
  const amount = discount.by === "amount" ? discount.value
    : discount.value === "" || !(price > 0) ? "" : String(priceLine(1, price, Number(discount.value), 0, true).discount);
  const save = async (e: React.FormEvent) => {
    e.preventDefault(); if (!item) return; setErr(""); setBusy(true);
    try {
      await api("/sale-rates", { method: "POST", body: { product_id: item.id, batch_id: item.batch_id, sale_rate: Number(rate), discount_percent: Number(percent || 0), gst_inclusive: inclusive } });
      toast("Sale rate saved");
      setItem(null); await load();
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };

  const filtered = (rows ?? []).filter((r) => [r.code, r.name, r.product_type, r.batch_no].join(" ").toLowerCase().includes(q.toLowerCase()));
  const shown = filtered.slice((page - 1) * size, page * size);

  const calc = item && Number(rate) > 0 ? priceLine(1, Number(rate), Number(percent || 0), Number(item.gst_rate), inclusive) : null;

  return (
    <div>
      <PageHeader title="Item Sale Rate" subtitle="Unit price, discount and GST for each batch" eyebrow="Inventory" />
      {!item && err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder="Search product or batch…" />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Code</th><th>Product</th><th>Batch</th><th>Expiry</th><th>Unit</th><th className="text-right">MRP</th><th className="text-right">Unit price</th><th className="text-right">Discount</th><th className="text-right">GST</th><th className="text-right">Net / unit</th><th>Effective from</th><th className="w-20 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={`${r.id}-${r.batch_id}`}>
                <td className="font-semibold text-brand-700">{r.code}</td><td>{r.name}</td><td>{r.batch_no || "—"}</td><td>{day(r.expiry_date)}</td><td>{r.unit_name || "—"}</td>
                <td className="text-right">{money(r.mrp)}</td>
                <td className="text-right">{money(r.sale_rate)}{r.inherited && <span className="block text-xs text-slate-500">all batches</span>}</td>
                <td className="text-right">{r.sale_rate == null ? "—" : `${pct(r.discount_percent)}%`}</td>
                <td className="text-right">{Number(r.gst_rate)}%{r.sale_rate != null && <span className="block text-xs text-slate-500">{r.gst_inclusive ? "included" : "extra"}</span>}</td>
                <td className="text-right font-semibold">{money(r.net_rate)}</td><td>{day(r.effective_from)}</td>
                <td className="text-right"><IconButton icon={Pencil} label="Set rate" onClick={() => open(r)} /></td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={12} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={filtered.length} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Drawer open={!!item} onClose={() => setItem(null)} as="form" onSubmit={save} title="Set sale rate" subtitle={item ? `${item.name}${item.batch_no ? ` · batch ${item.batch_no}` : ""}${item.unit_name ? ` · per ${item.unit_name}` : ""} · MRP ${money(item.mrp)}` : ""}
        footer={<><Button variant="secondary" onClick={() => setItem(null)}>Cancel</Button><Button type="submit" loading={busy}>Save</Button></>}>
        <InputField label="Unit price (₹)" type="number" req min={0.01} step="0.01" value={rate} onChange={(e) => setRate(e.target.value)} hint="Effective from today" />
        <div className="grid gap-4 sm:grid-cols-2">
          <InputField label="Discount (%)" type="number" min={0} max={100} step="any" value={percent} onChange={(e) => setDiscount({ by: "percent", value: e.target.value })} />
          <InputField label="Discount amount (₹ per unit)" type="number" min={0} max={price > 0 ? price : undefined} step="0.01" value={amount} onChange={(e) => setDiscount({ by: "amount", value: e.target.value })} />
        </div>
        <SelectField label={`GST ${Number(item?.gst_rate ?? 0)}%`} value={inclusive ? "in" : "extra"} onChange={(e) => setInclusive(e.target.value === "in")} hint="GST % comes from Product Master">
          <option value="in">Included in the unit price</option><option value="extra">Added on top of the unit price</option>
        </SelectField>
        {calc && <dl className="space-y-1 rounded-xl bg-brand-50/60 px-4 py-3 text-sm">
          {([["Unit price", calc.gross], ["Discount", -calc.discount], ["Taxable value", calc.taxable], ["GST", calc.gst], ["Net per unit", calc.net]] as [string, number][])
            .map(([k, v]) => <div key={k} className="flex justify-between"><dt className="text-slate-500">{k}</dt><dd className="font-semibold text-ink">{money(v)}</dd></div>)}
        </dl>}
        {err && <Alert>{err}</Alert>}
        {!!history.length && <div>
          <h3 className="mb-2 text-sm font-semibold text-ink">Rate history</h3>
          <ul className="divide-y divide-brand-100 text-sm">{history.map((h) => <li key={h.id} className="flex justify-between py-2"><span>From {day(h.effective_from)}</span><span className="font-semibold">{money(h.sale_rate)} · {pct(h.discount_percent)}% off · GST {h.gst_inclusive ? "included" : "extra"}</span></li>)}</ul>
        </div>}
      </Drawer>
    </div>
  );
}
