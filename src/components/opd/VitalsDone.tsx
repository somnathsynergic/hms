import { Badge } from "@/components/ui";

export default function VitalsDone({ done }: { done: boolean }) {
  return <Badge tone={done ? "green" : "amber"}>{done ? "Vitals done" : "Vitals not done"}</Badge>;
}
