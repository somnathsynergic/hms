"use client";
import CrudPage from "@/components/LazyCrudPage";
import { DATE_COLS, DATE_FIELDS, options } from "@/lib/rateFields";
import { rupeesGrouped, today } from "@/lib/format";
import { PAYER_TYPES } from "@/config/constants";

export default function Page() {
  return <CrudPage title="Package" subtitle="Packages of the selected hospital, by payer type" endpoint="/packages"
    cols={[{ key: "code", label: "Code" }, { key: "name", label: "Package" }, { key: "payer_type", label: "Payer" },
      { key: "amount", label: "Amount", render: (r) => rupeesGrouped(r.amount) }, { key: "upper_limit", label: "Upper limit", render: (r) => rupeesGrouped(r.upper_limit) }, ...DATE_COLS]}
    fields={[{ key: "payer_type", label: "Payer type", type: "select", options: "payer", required: true },
      { key: "code", label: "Package code", required: true }, { key: "name", label: "Package name", required: true },
      { key: "amount", label: "Package amount (₹)", type: "number", required: true },
      { key: "upper_limit", label: "Upper limit (₹)", type: "number", required: true }, ...DATE_FIELDS]}
    defaults={{ is_active: true, effective_from: today() }}
    optionSources={{ payer: options(PAYER_TYPES) }} />;
}
