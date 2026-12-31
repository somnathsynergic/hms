"use client";
import { HeartPulse } from "lucide-react";
import { Skeleton } from "@/components/ui";

/** Animated loader shown while a page chunk or its data is loading. */
export function PageLoader({ label = "Loading…", full = false }: { label?: string; full?: boolean }) {
  return (
    <div className={`grid place-items-center ${full ? "min-h-screen bg-canvas" : "min-h-[50vh]"}`} role="status" aria-live="polite">
      <div className="flex flex-col items-center gap-4">
        <div className="relative grid size-16 place-items-center rounded-2xl bg-brand-50 ring-1 ring-brand-100">
          <span className="animate-ping-slow absolute inset-0 rounded-2xl border border-brand-400/60" />
          <HeartPulse className="animate-heartbeat size-8 text-brand-600" />
        </div>
        <svg viewBox="0 0 200 30" className="h-6 w-40" fill="none" stroke="#ff8a6b" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
          <polyline points="0,18 55,18 68,4 82,26 96,18 200,18" strokeDasharray="1000" className="animate-pulse-line" /></svg>
        <p className="text-sm font-medium text-slate-500">{label}</p>
      </div>
    </div>
  );
}

/** Page-shaped skeleton used by route-level loading states. */
export function PageSkeleton() {
  return (
    <div className="animate-fade-in" role="status" aria-label="Loading page">
      <Skeleton className="h-4 w-48" /><Skeleton className="mt-6 h-3 w-24" /><Skeleton className="mt-3 h-9 w-72" /><Skeleton className="mt-3 h-4 w-96" />
      <div className="mt-8 grid grid-cols-2 gap-4 lg:grid-cols-5">{Array.from({ length: 5 }, (_, i) => <Skeleton key={i} className="h-[88px] rounded-2xl" />)}</div>
      <div className="mt-6 space-y-3">{Array.from({ length: 5 }, (_, i) => <Skeleton key={i} className="h-12 w-full rounded-xl" />)}</div>
    </div>
  );
}
