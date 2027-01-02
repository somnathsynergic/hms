import { Alert, PageHeader } from "@/components/ui";

/** Holds the place of an OPD screen until its build step. */
export default function ComingSoon({ title }: { title: string }) {
  return (
    <div>
      <PageHeader title={title} eyebrow="OPD" />
      <Alert kind="info">This screen is not ready yet.</Alert>
    </div>
  );
}
