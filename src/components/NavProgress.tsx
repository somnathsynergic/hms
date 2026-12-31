"use client";
import { useEffect, useState } from "react";
import { usePathname } from "next/navigation";

/** Thin top bar shown from the moment an internal link is clicked until the new route renders. */
export default function NavProgress() {
  const path = usePathname();
  const [busy, setBusy] = useState(false);
  useEffect(() => { setBusy(false); }, [path]);
  useEffect(() => {
    const click = (e: MouseEvent) => {
      const a = (e.target as HTMLElement).closest("a");
      if (!a || e.defaultPrevented || e.metaKey || e.ctrlKey || a.target === "_blank") return;
      const u = new URL(a.href, location.href);
      if (u.origin === location.origin && u.pathname !== location.pathname) { setBusy(true); setTimeout(() => setBusy(false), 8000); }
    };
    document.addEventListener("click", click, true); return () => document.removeEventListener("click", click, true);
  }, []);
  if (!busy) return null;
  return <div className="fixed inset-x-0 top-0 z-[90] h-[3px] overflow-hidden bg-brand-100"><div className="animate-progress h-full w-2/5 rounded-full bg-gradient-to-r from-brand-500 to-coral" /></div>;
}
