"use client";
import { useEffect } from "react";
import { createPortal } from "react-dom";
import { X } from "lucide-react";
import { cn } from "@/lib/cn";

let openOverlays = 0; // the page behind stays still until the last one closes

function useOverlay(open: boolean, onClose: () => void) {
  useEffect(() => {
    if (!open) return;
    const k = (e: KeyboardEvent) => e.key === "Escape" && onClose();
    document.addEventListener("keydown", k);
    openOverlays++; document.body.style.overflow = "hidden";
    return () => { document.removeEventListener("keydown", k); if (--openOverlays === 0) document.body.style.overflow = ""; };
  }, [open, onClose]);
}

type Props = { open: boolean; onClose: () => void; title: string; subtitle?: string; footer?: React.ReactNode; children: React.ReactNode; as?: "form" | "div"; onSubmit?: React.FormEventHandler; className?: string };

function Shell({ kind, open, onClose, title, subtitle, footer, children, as = "div", onSubmit, className }: Props & { kind: "modal" | "drawer" }) {
  useOverlay(open, onClose);
  if (!open || typeof document === "undefined") return null;
  const Tag = as as "form";
  return createPortal(
    <div className={cn("animate-fade-in fixed inset-0 z-50 bg-brand-900/40 backdrop-blur-[2px]", kind === "modal" ? "grid place-items-center p-4" : "flex justify-end")}
      onMouseDown={(e) => e.target === e.currentTarget && onClose()}>
      <Tag onSubmit={onSubmit} role="dialog" aria-modal="true" aria-label={title}
        className={cn("flex max-h-full flex-col bg-white shadow-2xl", kind === "modal" ? "animate-slide-up w-full max-w-md overflow-hidden rounded-3xl" : "animate-slide-in-right h-full w-full", className)}>
        <div className="flex items-start justify-between gap-4 border-b border-brand-100 px-6 py-4">
          <div><h2 className="text-lg font-semibold text-ink">{title}</h2>{subtitle && <p className="text-sm text-slate-500">{subtitle}</p>}</div>
          <button type="button" aria-label="Close" className="btn-ghost btn-sm" onClick={onClose}><X className="size-4" /></button>
        </div>
        <div className="flex-1 space-y-5 overflow-y-auto px-6 py-6">{children}</div>
        {footer && <div className="flex justify-end gap-2 border-t border-brand-100 bg-brand-50/50 px-6 py-4 first:rounded-b-3xl">{footer}</div>}
      </Tag>
    </div>, document.body);
}
/** Centered dialog. */
export const Modal = (p: Props) => <Shell kind="modal" {...p} />;
/** Right-hand slide-over panel. */
export const Drawer = (p: Props) => <Shell kind="drawer" {...p} />;
