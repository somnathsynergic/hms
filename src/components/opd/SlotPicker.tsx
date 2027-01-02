"use client";
import { Alert, Skeleton } from "@/components/ui";
import { cn } from "@/lib/cn";
import { clock } from "@/lib/format";

export type Slot = { start_time: string; end_time: string; state: "free" | "booked" | "past" };

/** A doctor's slots of one day as buttons; only free ones can be chosen. `slots` is null while loading. */
export default function SlotPicker({ slots, selected, onPick, empty, canPick = true }: { slots: Slot[] | null; selected?: string; onPick: (s: Slot) => void; empty: string; canPick?: boolean }) {
  if (!slots) return <div className="flex flex-wrap gap-2" aria-label="Loading slots">{[0, 1, 2, 3].map((i) => <Skeleton key={i} className="!h-12 w-28" />)}</div>;
  if (!slots.length) return <Alert kind="info">{empty}</Alert>;
  return (
    <div className="grid grid-cols-[repeat(auto-fill,minmax(6.75rem,1fr))] gap-2">
      {slots.map((s) => {
        const free = s.state === "free", on = selected === s.start_time;
        return (
          <button key={s.start_time} type="button" disabled={!free || !canPick} aria-pressed={on} onClick={() => onPick(s)}
            className={cn("touch rounded-xl border px-2 py-2 text-sm font-semibold transition", on ? "border-brand-600 bg-brand-600 text-white"
              : free ? "border-brand-300 bg-white text-brand-700 enabled:cursor-pointer enabled:hover:bg-brand-50" : "border-slate-200 bg-slate-100 text-slate-600")}>
            {clock(s.start_time)}
            <span className="block text-xs font-normal">{on ? "Chosen" : free ? "Free" : s.state === "booked" ? "Booked" : "Past"}</span>
          </button>);
      })}
    </div>
  );
}
