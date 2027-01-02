"use client";
import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Eye, Pencil, Plus } from "lucide-react";
import { api } from "@/lib/api";
import BulkUpload from "@/components/BulkUpload";
import { Alert, Badge, Button, EmptyRow, IconButton, PageHeader, Pager, SearchBox, TableWrap } from "@/components/ui";
import { useList } from "@/lib/useList";
import { dmy } from "@/lib/format";
import { STOCK_IN_STATUS } from "@/config/constants";

type Data = Record<string, any>;

export default function Page() {
  const router = useRouter();
  const [rows, setRows] = useState<Data[] | null>(null);
  const [err, setErr] = useState("");
  useEffect(() => { api("/stock-in").then(setRows).catch((e) => setErr(e.message)); }, []);

  const { q, search, shown, pager } = useList(rows, (r) => [r.entry_no, r.invoice_no, r.vendor_name, dmy(r.entry_date)].join(" "));

  return (
    <div>
      <PageHeader title="Stock In" subtitle="Goods received into stock" eyebrow="Inventory">
        <BulkUpload kind="stock-in" onDone={(r) => router.push(`/stock-in/${r.id}`)} />
        <Button icon={Plus} onClick={() => router.push("/stock-in/new")}>New stock in</Button>
      </PageHeader>
      {err && <Alert className="mb-4">{err}</Alert>}
      <SearchBox value={q} onChange={search} placeholder="Search entry or invoice…" />
      <TableWrap>
        <table className="tbl">
          <thead><tr><th>Entry no</th><th>Date</th><th>Received into</th><th>Invoice no</th><th>Vendor</th><th>Items</th><th>Status</th><th className="w-28 text-right">Action</th></tr></thead>
          <tbody>
            {shown.map((r) => (
              <tr key={r.id}>
                <td className="font-semibold text-brand-700">{r.entry_no}</td><td>{dmy(r.entry_date)}</td><td>{r.store_name}</td><td>{r.invoice_no || "—"}</td><td>{r.vendor_name || "—"}</td><td>{r.items_count}</td><td><Badge tone={STOCK_IN_STATUS[r.status].tone}>{STOCK_IN_STATUS[r.status].label}</Badge></td>
                <td className="text-right"><IconButton icon={r.status === "DRAFT" ? Pencil : Eye} label={r.status === "DRAFT" ? "Edit / finalize" : "View"} onClick={() => router.push(`/stock-in/${r.id}`)} /></td>
              </tr>))}
            {(!rows || !shown.length) && <EmptyRow cols={8} loading={!rows && !err} />}
          </tbody>
        </table>
      </TableWrap>
      <Pager {...pager} />

    </div>
  );
}
