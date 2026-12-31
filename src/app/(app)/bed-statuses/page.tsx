"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
import { ActiveBadge, Badge } from "@/components/ui";

const COLORS = [["green", "Green"], ["red", "Red"], ["amber", "Amber"], ["blue", "Blue"], ["slate", "Grey"]];

export default function Page() {
  return <CrudPage title="Bed Status" endpoint="/bed-statuses" subtitle="Statuses a bed can be in. Vacant is the default for every new bed."
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Status", render: (r) => <Badge tone={r.color}>{r.name}</Badge> }, { key: "description", label: "Description" },
      { key: "is_default", label: "Default", render: (r) => (r.is_default ? <Badge tone="blue">Default</Badge> : "—") },
      { key: "beds_count", label: "Beds" }, { key: "is_system", label: "Type", render: (r) => (r.is_system ? "System" : "Custom") },
      { key: "is_active", label: "Status flag", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Status name", required: true, hint: "System statuses cannot be renamed" },
      { key: "description", label: "Description", type: "textarea" },
      { key: "color", label: "Badge colour", type: "select", options: "colors", required: true },
      { key: "is_default", label: "Default status for new beds", type: "checkbox" }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ color: "slate", is_default: false, is_active: true }}
    optionSources={{ colors: async () => COLORS.map(([value, label]) => ({ value, label })) }} />;
}
