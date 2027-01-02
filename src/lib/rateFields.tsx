/** Columns and fields shared by the Package and Rate Card screens. */
import { Badge } from "@/components/ui";
import type { Col, FieldDef } from "@/components/CrudPage";
import { PERIOD_TONE } from "@/config/constants";
import { dmy } from "@/lib/format";

export const options = (list: string[]) => async () => list.map((v) => ({ value: v, label: v }));

export const DATE_COLS: Col[] = [
  { key: "effective_from", label: "From", render: (r) => dmy(r.effective_from) },
  { key: "effective_to", label: "To", render: (r) => dmy(r.effective_to) },
  { key: "status", label: "Status", render: (r) => <Badge tone={PERIOD_TONE[r.status]}>{r.status}</Badge> },
];
export const DATE_FIELDS: FieldDef[] = [
  { key: "effective_from", label: "Effective from", type: "date", required: true },
  { key: "effective_to", label: "Effective to", type: "date", hint: "Leave empty if it has no end date" },
  { key: "is_active", label: "Active", type: "checkbox" },
];
