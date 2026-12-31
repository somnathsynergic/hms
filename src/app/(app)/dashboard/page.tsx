"use client";
import { useEffect, useState } from "react";
import Link from "next/link";
import { BedDouble, CheckCircle2, Hospital, Lock, Sparkles, UserPlus, XCircle } from "lucide-react";
import { api } from "@/lib/api";
import { useAuth } from "@/components/AuthProvider";
import { Card, CardHeader, PageHeader, Skeleton, StatCard } from "@/components/ui";

export default function Dashboard() {
  const { tenant } = useAuth();
  const [wards, setWards] = useState<any[]>([]);
  const [beds, setBeds] = useState<any[]>([]);
  const [loaded, setLoaded] = useState(false);
  useEffect(() => { Promise.all([api("/wards"), api("/beds")]).then(([w, b]) => { setWards(w); setBeds(b.filter((x: any) => x.is_active)); setLoaded(true); }); }, []);
  const cnt = (s: string) => beds.filter((b) => b.status_name === s).length;
  const stats = [
    ["Wards", wards.length, Hospital, "bg-sky-50 text-sky-600"], ["Total beds", beds.length, BedDouble, "bg-brand-50 text-brand-600"],
    ["Vacant", cnt("Vacant"), CheckCircle2, "bg-emerald-50 text-emerald-600"], ["Occupied", cnt("Occupied"), XCircle, "bg-red-50 text-red-600"],
    ["Cleaning", cnt("Cleaning"), Sparkles, "bg-amber-50 text-amber-600"],
    ["Blocked", beds.length - cnt("Vacant") - cnt("Occupied") - cnt("Cleaning"), Lock, "bg-slate-100 text-slate-600"],
  ] as const;
  return (
    <div>
      <PageHeader title="Dashboard" subtitle={`Overview for ${tenant?.name}`} eyebrow="Overview">
        <Link href="/patients/new" className="btn-primary"><UserPlus className="size-4" />Register patient</Link>
      </PageHeader>
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-6">{stats.map(([label, value, icon, tone]) => <StatCard key={label} label={label} value={loaded ? value : <Skeleton className="h-7 w-10" />} icon={icon} tone={tone} />)}</div>
      <Card className="mt-6 overflow-hidden">
        <CardHeader icon={Hospital} title="Ward occupancy" subtitle="Occupied beds out of the beds in each ward" />
        <div className="divide-y divide-slate-100">
          {wards.map((w) => {
            const occ = beds.filter((b) => b.ward_id === w.id && b.status_name === "Occupied").length;
            const pct = w.bed_count ? Math.round((occ / w.bed_count) * 100) : 0;
            return (
              <div key={w.id} className="flex items-center gap-6 px-5 py-4">
                <div className="w-56"><div className="text-sm font-medium text-slate-800">{w.name}</div><div className="text-xs text-slate-500">{w.department_name}</div></div>
                <div className="h-2 flex-1 overflow-hidden rounded-full bg-slate-100"><div className="h-full rounded-full bg-gradient-to-r from-brand-400 to-brand-600 transition-all duration-700" style={{ width: `${pct}%` }} /></div>
                <div className="w-32 text-right text-xs text-slate-500">{occ}/{w.bed_count} occupied</div>
              </div>);
          })}
          {!loaded && Array.from({ length: 2 }, (_, i) => <div key={i} className="flex items-center gap-6 px-5 py-4"><Skeleton className="h-9 w-56" /><Skeleton className="h-2 flex-1" /><Skeleton className="w-32" /></div>)}
          {loaded && !wards.length && <div className="px-5 py-10 text-center text-sm text-slate-500">No wards yet. Add one in <Link href="/wards" className="text-brand-600 underline">Wards</Link>.</div>}
        </div>
      </Card>
    </div>
  );
}
