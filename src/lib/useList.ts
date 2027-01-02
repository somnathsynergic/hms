import { useState } from "react";
import { PAGE_SIZE } from "@/config/constants";

/** Search and paging of a list that is already loaded.
 *  `text` gives what a row is searched in; `order` sorts the matches before they are paged. */
export function useList<T>(rows: T[] | null, text?: (row: T) => string, order?: (rows: T[]) => T[]) {
  const [q, setQ] = useState("");
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(PAGE_SIZE);
  const found = text ? (rows ?? []).filter((r) => text(r).toLowerCase().includes(q.toLowerCase())) : rows ?? [];
  const shown = (order ? order(found) : found).slice((page - 1) * size, page * size);
  /** Also goes back to the first page. */
  const search = (value: string) => { setQ(value); setPage(1); };
  return { q, search, shown, setPage, pager: { total: found.length, page, size, setPage, setSize } };
}
