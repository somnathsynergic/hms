"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
import { DATE_COLS, DATE_FIELDS, money, options, today } from "@/lib/rateFields";

export default function Page() {
  return <CrudPage title="Package" subtitle="Packages of the selected hospital, by payer type" endpoint="/packages"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Package" }, { key: "payer_type", label: "Payer" },
      { key: "amount", label: "Amount", render: (r) => money(r.amount) }, { key: "upper_limit", label: "Upper limit", render: (r) => money(r.upper_limit) }, ...DATE_COLS]}
    fields={[{ key: "payer_type", label: "Payer type", type: "select", options: "payer", required: true },
      { key: "code", label: "Package code", required: true }, { key: "name", label: "Package name", required: true },
      { key: "amount", label: "Package amount (₹)", type: "number", required: true },
      { key: "upper_limit", label: "Upper limit (₹)", type: "number", required: true }, ...DATE_FIELDS]}
    defaults={{ is_active: true, effective_from: today() }}
    optionSources={{ payer: options(["Ayushman Bharat", "Medical insurance", "Direct cash"]) }} />;
}
