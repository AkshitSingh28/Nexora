import "@/styles/campus-events.css";
import { CampusEventsListing } from "@/components/campus-events/CampusEventsListing";

export const metadata = { title: "Campus Events | Nexora", description: "Register for verified college events and keep them connected to your Nexora tracker." };

export default function CampusEventsPage() { return <CampusEventsListing />; }
