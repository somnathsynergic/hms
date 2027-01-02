"use client";
import { useEffect, useState } from "react";
import Link from "next/link";
import { Eye, UserPlus, Zap } from "lucide-react";
import { api } from "@/lib/api";
import { Alert, Badge, Button, EmptyRow, PageHeader, Pager, SearchBox, TableWrap } from "@/components/ui";
import { useList } from "@/lib/useList";
import QuickRegister from "@/components/QuickRegister";

export default function Patients() {
  const [q, setQ] = useState("");
  const [rows, setRows] = useState<any[] | null>(null);
  const { shown, setPage, pager } = useList(rows);
  const [err, setErr] = useState("");
  const [quick, setQuick] = useState(false);
  useEffect(() => {
    const t = setTimeout(() => api(`/patients?q=${encodeURIComponent(q)}`).then(setRows).catch((e) => setErr(e.message)), 250);
    return () => clearTimeout(t);
  }, [q]);
  return (
    <div>
      <PageHeader title="Patients" subtitle="Search, register and manage patient records" eyebrow="Clinical">
        <Button variant="secondary" icon={Zap} onClick={() => setQuick(true)}>Quick register</Button>
        <Link href="/patients/new" className="btn-primary"><UserPlus className="size-4" />Register patient</Link>
      </PageHeader>
      {err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder="Name, mobile, UHID, patient ID or ID number" />
      <TableWrap>
        <table className="tbl">
          <thead><tr>{["LSM ID", "UHID", "Patient", "Gender", "Age", "Mobile", "Registered", "Status"].map((h) => <th key={h}>{h}</th>)}<th className="w-20 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((p) => (
              <tr key={p.id}>
                <td><Link className="font-semibold text-brand-700 hover:underline" href={`/patients/${p.id}`}>{p.lsm_patient_id}</Link></td>
                <td>{p.hospital_uhid || "—"}</td><td className="font-medium text-slate-900">{p.title} {p.first_name} {p.last_name}</td>
                <td>{p.gender}</td><td>{p.age}</td><td>{p.mobile}</td><td>{p.registration_date}</td>
                <td>{p.incomplete_registration ? <Badge tone="amber">Incomplete</Badge> : <Badge tone="green">{p.patient_status}</Badge>}</td>
                <td className="text-right"><Link href={`/patients/${p.id}`} className="icon-btn" title="View details" aria-label={`View details of ${p.first_name}`}><Eye className="size-4" /></Link></td>
              </tr>))}
            {(!rows || !rows.length) && <EmptyRow cols={9} loading={!rows}>No patients found</EmptyRow>}
          </tbody>
        </table>
      </TableWrap>
      <Pager {...pager} />

      {quick && <QuickRegister onClose={() => setQuick(false)} onSaved={(p) => { location.href = `/patients/${p.id}`; }} />}
    </div>
  );
}
