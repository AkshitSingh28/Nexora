import { redirect } from "next/navigation";

export const metadata = { title: "Nexora Organisers" };

export default function OrganizerLayout() {
  redirect("https://organisers.tonexora.com/dashboard");
}
