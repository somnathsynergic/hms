"use client";
import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Eye, Plus } from "lucide-react";
import { api } from "@/lib/api";
import { Alert, Button, Drawer, EmptyRow, IconButton, PageHeader, Pager, SearchBox, TableWrap } from "@/components/ui";

type Data = Record<string, any>;
const day = (v?: string) => (v ? v.split("-").reverse().join("-") : "—");

export default function Page() {
  const router = useRouter();
  const [rows, setRows] = useState<Data[] | null>(null);
  const [entry, setEntry] = useState<Data | null>(null);
  const [err, setErr] = useState("");
  const [q, setQ] = useState("");
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(10);
  useEffect(() => { api("/returns").then(setRows).catch((e) => setErr(e.message)); }, []);

  const view = async (id: number) => { try { setEntry(await api(`/returns/${id}`)); } catch (x) { setErr((x as Error).message); } };
  const filtered = (rows ?? []).filter((r) => [r.return_no, r.issue_no, r.patient_name, r.hospital_uhid, r.mobile, day(r.return_date)].join(" ").toLowerCase().includes(q.toLowerCase()));
  const shown = filtered.slice((page - 1) * size, page * size);

  return (
    <div>
      <PageHeader title="Return" subtitle="Items returned by patients" eyebrow="Inventory">
        <Button icon={Plus} onClick={() => router.push("/returns/new")}>New return</Button>
      </PageHeader>
      {err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder="Search…" />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Return no</th><th>Date</th><th>Bill</th><th>Patient</th><th>UHID</th><th>Items</th><th className="w-28 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={r.id}>
                <td className="font-semibold text-brand-700">{r.return_no}</td><td>{day(r.return_date)}</td><td>{r.issue_no}</td><td>{r.patient_name}</td><td>{r.hospital_uhid}</td><td>{r.items_count}</td>
                <td className="text-right"><IconButton icon={Eye} label="View" onClick={() => view(r.id)} /></td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={7} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={filtered.length} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Drawer open={!!entry} onClose={() => setEntry(null)} title={entry?.return_no ?? ""}
        subtitle={entry ? `${day(entry.return_date)} · ${entry.patient_name} · Bill ${entry.issue_no}` : ""}
        footer={<Button variant="secondary" onClick={() => setEntry(null)}>Close</Button>}>
        {entry && <>
          <TableWrap>
            <table className="tbl">
              <thead><tr><th>Product</th><th>Batch</th><th>Expiry</th><th className="text-right">Quantity</th></tr></thead>
              <tbody>{entry.items.map((i: Data) => (
                <tr key={i.id}><td>{i.product_name}</td><td>{i.batch_no || "—"}</td><td>{day(i.expiry_date)}</td><td className="text-right">{Number(i.quantity)} {i.unit_name}</td></tr>))}</tbody>
            </table>
          </TableWrap>
          {entry.remarks && <p className="text-sm text-slate-500">{entry.remarks}</p>}
        </>}
      </Drawer>
    </div>
  );
}
