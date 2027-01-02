"use client";
import { useRef } from "react";
import { Paperclip, X } from "lucide-react";
import { cn } from "@/lib/cn";

/** Label + control + hint/error wrapper. */
export function Field({ label, req, hint, error, children, className }: { label: string; req?: boolean; hint?: string; error?: string; children: React.ReactNode; className?: string }) {
  return (
    <label className={cn("field", className)}>
      <span className="field-label">{label}{req && <span className="ml-0.5 text-red-500">*</span>}</span>
      {children}
      {error ? <span className="mt-1 block text-xs text-red-600">{error}</span> : hint && <span className="hint">{hint}</span>}
    </label>
  );
}

type InputProps = React.ComponentProps<"input"> & { leftIcon?: React.ElementType; right?: React.ReactNode; invalid?: boolean };
export function Input({ leftIcon: Icon, right, invalid, className, ...p }: InputProps) {
  if (!Icon && !right) return <input className={cn("input", invalid && "!border-red-400", className)} {...p} />;
  return (
    <div className="relative">
      {Icon && <Icon className="pointer-events-none absolute left-3.5 top-1/2 size-4 -translate-y-1/2 text-slate-400" />}
      <input className={cn("input", Icon && "pl-10", !!right && "pr-10", invalid && "!border-red-400", className)} {...p} />
      {right && <div className="absolute right-3 top-1/2 -translate-y-1/2">{right}</div>}
    </div>
  );
}

export function Select({ className, variant = "default", ...p }: React.ComponentProps<"select"> & { variant?: "default" | "pill" }) {
  return <select className={cn(variant === "pill" ? "appearance-none rounded-full bg-white py-2 pl-9 pr-9 text-[13px] font-semibold text-ink shadow-sm outline-none ring-1 ring-brand-100 focus:ring-2 focus:ring-brand-500" : "input pr-8", className)} {...p} />;
}
export function Textarea({ className, ...p }: React.ComponentProps<"textarea">) {
  return <textarea rows={3} className={cn("input", className)} {...p} />;
}

export function Checkbox({ label, className, ...p }: React.ComponentProps<"input"> & { label: string }) {
  return (
    <label className={cn("touch flex cursor-pointer items-center gap-3 text-sm font-medium text-slate-700", className)}>
      <input type="checkbox" className="size-4 rounded accent-brand-600" {...p} />{label}
    </label>
  );
}

/** Styled file picker that returns a data URL; shows preview for images. */
export function FileInput({ value, onChange, accept, disabled, maxMB = 2 }: { value?: string | null; onChange: (dataUrl: string) => void; accept?: string; disabled?: boolean; maxMB?: number }) {
  const ref = useRef<HTMLInputElement>(null);
  const pick = (f: File) => {
    if (f.size > maxMB * 1_000_000) { alert(`File must be under ${maxMB} MB`); return; }
    const r = new FileReader(); r.onload = () => onChange(r.result as string); r.readAsDataURL(f);
  };
  const isImg = value?.startsWith("data:image");
  return (
    <div className="flex items-center gap-3 rounded-xl border border-dashed border-brand-300 bg-brand-50/60 p-3">
      {value && (isImg ? <img src={value} alt="" className="size-14 rounded-lg object-cover ring-1 ring-brand-200" /> : <span className="grid size-14 place-items-center rounded-lg bg-white text-brand-600 ring-1 ring-brand-200"><Paperclip className="size-5" /></span>)}
      <div className="min-w-0 flex-1 text-xs text-slate-500">{value ? "File attached" : `Click to upload (max ${maxMB} MB)`}</div>
      <input ref={ref} type="file" accept={accept} hidden onChange={(e) => e.target.files?.[0] && pick(e.target.files[0])} />
      {!disabled && <button type="button" className="btn-secondary btn-sm" onClick={() => ref.current?.click()}>{value ? "Replace" : "Choose"}</button>}
      {!disabled && value && <button type="button" aria-label="Remove file" className="btn-ghost btn-sm" onClick={() => onChange("")}><X className="size-4" /></button>}
    </div>
  );
}

/** Convenience: label + control in one. */
type FP = { label: string; req?: boolean; hint?: string; error?: string; className?: string };
export const InputField = ({ label, req, hint, error, className, ...p }: FP & InputProps) => <Field label={label} req={req} hint={hint} error={error} className={className}><Input required={req} invalid={!!error} {...p} /></Field>;
export const SelectField = ({ label, req, hint, error, className, children, ...p }: FP & React.ComponentProps<"select">) => <Field label={label} req={req} hint={hint} error={error} className={className}><Select required={req} {...p}>{children}</Select></Field>;
export const TextareaField = ({ label, req, hint, error, className, ...p }: FP & React.ComponentProps<"textarea">) => <Field label={label} req={req} hint={hint} error={error} className={className}><Textarea required={req} {...p} /></Field>;
