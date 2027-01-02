import { Button, Modal } from "@/components/ui";

/** "Are you sure?" before something that cannot be undone. `children` says what will happen. */
export default function ConfirmModal({ open, onClose, onConfirm, title, confirmLabel = "Confirm", cancelLabel = "Back", danger, busy, children }: {
  open: boolean; onClose: () => void; onConfirm: () => void; title: string; confirmLabel?: string; cancelLabel?: string; danger?: boolean; busy?: boolean; children: React.ReactNode;
}) {
  return (
    <Modal open={open} onClose={onClose} title={title}
      footer={<><Button variant="secondary" onClick={onClose}>{cancelLabel}</Button><Button variant={danger ? "danger" : "primary"} loading={busy} onClick={onConfirm}>{confirmLabel}</Button></>}>
      <p className="text-sm text-slate-600">{children}</p>
    </Modal>
  );
}
