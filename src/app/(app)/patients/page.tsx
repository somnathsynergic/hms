"use client";
import { useEffect, useState } from "react";
import Link from "next/link";
import { Eye, UserPlus, Zap } from "lucide-react";
import { api } from "@/lib/api";
import { Alert, Badge, Button, EmptyRow, InputField, Modal, PageHeader, Pager, SearchBox, SelectField, TableWrap } from "@/components/ui";

export default function Patients() {
  const [q, setQ] = useState("");
  const [rows, setRows] = useState<any[] | null>(null);
  const [err, setErr] = useState("");
  const [quick, setQuick] = useState<any>(null);
  const [busy, setBusy] = useState(false);
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);
  useEffect(() => {
    const t = setTimeout(() => api(`/patients?q=${encodeURIComponent(q)}`).then(setRows).catch((e) => setErr(e.message)), 250);
    return () => clearTimeout(t);
  }, [q]);
  const saveQuick = async (e: React.FormEvent) => {
    e.preventDefault(); setBusy(true); setErr("");
    try {
      const p = await api("/patients/quick", { method: "POST", body: { ...quick, age_years: Number(quick.age_years), mobile: quick.mobile || null, hospital_uhid: quick.hospital_uhid || null } });
      location.href = `/patients/${p.id}`;
    } catch (x) { setErr((x as Error).message); setBusy(false); }
  };
  const sq = (k: string, v: string) => setQuick({ ...quick, [k]: v });
  return (
    <div>
      <PageHeader title="Patients" subtitle="Search, register and manage patient records" eyebrow="Clinical">
        <Button variant="secondary" icon={Zap} onClick={() => { setErr(""); setQuick({ hospital_uhid: "", first_name: "Unknown", gender: "Male", age_years: "", mobile: "" }); }}>Quick register</Button>
        <Link href="/patients/new" className="btn-primary"><UserPlus className="size-4" />Register patient</Link>
      </PageHeader>
      {!quick && err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder="Name, mobile, UHID, patient ID or ID number" />
      <TableWrap>
        <table className="tbl">
          <thead><tr>{["LSM ID", "UHID", "Patient", "Gender", "Age", "Mobile", "Registered", "Status"].map((h) => <th key={h}>{h}</th>)}<th className="w-20 text-right">Action</th></tr></thead>
          <tbody>
            {(rows ?? []).slice((page - 1) * size, page * size).map((p) => (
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
      <Pager total={rows?.length ?? 0} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Modal open={!!quick} onClose={() => setQuick(null)} as="form" onSubmit={saveQuick} title="Quick register" subtitle="Emergency patient — complete the record later."
        footer={<><Button variant="secondary" onClick={() => setQuick(null)}>Cancel</Button><Button type="submit" loading={busy}>Save</Button></>}>
        {quick && <>
          <InputField label="Hospital UHID (optional)" value={quick.hospital_uhid} onChange={(e) => sq("hospital_uhid", e.target.value)} />
          <InputField label="Name" value={quick.first_name} onChange={(e) => sq("first_name", e.target.value)} />
          <div className="grid grid-cols-2 gap-4">
            <SelectField label="Gender" req value={quick.gender} onChange={(e) => sq("gender", e.target.value)}><option>Male</option><option>Female</option><option>Transgender</option></SelectField>
            <InputField label="Approx. age (yrs)" req type="number" min={0} value={quick.age_years} onChange={(e) => sq("age_years", e.target.value)} /></div>
          <InputField label="Mobile (optional)" maxLength={10} pattern="\d{10}" title="10 digits" inputMode="numeric" value={quick.mobile} onChange={(e) => sq("mobile", e.target.value)} />
          {err && <Alert>{err}</Alert>}</>}
      </Modal>
    </div>
  );
}
