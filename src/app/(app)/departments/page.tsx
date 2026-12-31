"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
import { ActiveBadge } from "@/components/ui";

export default function Page() {
  return <CrudPage title="Department" subtitle="Departments active under the selected tenant" endpoint="/departments"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Name" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Name", required: true },
      { key: "description", label: "Description", type: "textarea" }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }} />;
}
