"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });
import { DATE_COLS, DATE_FIELDS, money, options, today } from "@/lib/rateFields";

export default function Page() {
  const isDay = (d: any) => d.charge_type === "Day rate";
  return <CrudPage title="Rate" subtitle="Day rates by ward type, and agreed test, procedure and equipment rates" endpoint="/rates"
    cols={[{ key: "charge_type", label: "Charge" }, { key: "name", label: "Ward type / item", render: (r) => (isDay(r) ? `${r.ward_type} ward` : r.name) },
      { key: "amount", label: "Rate", render: (r) => money(r.amount) }, { key: "unit", label: "Unit" }, ...DATE_COLS]}
    fields={[{ key: "charge_type", label: "Charge type", type: "select", options: "type", required: true },
      { key: "ward_type", label: "Ward type", type: "select", options: "ward", required: true, showIf: isDay },
      { key: "name", label: "Test / procedure / equipment", required: true, showIf: (d) => !!d.charge_type && !isDay(d) },
      { key: "unit", label: "Charged", type: "select", options: "unit", required: true, showIf: (d) => d.charge_type === "Equipment" },
      { key: "amount", label: "Rate (₹)", type: "number", required: true }, ...DATE_FIELDS]}
    defaults={{ is_active: true, charge_type: "Day rate", effective_from: today() }}
    optionSources={{ type: options(["Day rate", "Test", "Procedure", "Equipment"]), ward: options(["ITU", "General", "Executive"]), unit: options(["Per day", "Per hour"]) }} />;
}
