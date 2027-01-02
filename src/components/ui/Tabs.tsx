"use client";
import { useCallback, useEffect, useLayoutEffect, useRef, useState } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { cn } from "@/lib/cn";

export type TabDef = { key: string; label: string; icon?: React.ElementType; badge?: string | number; error?: boolean };

/** Animated tab bar. A white pill with a gradient underline slides to the active tab;
 *  when the tabs overflow, scroll buttons appear on either side. */
export function Tabs({ tabs, value, onChange, className }: { tabs: TabDef[]; value: string; onChange: (key: string) => void; className?: string }) {
  const refs = useRef<Record<string, HTMLButtonElement | null>>({});
  const scroller = useRef<HTMLDivElement>(null);
  const [ind, setInd] = useState({ left: 0, width: 0 });
  const [edge, setEdge] = useState({ left: false, right: false });

  const measure = useCallback(() => {
    const el = refs.current[value]; if (el) setInd({ left: el.offsetLeft, width: el.offsetWidth });
    const s = scroller.current; if (s) setEdge({ left: s.scrollLeft > 4, right: s.scrollLeft + s.clientWidth < s.scrollWidth - 4 });
  }, [value]);

  useLayoutEffect(measure, [measure, tabs.length]);
  useEffect(() => {
    refs.current[value]?.scrollIntoView({ block: "nearest", inline: "center", behavior: "smooth" });
    const s = scroller.current;
    window.addEventListener("resize", measure); s?.addEventListener("scroll", measure, { passive: true });
    const ro = s ? new ResizeObserver(measure) : null; if (s && ro) ro.observe(s);
    return () => { window.removeEventListener("resize", measure); s?.removeEventListener("scroll", measure); ro?.disconnect(); };
  }, [value, measure]);

  const nudge = (dir: 1 | -1) => scroller.current?.scrollBy({ left: dir * Math.max(200, scroller.current.clientWidth * 0.6), behavior: "smooth" });
  const arrow = "touch pointer-coarse:size-11 absolute top-1/2 z-20 grid size-8 -translate-y-1/2 place-items-center rounded-full bg-white text-brand-700 shadow-md ring-1 ring-brand-100 transition hover:scale-110 hover:bg-brand-50";

  return (
    <div className={cn("relative rounded-2xl bg-brand-50 ring-1 ring-brand-100", className)}>
      {edge.left && <>
        <span aria-hidden className="pointer-events-none absolute inset-y-0 left-0 z-10 w-14 rounded-l-2xl bg-gradient-to-r from-brand-50 via-brand-50/80 to-transparent" />
        <button type="button" aria-label="Scroll tabs left" onClick={() => nudge(-1)} className={cn(arrow, "left-1.5")}><ChevronLeft className="size-4" /></button></>}
      {edge.right && <>
        <span aria-hidden className="pointer-events-none absolute inset-y-0 right-0 z-10 w-14 rounded-r-2xl bg-gradient-to-l from-brand-50 via-brand-50/80 to-transparent" />
        <button type="button" aria-label="Scroll tabs right" onClick={() => nudge(1)} className={cn(arrow, "right-1.5")}><ChevronRight className="size-4" /></button></>}

      <div ref={scroller} role="tablist" className="relative flex gap-1 overflow-x-auto p-1.5 [scrollbar-width:none] [&::-webkit-scrollbar]:hidden">
        <span aria-hidden className="absolute bottom-1.5 top-1.5 rounded-xl bg-white shadow-md ring-1 ring-brand-100 transition-all duration-300 ease-out" style={{ left: ind.left, width: ind.width }}>
          <span className="absolute inset-x-4 bottom-0 h-[3px] rounded-full bg-gradient-to-r from-brand-500 to-coral" />
        </span>
        {tabs.map((t, i) => {
          const on = t.key === value;
          return (
            <button key={t.key} ref={(el) => { refs.current[t.key] = el; }} role="tab" aria-selected={on} type="button" onClick={() => onChange(t.key)}
              className={cn("touch relative z-10 flex shrink-0 cursor-pointer items-center gap-2 whitespace-nowrap rounded-xl px-4 py-2.5 text-[13px] font-medium transition-colors duration-200", on ? "text-brand-800" : "text-brand-800/60 hover:text-brand-800")}>
              {t.icon ? <t.icon className={cn("size-4 transition-colors", on ? "text-brand-600" : "text-brand-800/40")} />
                : <span className={cn("grid size-5 place-items-center rounded-full text-[11px]", on ? "bg-brand-600 text-white" : "bg-brand-100 text-brand-700")}>{i + 1}</span>}
              {t.label}
              {t.badge !== undefined && <span className="rounded-full bg-coral/20 px-1.5 text-[10px] font-semibold text-coral">{t.badge}</span>}
              {t.error && <span className="size-2 rounded-full bg-red-500" />}
            </button>);
        })}
      </div>
    </div>
  );
}
