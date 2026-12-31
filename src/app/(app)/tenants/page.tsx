"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
import { ActiveBadge } from "@/components/ui";
import { useAuth } from "@/components/AuthProvider";

export default function Page() {
  const { reloadTenants } = useAuth();
  return <CrudPage title="Tenant" subtitle="Hospitals and operator companies using the platform" endpoint="/tenants" onChanged={reloadTenants}
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Name" }, { key: "tenant_type", label: "Type" }, { key: "phone", label: "Phone" },
      { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Name", required: true },
      { key: "tenant_type", label: "Type", type: "select", options: "types", required: true },
      { key: "address", label: "Address", type: "textarea" }, { key: "phone", label: "Phone" }, { key: "email", label: "Email" },
      { key: "issues_ip_number", label: "IP numbers are issued by this system (we run the whole hospital)", type: "checkbox" },
      { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ tenant_type: "HOSPITAL", is_active: true }}
    optionSources={{ types: async () => [{ value: "HOSPITAL", label: "Hospital" }, { value: "OPERATOR", label: "Operator company" }] }} />;
}
