"use client";
import { useState } from "react";
import { Search, X } from "lucide-react";
import { cn } from "@/lib/cn";
import { Input } from "@/components/ui";

export type Choice = { id: number; label: string; sub?: string; search?: string };

/** Type-to-search dropdown. Filters `options` itself unless `onQuery` is given (the caller then searches). */
export default function SearchSelect({ label, value, options, onSelect, onQuery, placeholder, autoFocus, required = true }: {
  label: string; value: Choice | null; options: Choice[]; onSelect: (c: Choice | null) => void; onQuery?: (q: string) => void; placeholder?: string; autoFocus?: boolean; required?: boolean;
}) {
  const [q, setQ] = useState("");
  const [open, setOpen] = useState(false);
  const [at, setAt] = useState(0);
  const shown = (onQuery ? options : options.filter((o) => `${o.label} ${o.sub ?? ""} ${o.search ?? ""}`.toLowerCase().includes(q.toLowerCase()))).slice(0, 50);
  const pick = (c: Choice) => { onSelect(c); setOpen(false); setQ(""); };
  const key = (e: React.KeyboardEvent) => {
    if (e.key === "ArrowDown") { e.preventDefault(); setOpen(true); setAt((i) => Math.min(i + 1, shown.length - 1)); }
    else if (e.key === "ArrowUp") { e.preventDefault(); setAt((i) => Math.max(i - 1, 0)); }
    else if (e.key === "Enter") { e.preventDefault(); if (open && shown[at]) pick(shown[at]); }
    else if (e.key === "Escape" && open) { e.stopPropagation(); setOpen(false); }
  };

  return (
    <div className="field relative">
      <span className="field-label">{label}{required && <span className="ml-0.5 text-red-500">*</span>}</span>
      <Input leftIcon={Search} aria-label={label} role="combobox" aria-expanded={open} autoFocus={autoFocus} placeholder={placeholder} value={open ? q : value?.label ?? ""}
        onFocus={() => { setOpen(true); setQ(""); setAt(0); onQuery?.(""); }} onBlur={() => setOpen(false)} onKeyDown={key}
        onChange={(e) => { setOpen(true); setQ(e.target.value); setAt(0); onQuery?.(e.target.value); }}
        right={value ? <button type="button" aria-label={`Clear ${label}`} onClick={() => onSelect(null)} className="touch inline-flex items-center justify-center text-slate-400 hover:text-brand-600"><X className="size-4" /></button> : undefined} />
      {open && (
        <ul role="listbox" className="absolute z-40 mt-1 max-h-72 w-full overflow-y-auto rounded-2xl bg-white p-1.5 shadow-xl ring-1 ring-brand-100">
          {shown.map((o, i) => (
            <li key={o.id} role="option" aria-selected={i === at} onMouseDown={(e) => { e.preventDefault(); pick(o); (document.activeElement as HTMLElement)?.blur(); }} onMouseEnter={() => setAt(i)}
              className={cn("cursor-pointer rounded-xl px-3 py-2 text-sm", i === at ? "bg-brand-50" : "")}>
              <div className="font-medium text-ink">{o.label}</div>{o.sub && <div className="text-xs text-slate-500">{o.sub}</div>}
            </li>))}
          {!shown.length && <li className="px-3 py-2 text-sm text-slate-500">Nothing found</li>}
        </ul>)}
    </div>
  );
}
