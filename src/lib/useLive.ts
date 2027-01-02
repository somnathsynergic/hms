import { useEffect, useRef } from "react";
import { LIVE_REFRESH_MS } from "@/config/constants";

/** Calls `refresh` every few seconds while the tab is visible, and as soon as it is looked at again. */
export function useLive(refresh: () => void, on = true) {
  const latest = useRef(refresh);
  useEffect(() => { latest.current = refresh; });
  useEffect(() => {
    if (!on) return;
    const run = () => { if (document.visibilityState === "visible") latest.current(); };
    const timer = setInterval(run, LIVE_REFRESH_MS);
    document.addEventListener("visibilitychange", run);
    return () => { clearInterval(timer); document.removeEventListener("visibilitychange", run); };
  }, [on]);
}
