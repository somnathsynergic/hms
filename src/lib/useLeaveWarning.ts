import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";

/** While `dirty`, asks before the tab is closed or reloaded, and holds back a link click until the user agrees.
 *  The browser's own Back button and the hospital list are not caught. */
export function useLeaveWarning(dirty: boolean) {
  const router = useRouter();
  const [to, setTo] = useState<string | null>(null);
  useEffect(() => {
    if (!dirty) return;
    const unload = (e: BeforeUnloadEvent) => e.preventDefault();
    const click = (e: MouseEvent) => {
      const href = (e.target as HTMLElement).closest("a[href]")?.getAttribute("href");
      if (href?.startsWith("/")) { e.preventDefault(); setTo(href); }
    };
    window.addEventListener("beforeunload", unload);
    document.addEventListener("click", click, true);
    return () => { window.removeEventListener("beforeunload", unload); document.removeEventListener("click", click, true); };
  }, [dirty]);
  return { asking: to !== null, stay: () => setTo(null), leave: () => { if (to) router.push(to); setTo(null); } };
}
