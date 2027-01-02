"use client";
import { ActiveBadge } from "@/components/ui";
import CrudPage from "@/components/LazyCrudPage";
import { useAuth } from "@/components/AuthProvider";
import { TEST_TYPES } from "@/config/constants";

const types = async () => TEST_TYPES.map((t) => ({ value: t, label: t }));

export default function Page() {
  const rights = useAuth().opd.TEST_LIST;
  return <CrudPage title="Test" heading="Test list" eyebrow="OPD" endpoint="/tests" subtitle="Laboratory and radiology tests a doctor can order"
    canAdd={!!rights?.add} canEdit={!!rights?.edit} bulk={false} empty={rights?.add ? "No tests yet. Press Add Test to start the list." : "No tests yet. Ask the administrator to add them."}
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Test" }, { key: "test_type", label: "Type" }, { key: "is_active", label: "Status", render: (r) => <ActiveBadge on={r.is_active} /> }]}
    fields={[{ key: "code", label: "Code", readOnly: true }, { key: "name", label: "Test name", required: true }, { key: "test_type", label: "Type", type: "select", options: "types", textValue: true, required: true }, { key: "is_active", label: "Active", type: "checkbox" }]}
    optionSources={{ types }} defaults={{ is_active: true, test_type: "Laboratory" }} />;
}
