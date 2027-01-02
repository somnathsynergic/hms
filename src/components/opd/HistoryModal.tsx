"use client";
import { useEffect, useState } from "react";
import { api, plainError } from "@/lib/api";
import { Alert, Button, Modal, Skeleton } from "@/components/ui";
import { clock, dateTime, dmy } from "@/lib/format";
import type { Booking } from "./types";

type History = { created_by: string; created_at: string; changes: { id: number; field: string; old_value: string; new_value: string; reason: string | null; changed_by: string; changed_at: string }[] };

const LABEL: Record<string, string> = { appointment_date: "Date", start_time: "Time", doctor_id: "Doctor", status: "Status" };
const shown = (field: string, v: string) => (field === "appointment_date" ? dmy(v) : field === "start_time" ? clock(v) : v);

/** What happened to one booking. Mount it to open it. */
export default function HistoryModal({ booking, onClose }: { booking: Booking; onClose: () => void }) {
  const [data, setData] = useState<History | null>(null);
  const [err, setErr] = useState("");
  useEffect(() => { api<History>(`/appointments/${booking.id}/history`).then(setData).catch((e) => setErr(plainError(e, "The history could not be loaded. Close this and try again."))); }, [booking.id]);
  return (
    <Modal open onClose={onClose} title="Booking history" subtitle={booking.patient_name} footer={<Button autoFocus onClick={onClose}>Close</Button>}>
      {err ? <Alert>{err}</Alert> : !data ? <Skeleton className="!h-16" /> : (
        <ul className="max-h-[50vh] divide-y divide-brand-100 overflow-y-auto text-sm">
          <li className="py-2"><span className="font-semibold text-ink">Booked</span><div className="text-xs text-slate-500">{dateTime(data.created_at)}{data.created_by && ` by ${data.created_by}`}</div></li>
          {data.changes.map((c) => (
            <li key={c.id} className="py-2">
              <span className="font-semibold text-ink">{LABEL[c.field] ?? c.field}</span>: {shown(c.field, c.old_value)} → {shown(c.field, c.new_value)}
              {c.reason && <div className="text-slate-600">Reason: {c.reason}</div>}
              <div className="text-xs text-slate-500">{dateTime(c.changed_at)} by {c.changed_by}</div>
            </li>))}
        </ul>)}
    </Modal>
  );
}
