"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
import { ActiveBadge, Badge } from "@/components/ui";
import { api } from "@/lib/api";


export default function Page() {
  return <CrudPage title="Bed" subtitle="Beds are Vacant by default until a patient is admitted" endpoint="/beds"
    cols={[{ key: "bed_no", label: "Bed No." }, { key: "ward_name", label: "Ward" }, { key: "category_name", label: "Category" },
      { key: "status_name", label: "Status", render: (r) => <Badge tone={r.status_color}>{r.status_name}</Badge> },
      { key: "is_active", label: "Active", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "ward_id", label: "Ward", type: "select", options: "ward", required: true },
      { key: "bed_no", label: "Bed No. (alphanumeric)", required: true },
      { key: "bed_category_id", label: "Bed category", type: "select", options: "cat", required: true },
      { key: "bed_status_id", label: "Bed status", type: "select", options: "status", hint: "Defaults to Vacant for a new bed" },
      { key: "remarks", label: "Remarks", type: "textarea" }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }}
    optionSources={{
      ward: async () => (await api("/wards")).filter((w: any) => w.is_active).map((w: any) => ({ value: w.id, label: `${w.name} · ${w.ward_type} (${w.bed_count} beds)` })),
      cat: async () => (await api("/bed-categories?active_only=true")).map((c: any) => ({ value: c.id, label: c.name })),
      status: async () => (await api("/bed-statuses?active_only=true")).map((c: any) => ({ value: c.id, label: c.name })),
    }} />;
}
