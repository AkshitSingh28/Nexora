import { redirect } from "next/navigation";

// Messages routes to the Notifications page (product direction). Any stray link
// to /messages lands on /notifications rather than dead-ending.
export default function MessagesPage() {
  redirect("/notifications");
}
