/** Preview of the line price. Mirrors app/shared/pricing.py in the API, which calculates the saved amounts. */
const paise = (v: number) => Math.round((v + Number.EPSILON) * 100) / 100;

/** A percentage for display, to two decimals at most. */
export const pct = (v: unknown) => Number(Number(v).toFixed(2));

export function priceLine(quantity: number, rate: number, discountPercent: number, gstRate: number, gstInclusive: boolean) {
  const gross = paise(quantity * rate);
  const discount = paise((gross * discountPercent) / 100);
  const after = paise(gross - discount);
  const taxable = gstInclusive ? paise((after * 100) / (100 + gstRate)) : after;
  const gst = gstInclusive ? paise(after - taxable) : paise((after * gstRate) / 100);
  return { gross, discount, taxable, gst, net: paise(taxable + gst) };
}
