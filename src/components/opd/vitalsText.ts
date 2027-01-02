import { VITALS, type VitalKey } from "@/config/constants";

export type VitalsEntry = Record<VitalKey, number | null> & { id: number; recorded_at: string; created_by: string | null; is_cancelled: boolean; cancel_reason: string | null };

/** One set of readings as a line of text. */
export const vitalsText = (v: VitalsEntry) => [
  v.bp_systolic != null && `BP ${v.bp_systolic}/${v.bp_diastolic}`,
  ...VITALS.filter((f) => !f.key.startsWith("bp_") && v[f.key] != null).map((f) => `${f.label} ${v[f.key]}${f.key === "pain_score" ? "/10" : f.unit === "%" ? "%" : ` ${f.unit}`}`),
].filter(Boolean).join(" · ");
