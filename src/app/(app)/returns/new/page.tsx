"use client";
import { useCallback, useState } from "react";
import { useRouter } from "next/navigation";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import type { Choice } from "@/components/SearchSelect";
import PatientSearch from "@/components/PatientSearch";
import { Alert, Button, Modal, PageHeader, SelectField, TableWrap, TextareaField } from "@/components/ui";

type Data = Record<string, any>;
const day = (v?: string) => (v ? v.split("-").reverse().join("-") : "—");

export default function Page() {
  const router = useRouter();
  const toast = useToast();
  const [patient, setPatient] = useState<Choice | null>(null);
  const [bills, setBills] = useState<Data[] | null>(null);
  const [billId, setBillId] = useState("");
  const [items, setItems] = useState<Data[]>([]);
  const [qty, setQty] = useState<Record<number, string>>({});
  const [remarks, setRemarks] = useState("");
  const [cond, setCond] = useState<Record<number, string>>({});
  const [why, setWhy] = useState<Record<number, string>>({});
  const [confirm, setConfirm] = useState(false);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const fail = useCallback((m: string) => setErr(m), []);

  const choosePatient = async (c: Choice | null) => {
    setPatient(c); setBills(null); setBillId(""); setItems([]); setQty({}); setErr("");
    if (c) try { setBills(await api(`/return-bills?patient_id=${c.id}`)); } catch (x) { fail((x as Error).message); }
  };
  const chooseBill = async (id: string) => {
    setBillId(id); setItems([]); setQty({}); setErr("");
    if (id) try { setItems((await api(`/return-bills/${id}`)).items); } catch (x) { fail((x as Error).message); }
  };
  const chosen = items.filter((i) => Number(qty[i.issue_item_id]) > 0);

  const review = (e: React.FormEvent) => {
    e.preventDefault(); setErr("");
    if (!billId) return setErr("Select the patient and the bill");
    if (!chosen.length) return setErr("Enter the quantity returned for at least one item");
    const over = chosen.find((i) => Number(qty[i.issue_item_id]) > Number(i.returnable));
    if (over) return setErr(`${over.product_name}: only ${Number(over.returnable)} can be returned`);
    setConfirm(true);
  };
  const save = async () => {
    setBusy(true); setErr("");
    try {
      const saved = await api("/returns", { method: "POST", body: {
        issue_id: Number(billId), remarks: remarks || null,
        items: chosen.map((i) => ({ issue_item_id: i.issue_item_id, quantity: Number(qty[i.issue_item_id]), condition: cond[i.issue_item_id] ?? "Resaleable", reason: why[i.issue_item_id] || null })),
      } });
      toast(`${saved.return_no} saved`);
      router.push("/returns");
    } catch (x) { setErr((x as Error).message); setBusy(false); setConfirm(false); }
  };

  return (
    <form onSubmit={review}>
      <PageHeader title="New Return" subtitle="Resaleable items go back to stock; damaged or opened ones are written off. An opened item stays on the patient's total." eyebrow="Inventory" crumb="New" />
      <div className="space-y-4">
        <PatientSearch value={patient} onSelect={choosePatient} onError={fail} />
        {patient && bills && <div className="max-w-xl">
          <SelectField label="Bill" req value={billId} disabled={!bills.length} onChange={(e) => chooseBill(e.target.value)}
            hint={bills.length ? undefined : "This patient has no bill with items left to return"}>
            <option value="">Select…</option>{bills.map((b) => <option key={b.id} value={b.id}>{b.issue_no} · {day(b.issue_date)} · {b.items_count} item{b.items_count === 1 ? "" : "s"}</option>)}
          </SelectField>
        </div>}
      </div>

      {!!items.length && <div className="mt-6">
        <TableWrap>
          <table className="tbl">
            <thead><tr><th>Product</th><th>Batch</th><th>Expiry</th><th className="text-right">Issued</th><th className="text-right">Already returned</th><th className="w-36">Return quantity</th><th className="w-48">Condition</th><th className="w-48">Reason</th></tr></thead>
            <tbody>{items.map((i) => (
              <tr key={i.issue_item_id}>
                <td>{i.product_name}</td><td>{i.batch_no || "—"}</td><td>{day(i.expiry_date)}</td>
                <td className="text-right">{Number(i.issued)} {i.unit_name}</td><td className="text-right">{Number(i.returned)}</td>
                <td><input className="input" type="number" aria-label={`Return quantity of ${i.product_name}`} min={0} step="0.001" max={Number(i.returnable)} disabled={!Number(i.returnable)}
                  placeholder={`Up to ${Number(i.returnable)}`} value={qty[i.issue_item_id] ?? ""} onChange={(e) => setQty((q) => ({ ...q, [i.issue_item_id]: e.target.value }))} /></td>
                <td><select className="input" aria-label={`Condition of ${i.product_name}`} value={cond[i.issue_item_id] ?? "Resaleable"} onChange={(e) => setCond((c) => ({ ...c, [i.issue_item_id]: e.target.value }))}>
                  <option>Resaleable</option><option>Damaged</option><option>Opened or unsealed</option></select></td>
                <td><input className="input" aria-label={`Reason for returning ${i.product_name}`} maxLength={300} value={why[i.issue_item_id] ?? ""} onChange={(e) => setWhy((w) => ({ ...w, [i.issue_item_id]: e.target.value }))} /></td>
              </tr>))}</tbody>
          </table>
        </TableWrap>
        <div className="mt-6"><TextareaField label="Remarks" maxLength={2000} value={remarks} onChange={(e) => setRemarks(e.target.value)} /></div>
      </div>}

      {err && <Alert className="mt-4">{err}</Alert>}
      <div className="mt-6 flex justify-end gap-2">
        <Button variant="secondary" onClick={() => router.push("/returns")}>Cancel</Button>
        <Button type="submit">Save return</Button>
      </div>

      <Modal open={confirm} onClose={() => setConfirm(false)} title="Save this return?"
        footer={<><Button variant="secondary" onClick={() => setConfirm(false)}>Back</Button><Button loading={busy} onClick={save}>Confirm</Button></>}>
        <p className="text-sm text-slate-600">{chosen.length} item{chosen.length === 1 ? "" : "s"} from <b>{patient?.label}</b> will be returned. This entry cannot be edited afterwards.</p>
      </Modal>
    </form>
  );
}
