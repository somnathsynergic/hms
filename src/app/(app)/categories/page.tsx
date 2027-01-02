"use client";
import { ActiveBadge } from "@/components/ui";
import CrudPage from "@/components/LazyCrudPage";

export default function Page() {
  return <CrudPage title="Category" endpoint="/categories" subtitle="Top level of product classification"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Category" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Category name", required: true }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }} />;
}
