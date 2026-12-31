"use client";
import { useEffect, useState } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { Printer } from "lucide-react";
import { api } from "@/lib/api";
import { Alert, Button, EmptyRow, PageHeader, TableWrap } from "@/components/ui";

type Data = Record<string, any>;
const day = (v?: string) => (v ? v.slice(0, 10).split("-").reverse().join("-") : "—");
const money = (v: unknown) => (v == null ? "—" : `₹${Number(v).toLocaleString("en-IN", { minimumFractionDigits: 2 })}`);

export default function Page() {
  const { id } = useParams<{ id: string }>();
  const [data, setData] = useState<Data | null>(null);
  const [err, setErr] = useState("");
  useEffect(() => { api(`/admissions/${id}/consumption`).then(setData).catch((e) => setErr(e.message)); }, [id]);
  if (!data) return err ? <Alert>{err}</Alert> : <p className="text-sm text-slate-500">Loading…</p>;
  const a = data.admission, h = data.hospital;

  return (
    <div>
      <div className="print:hidden">
        <PageHeader title="Consumption statement" subtitle="All items issued less returns, at sale price" eyebrow="Clinical" crumb={a.ip_number}>
          <Link href="/admissions" className="btn-secondary">Back</Link>
          <Button variant="secondary" icon={Printer} onClick={() => window.print()}>Print</Button>
        </PageHeader>
      </div>
      <div className="hidden text-center print:block">
        <h1 className="text-xl font-bold">{h.name}</h1>
        <p className="text-xs">{[h.address, h.phone, h.email].filter(Boolean).join(" · ")}</p>
        <h2 className="mt-3 border-y py-1 text-base font-semibold uppercase">Patient consumption statement</h2>
      </div>
      <p className="my-4 text-sm"><b>{a.patient_name}</b> · {a.lsm_patient_id} · IP {a.ip_number} · Admitted {day(a.admitted_at)}{a.discharged_at ? ` · Discharged ${day(a.discharged_at)}` : ""}</p>
      {data.unpriced > 0 && <Alert kind="warn" className="mb-3">{data.unpriced} line{data.unpriced === 1 ? " has" : "s have"} no sale rate and {data.unpriced === 1 ? "is" : "are"} not in the total.</Alert>}
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Date</th><th>Bill</th><th>Item</th><th>Batch</th><th className="text-right">Issued</th><th className="text-right">Returned</th><th className="text-right">Charged</th><th className="text-right">Rate</th><th className="text-right">Amount</th></tr></thead>
          <tbody>
            {(data.items as Data[]).map((x, i) => <tr key={i}><td>{day(x.issue_date)}</td><td>{x.issue_no}</td><td>{x.product_name}</td><td>{x.batch_no || "—"}</td>
              <td className="text-right">{Number(x.issued)}</td><td className="text-right">{Number(x.returned) || "—"}</td><td className="text-right">{Number(x.charged)} {x.unit_name}</td>
              <td className="text-right">{money(x.sale_rate)}</td><td className="text-right">{money(x.amount)}</td></tr>)}
            {!data.items.length && <EmptyRow cols={9} />}
          </tbody>
        </table>
      </TableWrap>
      <p className="mt-3 text-right text-base font-semibold text-ink">Total {money(data.total)}</p>
    </div>
  );
}
