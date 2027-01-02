"use client";
import { useEffect, useRef, useState } from "react";
import { createPortal } from "react-dom";
import Link from "next/link";
import { cn } from "@/lib/cn";

/** Click-triggered floating panel. `children` receives a close() helper. */
export function Popover({ trigger, children, align = "right", className }: {
  trigger: (open: boolean) => React.ReactNode; children: (close: () => void) => React.ReactNode; align?: "left" | "right"; className?: string;
}) {
  const [open, setOpen] = useState(false);
  const ref = useRef<HTMLDivElement>(null);
  useEffect(() => {
    if (!open) return;
    const down = (e: MouseEvent) => !ref.current?.contains(e.target as Node) && setOpen(false);
    const key = (e: KeyboardEvent) => e.key === "Escape" && setOpen(false);
    document.addEventListener("mousedown", down); document.addEventListener("keydown", key);
    return () => { document.removeEventListener("mousedown", down); document.removeEventListener("keydown", key); };
  }, [open]);
  return (
    <div ref={ref} className="relative">
      <div onClick={() => setOpen((o) => !o)}>{trigger(open)}</div>
      {open && <div className={cn("animate-toast-in absolute z-40 mt-2 min-w-44 rounded-2xl bg-white p-1.5 shadow-xl ring-1 ring-brand-100", align === "right" ? "right-0" : "left-0", className)}>{children(() => setOpen(false))}</div>}
    </div>
  );
}

const menuItem = "touch flex w-full items-center gap-2.5 rounded-xl px-3 py-2 text-sm transition";
const plain = "text-slate-700 hover:bg-brand-50";

/** Menu for a table row. It is drawn on the page body, so a scrolling table does not cut it off. */
export function RowMenu({ label, trigger, children }: { label: string; trigger: React.ReactNode; children: (close: () => void) => React.ReactNode }) {
  const [at, setAt] = useState<React.CSSProperties | null>(null);
  const button = useRef<HTMLButtonElement>(null);
  const menu = useRef<HTMLDivElement>(null);
  const open = !!at;
  const toggle = () => {
    if (open) return setAt(null);
    const r = button.current!.getBoundingClientRect();
    const right = document.documentElement.clientWidth - r.right;
    // open upwards when there is not enough room below
    setAt(window.innerHeight - r.bottom < 280 ? { right, bottom: window.innerHeight - r.top + 6 } : { right, top: r.bottom + 6 });
  };
  useEffect(() => {
    if (!open) return;
    const close = () => setAt(null);
    const down = (e: MouseEvent) => !menu.current?.contains(e.target as Node) && !button.current?.contains(e.target as Node) && close();
    const key = (e: KeyboardEvent) => e.key === "Escape" && close();
    document.addEventListener("mousedown", down); document.addEventListener("keydown", key);
    window.addEventListener("resize", close); window.addEventListener("scroll", close, true);
    return () => {
      document.removeEventListener("mousedown", down); document.removeEventListener("keydown", key);
      window.removeEventListener("resize", close); window.removeEventListener("scroll", close, true);
    };
  }, [open]);
  return (
    <>
      <button ref={button} type="button" aria-label={label} aria-expanded={open} onClick={toggle}
        className="touch inline-flex h-8 cursor-pointer items-center gap-1 rounded-lg bg-brand-50 px-2.5 text-xs font-semibold text-brand-700 ring-1 ring-inset ring-brand-200 transition hover:bg-brand-100">{trigger}</button>
      {at && createPortal(<div ref={menu} style={at} className="fixed z-40 min-w-56 rounded-2xl bg-white p-1.5 text-left shadow-xl ring-1 ring-brand-100">{children(() => setAt(null))}</div>, document.body)}
    </>
  );
}

export function MenuLink({ icon: Icon, href, children }: { icon: React.ElementType; href: string; children: React.ReactNode }) {
  return <Link href={href} className={cn(menuItem, plain)}><Icon className="size-4" />{children}</Link>;
}

export function MenuItem({ icon: Icon, danger, className, children, ...p }: React.ComponentProps<"button"> & { icon?: React.ElementType; danger?: boolean }) {
  return (
    <button type="button" className={cn(menuItem, danger ? "text-red-600 hover:bg-red-50" : plain, className)} {...p}>
      {Icon && <Icon className="size-4" />}{children}
    </button>
  );
}
