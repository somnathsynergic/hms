/** True when a filled-in value appears more than once, ignoring case and spaces at the ends. */
export function repeated(values: unknown[]) {
  const filled = values.map((v) => String(v ?? "").trim().toLowerCase()).filter(Boolean);
  return new Set(filled).size !== filled.length;
}
