import { createFileRoute, redirect } from "@tanstack/react-router";
import { PageLoadFailure } from "@/components/crm/PageLoadFailure";

// The version chooser was retired (owner, 2026-10-30); old links go to sign-in.
export const Route = createFileRoute("/versions")({
  errorComponent: ({ error }) => (
    <PageLoadFailure
      what="Versions"
      whatBn="ভার্সন"
      detail={String((error as Error)?.message ?? error)}
    />
  ),
  beforeLoad: () => {
    throw redirect({ to: "/signin", replace: true });
  },
});
