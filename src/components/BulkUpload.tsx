"use client";
import { useRef, useState } from "react";
import { Download, Upload } from "lucide-react";
import { apiRaw } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { Alert, Button, Modal } from "@/components/ui";

type Result = { rows: number; created: number; error_count: number; errors: { row: number; message: string }[]; id?: number; entry_no?: string };

/** "Template" and "Upload" buttons for a master screen or for stock in. */
export default function BulkUpload({ kind, onDone }: { kind: string; onDone: (r: Result) => void }) {
  const toast = useToast();
  const input = useRef<HTMLInputElement>(null);
  const [busy, setBusy] = useState(false);
  const [result, setResult] = useState<Result | null>(null);
  const [err, setErr] = useState("");

  const download = async () => {
    try {
      const blob = await (await apiRaw(`/bulk/${kind}/template`)).blob();
      const a = document.createElement("a");
      a.href = URL.createObjectURL(blob); a.download = `${kind}-template.xlsx`; a.click();
      URL.revokeObjectURL(a.href);
    } catch (x) { setErr((x as Error).message); }
  };
  const upload = async (file: File) => {
    setBusy(true);
    const body = new FormData(); body.append("file", file);
    try {
      const r: Result = await (await apiRaw(`/bulk/${kind}`, { method: "POST", body })).json();
      if (r.error_count) setResult(r);
      else {
        const count = `${r.created} ${r.entry_no ? "item" : "record"}${r.created === 1 ? "" : "s"} uploaded`;
        toast(r.entry_no ? `${count} to draft ${r.entry_no}. Finalize it to add the stock.` : count);
        onDone(r);
      }
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };
  const close = () => { setResult(null); setErr(""); };

  return (
    <>
      <Button variant="secondary" icon={Download} onClick={download}>Template</Button>
      <Button variant="secondary" icon={Upload} loading={busy} onClick={() => input.current?.click()}>Upload Excel / CSV</Button>
      <input ref={input} type="file" accept=".xlsx,.csv" hidden onChange={(e) => { const f = e.target.files?.[0]; e.target.value = ""; if (f) upload(f); }} />
      <Modal open={!!result || !!err} onClose={close} title="Nothing was uploaded" className="!max-w-xl"
        subtitle={result ? `${result.error_count} of ${result.rows} rows have errors. Correct them and upload the file again.` : undefined}
        footer={<Button variant="secondary" onClick={close}>Close</Button>}>
        {err && <Alert>{err}</Alert>}
        {result && <ul className="divide-y divide-brand-100 text-sm">
          {result.errors.map((e) => <li key={e.row} className="flex gap-3 py-2"><span className="w-16 shrink-0 font-semibold">Row {e.row}</span><span>{e.message}</span></li>)}
        </ul>}
      </Modal>
    </>
  );
}
