import { createFileRoute } from "@tanstack/react-router";

import { FirstHourGuide } from "@/components/crm/FirstHourGuide";
import { PageLoadFailure } from "@/components/crm/PageLoadFailure";

export const Route = createFileRoute("/first-day")({
  errorComponent: ({ error }) => (
    <PageLoadFailure
      what="First day guide"
      whatBn="প্রথম দিনের গাইড"
      detail={String((error as Error)?.message ?? error)}
    />
  ),
  head: () => ({
    meta: [
      { title: "প্রথম এক ঘণ্টা — WinFlux" },
      {
        name: "description",
        content:
          "নতুন সেলস এজেন্টের জন্য চার ধাপের গাইড: সাইন ইন, নিজের কাজ, ফোনের সিমে কল, আর রিপোর্ট — দিনশেষে কিছু লিখতে হয় না।",
      },
      { property: "og:title", content: "প্রথম এক ঘণ্টা — WinFlux" },
      {
        property: "og:description",
        content: "চার ধাপে WinFlux শুরুর গাইড — নতুন এজেন্টের জন্য, ফোনে পড়ার মতো।",
      },
      { property: "og:type", content: "article" },
      { name: "twitter:card", content: "summary" },
    ],
  }),
  component: FirstHourGuide,
});
