"use client";
import { useEffect, useState } from "react";
import { api, plainError } from "@/lib/api";
import { useAuth } from "@/components/AuthProvider";
import { useToast } from "@/components/Toast";
import SearchSelect, { type Choice } from "@/components/SearchSelect";
import { Alert, Badge, Button, Modal, TextareaField } from "@/components/ui";
import { dateTime } from "@/lib/format";
import { TEST_ORDER_TONE } from "@/config/constants";

export type TestOrder = { id: number; test_id: number; name: string; test_type: string; status: string; cancel_reason: string | null; created_at: string };
type Test = { id: number; name: string; test_type: string; is_active: boolean };

/** The tests of one visit. While the consultation is being written the doctor orders and cancels here; orders take effect at once. */
export default function TestOrders({ visitId, patient, orders, canOrder, onChange, onPicked }: {
  visitId: number; patient: string; orders: TestOrder[]; canOrder: boolean; onChange: (orders: TestOrder[]) => void; onPicked: (picked: boolean) => void;
}) {
  const rights = useAuth().opd.TEST_ORDERS;
  const toast = useToast();
  const adding = canOrder && !!rights?.add;
  const [tests, setTests] = useState<Test[] | null>(null);
  const [loadErr, setLoadErr] = useState("");
  const [pick, setPick] = useState<Choice | null>(null);
  const [cancelling, setCancelling] = useState<{ of: TestOrder; reason: string } | null>(null);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [tries, setTries] = useState(0);

  useEffect(() => {
    if (adding) api<Test[]>("/tests").then((t) => { setTests(t); setLoadErr(""); }).catch((e) => setLoadErr(plainError(e, "The test list could not be loaded.")));
  }, [adding, tries]);

  const choose = (c: Choice | null) => { setErr(""); setPick(c); onPicked(!!c); };
  const order = async () => {
    if (!pick || busy) return;
    setBusy(true); setErr("");
    try {
      onChange(await api<TestOrder[]>(`/opd/visits/${visitId}/test-orders`, { method: "POST", body: { test_id: pick.id } }));
      choose(null); // the new line in the list is the confirmation; a message would cover the allergy banner
    } catch (x) { setErr(plainError(x, "The test could not be ordered. Try again.")); }
    setBusy(false);
  };
  const cancel = async (e: React.FormEvent) => {
    e.preventDefault(); e.stopPropagation(); // React passes a dialog's submit on to the consultation form
    if (!cancelling || busy) return;
    setBusy(true); setErr("");
    try {
      onChange(await api<TestOrder[]>(`/test-orders/${cancelling.of.id}/cancel`, { method: "POST", body: { reason: cancelling.reason } }));
      toast("Test cancelled"); setCancelling(null);
    } catch (x) { setErr(plainError(x, "The test could not be cancelled. Try again.")); }
    setBusy(false);
  };

  const ordered = new Set(orders.filter((o) => o.status === "Ordered").map((o) => o.test_id));
  const options = (tests ?? []).filter((t) => t.is_active && !ordered.has(t.id)).map((t) => ({ id: t.id, label: t.name, sub: t.test_type }));

  return (
    <section aria-label="Tests" className="space-y-2">
      <h2 className="text-sm font-semibold text-ink">Tests</h2>
      {orders.length ? (
        <ul className="divide-y divide-brand-100">{orders.map((o) => (
          <li key={o.id} className="flex flex-wrap items-center gap-x-3 gap-y-1 py-2">
            <div className="min-w-0 flex-1">
              <div className={`break-words text-sm ${o.status === "Cancelled" ? "text-slate-500 line-through" : "font-medium text-ink"}`}>{o.name}</div>
              <div className="text-xs text-slate-500">{o.test_type} · ordered {dateTime(o.created_at)}{o.cancel_reason && ` · cancelled: ${o.cancel_reason}`}</div>
            </div>
            <Badge tone={TEST_ORDER_TONE[o.status]}>{o.status}</Badge>
            {canOrder && rights?.edit && o.status === "Ordered" && <Button variant="secondary" size="sm" aria-label={`Cancel ${o.name}`} onClick={() => { setErr(""); setCancelling({ of: o, reason: "" }); }}>Cancel</Button>}
          </li>))}
        </ul>
      ) : <p className="text-sm text-slate-500">{adding ? "None ordered yet. Choose one below." : "No tests were ordered."}</p>}

      {adding && (loadErr ? <Alert>{loadErr} <button type="button" className="touch ml-2 font-semibold underline" onClick={() => setTries((n) => n + 1)}>Try again</button></Alert>
        : tests && !tests.some((t) => t.is_active) ? <p className="text-sm text-slate-500">The test list is empty. Ask the administrator to add tests.</p>
        : <div className="flex flex-wrap items-end gap-3">
            <div className="min-w-56 flex-1"><SearchSelect label="Add a test" required={false} placeholder="Type a test name" value={pick} options={options} onSelect={choose} /></div>
            <Button variant="secondary" loading={busy && !cancelling} disabled={!pick} onClick={order}>Order test</Button>
          </div>)}
      {err && !cancelling && <Alert>{err}</Alert>}

      <Modal open={!!cancelling} onClose={() => { if (!cancelling?.reason) setCancelling(null); }} title="Cancel this test?"
        footer={<><Button variant="secondary" onClick={() => setCancelling(null)}>Keep the test</Button><Button type="submit" form="cancel-test" variant="danger" loading={busy}>Cancel test</Button></>}>
        {/* outside the consultation form: the modal is rendered at the end of the page */}
        {cancelling && <form id="cancel-test" onSubmit={cancel} className="space-y-3">
          <p className="text-sm text-slate-600"><b>{cancelling.of.name}</b> will be cancelled for {patient}. This cannot be undone; you can order it again.</p>
          <TextareaField label="Reason" req autoFocus minLength={2} maxLength={300} value={cancelling.reason} onChange={(e) => setCancelling({ ...cancelling, reason: e.target.value })} />
          {err && <Alert>{err}</Alert>}
        </form>}
      </Modal>
    </section>
  );
}
