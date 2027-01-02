"use client";
import { ActiveBadge } from "@/components/ui";
import CrudPage from "@/components/LazyCrudPage";

export default function Page() {
  return <CrudPage title="Unit" endpoint="/units" subtitle="Units in which products are bought and issued"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Unit" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Unit name", required: true }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }} />;
}
