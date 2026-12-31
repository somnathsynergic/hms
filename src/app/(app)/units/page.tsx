"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
import { ActiveBadge } from "@/components/ui";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });

export default function Page() {
  return <CrudPage title="Unit" endpoint="/units" subtitle="Units in which products are bought and issued"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Unit" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Unit name", required: true }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }} />;
}
