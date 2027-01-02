"use client";
import CrudPage from "@/components/LazyCrudPage";
import { ActiveBadge } from "@/components/ui";
import { api } from "@/lib/api";
import { WARD_TYPES } from "@/config/constants";

export default function Page() {
  return <CrudPage title="Ward" subtitle="Wards belong to a department. The bed count comes from the beds added to each ward" endpoint="/wards"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Ward" }, { key: "department_name", label: "Department" },
      { key: "ward_type", label: "Type" }, { key: "bed_count", label: "Beds" },
      { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "department_id", label: "Department", type: "select", options: "dept", required: true },
      { key: "name", label: "Ward name", required: true },
      { key: "ward_type", label: "Ward type", type: "select", options: "type", required: true }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }}
    optionSources={{ type: async () => WARD_TYPES.map((v) => ({ value: v, label: v })), dept: async () => (await api("/departments")).filter((d: any) => d.is_active).map((d: any) => ({ value: d.id, label: d.name })) }} />;
}
