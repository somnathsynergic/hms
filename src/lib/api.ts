export class ApiError extends Error {
  constructor(public status: number, public detail: unknown) {
    super(typeof detail === "string" ? detail : Array.isArray(detail) ? detail.map((d) => [(d.loc ?? []).slice(1).join("."), String(d.msg).replace(/^Value error, /, "")].filter(Boolean).join(": ")).join("; ") : (detail as { message?: string })?.message ?? "Request failed");
  }
}

/** The server's own words when it refused the request; `other` for a fault or no connection. */
export const plainError = (e: unknown, other: string) => (e instanceof ApiError && e.status < 500 ? e.message : other);

let csrf = "";
let tenant = "";
export const setCsrf = (v: string) => { csrf = v; };
export const setTenantHeader = (v: string) => { tenant = v; };
let viewRole = ""; // a super admin looking through one role; the server ignores it from anyone else
export const setViewRoleHeader = (v: string) => { viewRole = v; };

export async function api<T = any>(path: string, opts: { method?: string; body?: unknown } = {}): Promise<T> {
  const headers: Record<string, string> = { "Content-Type": "application/json" };
  if (csrf) headers["X-CSRF-Token"] = csrf;
  if (tenant) headers["X-Tenant-Id"] = tenant;
  if (viewRole) headers["X-View-Role"] = viewRole;
  const res = await fetch(`/api${path}`, {
    method: opts.method ?? "GET",
    headers,
    credentials: "same-origin",
    body: opts.body === undefined ? undefined : JSON.stringify(opts.body),
  });
  const data = await res.json().catch(() => null);
  if (!res.ok) throw new ApiError(res.status, data?.detail ?? res.statusText);
  return data as T;
}

/** Same auth headers as `api`, for file downloads and uploads. */
export async function apiRaw(path: string, init: RequestInit = {}): Promise<Response> {
  const headers: Record<string, string> = {};
  if (csrf) headers["X-CSRF-Token"] = csrf;
  if (tenant) headers["X-Tenant-Id"] = tenant;
  if (viewRole) headers["X-View-Role"] = viewRole;
  const res = await fetch(`/api${path}`, { ...init, headers, credentials: "same-origin" });
  if (!res.ok) throw new ApiError(res.status, (await res.json().catch(() => null))?.detail ?? res.statusText);
  return res;
}
