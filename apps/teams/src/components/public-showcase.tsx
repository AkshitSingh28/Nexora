"use client";

import {
  AlertTriangle,
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  ExternalLink,
  GitBranch,
  Globe2,
  Layers3,
  RefreshCw,
  Users2
} from "lucide-react";
import Image from "next/image";
import Link from "next/link";
import { useEffect, useState } from "react";
import { demoSnapshot } from "@/data/demo";
import {
  subscribeToPublicShowcase,
  type PublicShowcaseProjection
} from "@/lib/firebase/repository";
import { isFirebaseConfigured } from "@/lib/firebase/client";
import { formatDate, initials } from "@/lib/format";

type ShowcaseState =
  | { status: "loading"; data: null; message: null }
  | { status: "ready"; data: PublicShowcaseProjection; message: null }
  | { status: "missing"; data: null; message: null }
  | { status: "error"; data: null; message: string };

function demoProjection(slug: string): PublicShowcaseProjection | null {
  const showcase = demoSnapshot.showcases.find((item) => item.slug === slug);
  if (!showcase) return null;
  const project = demoSnapshot.projects.find((item) => item.id === showcase.projectId);
  const dossier = demoSnapshot.dossiers.find((item) => item.projectId === showcase.projectId);
  const team = project
    ? demoSnapshot.teams.find((item) => item.id === project.teamId)
    : undefined;
  if (!project || !dossier || !team) return null;

  return {
    ...showcase,
    published: true,
    teamId: team.id,
    updatedAt: showcase.publishedAt ?? dossier.updatedAt,
    project: {
      name: project.name,
      summary: project.summary,
      status: project.status,
      deadline: project.deadline,
      progress: project.progress,
      milestones: project.milestones
    },
    dossier,
    team: {
      name: `${team.name} sample`,
      category: team.category,
      members: team.members.map(({ displayName, responsibility, avatarUrl }) => ({
        displayName,
        responsibility,
        avatarUrl
      }))
    }
  };
}

function ShowcaseStatus({
  kind,
  message,
  onRetry
}: {
  kind: "loading" | "missing" | "error";
  message?: string;
  onRetry?: () => void;
}) {
  return (
    <main className="public-project public-project-state">
      <Link href="/" className="marketing-brand">
        <Image src="/nexora-logo.png" alt="Nexora" width={40} height={40} priority />
        <span><strong>Nexora</strong><small>Teams showcase</small></span>
      </Link>
      <section>
        <span className={kind === "loading" ? "auth-spinner" : "public-state-icon"}>
          {kind === "missing" && <Globe2 size={24} />}
          {kind === "error" && <AlertTriangle size={24} />}
        </span>
        <p className="public-state-kicker">NEXORA TEAMS · PROJECT SHOWCASE</p>
        <h1>
          {kind === "loading"
            ? "Opening this project…"
            : kind === "missing"
              ? "This showcase is not public."
              : "We could not load this showcase."}
        </h1>
        <p>
          {kind === "loading"
            ? "Fetching the latest public project story."
            : kind === "missing"
              ? "The link may be incorrect, or the team may have unpublished the project."
              : message ?? "Please check your connection and try again."}
        </p>
        <div>
          {kind === "error" && onRetry && (
            <button type="button" onClick={onRetry}><RefreshCw size={16} /> Try again</button>
          )}
          <Link href="/"><ArrowLeft size={15} /> Back to Nexora Teams</Link>
        </div>
      </section>
    </main>
  );
}

export function PublicShowcase({ slug }: { slug: string }) {
  const demoMode = process.env.NEXT_PUBLIC_TEAMS_DEMO_MODE === "true";
  const configured = isFirebaseConfigured();
  const isBundledSample = slug === "aerosense";
  const bundledSample = isBundledSample ? demoProjection(slug) : null;
  const [attempt, setAttempt] = useState(0);
  const [remoteResult, setRemoteResult] = useState<ShowcaseState>({
    status: "loading",
    data: null,
    message: null
  });

  useEffect(() => {
    if (isBundledSample || demoMode || !configured) return;
    return subscribeToPublicShowcase(
      slug,
      (showcase) => setRemoteResult(showcase
        ? { status: "ready", data: showcase, message: null }
        : { status: "missing", data: null, message: null }),
      (caught) => setRemoteResult({
        status: "error",
        data: null,
        message: caught.message || "The project could not be loaded."
      })
    );
  }, [attempt, configured, demoMode, isBundledSample, slug]);

  const demoData = demoMode ? demoProjection(slug) : null;
  const result: ShowcaseState = bundledSample
    ? { status: "ready", data: bundledSample, message: null }
    : demoMode
    ? demoData
      ? { status: "ready", data: demoData, message: null }
      : { status: "missing", data: null, message: null }
    : !configured
      ? {
          status: "error",
          data: null,
          message: "The Nexora Teams public service is not configured for this deployment."
        }
      : remoteResult;

  function retry() {
    setRemoteResult({ status: "loading", data: null, message: null });
    setAttempt((current) => current + 1);
  }

  if (result.status !== "ready") {
    return (
      <ShowcaseStatus
        kind={result.status}
        message={result.message ?? undefined}
        onRetry={retry}
      />
    );
  }

  const showcase = result.data;
  const { team, project, dossier } = showcase;
  const teamMark = initials(team.name);

  return (
    <main className="public-project">
      <nav className="public-project-nav">
        <Link href="/" className="marketing-brand">
          <Image src="/nexora-logo.png" alt="Nexora" width={36} height={36} />
          <span><strong>Nexora</strong><small>Teams showcase</small></span>
        </Link>
        <Link href="/signin?mode=signup">Build your project on Nexora <ArrowRight size={15} /></Link>
      </nav>

      <header className="public-project-hero">
        <div className="project-public-meta">
          <span><Globe2 size={14} /> Student project showcase</span>
          <span>{team.category.replace("-", " ")}</span>
          <span>India</span>
        </div>
        <h1>{showcase.headline}</h1>
        <p>{showcase.description}</p>
        <div className="project-public-actions">
          {showcase.demoUrl && (
            <a href={showcase.demoUrl} target="_blank" rel="noreferrer">
              View live demo <ExternalLink size={15} />
            </a>
          )}
          {showcase.repositoryUrl && (
            <a href={showcase.repositoryUrl} target="_blank" rel="noreferrer">
              <GitBranch size={15} /> View repository
            </a>
          )}
        </div>
      </header>

      <section className="public-project-snapshot">
        <div>
          <span className="public-project-mark">{teamMark}</span>
          <span><small>PROJECT</small><strong>{project.name}</strong></span>
        </div>
        <div><small>PROGRESS</small><strong>{project.progress}%</strong></div>
        <div><small>TEAM</small><strong>{team.members.length} students</strong></div>
        <div><small>DEADLINE</small><strong>{formatDate(project.deadline)}</strong></div>
      </section>

      <section className="public-story-grid">
        <div className="public-story-main">
          <article><span>01</span><div><small>THE PROBLEM</small><h2>Why we started</h2><p>{dossier.problem}</p></div></article>
          <article><span>02</span><div><small>THE SOLUTION</small><h2>What we built</h2><p>{dossier.solution}</p></div></article>
          <article><span>03</span><div><small>IMPLEMENTATION</small><h2>How it works</h2><p>{dossier.implementation}</p></div></article>
          <article><span>04</span><div><small>EXPECTED IMPACT</small><h2>What changes</h2><p>{dossier.impact}</p></div></article>
        </div>
        <aside>
          <div className="public-side-card">
            <span><Layers3 size={18} /></span>
            <h3>Project highlights</h3>
            {showcase.highlights.length ? showcase.highlights.map((highlight) => (
              <p key={highlight}><CheckCircle2 size={14} />{highlight}</p>
            )) : <p>The team is preparing its project highlights.</p>}
          </div>
          <div className="public-side-card">
            <span><Users2 size={18} /></span>
            <h3>Meet the team</h3>
            {team.members.map((member) => (
              <div className="public-team-member" key={`${member.displayName}-${member.responsibility}`}>
                <i>{initials(member.displayName)}</i>
                <span><strong>{member.displayName}</strong><small>{member.responsibility}</small></span>
              </div>
            ))}
          </div>
        </aside>
      </section>

      <section className="public-tech">
        <span>TECHNOLOGY</span>
        <h2>Built with</h2>
        <div>
          {dossier.technologies.length
            ? dossier.technologies.map((technology) => <span key={technology}>{technology}</span>)
            : <span>Project stack coming soon</span>}
        </div>
      </section>

      <section className="public-milestones">
        <span>PROJECT JOURNEY</span>
        <h2>From prototype to submission</h2>
        <div>
          {project.milestones.length ? project.milestones.map((milestone, index) => (
            <article key={milestone.id}>
              <i>{index + 1}</i>
              <span><strong>{milestone.title}</strong><small>{milestone.description}</small></span>
              <em>{milestone.progress}%</em>
            </article>
          )) : (
            <article>
              <i>1</i>
              <span><strong>Project underway</strong><small>The team will publish milestones as the work progresses.</small></span>
              <em>{project.progress}%</em>
            </article>
          )}
        </div>
      </section>

      <section className="public-project-footer-cta">
        <span><Image src="/nexora-logo.png" alt="" width={34} height={34} /></span>
        <h2>Built on Nexora Teams</h2>
        <p>Give your student team one place to plan, build, report and present.</p>
        <Link href="/signin?mode=signup">Create your workspace <ArrowRight size={16} /></Link>
      </section>

      <footer className="public-project-footer">
        <Link href="/"><ArrowLeft size={14} /> Back to Nexora Teams</Link>
        <span>Published by {team.name}</span>
      </footer>
    </main>
  );
}
