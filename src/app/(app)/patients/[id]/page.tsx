"use client";
import dynamic from "next/dynamic";
import { useParams } from "next/navigation";
import { PageLoader } from "@/components/PageLoader";
const PatientForm = dynamic(() => import("@/components/PatientForm"), { loading: () => <PageLoader label="Loading patient…" /> });
export default function View() { const { id } = useParams<{ id: string }>(); return <PatientForm key={id} id={Number(id)} />; }
