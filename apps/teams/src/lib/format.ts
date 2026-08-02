export function formatDate(value?: string, options?: Intl.DateTimeFormatOptions) {
  if (!value) return "No date";
  return new Intl.DateTimeFormat("en-IN", options ?? {
    day: "numeric",
    month: "short",
    year: "numeric"
  }).format(new Date(value));
}

export function initials(name: string) {
  return name
    .split(" ")
    .map((part) => part[0])
    .join("")
    .slice(0, 2)
    .toUpperCase();
}

export function relativeDate(value: string) {
  const diff = new Date(value).getTime() - Date.now();
  const days = Math.round(diff / 86_400_000);
  if (days === 0) return "Today";
  if (days === 1) return "Tomorrow";
  if (days === -1) return "Yesterday";
  return new Intl.RelativeTimeFormat("en", { numeric: "auto" }).format(days, "day");
}
