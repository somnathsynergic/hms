"use client";
import { Button, Modal } from "@/components/ui";
import type { Visit } from "./types";

/** The token, large enough to read out across the desk. Enter or Esc closes it. */
export default function TokenModal({ visit, onClose }: { visit: Visit | null; onClose: () => void }) {
  return (
    <Modal open={!!visit} onClose={onClose} title="Checked in" footer={<Button autoFocus onClick={onClose}>Done</Button>}>
      {visit && <div className="text-center" aria-live="polite">
        <div className="text-sm font-semibold text-slate-500">Token number</div>
        <div className="text-8xl font-bold leading-tight text-brand-700">{visit.token_no}</div>
        <div className="text-lg font-semibold text-ink">{visit.patient_name}</div>
        <div className="text-sm text-slate-600">{visit.doctor_name} · Visit {visit.visit_no}</div>
      </div>}
    </Modal>
  );
}
