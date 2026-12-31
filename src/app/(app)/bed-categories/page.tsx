"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
import { ActiveBadge } from "@/components/ui";

export default function Page() {
  return <CrudPage title="Bed Category" endpoint="/bed-categories" subtitle="Categories used to classify beds, such as General, Private or ICU"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Category" }, { key: "description", label: "Description" }, { key: "sort_order", label: "Order" }, { key: "beds_count", label: "Beds" },
      { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Category name", required: true }, { key: "description", label: "Description", type: "textarea" },
      { key: "sort_order", label: "Display order", type: "number", hint: "Lower numbers appear first in dropdowns" },
      { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ sort_order: 0, is_active: true }} />;
}
