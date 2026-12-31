"use client";
import dynamic from "next/dynamic";
import { api } from "@/lib/api";
import { PageLoader } from "@/components/PageLoader";
import { ActiveBadge } from "@/components/ui";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });

export default function Page() {
  return <CrudPage title="Subcategory" endpoint="/subcategories" subtitle="Second level of product classification, under a category"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Subcategory" }, { key: "category_name", label: "Category" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "category_id", label: "Category", type: "select", options: "category", required: true },
      { key: "name", label: "Subcategory name", required: true }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }}
    optionSources={{ category: async () => (await api("/categories")).map((c: any) => ({ value: c.id, label: c.is_active ? c.name : `${c.name} (inactive)` })) }} />;
}
