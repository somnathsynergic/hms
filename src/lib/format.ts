/** Dates and money as the screens show them. */

/** A date "2027-01-31" as 31-01-2027. */
export const dmy = (v?: string) => (v ? v.split("-").reverse().join("-") : "—");
/** The day of a timestamp as 31-01-2027. */
export const dmyStamp = (v?: string) => (v ? new Date(v).toLocaleDateString("en-GB").replaceAll("/", "-") : "—");
export const dateTime = (v?: string | null) => (v ? new Date(v).toLocaleString("en-IN", { dateStyle: "medium", timeStyle: "short" }) : "—");

/** Today, or a number of days back, as the value of a date input. */
export const daysAgo = (days: number) => new Date(Date.now() - days * 86400000).toLocaleDateString("en-CA");
export const today = () => daysAgo(0);
/** A time as the value of a datetime-local input. */
export const localDateTime = (d: Date = new Date()) => new Date(d.getTime() - d.getTimezoneOffset() * 60000).toISOString().slice(0, 16);

/** A time "13:05:00" as 1:05 pm. */
export const clock = (v: string) => {
  const [h, m] = v.split(":").map(Number);
  return `${h % 12 || 12}:${String(m).padStart(2, "0")} ${h < 12 ? "am" : "pm"}`;
};

/** ₹123456.00 */
export const rupees = (v: unknown) => (v == null ? "—" : `₹${Number(v).toFixed(2)}`);
/** ₹1,23,456.00 */
export const rupeesGrouped = (v: unknown, maximumFractionDigits?: number) =>
  v == null ? "—" : `₹${Number(v).toLocaleString("en-IN", { minimumFractionDigits: 2, maximumFractionDigits })}`;
