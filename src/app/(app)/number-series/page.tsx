"use client";
import dynamic from "next/dynamic";
import { PageLoader } from "@/components/PageLoader";
const CrudPage = dynamic(() => import("@/components/CrudPage"), { loading: () => <PageLoader /> });

export default function Page() {
  return <CrudPage title="Number Series" subtitle="Document numbers of the selected hospital. They restart every April" endpoint="/number-series" canAdd={false}
    cols={[{ key: "document", label: "Document" }, { key: "prefix", label: "Prefix" }, { key: "digits", label: "Digits" },
      { key: "fin_year", label: "Financial year" }, { key: "issued", label: "Issued" }, { key: "next_number", label: "Next number" }]}
    fields={[{ key: "document", label: "Document", readOnly: true },
      { key: "prefix", label: "Prefix", required: true, hint: "Letters, numbers and -. Fixed once a number is issued this year" },
      { key: "digits", label: "Digits in the running number", type: "number", required: true, hint: "3 to 8. Prefix and digits together: at most 10" },
      { key: "next_number", label: "Next number", readOnly: true }]}
    defaults={{}} />;
}
