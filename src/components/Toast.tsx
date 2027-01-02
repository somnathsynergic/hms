"use client";
import { createContext, useCallback, useContext, useState } from "react";
import { CheckCircle2, X, XCircle } from "lucide-react";

type T = { id: number; msg: string; kind: "success" | "error" };
const Ctx = createContext<(msg: string, kind?: "success" | "error") => void>(() => {});
export const useToast = () => useContext(Ctx);

export function ToastProvider({ children }: { children: React.ReactNode }) {
  const [items, setItems] = useState<T[]>([]);
  const dismiss = (id: number) => setItems((x) => x.filter((t) => t.id !== id));
  const push = useCallback((msg: string, kind: "success" | "error" = "success") => {
    const id = Date.now() + Math.random();
    setItems((x) => [...x, { id, msg, kind }]);
    setTimeout(() => dismiss(id), 3500);
  }, []);
  return (
    <Ctx.Provider value={push}>
      {children}
      <div className="fixed right-6 top-5 z-[100] space-y-3 print:hidden">
        {items.map((t) => (
          <div key={t.id} className={`animate-toast-in flex min-w-72 items-center gap-3 rounded-xl border-l-4 bg-white px-4 py-3 text-sm shadow-xl ${t.kind === "success" ? "border-emerald-500" : "border-red-500"}`}>
            {t.kind === "success" ? <CheckCircle2 className="size-5 text-emerald-500" /> : <XCircle className="size-5 text-red-500" />}
            <span className="flex-1 text-slate-700">{t.msg}</span>
            <button onClick={() => dismiss(t.id)} className="text-slate-400 hover:text-slate-600"><X className="size-4" /></button>
          </div>))}
      </div>
    </Ctx.Provider>
  );
}
