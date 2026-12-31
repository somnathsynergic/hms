"use client";
import { useCallback, useEffect, useState } from "react";
import { Eye, Pencil, Plus, Trash2 } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import BulkUpload from "@/components/BulkUpload";
import { ActiveBadge, Alert, Badge, Button, Checkbox, Drawer, EmptyRow, IconButton, InputField, PageHeader, Pager, SearchBox, SelectField, TableWrap, Tabs } from "@/components/ui";

type Data = Record<string, any>;
type F = [key: string, label: string, required?: boolean, maxLength?: number];

const address = (p: string): F[] => [[`${p}_address_line1`, "Address line 1", p === "reg", 255], [`${p}_city`, "City", p === "reg", 100], [`${p}_state`, "State", p === "reg", 100], [`${p}_pincode`, "PIN code", p === "reg", 10]];
const REG: F[] = [...address("reg"), ["reg_address_line2", "Address line 2", false, 255], ["reg_country", "Country", true, 100]];
const TAX: F[] = [["pan", "PAN", true, 10], ["gstin", "GSTIN", false, 15], ["tan", "TAN", false, 10]];
const CONTACT: F[] = [["contact_person", "Contact person", true, 100], ["designation", "Designation", false, 100], ["phone_no", "Phone", true, 20], ["email", "Email", true, 100], ["website", "Website", false, 150]];
const BANK: F[] = [["bank_name", "Bank name", true, 100], ["account_no", "Account number", true, 30], ["ifsc_code", "IFSC code", true, 11], ["branch_name", "Branch", false, 100]];
const MODES = ["NEFT", "RTGS", "IMPS", "UPI", "Cheque"];
const TABS = [{ key: "general", label: "General" }, { key: "address", label: "Addresses" }, { key: "contacts", label: "Contacts" }, { key: "banking", label: "Bank" }];

const blank = (): Data => ({ name: "", vendor_type_id: "", status: "Active", onboarding_date: new Date().toLocaleDateString("en-CA"), reg_country: "India", contacts: [], banking: [] });

export default function Page() {
  const toast = useToast();
  const [rows, setRows] = useState<Data[] | null>(null);
  const [types, setTypes] = useState<Data[]>([]);
  const [modal, setModal] = useState<null | { mode: "add" | "edit" | "view"; data: Data }>(null);
  const [tab, setTab] = useState("general");
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [q, setQ] = useState("");
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);

  const load = useCallback(async () => {
    const [v, t] = await Promise.all([api("/vendors"), api("/vendor-types")]);
    setRows(v); setTypes(t);
  }, []);
  useEffect(() => { load().catch((e) => setErr(e.message)); }, [load]);

  const open = async (mode: "add" | "edit" | "view", id?: number) => {
    setErr(""); setTab("general");
    try { setModal({ mode, data: id ? await api(`/vendors/${id}`) : blank() }); } catch (x) { setErr((x as Error).message); }
  };
  const ro = modal?.mode === "view";
  const set = (k: string, v: unknown) => setModal((m) => m && { ...m, data: { ...m.data, [k]: v } });
  const setItem = (list: string, i: number, k: string, v: unknown) => set(list, modal!.data[list].map((x: Data, j: number) => (j === i ? { ...x, [k]: v } : k === "is_primary" && v ? { ...x, is_primary: false } : x)));

  // Fields on hidden tabs are not in the DOM, so required values are checked here.
  const missing = (d: Data): [string, string] | null => {
    const empty = (o: Data, fs: F[]) => fs.find(([k, , req]) => req && !String(o[k] ?? "").trim())?.[1];
    const general = !d.name?.trim() ? "Vendor name" : !d.vendor_type_id ? "Vendor type" : empty(d, TAX);
    if (general) return ["general", general];
    const addr = empty(d, REG);
    if (addr) return ["address", addr];
    for (const c of d.contacts) { const m = empty(c, CONTACT); if (m) return ["contacts", m]; }
    for (const b of d.banking) { const m = empty(b, BANK); if (m) return ["banking", m]; }
    return null;
  };

  const save = async (e: React.FormEvent) => {
    e.preventDefault(); if (!modal || ro) return;
    const gap = missing(modal.data);
    if (gap) { setTab(gap[0]); setErr(`${gap[1]} is required`); return; }
    setErr(""); setBusy(true);
    const body = { ...modal.data, vendor_type_id: Number(modal.data.vendor_type_id), onboarding_date: modal.data.onboarding_date || undefined };
    try {
      await api(modal.mode === "add" ? "/vendors" : `/vendors/${modal.data.id}`, { method: modal.mode === "add" ? "POST" : "PUT", body });
      toast(`Vendor ${modal.mode === "add" ? "created" : "updated"} successfully`);
      setModal(null); await load();
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };

  const inputs = (fs: F[], obj: Data, onChange: (k: string, v: string) => void) => (
    <div className="grid gap-4 sm:grid-cols-2">
      {fs.map(([k, label, req, max]) => <InputField key={k} label={label} req={req && !ro} maxLength={max} disabled={ro} type={k === "email" ? "email" : "text"} value={obj[k] ?? ""} onChange={(e) => onChange(k, e.target.value)} />)}
    </div>);

  const items = (list: "contacts" | "banking", noun: string, fs: F[], extra: Data) => (
    <div className="space-y-4">
      {modal!.data[list].map((item: Data, i: number) => (
        <div key={i} className="space-y-4 rounded-2xl p-4 ring-1 ring-brand-100">
          <div className="flex items-center justify-between">
            <span className="text-sm font-semibold text-ink">{noun} {i + 1}</span>
            {!ro && <IconButton icon={Trash2} label={`Remove ${noun.toLowerCase()}`} onClick={() => set(list, modal!.data[list].filter((_: Data, j: number) => j !== i))} />}
          </div>
          {inputs(fs, item, (k, v) => setItem(list, i, k, v))}
          {list === "banking" && <SelectField label="Payment mode" disabled={ro} value={item.payment_mode_pref} onChange={(e) => setItem(list, i, "payment_mode_pref", e.target.value)}>{MODES.map((m) => <option key={m}>{m}</option>)}</SelectField>}
          <Checkbox label="Primary" disabled={ro} checked={!!item.is_primary} onChange={(e) => setItem(list, i, "is_primary", e.target.checked)} />
        </div>))}
      {!modal!.data[list].length && <p className="text-sm text-slate-500">No {noun.toLowerCase()} added.</p>}
      {!ro && <Button variant="secondary" icon={Plus} onClick={() => set(list, [...modal!.data[list], { ...extra, is_primary: !modal!.data[list].length }])}>Add {noun.toLowerCase()}</Button>}
    </div>);

  const filtered = (rows ?? []).filter((r) => [r.code, r.name, r.vendor_type_name, r.reg_city, r.gstin, r.status].join(" ").toLowerCase().includes(q.toLowerCase()));
  const shown = filtered.slice((page - 1) * size, page * size);

  return (
    <div>
      <PageHeader title="Vendor Master" subtitle="Suppliers with their addresses, tax numbers, contacts and bank accounts" eyebrow="Masters">
        <BulkUpload kind="vendors" onDone={() => { load().catch((e) => setErr(e.message)); }} />
        <Button icon={Plus} onClick={() => open("add")}>Add Vendor</Button>
      </PageHeader>
      {!modal && err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder="Search vendor…" />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Code</th><th>Vendor</th><th>Type</th><th>City</th><th>GSTIN</th><th>Status</th><th className="w-28 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={r.id}>
                <td className="font-semibold text-brand-700">{r.code}</td><td>{r.name}</td><td><Badge tone="blue">{r.vendor_type_name}</Badge></td>
                <td>{r.reg_city}</td><td>{r.gstin || "—"}</td><td><ActiveBadge on={r.status === "Active"} /></td>
                <td className="whitespace-nowrap text-right"><span className="inline-flex gap-1.5">
                  <IconButton icon={Eye} label="View" onClick={() => open("view", r.id)} />
                  <IconButton icon={Pencil} label="Edit" onClick={() => open("edit", r.id)} /></span></td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={7} loading={!rows} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={filtered.length} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Drawer open={!!modal} onClose={() => setModal(null)} as="form" onSubmit={save}
        title={`${modal?.mode === "add" ? "Add" : modal?.mode === "edit" ? "Edit" : "View"} vendor`} subtitle={modal?.data.code}
        footer={<><Button variant="secondary" onClick={() => setModal(null)}>{ro ? "Close" : "Cancel"}</Button>{!ro && <Button type="submit" loading={busy}>Save</Button>}</>}>
        {modal && <>
          <Tabs tabs={TABS} value={tab} onChange={setTab} />
          {err && <Alert>{err}</Alert>}
          {tab === "general" && <>
            <InputField label="Vendor name" req={!ro} maxLength={150} disabled={ro} value={modal.data.name} onChange={(e) => set("name", e.target.value)} />
            <div className="grid gap-4 sm:grid-cols-2">
              <SelectField label="Vendor type" req={!ro} disabled={ro} value={modal.data.vendor_type_id} onChange={(e) => set("vendor_type_id", e.target.value)}>
                <option value="">Select…</option>
                {types.filter((t) => t.is_active || t.id === modal.data.vendor_type_id).map((t) => <option key={t.id} value={t.id}>{t.name}</option>)}
              </SelectField>
              <SelectField label="Status" disabled={ro} value={modal.data.status} onChange={(e) => set("status", e.target.value)}><option>Active</option><option>Inactive</option></SelectField>
              <InputField label="Onboarding date" type="date" disabled={ro} value={modal.data.onboarding_date ?? ""} onChange={(e) => set("onboarding_date", e.target.value)} />
            </div>
            {inputs(TAX, modal.data, set)}
          </>}
          {tab === "address" && ([["Registered", REG], ["Billing", address("billing")], ["Shipping", address("shipping")]] as [string, F[]][]).map(([title, fs]) => (
            <div key={title} className="space-y-3"><h3 className="text-sm font-semibold text-ink">{title} address</h3>{inputs(fs, modal.data, set)}</div>))}
          {tab === "contacts" && items("contacts", "Contact", CONTACT, {})}
          {tab === "banking" && items("banking", "Bank account", BANK, { payment_mode_pref: "NEFT" })}
        </>}
      </Drawer>
    </div>
  );
}
