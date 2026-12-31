"use client";
import { useEffect, useState } from "react";
import { useParams } from "next/navigation";
import { api } from "@/lib/api";
import StockInForm from "@/components/StockInForm";
import { PageLoader } from "@/components/PageLoader";
import { Alert } from "@/components/ui";

export default function Page() {
  const { id } = useParams<{ id: string }>();
  const [entry, setEntry] = useState<Record<string, any> | null>(null);
  const [err, setErr] = useState("");
  useEffect(() => { api(`/stock-in/${id}`).then(setEntry).catch((e) => setErr(e.message)); }, [id]);

  if (err) return <Alert>{err}</Alert>;
  if (!entry) return <PageLoader />;
  return <StockInForm key={`${entry.id}-${entry.status}-${entry.updated_at}`} entry={entry} onChange={setEntry} />;
}
