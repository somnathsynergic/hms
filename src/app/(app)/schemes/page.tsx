"use client";
import dynamic from "next/dynamic";
import { api } from "@/lib/api";
import { PageLoader } from "@/components/PageLoader";
import { ActiveBadge, Badge } from "@/components/ui";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });

export default function Page() {
  return <CrudPage title="Scheme" endpoint="/schemes" subtitle="Schemes, insurers and corporates under each payment category (e.g. PM-JAY, CGHS under Govt Scheme)"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Scheme" }, { key: "payment_category_name", label: "Payment category", render: (r) => <Badge tone="blue">{r.payment_category_name}</Badge> },
      { key: "description", label: "Description" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "payment_category_id", label: "Payment category", type: "select", options: "cat", required: true },
      { key: "name", label: "Scheme name", required: true }, { key: "description", label: "Description", type: "textarea" }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }}
    optionSources={{ cat: async () => (await api("/payment-categories?active_only=true")).map((c: any) => ({ value: c.id, label: c.name })) }} />;
}
