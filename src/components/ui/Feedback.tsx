import { Loader2 } from "lucide-react";
import { cn } from "@/lib/cn";

export const Spinner = ({ className }: { className?: string }) => <Loader2 className={cn("size-4 animate-spin", className)} />;

export function Alert({ kind = "error", children, className }: { kind?: "error" | "warn" | "info"; children: React.ReactNode; className?: string }) {
  const c = { error: "bg-red-50 text-red-700 border-red-200", warn: "bg-amber-50 text-amber-800 border-amber-200", info: "bg-sky-50 text-sky-800 border-sky-200" }[kind];
  return <div role="alert" className={cn("animate-fade-in rounded-xl border px-4 py-3 text-sm", c, className)}>{children}</div>;
}

type Tone = "green" | "red" | "amber" | "slate" | "blue";
// Literal class names so Tailwind can see them (dynamic `badge-${tone}` would be purged).
const TONE: Record<Tone, string> = { green: "badge-green", red: "badge-red", amber: "badge-amber", slate: "badge-slate", blue: "badge-blue" };
export const Badge = ({ tone = "slate", children, className }: { tone?: Tone | string; children: React.ReactNode; className?: string }) => <span className={cn(TONE[tone as Tone] ?? TONE.slate, className)}>{children}</span>;
export const ActiveBadge = ({ on }: { on: boolean }) => <Badge tone={on ? "green" : "slate"}>{on ? "Active" : "Inactive"}</Badge>;
export const Skeleton = ({ className }: { className?: string }) => <div className={cn("skeleton h-4", className)} />;

/** Table body placeholder: shimmering rows while loading, or an empty-state message. */
export function EmptyRow({ cols, loading, children = "No records found" }: { cols: number; loading?: boolean; children?: React.ReactNode }) {
  if (!loading) return <tr><td colSpan={cols} className="!py-14 text-center text-slate-500">{children}</td></tr>;
  return <>{Array.from({ length: 5 }, (_, r) => (
    <tr key={r}>{Array.from({ length: cols }, (_, c) => <td key={c}><Skeleton className={c === cols - 1 ? "ml-auto w-16" : c === 0 ? "w-20" : "w-3/4"} /></td>)}</tr>))}</>;
}
