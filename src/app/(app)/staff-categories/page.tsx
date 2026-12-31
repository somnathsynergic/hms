"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
import { ActiveBadge } from "@/components/ui";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });

export default function Page() {
  return <CrudPage title="Staff Category" endpoint="/staff-categories" eyebrow="HRMS" subtitle="Groups of medical staff, such as Doctor, Nurse, Allied Health, Pharmacy and Support"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Category" }, { key: "code_prefix", label: "Staff code prefix" }, { key: "designations_count", label: "Designations" },
      { key: "employees_count", label: "Employees" }, { key: "sort_order", label: "Order" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Category name", required: true },
      { key: "code_prefix", label: "Staff code prefix", required: true, hint: "2–4 letters used in employee codes, e.g. DR gives DR-0001" },
      { key: "description", label: "Description", type: "textarea" },
      { key: "sort_order", label: "Display order", type: "number", hint: "Lower numbers appear first in dropdowns" }, { key: "is_active", label: "Active", type: "checkbox" }]}
    defaults={{ sort_order: 0, is_active: true }} />;
}
