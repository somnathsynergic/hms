"use client";
import { Suspense, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { Eye, EyeOff, HeartPulse, Lock, LogIn, User } from "lucide-react";
import { api } from "@/lib/api";
import { Alert, Button, Field, Input } from "@/components/ui";
import { useToast } from "@/components/Toast";
import Ambient from "@/components/Ambient";

function Form() {
  const router = useRouter();
  const toast = useToast();
  const next = useSearchParams().get("next") || "/dashboard";
  const [userId, setUserId] = useState("");
  const [password, setPassword] = useState("");
  const [show, setShow] = useState(false);
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const submit = async (e: React.FormEvent) => {
    e.preventDefault(); setBusy(true); setErr("");
    try {
      await api("/auth/login", { method: "POST", body: { user_id: userId, password } });
      toast("Signed in successfully. Redirecting…");
      router.replace(next.startsWith("/") && !next.startsWith("//") ? next : "/dashboard");
    } catch (x) { setErr((x as Error).message); setBusy(false); }
  };
  return (
    <form onSubmit={submit} className="animate-slide-up w-full max-w-[384px] rounded-[28px] bg-white/95 p-8 shadow-2xl shadow-black/20 backdrop-blur">
      <div className="mx-auto mb-3 grid size-12 place-items-center rounded-2xl bg-brand-50 ring-1 ring-brand-100"><HeartPulse className="size-6 text-brand-600" /></div>
      <h2 className="text-center text-xl font-semibold text-ink">Welcome back</h2>
      <p className="mb-6 mt-1 text-center text-xs text-slate-500">Sign in to HMS to continue</p>
      <div className="space-y-4">
        <Field label="User ID"><Input leftIcon={User} placeholder="Enter your user ID" autoFocus autoComplete="username" value={userId} onChange={(e) => setUserId(e.target.value)} required /></Field>
        <Field label="Password">
          <Input leftIcon={Lock} type={show ? "text" : "password"} placeholder="Enter your password" autoComplete="current-password" value={password} onChange={(e) => setPassword(e.target.value)} required
            right={<button type="button" aria-label="Toggle password" onClick={() => setShow((x) => !x)} className="text-slate-400 hover:text-brand-600">{show ? <EyeOff className="size-4" /> : <Eye className="size-4" />}</button>} /></Field>
        {err && <Alert>{err}</Alert>}
        <Button type="submit" size="lg" icon={LogIn} loading={busy} className="w-full rounded-xl bg-gradient-to-r from-brand-500 to-brand-800">{busy ? "Signing in…" : "Sign In"}</Button>
      </div>
      <p className="mt-6 text-center text-[11px] text-slate-400">© 2026 Life Safe Medical. All rights reserved.</p>
    </form>
  );
}

export default function Login() {
  return (
    <div className="relative grid min-h-screen overflow-hidden bg-gradient-to-br from-brand-900 via-brand-700 to-brand-500 lg:grid-cols-[1.15fr_1fr]">
      <Ambient dark />
      <div className="relative z-10 hidden flex-col justify-between p-12 text-white lg:flex">
        <div className="animate-fade-in">
          <div className="text-[34px] font-bold leading-none tracking-tight">LIFE SAFE <span className="text-coral">MEDICAL</span></div>
          <div className="mt-2 font-serif text-sm italic text-white/80">Leading you to better health…</div>
        </div>



        <div className="relative max-w-md animate-slide-up">
          <div className="absolute -left-24 top-1/2 size-80 -translate-y-1/2 rounded-full border border-white/15" />
          <div className="absolute -left-24 top-1/2 size-80 -translate-y-1/2 animate-ping-slow rounded-full border border-white/20" />
          <h1 className="text-4xl font-bold leading-tight tracking-tight">Precision care starts with precise systems.</h1>
          <p className="mt-4 text-sm leading-relaxed text-white/80">Register patients, manage wards and beds, and run tenant-wise hospital operations from a single, secure workspace.</p>
          <svg viewBox="0 0 400 60" className="mt-10 h-14 w-96" fill="none" stroke="#ff8a6b" strokeWidth="3" strokeLinejoin="round" strokeLinecap="round">
            <polyline points="0,40 90,40 110,8 135,52 160,40 215,40 235,4 262,56 285,40 400,40" strokeDasharray="1000" className="animate-pulse-line" /></svg>
        </div>
        <p className="text-xs text-white/70">© 2026 Life Safe Medical. All rights reserved.</p>
      </div>
      <div className="relative z-10 grid place-items-center p-6"><Suspense><Form /></Suspense></div>
    </div>
  );
}
