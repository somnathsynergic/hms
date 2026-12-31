"use client";
import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Eye, Plus } from "lucide-react";
import { api } from "@/lib/api";
import { useToast } from "@/components/Toast";
import { Alert, Badge, Button, Drawer, EmptyRow, IconButton, PageHeader, Pager, SearchBox, TableWrap } from "@/components/ui";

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
  useEffect(() => { api("/damages").then(setRows).catch((e) => setErr(e.message)); }, []);

  const toast = useToast();
  const [busy, setBusy] = useState(false);
  const decide = async (action: "approve" | "reject") => {
    if (!entry) return; setErr(""); setBusy(true);
    try { await api(`/damages/${entry.id}/${action}`, { method: "POST" }); toast(`${entry.damage_no} ${action === "approve" ? "approved; stock reduced" : "rejected"}`); setEntry(null); setRows(await api("/damages")); }
    catch (x) { setErr((x as Error).message); } finally { setBusy(false); }
  };
  const view = async (id: number) => { try { setEntry(await api(`/damages/${id}`)); } catch (x) { setErr((x as Error).message); } };
  const filtered = (rows ?? []).filter((r) => [r.damage_no, r.reason, r.remarks, day(r.damage_date)].join(" ").toLowerCase().includes(q.toLowerCase()));
  const shown = filtered.slice((page - 1) * size, page * size);

  return (
    <div>
      <PageHeader title="Damage" subtitle="Stock written off" eyebrow="Inventory">
        <Button icon={Plus} onClick={() => router.push("/damage/new")}>New damage entry</Button>
      </PageHeader>
      {err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={(v) => { setQ(v); setPage(1); }} placeholder="Search…" />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Entry no</th><th>Date</th><th>Stock point</th><th>Reason</th><th>Items</th><th>Value</th><th>Status</th><th className="w-28 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={r.id}>
                <td className="font-semibold text-brand-700">{r.damage_no}</td><td>{day(r.damage_date)}</td><td>{r.store_name}</td><td>{r.reason}</td><td>{r.items_count}</td><td>{r.stock_value == null ? "—" : `₹${Number(r.stock_value).toFixed(2)}`}</td><td><Badge tone={r.status === "Approved" ? "green" : r.status === "Pending" ? "amber" : "red"}>{r.status}</Badge></td>
                <td className="text-right"><IconButton icon={Eye} label="View" onClick={() => view(r.id)} /></td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={8} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager total={filtered.length} page={page} size={size} setPage={setPage} setSize={setSize} />

      <Drawer open={!!entry} onClose={() => setEntry(null)} title={entry?.damage_no ?? ""}
        subtitle={entry ? `${day(entry.damage_date)} · ${entry.reason}` : ""}
        footer={<><Button variant="secondary" onClick={() => setEntry(null)}>Close</Button>
          {entry?.status === "Pending" && <><Button variant="danger" loading={busy} onClick={() => decide("reject")}>Reject</Button><Button loading={busy} onClick={() => decide("approve")}>Approve</Button></>}</>}>
        {entry && <>
          <TableWrap>
            <table className="tbl">
              <thead><tr><th>Product</th><th>Batch</th><th>Expiry</th><th className="text-right">Quantity</th></tr></thead>
              <tbody>{entry.items.map((i: Data) => (
                <tr key={i.id}><td>{i.product_name}</td><td>{i.batch_no || "—"}</td><td>{day(i.expiry_date)}</td><td className="text-right">{Number(i.quantity)} {i.unit_name}</td></tr>))}</tbody>
            </table>
          </TableWrap>
          {entry.remarks && <p className="text-sm text-slate-500">{entry.remarks}</p>}
          {entry.note && <p className="text-sm text-slate-500">{entry.note}</p>}
          <p className="text-sm text-slate-600">{entry.status}{entry.approved_by ? ` by ${entry.approved_by}` : ", waiting for approval"}. Entered by {entry.created_by}.</p>
          {entry.photo?.startsWith("data:image") && <img src={entry.photo} alt="Damage" className="max-h-64 rounded-lg ring-1 ring-brand-100" />}
          {entry.photo?.startsWith("data:application") && <a href={entry.photo} download={`${entry.damage_no}.pdf`} className="text-sm text-brand-700 underline">Download attachment</a>}
          {err && <Alert>{err}</Alert>}
        </>}
      </Drawer>
    </div>
  );
}
