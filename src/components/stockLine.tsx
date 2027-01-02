/** What the item rows of "Issue Items" and "New Damage Entry" share. */
import { dmy } from "@/lib/format";

type Data = Record<string, any>;
type Row = { key: number; product_id: number | null; batch: string; quantity: string };

export const batchKey = (b: Data) => String(b.batch_id ?? "none");
export const batchLabel = (b: Data) => `${b.batch_no ?? "No batch"}${b.expiry_date ? ` · exp ${dmy(b.expiry_date)}` : ""} · ${Number(b.quantity)} in stock`;
/** A product as a search choice, without its second line. */
export const productChoice = (p: Data) => ({
  id: p.id as number, label: [p.name, p.strength, p.size_spec].filter(Boolean).join(" "), search: `${p.code} ${p.generic_name ?? ""} ${p.model_number ?? ""}`,
});

/** Stock of the row's batch that the other rows have not already taken. */
export function freeStock(batch: Data | undefined, row: Row, rows: Row[]) {
  if (!batch) return 0;
  const taken = rows.filter((x) => x.key !== row.key && x.product_id === row.product_id && x.batch === row.batch).reduce((s, x) => s + Number(x.quantity || 0), 0);
  return Math.max(0, Number((Number(batch.quantity) - taken).toFixed(3)));
}

/** "of 12" inside a quantity box. */
export const FreeOf = ({ free }: { free: number }) =>
  <span className="pointer-events-none block whitespace-nowrap rounded-md bg-white px-1.5 py-0.5 text-[11px] font-semibold text-brand-700 ring-1 ring-brand-200">of {free}</span>;
