"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";

/** `CrudPage`, loaded when a master screen is opened. */
export default dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
