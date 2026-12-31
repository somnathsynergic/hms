"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
import { ActiveBadge } from "@/components/ui";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });

export default function Page() {
  return <CrudPage title="Payment Category" endpoint="/payment-categories" subtitle="Coverage types a patient can be admitted under, such as Govt Scheme, Insurance or Corporate"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Category" }, { key: "description", label: "Description" }, { key: "schemes_count", label: "Schemes" },
      { key: "sort_order", label: "Order" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Category name", required: true }, { key: "description", label: "Description", type: "textarea" },
      { key: "sort_order", label: "Display order", type: "number" }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ sort_order: 0, is_active: true }} />;
}
