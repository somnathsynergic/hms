import { AlertTriangle } from "lucide-react";
import { cn } from "@/lib/cn";

type Allergy = { allergen: string; reaction?: string | null };

/** Red warning naming a patient's allergies. `brief` gives the names only, without icon and reactions. */
export default function AllergyBanner({ allergies, brief, className }: { allergies: Allergy[]; brief?: boolean; className?: string }) {
  const names = allergies.map((a) => (!brief && a.reaction ? `${a.allergen} (${a.reaction})` : a.allergen)).join(", ");
  return (
    <div className={cn("rounded-lg bg-red-600 px-4 py-3 text-sm font-medium text-white", !brief && "flex items-center gap-3", className)}>
      {!brief && <AlertTriangle className="size-5 shrink-0" />}ALLERGY: {names}
    </div>
  );
}
