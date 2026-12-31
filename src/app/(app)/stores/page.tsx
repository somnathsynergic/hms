"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
import { ActiveBadge } from "@/components/ui";
import { api } from "@/lib/api";

const TYPES = ["Main store", "Pharmacy", "OT", "Ward"];

export default function Page() {
  return <CrudPage title="Stock Point" eyebrow="Inventory" subtitle="Main store, pharmacy, OT and ward stock, each with its own balance" endpoint="/stores"
    cols={[{ key: "name", label: "Name" }, { key: "store_type", label: "Type" }, { key: "ward_name", label: "Ward", render: (r) => r.ward_name ?? "—" },
      { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "name", label: "Name", required: true }, { key: "store_type", label: "Type", type: "select", options: "type", required: true },
      { key: "ward_id", label: "Ward", type: "select", options: "ward", showIf: (d) => d.store_type === "Ward" }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ is_active: true }}
    optionSources={{ type: async () => TYPES.map((v) => ({ value: v, label: v })), ward: async () => (await api("/wards")).filter((w: any) => w.is_active).map((w: any) => ({ value: w.id, label: w.name })) }} />;
}
