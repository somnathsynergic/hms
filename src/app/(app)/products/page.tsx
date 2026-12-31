"use client";
import { useCallback, useEffect, useState } from "react";
import { Eye, Pencil, Pill, Plus, Scissors, Trash2 } from "lucide-react";
import { api } from "@/lib/api";
import { repeated } from "@/lib/repeated";
import { useToast } from "@/components/Toast";
import BulkUpload from "@/components/BulkUpload";
import { ActiveBadge, Alert, Button, Checkbox, Drawer, EmptyRow, IconButton, InputField, PageHeader, Pager, SearchBox, SelectField, TableWrap, Tabs, TextareaField } from "@/components/ui";

type Data = Record<string, any>;
type Type = "medicine" | "instrument";
type F = { key: string; label: string; req?: boolean; type?: "number" | "select" | "checkbox"; max?: number; options?: string[]; hint?: string };

const TYPES = [{ key: "medicine", label: "Medicine", icon: Pill }, { key: "instrument", label: "Instrument", icon: Scissors }];
const NAME: Record<Type, string> = { medicine: "medicine", instrument: "instrument" };

/** Fields specific to each product type (stored in `attributes`). */
const ATTRS: Record<Type, F[]> = {
  medicine: [
    { key: "generic_name", label: "Generic name / composition", max: 255 },
    { key: "strength", label: "Strength", req: true, max: 50, hint: "e.g. 500 mg, 5 mg/ml" },
    { key: "dosage_form", label: "Dosage form", type: "select", options: ["Tablet", "Capsule", "Syrup", "Suspension", "Injection", "IV fluid", "Ointment", "Cream", "Drops", "Inhaler", "Powder", "Other"] },
    { key: "route", label: "Route", type: "select", options: ["Oral", "IV", "IM", "SC", "Topical", "Inhalation", "Other"] },
    { key: "drug_schedule", label: "Drug schedule", type: "select", options: ["None", "H", "H1", "X", "G", "Narcotic"] },
    { key: "storage", label: "Storage", type: "select", options: ["Room temperature", "Cool place", "2-8 °C", "Frozen"] },
    { key: "prescription_required", label: "Prescription required", type: "checkbox" },
    { key: "high_alert", label: "High-alert medicine", type: "checkbox" },
  ],
  instrument: [
    { key: "model_number", label: "Model number", max: 100 },
    { key: "catalogue_number", label: "Catalogue / reference number", max: 100 },
    { key: "size_spec", label: "Size / specification", max: 100 },
    { key: "material", label: "Material", max: 100 },
    { key: "usage", label: "Usage", type: "select", options: ["Reusable", "Single-use"] },
    { key: "sterilisation", label: "Sterilisation", type: "select", options: ["Autoclave", "ETO", "Gamma", "Plasma", "Not applicable"] },
    { key: "risk_class", label: "Device risk class", type: "select", options: ["A", "B", "C", "D"] },
    { key: "warranty_months", label: "Warranty (months)", type: "number" },
    { key: "calibration_months", label: "Calibration every (months)", type: "number", hint: "Leave empty if not calibrated" },
    { key: "serial_tracked", label: "Track by serial number", type: "checkbox" },
    { key: "batch_tracked", label: "Track by batch and expiry", type: "checkbox" },
    { key: "implant", label: "Implant (serial number and surgeon recorded)", type: "checkbox" },
  ],
};

/** Form tabs, and the required common fields on each (type-specific ones are marked in ATTRS). */
const FORM_TABS = [{ key: "product", label: "Product" }, { key: "details", label: "Details" }, { key: "supply", label: "Manufacturer & vendor" }, { key: "class", label: "Classification" }, { key: "pricing", label: "Pricing, tax & stock" }];
const REQUIRED: [tab: string, key: string, label: string][] = [["product", "name", "Product name"], ["product", "pack_size", "Pack size"], ["product", "gst_rate", "GST %"]];

const blank = (type: Type): Data => ({
  product_type: type, gst_rate: "", is_active: true,
  attributes: type === "medicine" ? { drug_schedule: "None", storage: "Room temperature" } : { usage: "Reusable", sterilisation: "Not applicable" },
});
const num = (v: unknown) => (v === "" || v == null ? null : Number(v));

export default function Page() {
  const toast = useToast();
  const [type, setType] = useState<Type>("medicine");
  const [rows, setRows] = useState<Data[] | null>(null);
  const [look, setLook] = useState<Record<string, Data[]>>({});
  const [modal, setModal] = useState<null | { mode: "add" | "edit" | "view"; data: Data }>(null);
  const [err, setErr] = useState("");
  const [tab, setTab] = useState("product");
  const [busy, setBusy] = useState(false);
  const [q, setQ] = useState("");
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);

  const load = useCallback(async () => {
    const keys = ["manufacturers", "vendors", "categories", "subcategories", "product-groups", "units"];
    const [products, ...lists] = await Promise.all([api("/products"), ...keys.map((k) => api(`/${k}`))]);
    setRows(products);
    setLook(Object.fromEntries(keys.map((k, i) => [k, lists[i]])));
  }, []);
  useEffect(() => { load().catch((e) => setErr(e.message)); }, [load]);

  const open = (mode: "add" | "edit" | "view", data: Data) => { setErr(""); setTab("product"); setModal({ mode, data }); };
  const ro = modal?.mode === "view";
  const d = modal?.data ?? {};
  const set = (k: string, v: unknown) => setModal((m) => m && {
    ...m, data: { ...m.data, [k]: v, ...(k === "category_id" ? { subcategory_id: "", group_id: "" } : k === "subcategory_id" ? { group_id: "" } : {}) },
  });
  const setAttr = (k: string, v: unknown) => setModal((m) => m && { ...m, data: { ...m.data, attributes: { ...m.data.attributes, [k]: v } } });

  const save = async (e: React.FormEvent) => {
    e.preventDefault(); if (!modal || ro) return;
    // Fields on hidden tabs are not in the DOM, so required values are checked here.
    const empty = (v: unknown) => !String(v ?? "").trim();
    const attr = ATTRS[d.product_type as Type].find((f) => f.req && empty(d.attributes[f.key]));
    const gaps = [...REQUIRED.filter(([, k]) => empty(d[k])).map(([t, , label]) => [t, label]), ...(attr ? [["details", attr.label]] : [])];
    const order = FORM_TABS.map((t) => t.key);
    const gap = gaps.sort((a, b) => order.indexOf(a[0]) - order.indexOf(b[0]))[0];
    if (gap) { setTab(gap[0]); setErr(`${gap[1]} is required`); return; }
    setErr(""); setBusy(true);
    const attributes = { ...d.attributes };
    ATTRS[d.product_type as Type].forEach((f) => { if (f.type === "number") attributes[f.key] = num(attributes[f.key]); });
    const body = {
      ...d, attributes, gst_rate: num(d.gst_rate),
      packs: (d.packs ?? []).filter((p: Data) => p.name && p.qty).map((p: Data) => ({ name: p.name, qty: Number(p.qty) })),
      ...Object.fromEntries(["manufacturer_id", "vendor_id", "category_id", "subcategory_id", "group_id", "unit_id", "mrp", "reorder_level"].map((k) => [k, num(d[k])])),
    };
    if (repeated(body.packs.map((p: Data) => p.name))) { setBusy(false); return setErr("Two packs have the same name"); }
    try {
      await api(modal.mode === "add" ? "/products" : `/products/${d.id}`, { method: modal.mode === "add" ? "POST" : "PUT", body });
      toast(`Product ${modal.mode === "add" ? "created" : "updated"} successfully`);
      setModal(null); await load();
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };

  const text = (key: string, label: string, max: number, req = false) =>
    <InputField label={label} req={req && !ro} disabled={ro} maxLength={max} value={d[key] ?? ""} onChange={(e) => set(key, e.target.value)} />;
  const number = (key: string, label: string, step = "0.01", req = false) =>
    <InputField label={label} req={req && !ro} type="number" min={0} step={step} disabled={ro} value={d[key] ?? ""} onChange={(e) => set(key, e.target.value)} />;
  /** Dropdown of active master records; the record's current value is kept even if now inactive. */
  const pick = (key: string, label: string, list: string, req = false, filter: (o: Data) => boolean = () => true) =>
    <SelectField label={label} req={req && !ro} disabled={ro} value={d[key] ?? ""} onChange={(e) => set(key, e.target.value)}>
      <option value="">Select…</option>
      {(look[list] ?? []).filter((o) => filter(o) && ((o.is_active ?? o.status === "Active") || o.id === d[key])).map((o) => <option key={o.id} value={o.id}>{o.name}</option>)}
    </SelectField>;

  const attr = (f: F) => {
    const v = d.attributes?.[f.key];
    if (f.type === "checkbox") return <Checkbox key={f.key} label={f.label} disabled={ro} checked={!!v} onChange={(e) => setAttr(f.key, e.target.checked)} />;
    if (f.type === "select") return (
      <SelectField key={f.key} label={f.label} req={f.req && !ro} hint={f.hint} disabled={ro} value={v ?? ""} onChange={(e) => setAttr(f.key, e.target.value)}>
        <option value="">Select…</option>{f.options!.map((o) => <option key={o}>{o}</option>)}
      </SelectField>);
    return <InputField key={f.key} label={f.label} req={f.req && !ro} hint={f.hint} disabled={ro} type={f.type ?? "text"} min={f.type === "number" ? 0 : undefined} maxLength={f.max} value={v ?? ""} onChange={(e) => setAttr(f.key, e.target.value)} />;
  };

  const grid = (children: React.ReactNode) => <div className="grid gap-4 sm:grid-cols-2">{children}</div>;

  const mine = (rows ?? []).filter((r) => r.product_type === type);
  const filtered = mine.filter((r) => [r.code, r.name, r.short_name, r.attributes.generic_name, r.attributes.model_number, r.manufacturer_name, r.vendor_name, r.category_name, r.barcode].join(" ").toLowerCase().includes(q.toLowerCase()));
  const shown = filtered.slice((page - 1) * size, page * size);
  const detail = type === "medicine" ? "Generic name" : "Model";

  return (
    <div>
      <PageHeader title="Product Master" subtitle="Medicines and instruments, with their manufacturer and vendor" eyebrow="Masters">
        <BulkUpload key={type} kind={`products-${type}`} onDone={() => { load().catch((e) => setErr(e.message)); }} />
        <Button icon={Plus} onClick={() => open("add", blank(type))}>Add {NAME[type]}</Button>
      </PageHeader>
      {!modal && err && <Alert className="mb-4">{err}</Alert>}
      <Tabs tabs={TYPES} value={type} onChange={(k) => { setType(k as Type); setPage(1); setQ(""); }} className="mb-5" />
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder={`Search ${NAME[type]}…`} />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Code</th><th>Name</th><th>{detail}</th><th>Manufacturer</th><th>Vendor</th><th>Category</th><th>Unit</th><th>Status</th><th className="w-28 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={r.id}>
                <td className="font-semibold text-brand-700">{r.code}</td><td>{r.name}</td>
                <td>{(type === "medicine" ? r.attributes.generic_name : r.attributes.model_number) || "—"}</td>
                <td>{r.manufacturer_name || "—"}</td><td>{r.vendor_name || "—"}</td><td>{r.category_name || "—"}</td><td>{r.unit_name || "—"}</td>
                <td><ActiveBadge on={r.is_active} /></td>
                <td className="whitespace-nowrap text-right"><span className="inline-flex gap-1.5">
                  <IconButton icon={Eye} label="View" onClick={() => open("view", r)} />
                  <IconButton icon={Pencil} label="Edit" onClick={() => open("edit", r)} /></span></td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={9} loading={!rows} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={filtered.length} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Drawer open={!!modal} onClose={() => setModal(null)} as="form" onSubmit={save}
        title={`${modal?.mode === "add" ? "Add" : modal?.mode === "edit" ? "Edit" : "View"} ${NAME[(d.product_type as Type) ?? type]}`} subtitle={d.code}
        footer={<><Button variant="secondary" onClick={() => setModal(null)}>{ro ? "Close" : "Cancel"}</Button>{!ro && <Button type="submit" loading={busy}>Save</Button>}</>}>
        {modal && <>
          <Tabs tabs={FORM_TABS} value={tab} onChange={setTab} />
          {err && <Alert>{err}</Alert>}
          {tab === "product" && <>
            {grid(<>{text("name", "Product name", 255, true)}{text("pack_size", "Pack size", 50, true)}{number("gst_rate", "GST %", "0.01", true)}{text("short_name", "Short name", 100)}{text("hsn_code", "HSN code", 20)}</>)}
            <TextareaField label="Description" disabled={ro} value={d.description ?? ""} onChange={(e) => set("description", e.target.value)} />
            <Checkbox label="Active" disabled={ro} checked={!!d.is_active} onChange={(e) => set("is_active", e.target.checked)} />
          </>}
          {tab === "details" && grid(ATTRS[d.product_type as Type].map(attr))}
          {tab === "supply" && grid(<>{pick("manufacturer_id", "Manufacturer", "manufacturers")}{pick("vendor_id", "Vendor", "vendors")}</>)}
          {tab === "class" && grid(<>
            {pick("category_id", "Category", "categories")}
            {pick("subcategory_id", "Subcategory", "subcategories", false, (o) => o.category_id === Number(d.category_id))}
            {pick("group_id", "Group", "product-groups", false, (o) => o.subcategory_id === Number(d.subcategory_id))}
            {pick("unit_id", "Unit", "units")}
          </>)}
          {tab === "pricing" && <>
            {grid(<>
              {number("mrp", "MRP (₹)")}
              {number("reorder_level", "Reorder level", "1")}{text("barcode", "Barcode", 50)}
            </>)}
            <div>
              <h3 className="mb-1 text-sm font-semibold text-ink">Packs</h3>
              <p className="mb-2 text-xs text-slate-500">How many base units each pack holds. For tablets: Strip = 10, Box = 100.</p>
              {((d.packs ?? []) as Data[]).map((p, i) => {
                const put = (k: string, v: string) => set("packs", (d.packs as Data[]).map((x, n) => (n === i ? { ...x, [k]: v } : x)));
                return (
                  <div key={i} className="mb-2 grid grid-cols-[1fr_1fr_auto] items-end gap-3">
                    <InputField label="Pack name" disabled={ro} maxLength={50} value={p.name} onChange={(e) => put("name", e.target.value)} />
                    <InputField label="Units in one pack" type="number" min={1.001} step="0.001" disabled={ro} value={p.qty} onChange={(e) => put("qty", e.target.value)} />
                    {!ro && <IconButton icon={Trash2} label="Remove pack" onClick={() => set("packs", (d.packs as Data[]).filter((_, n) => n !== i))} />}
                  </div>);
              })}
              {!ro && (d.packs ?? []).length < 5 && <Button variant="secondary" size="sm" icon={Plus} onClick={() => set("packs", [...(d.packs ?? []), { name: "", qty: "" }])}>Add pack</Button>}
            </div>
          </>}
        </>}
      </Drawer>
    </div>
  );
}
