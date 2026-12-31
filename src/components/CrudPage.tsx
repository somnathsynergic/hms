"use client";
import { useCallback, useEffect, useState } from "react";
import { ChevronsUpDown, Eye, Pencil, Plus } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import BulkUpload from "@/components/BulkUpload";
import { Alert, Button, Checkbox, Drawer, EmptyRow, IconButton, InputField, PageHeader, Pager, SearchBox, SelectField, TableWrap, TextareaField } from "@/components/ui";

export type Opt = { value: string | number; label: string; parent?: string | number };
export type FieldDef = { key: string; label: string; type?: "text" | "number" | "date" | "select" | "checkbox" | "textarea"; options?: string; required?: boolean; hint?: string; readOnly?: boolean; readOnlyOnEdit?: boolean; hideOnAdd?: boolean; dependsOn?: string; format?: "datetime"; showIf?: (data: any) => boolean };
export type Col = { key: string; label: string; render?: (r: any) => React.ReactNode };
type Props = {
  title: string; subtitle?: string; eyebrow?: string; endpoint: string; cols: Col[]; fields: FieldDef[]; defaults: Record<string, any>;
  optionSources?: Record<string, () => Promise<Opt[]>>; onChanged?: () => void; canAdd?: boolean;
};

export default function CrudPage({ title, subtitle, eyebrow = "Masters", endpoint, cols, fields, defaults, optionSources = {}, onChanged, canAdd = true }: Props) {
  const toast = useToast();
  const [rows, setRows] = useState<any[] | null>(null);
  const [opts, setOpts] = useState<Record<string, Opt[]>>({});
  const [modal, setModal] = useState<null | { mode: "add" | "edit" | "view"; data: any }>(null);
  const [err, setErr] = useState("");
  const [q, setQ] = useState("");
  const [busy, setBusy] = useState(false);
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);
  const [sort, setSort] = useState<{ k: string; d: 1 | -1 } | null>(null);

  const load = useCallback(async () => {
    setRows(await api(endpoint));
    const o: Record<string, Opt[]> = {};
    for (const [k, fn] of Object.entries(optionSources)) o[k] = await fn();
    setOpts(o);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [endpoint]);
  useEffect(() => { load().catch((e) => setErr(e.message)); }, [load]);

  const save = async (e: React.FormEvent) => {
    e.preventDefault(); if (!modal) return; setErr(""); setBusy(true);
    const body: Record<string, any> = {};
    for (const f of fields) {
      if (f.readOnly) continue;
      let v = modal.data[f.key];
      if (f.type === "number" || f.type === "select") v = v === "" || v == null ? null : Number.isNaN(Number(v)) ? v : Number(v);
      if (f.type === "date") v = v || null;
      body[f.key] = v;
    }
    try {
      if (modal.mode === "add") await api(endpoint, { method: "POST", body });
      else await api(`${endpoint}/${modal.data.id}`, { method: "PUT", body });
      toast(`${title} ${modal.mode === "add" ? "created" : "updated"} successfully`);
      setModal(null); await load(); onChanged?.();
    } catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };
  const set = (k: string, v: any) => setModal((m) => {
    if (!m) return m;
    const data = { ...m.data, [k]: v };
    fields.forEach((f) => { if (f.dependsOn === k) data[f.key] = ""; }); // clear dependent dropdowns
    return { ...m, data };
  });
  const filtered = (rows ?? []).filter((r) => JSON.stringify(Object.values(r)).toLowerCase().includes(q.toLowerCase()));
  const sorted = sort ? [...filtered].sort((a, b) => String(a[sort.k] ?? "").localeCompare(String(b[sort.k] ?? ""), undefined, { numeric: true }) * sort.d) : filtered;
  const shown = sorted.slice((page - 1) * size, page * size);
  const ro = modal?.mode === "view";
  const open = (mode: "add" | "edit" | "view", data: any) => { setErr(""); setModal({ mode, data }); };

  return (
    <div>
      <PageHeader title={`${title} Master`} subtitle={subtitle} eyebrow={eyebrow}>
        {canAdd && <BulkUpload kind={endpoint.slice(1)} onDone={() => { load().catch((e) => setErr(e.message)); onChanged?.(); }} />}
        {canAdd && <Button icon={Plus} onClick={() => open("add", { ...defaults })}>Add {title}</Button>}
      </PageHeader>
      {!modal && err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder={`Search ${title.toLowerCase()}…`} />
      <TableWrap>
        <table className="tbl">
          <thead><tr>
            {cols.map((c) => (
              <th key={c.key}><button type="button" className="inline-flex cursor-pointer items-center gap-1.5 uppercase" onClick={() => setSort((x) => (x?.k === c.key ? { k: c.key, d: x.d === 1 ? -1 : 1 } : { k: c.key, d: 1 }))}>{c.label}<ChevronsUpDown className="size-3 opacity-50" /></button></th>))}
            <th className="w-28 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={r.id}>
                {cols.map((c, i) => <td key={c.key} className={i === 0 ? "font-semibold text-brand-700" : ""}>{c.render ? c.render(r) : String(r[c.key] ?? "—")}</td>)}
                <td className="whitespace-nowrap text-right"><span className="inline-flex gap-1.5">
                  <IconButton icon={Eye} label="View" onClick={() => open("view", { ...r })} />
                  <IconButton icon={Pencil} label="Edit" onClick={() => open("edit", { ...r })} /></span></td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={cols.length + 1} loading={!rows} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={filtered.length} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Drawer open={!!modal} onClose={() => setModal(null)} as="form" onSubmit={save}
        title={`${modal?.mode === "add" ? "Add" : modal?.mode === "edit" ? "Edit" : "View"} ${title.toLowerCase()}`}
        footer={<><Button variant="secondary" onClick={() => setModal(null)}>{ro ? "Close" : "Cancel"}</Button>{!ro && <Button type="submit" loading={busy}>Save</Button>}</>}>
        {modal && fields.map((f) => {
          if (f.hideOnAdd && modal.mode === "add") return null;
          if (f.showIf && !f.showIf(modal.data)) return null;
          const v = modal.data[f.key];
          const locked = ro || (f.readOnlyOnEdit && modal.mode === "edit");
          const common = { label: f.label, req: f.required && !locked, hint: f.hint, disabled: locked };
          if (f.readOnly) return <InputField key={f.key} label={f.label} disabled value={f.format === "datetime" && v ? new Date(v).toLocaleString() : v ?? ""} placeholder="Auto-generated on save" readOnly />;
          if (f.type === "checkbox") return <Checkbox key={f.key} label={f.label} disabled={ro} checked={!!v} onChange={(e) => set(f.key, e.target.checked)} />;
          if (f.type === "select") return (
            <SelectField key={f.key} {...common} value={v ?? ""} onChange={(e) => set(f.key, e.target.value)}>
              <option value="">{f.dependsOn && !modal.data[f.dependsOn] ? "Select the parent field first" : "Select…"}</option>
              {(opts[f.options!] ?? []).filter((o) => !f.dependsOn || String(o.parent) === String(modal.data[f.dependsOn])).map((o) => <option key={o.value} value={o.value}>{o.label}</option>)}</SelectField>);
          if (f.type === "textarea") return <TextareaField key={f.key} {...common} value={v ?? ""} onChange={(e) => set(f.key, e.target.value)} />;
          return <InputField key={f.key} {...common} type={f.type === "number" || f.type === "date" ? f.type : "text"} min={f.type === "number" ? 0 : undefined} value={v ?? ""} onChange={(e) => set(f.key, e.target.value)} />;
        })}
        {err && <Alert>{err}</Alert>}
      </Drawer>
    </div>
  );
}
