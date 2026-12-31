"use client";
import { useCallback, useEffect, useState } from "react";
import { History, Pencil, Play, Plus, Square } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { Alert, Badge, Button, Checkbox, Drawer, EmptyRow, IconButton, InputField, Modal, PageHeader, Pager, SearchBox, SelectField, TableWrap, TextareaField } from "@/components/ui";

type Data = Record<string, any>;
const TONE: Record<string, string> = { Available: "green", "In use": "blue", "Under repair": "amber" };
const when = (v?: string | null) => (v ? new Date(v).toLocaleString("en-IN", { dateStyle: "medium", timeStyle: "short" }) : "—");
const local = () => { const d = new Date(); return new Date(d.getTime() - d.getTimezoneOffset() * 60000).toISOString().slice(0, 16); };

export default function Page() {
  const toast = useToast();
  const [rows, setRows] = useState<Data[] | null>(null);
  const [wards, setWards] = useState<Data[]>([]);
  const [opts, setOpts] = useState<{ admissions: Data[]; rates: Data[] }>({ admissions: [], rates: [] });
  const [form, setForm] = useState<Data | null>(null);
  const [act, setAct] = useState<null | { kind: "allot" | "stop"; row: Data; admission: string; rate: string; at: string; repair: boolean }>(null);
  const [history, setHistory] = useState<null | { row: Data; items: Data[] }>(null);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [q, setQ] = useState("");
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);

  const load = useCallback(async () => {
    const [list, options] = await Promise.all([api("/equipment"), api("/equipment/options")]);
    setRows(list); setOpts(options);
  }, []);
  useEffect(() => { Promise.all([load(), api("/wards").then(setWards)]).catch((e) => setErr(e.message)); }, [load]);

  const run = async (fn: () => Promise<unknown>, done: string) => {
    setErr(""); setBusy(true);
    try { await fn(); toast(done); setForm(null); setAct(null); await load(); } catch (e) { setErr((e as Error).message); } finally { setBusy(false); }
  };
  const save = (e: React.FormEvent) => {
    e.preventDefault(); const f = form!;
    run(() => api(f.id ? `/equipment/${f.id}` : "/equipment", { method: f.id ? "PUT" : "POST", body: {
      name: f.name, serial_no: f.serial_no, ward_id: f.ward_id ? Number(f.ward_id) : null, status: f.status, notes: f.notes || null, is_active: f.is_active } }), "Equipment saved");
  };
  const submit = (e: React.FormEvent) => {
    e.preventDefault(); const a = act!;
    run(() => api(`/equipment/${a.row.id}/${a.kind}`, { method: "POST", body: a.kind === "allot"
      ? { admission_id: Number(a.admission), started_at: a.at, rate_id: a.rate ? Number(a.rate) : null } : { stopped_at: a.at, needs_repair: a.repair } }), a.kind === "allot" ? "Allotted" : "Use stopped");
  };
  const usage = async (row: Data) => { setErr(""); try { setHistory({ row, items: await api(`/equipment/${row.id}/usage`) }); } catch (e) { setErr((e as Error).message); } };
  const begin = (kind: "allot" | "stop", row: Data) => { setErr(""); setAct({ kind, row, admission: "", rate: "", at: local(), repair: false }); };

  const filtered = (rows ?? []).filter((r) => [r.name, r.serial_no, r.ward_name, r.status, r.patient_name, r.ip_number].join(" ").toLowerCase().includes(q.toLowerCase()));

  return (
    <div>
      <PageHeader title="Equipment" subtitle="Where each instrument and monitor is, and who is using it" eyebrow="Inventory">
        <Button icon={Plus} onClick={() => { setErr(""); setForm({ name: "", serial_no: "", ward_id: "", status: "Available", notes: "", is_active: true }); }}>Add equipment</Button>
      </PageHeader>
      {!form && !act && err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder="Search item, serial, ward or patient…" />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Item</th><th>Serial no</th><th>Ward</th><th>Status</th><th>With patient</th><th>Since</th><th className="text-right">Action</th></tr></thead>
          <tbody>
            {filtered.slice((page - 1) * size, page * size).map((r) => (
              <tr key={r.id}><td className="font-semibold text-brand-700">{r.name}</td><td>{r.serial_no}</td><td>{r.ward_name ?? "—"}</td>
                <td><Badge tone={r.is_active ? TONE[r.status] : "slate"}>{r.is_active ? r.status : "Inactive"}</Badge></td>
                <td>{r.use_id ? `${r.patient_name} · IP ${r.ip_number}` : "—"}</td><td>{when(r.started_at)}</td>
                <td className="whitespace-nowrap text-right"><span className="inline-flex gap-1.5">
                  {r.is_active && r.status === "Available" && <IconButton icon={Play} label="Allot to patient" onClick={() => begin("allot", r)} />}
                  {r.use_id && <IconButton icon={Square} label="Stop use" onClick={() => begin("stop", r)} />}
                  <IconButton icon={History} label="Usage history" onClick={() => usage(r)} />
                  <IconButton icon={Pencil} label="Edit" onClick={() => { setErr(""); setForm({ ...r, ward_id: r.ward_id ?? "" }); }} /></span></td></tr>))}
            {(!rows || !filtered.length) && <EmptyRow cols={7} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={filtered.length} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Drawer open={!!form} onClose={() => setForm(null)} title={form?.id ? "Edit equipment" : "Add equipment"} as="form" onSubmit={save}
        footer={<><Button variant="secondary" onClick={() => setForm(null)}>Cancel</Button><Button type="submit" loading={busy}>Save</Button></>}>
        {form && <>
          <InputField label="Item" req maxLength={150} value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} />
          <InputField label="Serial number" req maxLength={80} value={form.serial_no} onChange={(e) => setForm({ ...form, serial_no: e.target.value })} />
          <SelectField label="Ward" value={form.ward_id} onChange={(e) => setForm({ ...form, ward_id: e.target.value })}>
            <option value="">Not in a ward</option>{wards.map((w) => <option key={w.id} value={w.id}>{w.name}</option>)}</SelectField>
          <SelectField label="Status" value={form.status} disabled={!!form.use_id} onChange={(e) => setForm({ ...form, status: e.target.value })}>
            {(form.status === "In use" ? ["In use", "Available", "Under repair"] : ["Available", "Under repair"]).map((s) => <option key={s}>{s}</option>)}</SelectField>
          <TextareaField label="Notes" value={form.notes ?? ""} onChange={(e) => setForm({ ...form, notes: e.target.value })} />
          <Checkbox label="Active" checked={!!form.is_active} onChange={(e) => setForm({ ...form, is_active: e.target.checked })} />
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>

      <Modal open={!!act} onClose={() => setAct(null)} as="form" onSubmit={submit} title={act?.kind === "allot" ? "Allot to patient" : "Stop use"}
        subtitle={act ? `${act.row.name} · ${act.row.serial_no}` : ""}
        footer={<><Button variant="secondary" onClick={() => setAct(null)}>Cancel</Button><Button type="submit" loading={busy}>Save</Button></>}>
        {act && <>
          {act.kind === "allot" && <>
            <SelectField label="Admitted patient" req value={act.admission} onChange={(e) => setAct({ ...act, admission: e.target.value })}>
              <option value="">Select…</option>{opts.admissions.map((a) => <option key={a.id} value={a.id}>{a.patient_name} · IP {a.ip_number}</option>)}</SelectField>
            <SelectField label="Charge rate" value={act.rate} onChange={(e) => setAct({ ...act, rate: e.target.value })} hint="Only where charges are agreed. Rates come from the Rate Card">
              <option value="">Not charged</option>{opts.rates.map((r) => <option key={r.id} value={r.id}>{r.name} · ₹{Number(r.amount)} {r.unit.toLowerCase()}</option>)}</SelectField></>}
          <InputField label={act.kind === "allot" ? "Start time" : "Stop time"} type="datetime-local" req max={local()} value={act.at} onChange={(e) => setAct({ ...act, at: e.target.value })} />
          {act.kind === "stop" && <Checkbox label="Needs repair" checked={act.repair} onChange={(e) => setAct({ ...act, repair: e.target.checked })} />}
          {err && <Alert>{err}</Alert>}
        </>}
      </Modal>

      <Drawer open={!!history} onClose={() => setHistory(null)} title="Usage history" subtitle={history ? `${history.row.name} · ${history.row.serial_no}` : ""}
        footer={<Button variant="secondary" onClick={() => setHistory(null)}>Close</Button>}>
        {history && (history.items.length ? <ul className="divide-y divide-brand-100 text-sm">{history.items.map((x) => (
          <li key={x.id} className="py-2"><b>{x.patient_name}</b> · IP {x.ip_number}
            <span className="block text-xs text-slate-500">{when(x.started_at)} → {x.stopped_at ? when(x.stopped_at) : "now"} · {x.hours} hours{x.charge != null ? ` · ₹${x.charge} (${x.units} ${x.rate_unit.replace("Per ", "")}${x.units === 1 ? "" : "s"} at ₹${Number(x.rate_amount)})` : ""}</span></li>))}</ul>
          : <p className="text-sm text-slate-500">Never allotted.</p>)}
      </Drawer>
    </div>
  );
}
