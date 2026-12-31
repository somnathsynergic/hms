"use client";
import dynamic from "next/dynamic";
import { api } from "@/lib/api";
import { PageLoader } from "@/components/PageLoader";
import { ActiveBadge, Badge } from "@/components/ui";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });

export default function Page() {
  return <CrudPage title="Designation" endpoint="/designations" eyebrow="HRMS" subtitle="Job designations under each staff category"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Designation" }, { key: "staff_category_name", label: "Staff category", render: (r) => <Badge tone="blue">{r.staff_category_name}</Badge> },
      { key: "employees_count", label: "Employees" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "staff_category_id", label: "Staff category", type: "select", options: "cat", required: true },
      { key: "name", label: "Designation name", required: true }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }}
    optionSources={{ cat: async () => (await api("/staff-categories?active_only=true")).map((c: any) => ({ value: c.id, label: c.name })) }} />;
}
