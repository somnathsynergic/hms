"use client";
import { useEffect, useState } from "react";
import { api, ApiError, plainError } from "@/lib/api";
import { useAuth } from "@/components/AuthProvider";
import { useToast } from "@/components/Toast";
import MedicineFields, { bodyOf, choiceOf, emptyLine, missing, started, useWarnings, type Line, type Medicine } from "@/components/opd/MedicineFields";
import { Alert, Badge, Button, Drawer, TextareaField } from "@/components/ui";
import { FREQUENCIES } from "@/config/constants";

export type Item = {
  id: number; product_id: number; name: string; generic_name: string | null; strength: string | null; dose: string; route: string; frequency: string;
  duration_days: number | null; instructions: string | null; warning_reason: string | null; status: string; stop_reason: string | null;
};

/** "1 tablet · Oral · Twice a day · 5 days · After food" */
export const directions = (i: Item) => [i.dose, i.route, i.frequency, i.duration_days && `${i.duration_days} day${i.duration_days > 1 ? "s" : ""}`, i.instructions].filter(Boolean).join(" · ");

type Dialog = { mode: "edit" | "change" | "stop"; item: Item; line: Line; reason: string };

/** The medicines of one visit. While the consultation is being written lines are added, edited and removed;
 *  after signing a line can only be changed or stopped, with a reason. */
export default function Medicines({ visitId, patient, items, writing, signed, onChange, onStarted }: {
  visitId: number; patient: string; items: Item[]; writing: boolean; signed: boolean; onChange: (items: Item[]) => void; onStarted: (started: boolean) => void;
}) {
  const rights = useAuth().opd.PRESCRIPTION;
  const toast = useToast();
  const adding = writing && !!rights?.add;
  const changing = signed && !!rights?.add && !!rights.edit;
  const [medicines, setMedicines] = useState<Medicine[] | null>(null);
  const [loadErr, setLoadErr] = useState("");
  const [tries, setTries] = useState(0);
  const [line, setLine] = useState<Line>(emptyLine);
  const [dialog, setDialog] = useState<Dialog | null>(null);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState("");
  const [again, setAgain] = useState(0); // the warnings are asked again after every change to the list

  const needed = adding || changing;
  useEffect(() => {
    if (needed) api<(Omit<Medicine, "dosage_form" | "route" | "strength" | "generic_name"> & { product_type: string; attributes: Record<string, string> })[]>("/products")
      .then((p) => { setMedicines(p.filter((x) => x.product_type === "medicine").map((x) => ({ id: x.id, name: x.name, is_active: x.is_active, generic_name: x.attributes.generic_name ?? null, strength: x.attributes.strength ?? null, dosage_form: x.attributes.dosage_form ?? "", route: x.attributes.route ?? "" }))); setLoadErr(""); })
      .catch((e) => setLoadErr(plainError(e, "The medicine list could not be loaded.")));
  }, [needed, tries]);

  const add = useWarnings(visitId, line.product?.id, undefined, again);
  const dlg = useWarnings(visitId, dialog && dialog.mode !== "stop" ? dialog.line.product?.id : undefined, dialog?.item.id, again);

  const setEntry = (l: Line) => { setErr(""); setLine(l); onStarted(started(l)); };
  const done = (list: Item[], message: string) => { onChange(list); setAgain((n) => n + 1); toast(message); };
  const send = async (what: string, call: () => Promise<void>) => {
    if (busy) return;
    setBusy(what); setErr("");
    try { await call(); }
    catch (x) { setErr(plainError(x, "This could not be saved. What you typed is still here. Try again.")); if (x instanceof ApiError && x.status < 500) setAgain((n) => n + 1); }
    setBusy("");
  };
  const addLine = () => {
    const m = missing(line, add.check);
    if (m) { setErr(m); return; }
    send("add", async () => {
      onChange(await api<Item[]>(`/opd/visits/${visitId}/prescription-items`, { method: "POST", body: bodyOf(line) }));
      setAgain((n) => n + 1); setLine(emptyLine); onStarted(false); // the new line in the list is the confirmation
    });
  };
  const remove = (i: Item) => send(`remove${i.id}`, async () => done(await api<Item[]>(`/prescription-items/${i.id}`, { method: "DELETE" }), `Removed: ${i.name}`));
  const open = (mode: Dialog["mode"], i: Item) => {
    const typed = !(FREQUENCIES as readonly string[]).includes(i.frequency);
    const m = medicines?.find((x) => x.id === i.product_id);
    setErr("");
    setDialog({ mode, item: i, reason: "", line: { product: m ? choiceOf(m) : { id: i.product_id, label: i.name }, dose: i.dose, route: i.route, frequency: typed ? "Other" : i.frequency, other: typed ? i.frequency : "", duration_days: i.duration_days?.toString() ?? "", instructions: i.instructions ?? "", warning_reason: i.warning_reason ?? "" } });
  };
  const submit = (e: React.FormEvent) => {
    e.preventDefault(); e.stopPropagation(); // React passes a drawer's submit on to the consultation form
    if (!dialog) return;
    const m = dialog.mode === "stop" ? "" : missing(dialog.line, dlg.check);
    if (m) { setErr(m); return; }
    send("dialog", async () => {
      const { mode, item, reason } = dialog;
      const list = mode === "edit" ? await api<Item[]>(`/prescription-items/${item.id}`, { method: "PUT", body: bodyOf(dialog.line) })
        : await api<Item[]>(`/prescription-items/${item.id}/stop`, { method: "POST", body: { reason, replacement: mode === "change" ? bodyOf(dialog.line) : null } });
      done(list, mode === "edit" ? "Medicine updated" : mode === "change" ? "Medicine changed" : "Medicine stopped");
      setDialog(null);
    });
  };
  /** Enter adds the line and must not submit the consultation form around it. The medicine list takes its own Enter. */
  const enter = (e: React.KeyboardEvent) => {
    const el = e.target as HTMLElement;
    if (e.key !== "Enter" || !el.matches("input, select") || el.matches("[role=combobox]")) return;
    e.preventDefault(); addLine();
  };

  const title = { edit: "Edit medicine", change: "Change medicine", stop: "Stop this medicine?" };
  return (
    <section aria-label="Medicines" className="space-y-3">
      <h2 className="text-sm font-semibold text-ink">Medicines</h2>
      {items.length ? (
        <ul className="divide-y divide-brand-100">{items.map((i) => (
          <li key={i.id} className="flex flex-wrap items-center gap-x-3 gap-y-2 py-2">
            <div className="min-w-48 flex-1">
              <div className={`break-words text-sm ${i.status === "Stopped" ? "text-slate-500 line-through" : "font-medium text-ink"}`}>{i.name}{i.strength ? ` ${i.strength}` : ""}</div>
              <div className="break-words text-xs text-slate-600">{directions(i)}</div>
              {i.warning_reason && <div className="text-xs font-medium text-red-700">Given despite a warning: {i.warning_reason}</div>}
              {i.stop_reason && <div className="text-xs text-slate-500">Stopped: {i.stop_reason}</div>}
            </div>
            {i.status === "Stopped" && <Badge tone="slate">Stopped</Badge>}
            {writing && rights?.edit && <span className="flex gap-2">
              <Button variant="secondary" size="sm" disabled={!medicines} aria-label={`Edit ${i.name}`} onClick={() => open("edit", i)}>Edit</Button>
              <Button variant="ghost" size="sm" loading={busy === `remove${i.id}`} aria-label={`Remove ${i.name}`} onClick={() => remove(i)}>Remove</Button></span>}
            {changing && i.status === "Active" && <span className="flex gap-2">
              <Button variant="secondary" size="sm" disabled={!medicines} aria-label={`Change ${i.name}`} onClick={() => open("change", i)}>Change</Button>
              <Button variant="ghost" size="sm" aria-label={`Stop ${i.name}`} onClick={() => open("stop", i)}>Stop</Button></span>}
          </li>))}
        </ul>
      ) : <p className="text-sm text-slate-500">{adding ? "None yet. Add one below." : "No medicines were prescribed."}</p>}

      {needed && loadErr && <Alert>{loadErr} <button type="button" className="touch ml-2 font-semibold underline" onClick={() => setTries((n) => n + 1)}>Try again</button></Alert>}
      {adding && medicines && (!medicines.some((m) => m.is_active) ? <p className="text-sm text-slate-500">There are no medicines in the product list. Ask the pharmacy to add them.</p>
        : <div className="space-y-3 rounded-2xl p-4 ring-1 ring-brand-100" onKeyDown={enter}>
            <MedicineFields line={line} medicines={medicines} onChange={setEntry} check={add.check} checkError={add.error} />
            <div className="flex flex-wrap gap-2">
              <Button variant="secondary" loading={busy === "add"} disabled={!line.product} onClick={addLine}>Add medicine</Button>
              {started(line) && <Button variant="ghost" onClick={() => setEntry(emptyLine)}>Clear</Button>}
            </div>
          </div>)}
      {err && !dialog && <Alert>{err}</Alert>}

      <Drawer open={!!dialog} onClose={() => setDialog(null)} title={dialog ? title[dialog.mode] : ""}
        footer={<><Button variant="secondary" onClick={() => setDialog(null)}>Back</Button><Button type="submit" form="medicine-dialog" variant={dialog?.mode === "stop" ? "danger" : "primary"} loading={busy === "dialog"}>{dialog?.mode === "stop" ? "Stop medicine" : "Save"}</Button></>}>
        {dialog && <form id="medicine-dialog" onSubmit={submit} className="space-y-4">
          {dialog.mode !== "edit" && <p className="text-sm text-slate-600"><b>{dialog.item.name}</b> ({directions(dialog.item)}) will be marked as stopped for {patient}{dialog.mode === "change" ? " and the line below added in its place" : ""}. This cannot be undone.</p>}
          {dialog.mode !== "stop" && <MedicineFields line={dialog.line} medicines={medicines ?? []} onChange={(l) => { setErr(""); setDialog({ ...dialog, line: l }); }} check={dlg.check} checkError={dlg.error} />}
          {dialog.mode !== "edit" && <TextareaField label={dialog.mode === "stop" ? "Reason for stopping" : "Reason for the change"} req autoFocus={dialog.mode === "stop"} minLength={2} maxLength={300} value={dialog.reason} onChange={(e) => setDialog({ ...dialog, reason: e.target.value })} />}
          {err && <Alert>{err}</Alert>}
        </form>}
      </Drawer>
    </section>
  );
}
