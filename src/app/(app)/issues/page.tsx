"use client";
import { Suspense, useEffect, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { Eye, List, Plus, Stethoscope } from "lucide-react";
import { api } from "@/lib/api";
import { pct } from "@/lib/price";
import { Alert, Button, Drawer, EmptyRow, IconButton, PageHeader, Pager, SearchBox, TableWrap, Tabs } from "@/components/ui";
import { useList } from "@/lib/useList";
import { useAuth } from "@/components/AuthProvider";
import OpdPrescriptionList from "@/components/opd/OpdPrescriptionList";
import { dmy, rupees } from "@/lib/format";

type Data = Record<string, any>;

export default function Page() {
  return <Suspense><Issues /></Suspense>; // the address is read with useSearchParams
}

function Issues() {
  const opdRights = useAuth().opd.OPD_ISSUE;
  const tab = useSearchParams().get("tab") === "opd" && opdRights?.view ? "opd" : "all";
  const router = useRouter();
  const [rows, setRows] = useState<Data[] | null>(null);
  const [issue, setIssue] = useState<Data | null>(null);
  const [err, setErr] = useState("");
  useEffect(() => { api("/issues").then(setRows).catch((e) => setErr(e.message)); }, []);

  const view = async (id: number) => { try { setIssue(await api(`/issues/${id}`)); } catch (x) { setErr((x as Error).message); } };
  const { q, search, shown, pager } = useList(rows, (r) => [r.issue_no, r.patient_name, r.lsm_patient_id, r.hospital_uhid, r.mobile, dmy(r.issue_date)].join(" "));

  return (
    <div>
      <PageHeader title="Issue Items" subtitle="Medicines and instruments issued to patients" eyebrow="Inventory">
        <Button icon={Plus} onClick={() => router.push("/issues/new")}>New issue</Button>
      </PageHeader>
      {err && <Alert className="mb-4">{err}</Alert>}
      {opdRights?.view && <Tabs className="mb-4" value={tab} onChange={(k) => router.replace(k === "opd" ? "/issues?tab=opd" : "/issues")}
        tabs={[{ key: "all", label: "All issues", icon: List }, { key: "opd", label: "OPD prescriptions", icon: Stethoscope }]} />}
      {tab === "opd" ? <OpdPrescriptionList canIssue={!!opdRights?.add} /> : <>
      <SearchBox value={q} onChange={search} placeholder="Search issue or patient…" />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Issue no</th><th>Date</th><th>Patient</th><th>UHID</th><th>IP number / OPD visit</th><th>Items</th><th className="w-28 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={r.id}>
                <td className="font-semibold text-brand-700">{r.issue_no}</td><td>{dmy(r.issue_date)}</td><td>{r.patient_name}</td><td>{r.hospital_uhid}</td><td>{r.ip_number ?? (r.opd_visit_no ? `OPD ${r.opd_visit_no}` : "—")}</td><td>{r.items_count}</td>
                <td className="text-right"><IconButton icon={Eye} label="View" onClick={() => view(r.id)} /></td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={7} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager {...pager} />
      </>}

      <Drawer open={!!issue} onClose={() => setIssue(null)} title={issue?.issue_no ?? ""}
        subtitle={issue ? `${dmy(issue.issue_date)} · ${issue.patient_name} · UHID ${issue.hospital_uhid ?? "—"}${issue.ip_number ? ` · IP ${issue.ip_number}` : ""}${issue.opd_visit_no ? ` · OPD ${issue.opd_visit_no}` : ""}` : ""}
        footer={<Button variant="secondary" onClick={() => setIssue(null)}>Close</Button>}>
        {issue && <>
          <TableWrap>
            <table className="tbl">
              <thead><tr><th>Product</th><th>Batch</th><th>Expiry</th><th className="text-right">Quantity</th><th className="text-right">Unit price</th><th className="text-right">Discount</th><th className="text-right">GST</th><th className="text-right">Net amount</th></tr></thead>
              <tbody>{issue.items.map((i: Data) => (
                <tr key={i.id}><td>{i.product_name}</td><td>{i.batch_no || "—"}</td><td>{dmy(i.expiry_date)}</td><td className="text-right">{Number(i.quantity)} {i.unit_name}</td>
                  <td className="text-right">{rupees(i.sale_rate)}</td>
                  <td className="text-right">{i.discount_percent == null ? "—" : `${pct(i.discount_percent)}%`}</td>
                  <td className="text-right">{i.gst_amount == null ? "—" : `${rupees(i.gst_amount)} (${Number(i.gst_rate)}% ${i.gst_inclusive ? "incl." : "extra"})`}</td>
                  <td className="text-right font-semibold">{rupees(i.net_amount)}</td></tr>))}</tbody>
            </table>
          </TableWrap>
          {issue.items.some((i: Data) => i.net_amount != null) && <p className="text-right text-sm font-semibold text-ink">
            Total {rupees(issue.items.reduce((s: number, i: Data) => s + Number(i.net_amount ?? 0), 0))}</p>}
          {issue.remarks && <p className="text-sm text-slate-500">{issue.remarks}</p>}
        </>}
      </Drawer>
    </div>
  );
}
