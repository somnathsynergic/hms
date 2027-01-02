"use client";
import { Suspense, useCallback, useEffect, useRef, useState } from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { BedDouble, ChevronDown, Eye, FileText, LogOut, Receipt, Pencil, Plus } from "lucide-react";
import { api, plainError } from "@/lib/api";
import { useToast } from "@/components/Toast";
import PatientSearch from "@/components/PatientSearch";
import type { Choice } from "@/components/SearchSelect";
import { Alert, Badge, Button, Checkbox, Drawer, EmptyRow, IconButton, InputField, MenuItem, MenuLink, Modal, PageHeader, RowMenu, Pager, SearchBox, SelectField, TableWrap, TextareaField } from "@/components/ui";
import { useList } from "@/lib/useList";
import AllergyBanner from "@/components/AllergyBanner";
import { dateTime, localDateTime, rupeesGrouped } from "@/lib/format";
import { ADMISSION_TONE, PAYER_TYPES } from "@/config/constants";

type Data = Record<string, any>;
const TYPES = ["Emergency", "Planned", "Transfer"];
const SOURCES = ["OPD", "Emergency", "Ward transfer", "Referral", "Direct"];
const BASES = ["Day rate", "Per item", "Fixed amount"];
const NONE = "none"; // the "no package" choice
const DISCHARGES = ["Normal", "Against advice", "Referred", "Transferred to another department", "Death"];
const bedLabel = (b: Data) => `${b.ward_name} (${b.ward_type}) / ${b.bed_no}`;
const LABEL: Record<string, string> = {
  ip_number: "IP number", admitted_at: "Admission time", admission_type: "Type", source: "Source", diagnosis: "Diagnosis", doctor_id: "Doctor",
  nurse_id: "Nurse", payer_type: "Payer", package_id: "Package", approved_limit: "Limit", charge_basis: "Charge basis", status: "Status",
};

type FromOpd = { visit_no: string; patient_id: number; patient_name: string; lsm_patient_id: string; doctor_id: number; doctor_name: string; diagnosis: string | null; admission: { id: number; ip_number: string; from_this_visit: boolean } | null };

export default function Page() {
  return <Suspense><Admissions /></Suspense>; // the address is read with useSearchParams
}

function Admissions() {
  const router = useRouter();
  const opdVisit = useSearchParams().get("opd_visit"); // set by "Admit" on the OPD desk
  const [opd, setOpd] = useState<FromOpd | null>(null);
  const [notice, setNotice] = useState("");
  const asked = useRef("");
  const toast = useToast();
  const [rows, setRows] = useState<Data[] | null>(null);
  const [opts, setOpts] = useState<Data>({ doctors: [], nurses: [], packages: [], beds: [] });
  const [modal, setModal] = useState<null | { mode: "add" | "edit" | "view"; data: Data; old?: Data }>(null);
  const [patient, setPatient] = useState<Choice | null>(null);
  const [allergy, setAllergy] = useState<Data | null>(null);
  const [cancel, setCancel] = useState<string | null>(null);
  const [act, setAct] = useState<null | { kind: "bed" | "discharge"; row: Data; bed_id: string; type: string; at: string; note: string }>(null);
  const [issued, setIssued] = useState<Data[] | null>(null); // what was given on the stay being discharged
  const [equipment, setEquipment] = useState<Data[]>([]); // still with this patient
  const [clear, setClear] = useState({ items: false, issues: false, equipment: false, reason: "" });
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);

  const load = useCallback(async () => {
    const [list, options] = await Promise.all([api("/admissions"), api("/admissions/options")]);
    setRows(list); setOpts(options);
  }, []);
  useEffect(() => { load().catch((e) => setErr(e.message)); }, [load]);

  const add = () => {
    setErr(""); setCancel(null); setPatient(null); setAllergy(null); setOpd(null); setNotice("");
    setModal({ mode: "add", data: { admitted_at: localDateTime(new Date()), admission_type: "Planned", source: "Direct", payer_type: "Direct cash", package_id: "" } });
  };
  const open = async (mode: "edit" | "view", id: number) => {
    setErr(""); setCancel(null); setNotice("");
    try {
      const a = await api(`/admissions/${id}`);
      setAllergy(a);
      setModal({ mode, old: a, data: { ...a, admitted_at: localDateTime(new Date(a.admitted_at)), package_id: a.package_id ?? NONE, approved_limit: a.approved_limit == null ? "" : String(Number(a.approved_limit)), charge_basis: a.charge_basis ?? "", change_reason: "" } });
    } catch (x) { setErr((x as Error).message); }
  };
  /** Admit from OPD: the form with the visit's patient, doctor and diagnosis, or the admission that is already there. */
  useEffect(() => {
    if (!opdVisit || asked.current === opdVisit) return;
    asked.current = opdVisit;
    api<FromOpd>(`/opd/visits/${opdVisit}/admission`).then(async (v) => {
      if (v.admission) {
        await open("view", v.admission.id);
        setNotice(v.admission.from_this_visit ? `${v.patient_name} was already admitted from this visit (IP ${v.admission.ip_number}).` : `${v.patient_name} already has an open admission (IP ${v.admission.ip_number}), so a new one cannot be made.`);
        return;
      }
      add(); setOpd(v);
      setModal({ mode: "add", data: { patient_id: v.patient_id, opd_visit_id: Number(opdVisit), doctor_id: v.doctor_id, diagnosis: v.diagnosis ?? "", source: "OPD", admitted_at: localDateTime(new Date()), admission_type: "Planned", payer_type: "Direct cash", package_id: "" } });
      setAllergy(await api(`/patients/${v.patient_id}`));
    }).catch((e) => setErr(plainError(e, "The OPD visit could not be opened for admission.")));
  }, [opdVisit]);
  /** Closing the form also drops the visit from the address, so a reload does not open it again. */
  const close = () => { setModal(null); setOpd(null); setNotice(""); if (opdVisit) { asked.current = ""; router.replace("/admissions"); } };

  const choosePatient = (c: Choice | null) => {
    setPatient(c); setAllergy(null); set("patient_id", c?.id ?? null);
    if (c) api(`/patients/${c.id}`).then(setAllergy).catch((e) => setErr(e.message));
  };

  const d = modal?.data ?? {};
  const ro = modal?.mode === "view";
  const set = (k: string, v: unknown) => setModal((m) => m && {
    ...m, data: {
      ...m.data, [k]: v,
      ...(k === "payer_type" || k === "admitted_at" ? (m.data.package_id === NONE ? {} : { package_id: "", approved_limit: "" }) : {}),
      ...(k === "package_id" ? { approved_limit: v === NONE || !v ? "" : String(Number(opts.packages.find((p: Data) => p.id === Number(v))?.upper_limit ?? 0)), charge_basis: "" } : {}),
    },
  });
  const day = String(d.admitted_at ?? "").slice(0, 10);
  // packages in force for the payer on the admission date; the one already on the record stays listed
  const packages = (opts.packages as Data[]).filter((p) => (p.payer_type === d.payer_type && p.effective_from <= day && (!p.effective_to || p.effective_to >= day)) || p.id === modal?.old?.package_id);
  const chosen = modal?.old && Number(d.package_id) === modal.old.package_id ? { amount: modal.old.package_amount } : packages.find((p) => p.id === Number(d.package_id));
  const billChanged = modal?.mode === "edit" && modal.old && (
    String(d.package_id) !== String(modal.old.package_id ?? NONE) || Number(d.approved_limit || 0) !== Number(modal.old.approved_limit ?? 0) || (d.charge_basis || "") !== (modal.old.charge_basis ?? ""));

  const save = async (e: React.FormEvent) => {
    e.preventDefault(); if (!modal || ro) return; setErr("");
    if (!d.patient_id) return setErr("Select the patient");
    setBusy(true);
    const none = d.package_id === NONE;
    const body = {
      patient_id: d.patient_id, ip_number: d.ip_number || null, admitted_at: d.admitted_at, admission_type: d.admission_type, source: d.source, diagnosis: d.diagnosis,
      doctor_id: Number(d.doctor_id), nurse_id: Number(d.nurse_id), payer_type: d.payer_type, package_id: none ? null : Number(d.package_id),
      approved_limit: none || !d.approved_limit ? null : Number(d.approved_limit), charge_basis: none ? d.charge_basis : null, change_reason: d.change_reason || null,
      bed_id: modal.mode === "add" && d.bed_id ? Number(d.bed_id) : null,
      opd_visit_id: modal.mode === "add" ? d.opd_visit_id ?? null : null,
    };
    try {
      const saved = await api(modal.mode === "add" ? "/admissions" : `/admissions/${d.id}`, { method: modal.mode === "add" ? "POST" : "PUT", body });
      toast(modal.mode === "add" ? `Admitted: IP ${saved.ip_number}` : "Admission updated");
      close(); await load();
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };
  const doCancel = async () => {
    setErr(""); setBusy(true);
    try {
      await api(`/admissions/${d.id}/cancel`, { method: "POST", body: { reason: cancel } });
      toast("Admission cancelled"); close(); await load();
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };

  const startAct = (kind: "bed" | "discharge", row: Data) => { setErr(""); setAct({ kind, row, bed_id: "", type: "Normal", at: localDateTime(new Date()), note: "" });
    setIssued(null); setEquipment([]); setClear({ items: false, issues: false, equipment: false, reason: "" });
    if (kind === "discharge") api(`/admissions/${row.id}/clearance`).then((r) => { setIssued(r.items); setEquipment(r.equipment); }).catch((e) => setErr(e.message));
    load().catch((e) => setErr(e.message));
  };
  const doAct = async (e: React.FormEvent) => {
    e.preventDefault(); if (!act) return; setErr(""); setBusy(true);
    try {
      if (act.kind === "bed") await api(`/admissions/${act.row.id}/bed`, { method: "POST", body: { bed_id: Number(act.bed_id), at: act.at } });
      else await api(`/admissions/${act.row.id}/discharge`, { method: "POST", body: { discharged_at: act.at, discharge_type: act.type, note: act.note || null,
        items_returned: clear.items, issues_closed: clear.issues, equipment_released: clear.equipment, override_reason: cleared ? null : clear.reason || null } });
      toast(act.kind === "bed" ? "Bed updated" : `${act.row.patient_name} discharged`);
      setAct(null); await load();
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };

  const unreturned = (issued ?? []).filter((x) => Number(x.outstanding) > 0);
  const cleared = (clear.items || (!!issued && !unreturned.length)) && clear.issues && clear.equipment && !equipment.length;

  const pick = (key: string, label: string, list: string[], disabled = false) =>
    <SelectField label={label} req={!ro} disabled={ro || disabled} value={d[key] ?? ""} onChange={(e) => set(key, e.target.value)}>
      <option value="">Select…</option>{list.map((x) => <option key={x}>{x}</option>)}
    </SelectField>;
  const staff = (key: string, label: string, list: Data[], current?: string) =>
    <SelectField label={label} req={!ro} disabled={ro} value={d[key] ?? ""} onChange={(e) => set(key, e.target.value)}
      hint={!ro && !list.length ? "None found. Add one under HRMS → Employee" : undefined}>
      <option value="">Select…</option>
      {modal?.old && !list.some((x) => x.id === modal.old![key]) && <option value={modal.old[key]}>{current}</option>}
      {list.map((x) => <option key={x.id} value={x.id}>{x.full_name} ({x.staff_code})</option>)}
    </SelectField>;
  const { q, search, shown, pager } = useList(rows, (r) => [r.ip_number, r.bed_name, r.patient_name, r.lsm_patient_id, r.hospital_uhid, r.doctor_name, r.package_name, r.status].join(" "));

  return (
    <div>
      <PageHeader title="Admissions" subtitle="In-patient stays of the selected hospital" eyebrow="Clinical">
        <Button icon={Plus} onClick={add}>New admission</Button>
      </PageHeader>
      {!modal && !act && err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={search} placeholder="Search IP number, patient, doctor…" />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>IP number</th><th>Admitted</th><th>Patient</th><th>Bed</th><th>Doctor</th><th>Nurse</th><th>Payer</th><th>Package</th><th className="text-right">Limit</th><th>Status</th><th className="w-36 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={r.id}>
                <td className="font-semibold text-brand-700">{r.ip_number}</td><td>{dateTime(r.admitted_at)}</td>
                <td>{r.patient_name}<span className="block text-xs text-slate-500">{r.lsm_patient_id}{r.status !== "Cancelled" && r.admission_count > 1 ? ` · admission no. ${r.admission_count}` : ""}</span></td>
                <td>{r.status === "Admitted" ? r.bed_name ?? "Not allotted" : "—"}</td>
                <td>{r.doctor_name}</td><td>{r.nurse_name}</td><td>{r.payer_type}</td><td>{r.package_name ?? `No package · ${r.charge_basis}`}</td>
                <td className="text-right">{rupeesGrouped(r.approved_limit)}</td><td><Badge tone={ADMISSION_TONE[r.status]}>{r.status}</Badge>{r.discharged_at && <span className="block text-xs text-slate-500">{dateTime(r.discharged_at)} · {r.discharge_type}</span>}</td>
                <td className="whitespace-nowrap text-right"><span className="inline-flex items-center gap-1.5">
                  <IconButton icon={Eye} label="View" onClick={() => open("view", r.id)} />
                  {r.status !== "Cancelled" && <RowMenu label={`Actions for ${r.patient_name}`} trigger={<>Actions<ChevronDown className="size-3.5" /></>}>{(close) => <>
                    {r.status === "Admitted" && <>
                      <MenuItem icon={Pencil} onClick={() => { close(); open("edit", r.id); }}>Edit admission</MenuItem>
                      <MenuItem icon={BedDouble} onClick={() => { close(); startAct("bed", r); }}>{r.bed_name ? "Transfer bed" : "Allot bed"}</MenuItem>
                    </>}
                    <MenuLink icon={FileText} href={`/admissions/${r.id}/summary`}>Discharge summary</MenuLink>
                    <MenuLink icon={Receipt} href={`/admissions/${r.id}/statement`}>Consumption statement</MenuLink>
                    {r.status === "Admitted" && <div className="mt-1 border-t border-brand-100 pt-1">
                      <MenuItem icon={LogOut} danger onClick={() => { close(); startAct("discharge", r); }}>Discharge patient</MenuItem>
                    </div>}
                  </>}</RowMenu>}</span></td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={11} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager {...pager} />

      <Drawer open={!!modal} onClose={close} as="form" onSubmit={save}
        title={modal?.mode === "add" ? "New admission" : `${ro ? "" : "Edit "}IP ${d.ip_number ?? ""}`} subtitle={modal?.old ? `${modal.old.patient_name} · ${modal.old.lsm_patient_id}` : ""}
        footer={<><Button variant="secondary" onClick={close}>{ro ? "Close" : "Cancel"}</Button>{!ro && <Button type="submit" loading={busy}>Save</Button>}</>}>
        {modal && <>
          {notice && <Alert kind="warn">{notice}</Alert>}
          {modal.mode === "add" && (opd
            ? <div><div className="field-label">Patient</div><p className="text-sm font-semibold text-ink">{opd.patient_name} · {opd.lsm_patient_id}</p><p className="text-xs text-slate-500">From OPD visit {opd.visit_no} with {opd.doctor_name}</p></div>
            : <PatientSearch value={patient} onSelect={choosePatient} onError={setErr} />)}
          {modal.old?.opd_visit_no && <p className="text-sm text-slate-600">Admitted from OPD visit {modal.old.opd_visit_no}</p>}
          {allergy?.known_allergies === "Yes" && <AllergyBanner allergies={allergy.allergy_details} />}
          {allergy?.incomplete_registration && <Alert kind="warn">This patient&apos;s registration is incomplete.</Alert>}
          {modal.old?.status === "Cancelled" && <Alert kind="warn">Cancelled: {modal.old.cancel_reason}</Alert>}
          <InputField label="Hospital IP number" req={!ro && !opts.issues_ip_number} disabled={ro} maxLength={30} value={d.ip_number ?? ""} onChange={(e) => set("ip_number", e.target.value)}
            hint={opts.issues_ip_number && modal.mode === "add" ? "Leave empty to issue the next number" : undefined} />
          <InputField label="Admission date and time" type="datetime-local" req={!ro} disabled={ro} max={localDateTime(new Date())} value={d.admitted_at ?? ""} onChange={(e) => set("admitted_at", e.target.value)}
            hint={modal.old ? `Entered ${dateTime(modal.old.created_at)} by ${modal.old.created_by}` : "Can be back-dated; the time of entry is recorded separately"} />
          <div className="grid gap-4 sm:grid-cols-2">{pick("admission_type", "Admission type", TYPES)}{pick("source", "Source", SOURCES)}</div>
          <TextareaField label="Diagnosis" req={!ro} disabled={ro} value={d.diagnosis ?? ""} onChange={(e) => set("diagnosis", e.target.value)} />
          <div className="grid gap-4 sm:grid-cols-2">
            {staff("doctor_id", "Doctor in charge", opts.doctors, modal.old?.doctor_name)}
            {staff("nurse_id", "Nurse in charge", opts.nurses, modal.old?.nurse_name)}
          </div>
          {pick("payer_type", "Payer type", PAYER_TYPES)}
          <SelectField label="Package" req={!ro} disabled={ro} value={d.package_id ?? ""} onChange={(e) => set("package_id", e.target.value)}
            hint={chosen?.amount != null ? `Package amount ${rupeesGrouped(chosen.amount)}` : undefined}>
            <option value="">Select…</option><option value={NONE}>No package</option>
            {packages.map((p) => <option key={p.id} value={p.id}>{p.code} · {p.name}</option>)}
          </SelectField>
          {d.package_id === NONE ? pick("charge_basis", "Charge basis", BASES)
            : <InputField label="Approved upper limit (₹)" type="number" req={!ro} disabled={ro || !d.package_id} min={0.01} step="0.01" value={d.approved_limit ?? ""} onChange={(e) => set("approved_limit", e.target.value)} />}
          {billChanged && <TextareaField label="Reason for the package or limit change" req value={d.change_reason ?? ""} onChange={(e) => set("change_reason", e.target.value)} />}
          {modal.mode === "add" && <SelectField label="Bed" value={d.bed_id ?? ""} onChange={(e) => set("bed_id", e.target.value)}
            hint={opts.beds.length ? "Can also be allotted later" : "No free bed. Check the Bed board, or add beds under Masters → Bed"}>
            <option value="">Not allotted yet</option>{(opts.beds as Data[]).map((b) => <option key={b.id} value={b.id}>{bedLabel(b)}</option>)}
          </SelectField>}
          {ro && modal.old?.discharged_at && <Alert kind="warn">Discharged {dateTime(modal.old.discharged_at)} · {modal.old.discharge_type}{modal.old.discharge_note ? ` · ${modal.old.discharge_note}` : ""}</Alert>}
          {ro && modal.old?.discharged_at && modal.old.items_returned != null && (modal.old.clearance_override_reason
            ? <Alert kind="warn">Discharged without full clearance. Override reason: {modal.old.clearance_override_reason}</Alert>
            : <p className="text-sm text-slate-600">Clearance complete: items returned, issues closed, equipment released.</p>)}
          {ro && !!modal.old?.beds?.length && <div>
            <h3 className="mb-2 text-sm font-semibold text-ink">Bed history</h3>
            <ul className="divide-y divide-brand-100 text-sm">{(modal.old.beds as Data[]).map((h) => (
              <li key={h.id} className="py-2"><b>{h.ward_name} / {h.bed_no}</b><span className="block text-xs text-slate-500">{dateTime(h.from_at)} → {h.to_at ? dateTime(h.to_at) : "now"} · {h.created_by}</span></li>))}</ul>
          </div>}
          {err && <Alert>{err}</Alert>}
          {modal.mode === "edit" && (cancel === null
            ? <Button variant="danger" onClick={() => setCancel("")}>Cancel this admission</Button>
            : <div className="space-y-3 rounded-2xl p-4 ring-1 ring-brand-100">
              <TextareaField label="Why is this admission being cancelled?" value={cancel} onChange={(e) => setCancel(e.target.value)} />
              <div className="flex gap-2"><Button variant="secondary" onClick={() => setCancel(null)}>Keep it</Button><Button variant="danger" loading={busy} onClick={doCancel}>Confirm cancellation</Button></div>
            </div>)}
          {ro && !!modal.old?.history?.length && <div>
            <h3 className="mb-2 text-sm font-semibold text-ink">Changes</h3>
            <ul className="divide-y divide-brand-100 text-sm">{(modal.old.history as Data[]).map((h) => (
              <li key={h.id} className="py-2"><b>{LABEL[h.field] ?? h.field}</b>: {h.old_value ?? "—"} → {h.new_value ?? "—"}
                <span className="block text-xs text-slate-500">{h.changed_by} · {dateTime(h.changed_at)}{h.reason ? ` · ${h.reason}` : ""}</span></li>))}</ul>
          </div>}
        </>}
      </Drawer>

      <Modal open={!!act} onClose={() => setAct(null)} as="form" onSubmit={doAct}
        title={act?.kind === "discharge" ? "Discharge or transfer out" : act?.row.bed_name ? "Transfer bed" : "Allot bed"}
        subtitle={act ? `${act.row.patient_name} · IP ${act.row.ip_number}${act.row.bed_name ? ` · now in ${act.row.bed_name}` : ""}` : ""}
        footer={<><Button variant="secondary" onClick={() => setAct(null)}>Cancel</Button><Button type="submit" loading={busy}>{act?.kind === "discharge" ? "Discharge" : "Save"}</Button></>}>
        {act && <>
          {act.kind === "bed"
            ? <SelectField label="Vacant bed" req value={act.bed_id} onChange={(e) => setAct({ ...act, bed_id: e.target.value })} hint={opts.beds.length ? undefined : "No vacant bed"}>
              <option value="">Select…</option>{(opts.beds as Data[]).map((b) => <option key={b.id} value={b.id}>{bedLabel(b)}</option>)}</SelectField>
            : <SelectField label="Type" req value={act.type} onChange={(e) => setAct({ ...act, type: e.target.value })}>{DISCHARGES.map((x) => <option key={x}>{x}</option>)}</SelectField>}
          <InputField label={act.kind === "bed" ? "From date and time" : "Discharge date and time"} type="datetime-local" req max={localDateTime(new Date())} value={act.at} onChange={(e) => setAct({ ...act, at: e.target.value })} />
          {act.kind === "discharge" && <TextareaField label="Note" value={act.note} onChange={(e) => setAct({ ...act, note: e.target.value })} />}
          {act.kind === "discharge" && <fieldset className="space-y-3 rounded-xl border border-brand-100 p-4">
            <legend className="px-1 text-sm font-semibold text-ink">Clearance</legend>
            {!issued ? <p className="text-sm text-slate-500">Checking issued items…</p>
              : !unreturned.length ? <p className="text-sm text-slate-600">{issued.length ? "Everything issued has been returned." : "No items were issued on this admission."}</p>
                : <>
                  <ul className="max-h-40 divide-y divide-brand-100 overflow-y-auto text-sm">{unreturned.map((x, i) => (
                    <li key={i} className="flex justify-between gap-3 py-1.5"><span>{x.product_name}<span className="text-xs text-slate-500"> · {x.issue_no}{x.batch_no ? ` · ${x.batch_no}` : ""}</span></span><b className="whitespace-nowrap">{Number(x.outstanding)} {x.unit_name}</b></li>))}</ul>
                  <p className="text-xs text-slate-500">Issued and not returned. Record anything unused under <Link href="/returns" className="underline">Returns</Link>, then confirm the rest was used.</p>
                  <Checkbox label="Unused items have been returned" checked={clear.items} onChange={(e) => setClear({ ...clear, items: e.target.checked })} />
                </>}
            <Checkbox label="No issues are pending" checked={clear.issues} onChange={(e) => setClear({ ...clear, issues: e.target.checked })} />
            {!!equipment.length && <Alert kind="warn">Still with this patient: {equipment.map((e) => `${e.name} (${e.serial_no})`).join(", ")}. Stop its use under <Link href="/equipment" className="underline">Equipment</Link>.</Alert>}
            <Checkbox label="Equipment has been released" disabled={!!equipment.length} checked={clear.equipment} onChange={(e) => setClear({ ...clear, equipment: e.target.checked })} />
            {issued && !cleared && <TextareaField label="Supervisor override reason" value={clear.reason} onChange={(e) => setClear({ ...clear, reason: e.target.value })}
              hint="Only to discharge without full clearance. Your name is recorded with it" />}
          </fieldset>}
          {err && <Alert>{err}</Alert>}
        </>}
      </Modal>
    </div>
  );
}
