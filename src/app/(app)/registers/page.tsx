"use client";
import { useEffect, useState } from "react";
import { Printer } from "lucide-react";
import { api } from "@/lib/api";
import { useAuth } from "@/components/AuthProvider";
import { Alert, Button, EmptyRow, InputField, PageHeader, SelectField, TableWrap, Tabs } from "@/components/ui";

type Data = Record<string, any>;
const when = (v: string) => new Date(v).toLocaleString("en-IN", { dateStyle: "short", timeStyle: "short" });
const ago = (days: number) => new Date(Date.now() - days * 86400000).toLocaleDateString("en-CA");
const SCHEDULES = [["H1", "Schedule H1"], ["X", "Schedule X"], ["Narcotic", "Narcotics"]];

export default function Page() {
  const { tenant } = useAuth();
  const [tab, setTab] = useState("drugs");
  const [schedule, setSchedule] = useState("H1");
  const [from, setFrom] = useState(ago(30));
  const [to, setTo] = useState(ago(0));
  const [q, setQ] = useState("");
  const [rows, setRows] = useState<Data[] | null>(null);
  const [err, setErr] = useState("");

  useEffect(() => {
    setRows(null); setErr("");
    const url = tab === "drugs" ? `/registers/controlled?schedule=${schedule}&date_from=${from}&date_to=${to}` : `/registers/implants?q=${encodeURIComponent(q)}`;
    let current = true;
    api(url).then((r) => { if (current) setRows(r); }).catch((e) => setErr(e.message));
    return () => { current = false; };
  }, [tab, schedule, from, to, q]);

  return (
    <div>
      <div className="print:hidden">
        <PageHeader title="Registers" subtitle="Controlled drugs and implants" eyebrow="Inventory">
          <Button variant="secondary" icon={Printer} onClick={() => window.print()}>Print</Button>
        </PageHeader>
        <Tabs tabs={[{ key: "drugs", label: "Controlled drugs" }, { key: "implants", label: "Implants" }]} value={tab} onChange={(k) => { setRows(null); setTab(k); }} className="mb-4" />
        {tab === "drugs" ? <div className="mb-4 grid max-w-3xl gap-4 sm:grid-cols-3">
          <SelectField label="Register" value={schedule} onChange={(e) => setSchedule(e.target.value)}>{SCHEDULES.map(([v, l]) => <option key={v} value={v}>{l}</option>)}</SelectField>
          <InputField label="From" type="date" value={from} onChange={(e) => setFrom(e.target.value)} />
          <InputField label="To" type="date" value={to} onChange={(e) => setTo(e.target.value)} />
        </div> : <div className="mb-4 max-w-md"><InputField label="Search serial, batch, product or IP number" value={q} onChange={(e) => setQ(e.target.value)} /></div>}
      </div>
      {err && <Alert className="mb-4">{err}</Alert>}
      <h2 className="mb-2 hidden text-base font-semibold print:block">{tenant?.name} · {tab === "drugs" ? `${SCHEDULES.find((s) => s[0] === schedule)![1]} register, ${from} to ${to}` : "Implant register"}</h2>
      <TableWrap>
        {tab === "drugs" ? <table className="tbl">
          <thead><tr><th>Date</th><th>Document</th><th>Medicine</th><th>Batch</th><th>Patient</th><th>Prescriber</th><th className="text-right">In / out</th><th className="text-right">Balance</th></tr></thead>
          <tbody>
            {(rows ?? []).map((r) => <tr key={r.id}><td>{when(r.created_at)}</td><td>{r.document}</td><td>{r.product_name}</td><td>{r.batch_no || "—"}</td>
              <td>{r.patient_name ? <>{r.patient_name}<span className="block text-xs text-slate-500">{[r.address_line1, r.city].filter(Boolean).join(", ")}</span></> : "—"}</td>
              <td>{r.prescriber ? <>{r.prescriber}<span className="block text-xs text-slate-500">{[r.prescriber_reg, r.prescriber_address].filter(Boolean).join(", ")}</span></> : "—"}</td>
              <td className="text-right">{Number(r.delta) > 0 ? "+" : ""}{Number(r.delta)} {r.unit_name}</td><td className="text-right font-semibold">{Number(r.balance)}</td></tr>)}
            {!rows?.length && <EmptyRow cols={8} loading={!rows && !err} />}
          </tbody>
        </table> : <table className="tbl">
          <thead><tr><th>Date</th><th>Implant</th><th>Serial</th><th>Batch</th><th>Patient</th><th>IP number</th><th>Surgeon</th><th>Returned</th></tr></thead>
          <tbody>
            {(rows ?? []).map((r) => <tr key={r.id}><td>{r.issue_date?.split("-").reverse().join("-")}</td><td>{r.product_name}</td><td className="font-semibold">{r.serial_no}</td><td>{r.batch_no || "—"}</td>
              <td>{r.patient_name}<span className="block text-xs text-slate-500">{r.mobile}</span></td><td>{r.ip_number}</td><td>{r.surgeon}</td><td>{Number(r.returned) ? "Yes" : "No"}</td></tr>)}
            {!rows?.length && <EmptyRow cols={8} loading={!rows && !err} />}
          </tbody>
        </table>}
      </TableWrap>
    </div>
  );
}
