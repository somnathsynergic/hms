import { Activity, BedDouble, HeartPulse, Pill, ShieldCheck, Stethoscope, Syringe, Thermometer } from "lucide-react";

// Deterministic pseudo-random so server and client render identically.
const rnd = (seed: number) => { let x = seed; return () => ((x = (x * 1664525 + 1013904223) % 4294967296) / 4294967296); };
const mk = (n: number, seed: number, f: (r: () => number, i: number) => object) => { const r = rnd(seed); return Array.from({ length: n }, (_, i) => f(r, i)); };

const BUBBLES = mk(16, 11, (r) => ({ left: r() * 100, size: 14 + r() * 50, dur: 11 + r() * 14, delay: -r() * 24 })) as { left: number; size: number; dur: number; delay: number }[];
const TWINKLES = mk(34, 7, (r) => ({ left: r() * 100, top: r() * 100, size: 3 + r() * 5, dur: 2.4 + r() * 3, delay: -r() * 5 })) as { left: number; top: number; size: number; dur: number; delay: number }[];
const CROSSES = mk(12, 23, (r) => ({ left: 3 + r() * 94, top: 3 + r() * 94, size: 18 + r() * 26, dur: 5 + r() * 5, delay: -r() * 7, coral: r() > 0.55 })) as { left: number; top: number; size: number; dur: number; delay: number; coral: boolean }[];

const TILES: [React.ElementType, string, string, boolean][] = [
  [Stethoscope, "left-[18%] top-[10%] size-16", "0s", false], [HeartPulse, "left-[38%] top-[6%] size-14", "1.2s", true],
  [Syringe, "left-[62%] top-[12%] size-14", "2.4s", false], [Pill, "left-[84%] top-[8%] size-16", "0.8s", true],
  [ShieldCheck, "left-[28%] top-[30%] size-14", "3.4s", true], [BedDouble, "left-[52%] top-[28%] size-16", "1.8s", false],
  [Thermometer, "left-[76%] top-[32%] size-12", "2.9s", true], [Activity, "left-[92%] top-[44%] size-12", "4s", false],
  [Syringe, "left-[14%] top-[52%] size-14", "0.4s", true], [Stethoscope, "left-[40%] top-[56%] size-14", "2.1s", false],
  [HeartPulse, "left-[66%] top-[58%] size-16", "3s", false], [Pill, "left-[22%] top-[78%] size-14", "1.5s", false],
  [ShieldCheck, "left-[48%] top-[82%] size-14", "0.6s", false], [BedDouble, "left-[72%] top-[84%] size-14", "2.6s", true],
  [Thermometer, "left-[90%] top-[80%] size-12", "3.6s", false], [Activity, "left-[8%] top-[30%] size-12", "1s", false],
];
const RINGS: [string, string, "brand" | "coral"][] = [["left-[30%] top-[45%] size-[26rem]", "0s", "brand"], ["right-[10%] top-[12%] size-72", "1.4s", "coral"], ["left-[8%] bottom-[8%] size-64", "0.7s", "brand"], ["right-[30%] bottom-[6%] size-80", "2.1s", "coral"]];
const ECG: [string, number, string][] = [["bottom-6 left-[20%] w-96", 0.7, "0s"], ["right-10 top-24 w-96", 0.6, "1s"], ["left-[35%] top-[44%] w-[28rem]", 0.45, "2s"], ["right-[8%] bottom-[22%] w-80", 0.55, "0.5s"], ["left-[6%] top-[18%] w-72", 0.5, "1.6s"]];

/** Full-screen animated backdrop (shared by the login screen and the app shell). `dark` = for dark gradient backgrounds. */
export default function Ambient({ dark = false }: { dark?: boolean }) {
  const A = dark
    ? { blobA: "bg-white/15", blobB: "bg-coral/25", blobC: "bg-brand-300/20", tile: "bg-white/15 text-white", tileC: "bg-coral/30 text-coral", ringB: "border-white/20", ringBp: "border-white/30", ringC: "border-coral/30", ringCp: "border-coral/40", bubble: "border-white/35 bg-white/5", dot: "bg-white", crossB: "text-white/35", crossC: "text-coral/60", dash: "border-white/25", ecgA: "#ff8a6b", ecgB: "#ffffff", orbit: "bg-coral" }
    : { blobA: "bg-brand-300/40", blobB: "bg-coral/25", blobC: "bg-brand-400/30", tile: "bg-brand-500/25 text-brand-600", tileC: "bg-coral/30 text-coral", ringB: "border-brand-500/25", ringBp: "border-brand-500/35", ringC: "border-coral/30", ringCp: "border-coral/40", bubble: "border-brand-500/30 bg-brand-400/10", dot: "bg-brand-500", crossB: "text-brand-500/40", crossC: "text-coral/55", dash: "border-brand-500/30", ecgA: "#ff8a6b", ecgB: "#2a9a90", orbit: "bg-coral" };
  // Calm mode (login): fewer elements, slower motion, softer opacity.
  const k = dark ? 1.9 : 1;
  const bubbles = dark ? BUBBLES.filter((_, i) => i % 2 === 0) : BUBBLES;
  const twinkles = dark ? TWINKLES.filter((_, i) => i % 2 === 0) : TWINKLES;
  const crosses = dark ? CROSSES.filter((_, i) => i % 2 === 0) : CROSSES;
  const tiles = dark ? TILES.filter((_, i) => i % 2 === 0) : TILES;
  const ecg = dark ? ECG.slice(0, 3) : ECG;
  return (
    <div aria-hidden className={`pointer-events-none fixed inset-0 z-0 overflow-hidden ${dark ? "opacity-55" : ""}`}>
      {/* drifting glow blobs */}
      <div className={`animate-drift absolute -left-24 -top-24 size-[28rem] rounded-full blur-3xl ${A.blobA}`} />
      <div className={`animate-drift absolute -bottom-32 left-1/3 size-[34rem] rounded-full blur-3xl ${A.blobB}`} style={{ animationDelay: "-6s", animationDuration: "20s" }} />
      <div className={`animate-drift absolute -right-24 top-1/4 size-[28rem] rounded-full blur-3xl ${A.blobC}`} style={{ animationDelay: "-3s" }} />

      {/* pulsing rings */}
      {RINGS.map(([pos, d, c], i) => (
        <span key={i}><span className={`absolute rounded-full border ${pos} ${c === "coral" ? A.ringC : A.ringB}`} />
          <span className={`absolute animate-ping-slow rounded-full border ${pos} ${c === "coral" ? A.ringCp : A.ringBp}`} style={{ animationDelay: d }} /></span>))}

      {/* rotating dashed rings with an orbiting dot */}
      <div className={`animate-spin-slow absolute left-[55%] top-[35%] size-[22rem] rounded-full border border-dashed ${A.dash}`}><span className={`absolute -top-1.5 left-1/2 size-3 rounded-full ${A.orbit}`} /></div>
      <div className={`animate-spin-rev absolute left-[2%] top-[58%] size-72 rounded-full border border-dashed ${A.dash}`}><span className={`absolute -top-1.5 left-1/2 size-3 rounded-full ${A.dot}`} /></div>
      <div className={`animate-spin-slow absolute right-[2%] bottom-[6%] size-56 rounded-full border border-dashed ${A.dash}`}><span className={`absolute -top-1.5 left-1/2 size-2.5 rounded-full ${A.orbit}`} /></div>

      {/* rising bubbles */}
      {bubbles.map((b, i) => <span key={i} className={`animate-rise absolute -bottom-20 rounded-full border ${A.bubble}`} style={{ left: `${b.left}%`, width: b.size, height: b.size, animationDuration: `${b.dur * k}s`, animationDelay: `${b.delay}s` }} />)}

      {/* twinkling dots */}
      {twinkles.map((t, i) => <span key={i} className={`animate-twinkle absolute rounded-full ${A.dot}`} style={{ left: `${t.left}%`, top: `${t.top}%`, width: t.size, height: t.size, animationDuration: `${t.dur * k}s`, animationDelay: `${t.delay}s` }} />)}

      {/* swaying medical crosses */}
      {crosses.map((c, i) => (
        <svg key={i} viewBox="0 0 24 24" className={`animate-sway absolute ${c.coral ? A.crossC : A.crossB}`} style={{ left: `${c.left}%`, top: `${c.top}%`, width: c.size, height: c.size, animationDuration: `${c.dur * k}s`, animationDelay: `${c.delay}s` }} fill="currentColor">
          <path d="M9 2h6v7h7v6h-7v7H9v-7H2V9h7z" /></svg>))}

      {/* floating icon tiles (some with a heartbeat pulse) */}
      {tiles.map(([I, pos, d, coral], i) => (
        <div key={i} className={`animate-float absolute grid place-items-center rounded-2xl backdrop-blur ${pos} ${coral ? A.tileC : A.tile}`} style={{ animationDelay: d, animationDuration: `${6 * k}s` }}>
          <I className={`size-1/2 ${i % 4 === 1 ? "animate-heartbeat" : ""}`} /></div>))}

      {/* self-drawing ECG lines */}
      {ecg.map(([pos, op, d], i) => (
        <svg key={i} viewBox="0 0 400 60" className={`absolute h-14 ${pos}`} style={{ opacity: op }} fill="none" stroke={i % 2 ? A.ecgB : A.ecgA} strokeWidth="3" strokeLinejoin="round" strokeLinecap="round">
          <polyline points="0,40 90,40 110,8 135,52 160,40 215,40 235,4 262,56 285,40 400,40" strokeDasharray="1000" className="animate-pulse-line" style={{ animationDelay: d, animationDuration: `${3.5 * k}s` }} /></svg>))}
    </div>
  );
}
