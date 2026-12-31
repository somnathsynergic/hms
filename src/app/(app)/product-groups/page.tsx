"use client";
import dynamic from "next/dynamic";
import { api } from "@/lib/api";
import { PageLoader } from "@/components/PageLoader";
import { ActiveBadge } from "@/components/ui";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
const label = (x: any) => (x.is_active ? x.name : `${x.name} (inactive)`);

export default function Page() {
  return <CrudPage title="Group" endpoint="/product-groups" subtitle="Third level of product classification, under a subcategory"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Group" }, { key: "subcategory_name", label: "Subcategory" }, { key: "category_name", label: "Category" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "category_id", label: "Category", type: "select", options: "category", required: true },
      { key: "subcategory_id", label: "Subcategory", type: "select", options: "subcategory", dependsOn: "category_id", required: true },
      { key: "name", label: "Group name", required: true }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }}
    optionSources={{
      category: async () => (await api("/categories")).map((c: any) => ({ value: c.id, label: label(c) })),
      subcategory: async () => (await api("/subcategories")).map((s: any) => ({ value: s.id, label: label(s), parent: s.category_id })),
    }} />;
}
