import { EditorialPage } from "@/components/public/EditorialPage";

export default function ProjectsPage() {
  return (
    <EditorialPage
      title="Projects"
      subtitle="Projects are the fastest way to turn learning into visible proof. Use this page to choose work that becomes easy to explain, verify, and improve."
      cards={[
        {
          kicker: "Scope",
          heading: "Start with a small promise",
          body: "A good project has a user, a problem, and a visible output. Keep the first version narrow enough to finish, then add polish after it works.",
        },
        {
          kicker: "Evidence",
          heading: "Publish the trail",
          body: "Capture a live link, screenshots, repository, short write-up, and measurable result. Employers and collaborators trust artifacts they can inspect.",
        },
        {
          kicker: "Growth",
          heading: "Iterate in public",
          body: "Update projects as your skills grow. A clear changelog and better version two often says more than a perfect-looking first attempt.",
        },
      ]}
    />
  );
}
