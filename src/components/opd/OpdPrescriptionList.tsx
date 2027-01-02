"use client";
import { useCallback, useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import { api, plainError } from "@/lib/api";
import AllergyBanner from "@/components/AllergyBanner";
import type { Prescription } from "@/components/opd/OpdPrescription";
import { Alert, Badge, Button, EmptyRow, InputField, TableWrap } from "@/components/ui";
import { useLive } from "@/lib/useLive";
import { today } from "@/lib/format";

/** The signed prescriptions of one day, for the pharmacy. Refreshes by itself. */
export default function OpdPrescriptionList({ canIssue }: { canIssue: boolean }) {
  const router = useRouter();
  const [date, setDate] = useState(today());
  const [list, setList] = useState<{ date: string; rows: Prescription[] } | null>(null);
  const [err, setErr] = useState("");
  const latest = useRef(0);

  const load = useCallback(() => {
    const n = ++latest.current;
    return api<Prescription[]>(`/opd/prescriptions?date=${date}`)
      .then((rows) => { if (n === latest.current) { setList({ date, rows }); setErr(""); } })
      .catch((e) => { if (n === latest.current) setErr(plainError(e, "The prescriptions could not be loaded.")); });
  }, [date]);
  useEffect(() => { load(); }, [load]);
  useLive(load, true);

  const rows = list?.date === date ? list.rows : null;
  return (
    <div>
      <InputField label="Signed on" type="date" className="mb-4 max-w-56" max={today()} value={date} onChange={(e) => { if (e.target.value) setDate(e.target.value); }} />
      {err && <Alert className="mb-4">{err} <button type="button" className="touch ml-2 font-semibold underline" onClick={() => { setErr(""); load(); }}>Try again</button></Alert>}
      <TableWrap>
        <table className="tbl min-w-[40rem]">
          <thead><tr><th>Patient</th><th>Doctor</th><th>Medicines</th><th>Issued</th>{canIssue && <th>Action</th>}</tr></thead>
          <tbody>
            {rows?.map((r) => (
              <tr key={r.visit_id}>
                <td><div className="font-semibold text-ink">{r.patient_name}</div>
                  <div className="text-xs text-slate-500">{[r.hospital_uhid ?? r.lsm_patient_id, r.visit_no, `Token ${r.token_no}`].join(" · ")}</div>
                  {r.known_allergies === "Yes" && <AllergyBanner brief allergies={r.allergy_details} className="mt-1 !py-1 text-xs" />}</td>
                <td>{r.doctor_name}</td>
                <td className="text-sm">{r.items.map((i) => i.name).join(", ")}</td>
                <td>{r.issue_numbers.length ? <><Badge tone={r.items.every((i) => i.issued > 0) ? "green" : "amber"}>{r.items.every((i) => i.issued > 0) ? "Issued" : "Part issued"}</Badge><div className="mt-1 text-xs text-slate-500">{r.issue_numbers.join(", ")}</div></> : <Badge tone="slate">Not issued</Badge>}</td>
                {canIssue && <td><Button size="sm" variant={r.issue_numbers.length ? "secondary" : "primary"} aria-label={`Issue to ${r.patient_name}`} onClick={() => router.push(`/issues/new?opd_visit=${r.visit_id}`)}>Issue</Button></td>}
              </tr>))}
            {!rows?.length && <EmptyRow cols={canIssue ? 5 : 4} loading={!rows && !err}>{err ? "Nothing to show." : "No signed prescriptions on this day. They appear here when a doctor signs."}</EmptyRow>}
          </tbody>
        </table>
      </TableWrap>
    </div>
  );
}
