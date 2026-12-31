import { Badge } from "@/components/ui";
import { pct } from "@/lib/price";

type Data = Record<string, any>;
const day = (v: string) => v.split("-").reverse().join("-");
const money = (v: unknown) => `₹${Number(v).toLocaleString("en-IN", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;

const Fact = ({ label, children, note, tone = "text-ink" }: { label: string; children: React.ReactNode; note?: string; tone?: string }) => (
  <div className="rounded-xl bg-white px-3 py-2 ring-1 ring-brand-100">
    <dt className="text-[10px] font-semibold uppercase tracking-wide text-slate-500">{label}</dt>
    <dd className={`text-sm font-semibold ${tone}`}>{children}</dd>
    {note && <dd className="text-[11px] text-slate-500">{note}</dd>}
  </div>
);

/** What the chosen product and batch are, shown under an issue row. `amounts` is set once a quantity is typed. */
export default function IssueItemDetails({ product: p, batch: b, amounts: a }: { product: Data; batch?: Data; amounts: Data | null }) {
  // whole days from today, both taken as calendar dates
  const left = b?.expiry_date ? Math.round((Date.parse(b.expiry_date) - Date.parse(new Date().toLocaleDateString("en-CA"))) / 86400000) : null;
  const expiryTone = left == null ? "text-ink" : left <= 30 ? "text-red-600" : left <= 90 ? "text-amber-700" : "text-emerald-700";
  const mrp = b?.batch_mrp ?? p.mrp;
  const about = [
    ["Generic", p.generic_name], ["Strength", p.strength], ["Size", p.size_spec], ["Model", p.model_number], ["Pack size", p.pack_size], ["Made by", p.manufacturer_name],
  ].filter(([, v]) => v);
  return (
    <div className="mt-3 overflow-hidden rounded-xl bg-brand-50/60 ring-1 ring-brand-100">
      <div className="flex flex-wrap items-center gap-2 border-b border-brand-100 px-4 py-2.5">
        <span className="text-sm font-semibold text-ink">{p.name}</span>
        <span className="text-xs text-slate-500">{p.code}</span>
        <Badge tone="blue">{p.product_type === "medicine" ? "Medicine" : "Instrument"}</Badge>
        {p.drug_schedule && <Badge tone={["H1", "X", "Narcotic"].includes(p.drug_schedule) ? "red" : "amber"}>{p.drug_schedule === "Narcotic" ? "Narcotic" : `Schedule ${p.drug_schedule}`}</Badge>}
        {p.implant && <Badge tone="red">Implant</Badge>}
        {p.serial_tracked && <Badge tone="slate">Serial tracked</Badge>}
      </div>
      {!!about.length && <dl className="flex flex-wrap gap-x-6 gap-y-1 px-4 pt-3 text-xs">
        {about.map(([k, v]) => <div key={k} className="flex gap-1.5"><dt className="text-slate-500">{k}:</dt><dd className="font-semibold text-ink">{v}</dd></div>)}
      </dl>}
      <dl className="grid grid-cols-2 gap-2 p-4 sm:grid-cols-3 lg:grid-cols-6">
        <Fact label="Batch" note={b ? `${Number(b.quantity)} ${p.unit_name ?? ""} in stock` : undefined}>{b ? b.batch_no ?? "No batch" : "—"}</Fact>
        <Fact label="Expiry" tone={expiryTone} note={left == null ? undefined : left === 0 ? "Expires today" : `${left} day${left === 1 ? "" : "s"} left`}>{b?.expiry_date ? day(b.expiry_date) : "—"}</Fact>
        <Fact label="MRP">{mrp == null ? "—" : money(mrp)}</Fact>
        <Fact label="Unit price" tone={b && b.sale_rate == null ? "text-amber-700" : "text-ink"} note={b?.sale_rate == null ? undefined : b.gst_inclusive ? "GST included" : "GST extra"}>
          {!b ? "—" : b.sale_rate == null ? "Not set" : money(b.sale_rate)}</Fact>
        <Fact label="Discount">{b?.sale_rate == null ? "—" : `${pct(b.discount_percent)}%`}</Fact>
        <Fact label="GST">{`${Number(p.gst_rate)}%`}</Fact>
      </dl>
      {a && <div className="flex flex-wrap items-center justify-end gap-x-6 gap-y-1 border-t border-brand-100 bg-white px-4 py-2.5 text-xs text-slate-500">
        <span>Discount {money(a.discount)}</span><span>Taxable {money(a.taxable)}</span><span>GST {money(a.gst)}</span>
        <span className="text-base font-bold text-ink">Net {money(a.net)}</span>
      </div>}
    </div>
  );
}
