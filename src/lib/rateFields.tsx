/** Columns and fields shared by the Package and Rate Card screens. */
import { Badge } from "@/components/ui";
import type { Col, FieldDef } from "@/components/CrudPage";

const day = (v?: string) => (v ? v.split("-").reverse().join("-") : "—");
export const money = (v: unknown) => `₹${Number(v).toLocaleString("en-IN", { minimumFractionDigits: 2 })}`;
export const options = (list: string[]) => async () => list.map((v) => ({ value: v, label: v }));

const TONE: Record<string, "green" | "amber" | "slate"> = { Current: "green", Upcoming: "amber", Ended: "slate", Inactive: "slate" };
export const DATE_COLS: Col[] = [
  { key: "effective_from", label: "From", render: (r) => day(r.effective_from) },
  { key: "effective_to", label: "To", render: (r) => day(r.effective_to) },
  { key: "status", label: "Status", render: (r) => <Badge tone={TONE[r.status]}>{r.status}</Badge> },
];
export const DATE_FIELDS: FieldDef[] = [
  { key: "effective_from", label: "Effective from", type: "date", required: true },
  { key: "effective_to", label: "Effective to", type: "date", hint: "Leave empty if it has no end date" },
  { key: "is_active", label: "Active", type: "checkbox" },
];
export const today = () => new Date().toLocaleDateString("en-CA");
