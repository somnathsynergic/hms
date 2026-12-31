"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const PatientForm = dynamic(() => import("@/components/PatientForm"), { loading: () => <PageLoader label="Loading registration form…" /> });
export default function New() { return <PatientForm />; }
