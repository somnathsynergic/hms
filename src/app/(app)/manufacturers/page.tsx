"use client";
import { ActiveBadge } from "@/components/ui";
import CrudPage from "@/components/LazyCrudPage";

export default function Page() {
  return <CrudPage title="Manufacturer" endpoint="/manufacturers" subtitle="Makers of devices, consumables and drugs"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Manufacturer" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Manufacturer name", required: true }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }} />;
}
