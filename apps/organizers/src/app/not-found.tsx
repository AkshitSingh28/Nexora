import Link from "next/link";
import { ArrowRight } from "lucide-react";
import { Brand } from "@/components/brand";

export default function NotFound() {
  return <main className="not-found"><Brand /><p>404 · PAGE NOT FOUND</p><h1>This public page is not available.</h1><span>Explore the Nexora Organisers sample or return to the public site.</span><Link className="button button-large" href="/">Return home <ArrowRight size={16} /></Link></main>;
}
