import { ContentPage } from "@/components/public/ContentPage";

export const metadata = { title: "Nexora | Terms of Service" };

export default function TermsPage() {
  return (
    <ContentPage title="Terms of Service" reveal={false}>
      <p>
        <em>Last Updated: June 2026</em>
      </p>
      <p>
        By accessing or using Nexora, you agree to be bound by these Terms of Service. If you do not
        agree to these terms, do not use our platform.
      </p>
      <h2>1. Use of the Platform</h2>
      <p>
        Nexora is a platform connecting student builders with opportunities. You agree to use the
        platform only for lawful purposes and in accordance with these Terms. You are responsible for
        all activity under your account.
      </p>
      <h2>2. User Content</h2>
      <p>
        You retain all rights to the projects, code, and content you submit to your profile. By
        posting content on Nexora, you grant us a non-exclusive license to display it on the platform
        for the purpose of showcasing your skills.
      </p>
      <h2>3. Gmail Auto Tracker</h2>
      <p>
        Gmail Auto Tracker is an optional mobile-app feature. If you connect Gmail, you authorize
        Nexora to use limited Gmail metadata and optional matched snippets only to detect
        application-related signals and update your private application tracker. You remain responsible
        for reviewing detected items before relying on them.
      </p>
      <p>
        You can disable Auto Tracker, disconnect Gmail, update tracker statuses, or delete detected
        tracker items from your pipeline at any time. Nexora does not use Gmail data for advertising,
        does not sell Gmail data, and does not share Gmail data with organizers, recruiters, or other
        users.
      </p>
      <h2>4. Organizer Responsibilities</h2>
      <p>
        If you use Nexora to host an event or list an opportunity, you agree to provide accurate
        information, honor the stated prizes/stipends, and communicate transparently with applicants.
        Nexora reserves the right to remove any listing that violates our Trust &amp; Safety
        guidelines.
      </p>
      <h2>5. Termination</h2>
      <p>
        We reserve the right to suspend or terminate your account if you violate these terms, engage
        in fraudulent behavior, or attempt to manipulate the platform&apos;s verification systems.
      </p>
      <h2>6. Limitation of Liability</h2>
      <p>
        Nexora is not a party to the agreements between students and organizers. We are not liable for
        the outcome of any hackathon, internship, or competition listed on the platform.
      </p>
    </ContentPage>
  );
}
