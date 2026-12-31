import { Loader2 } from "lucide-react";
import { cn } from "@/lib/cn";

type Props = React.ComponentProps<"button"> & {
  variant?: "primary" | "secondary" | "ghost" | "danger" | "soft";
  size?: "sm" | "md" | "lg";
  loading?: boolean;
  icon?: React.ElementType;
};
const V = { primary: "btn-primary", secondary: "btn-secondary", ghost: "btn-ghost", danger: "btn-danger", soft: "icon-btn !w-auto !px-3" };
const S = { sm: "btn-sm", md: "", lg: "!px-5 !py-3 !text-sm" };

export function Button({ variant = "primary", size = "md", loading, icon: Icon, className, children, disabled, type = "button", ...p }: Props) {
  return (
    <button type={type} disabled={disabled || loading} className={cn(V[variant], S[size], className)} {...p}>
      {loading ? <Loader2 className="size-4 animate-spin" /> : Icon && <Icon className="size-4" />}{children}
    </button>
  );
}

/** Square icon-only button (table actions, close buttons). */
export function IconButton({ icon: Icon, label, className, ...p }: React.ComponentProps<"button"> & { icon: React.ElementType; label: string }) {
  return <button type="button" title={label} aria-label={label} className={cn("icon-btn", className)} {...p}><Icon className="size-4" /></button>;
}
