"use client";
import { api } from "@/lib/api";
import { Badge } from "@/components/ui";
import CrudPage from "@/components/LazyCrudPage";
import { ACTIVE_STATUSES } from "@/config/constants";

export default function Page() {
  return <CrudPage title="Employee" endpoint="/employees" eyebrow="HRMS" subtitle="Doctors, nurses and other staff working at the selected tenant"
    cols={[{ key: "staff_code", label: "Staff code" }, { key: "full_name", label: "Name", render: (r) => `${r.title} ${r.full_name}` },
      { key: "staff_category_name", label: "Category", render: (r) => <Badge tone="blue">{r.staff_category_name}</Badge> }, { key: "designation_name", label: "Designation" },
      { key: "mobile", label: "Mobile" }, { key: "registration_no", label: "Registration no." },
      { key: "status", label: "Status", render: (r) => <Badge tone={r.status === "Active" ? "green" : "slate"}>{r.status}</Badge> }]}
    fields={[{ key: "staff_code", label: "Staff code", readOnly: true },
      { key: "staff_category_id", label: "Staff category", type: "select", options: "cat", required: true, readOnlyOnEdit: true, hint: "Cannot be changed after saving (it is part of the staff code)" },
      { key: "title", label: "Title", type: "select", options: "title", required: true }, { key: "full_name", label: "Full name", required: true },
      { key: "designation_id", label: "Designation", type: "select", options: "desig", required: true, dependsOn: "staff_category_id" },
      { key: "mobile", label: "Mobile" }, { key: "registration_no", label: "Registration no.", hint: "Medical council / nursing council number, if applicable" },
      { key: "department_id", label: "Department", type: "select", options: "dept" },
      { key: "specialty", label: "Specialty" },
      { key: "login_user_id", label: "User login", type: "select", options: "login", textValue: true, hint: "Needed for a doctor who uses the OPD screens" },
      { key: "status", label: "Status", type: "select", options: "status", required: true },
      { key: "created_by", label: "Created by", readOnly: true, hideOnAdd: true }, { key: "created_at", label: "Created on", readOnly: true, hideOnAdd: true, format: "datetime" },
      { key: "modified_by", label: "Modified by", readOnly: true, hideOnAdd: true }, { key: "modified_at", label: "Modified on", readOnly: true, hideOnAdd: true, format: "datetime" }]}
    defaults={{ status: "Active", title: "Dr." }}
    optionSources={{
      cat: async () => (await api("/staff-categories?active_only=true")).map((c: any) => ({ value: c.id, label: c.name })),
      desig: async () => (await api("/designations")).map((d: any) => ({ value: d.id, label: d.name, parent: d.staff_category_id })),
      dept: async () => (await api("/departments")).map((d: { id: number; name: string; is_active: boolean }) => ({ value: d.id, label: d.is_active ? d.name : `${d.name} (inactive)` })),
      login: async () => (await api("/employees/logins")).map((u: { user_id: string; name: string | null }) => ({ value: u.user_id, label: u.name ? `${u.user_id} · ${u.name}` : u.user_id })),
      title: async () => ["Dr.", "Mr.", "Ms.", "Mrs.", "Sr."].map((v) => ({ value: v, label: v })),
      status: async () => ACTIVE_STATUSES.map((v) => ({ value: v, label: v })),
    }} />;
}
