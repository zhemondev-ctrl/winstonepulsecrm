import { createFileRoute } from "@tanstack/react-router";

import { jsonSafe } from "@/lib/device-auth.server";

/**
 * Serves the latest Winstone Connect agent APK.
 *
 * The binary lives in the private "app-downloads" bucket; this route streams it
 * back with the Android installer content type so phones install it instead of
 * unzipping it.
 */
export const Route = createFileRoute("/api/public/download/apk")({
  server: {
    handlers: {
      GET: () =>
        jsonSafe(async () => {
          const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
          // New uploads use the branded name; the legacy object is still tried so the
          // APK already in storage keeps resolving from this same URL instead of 404ing.
          const bucket = supabaseAdmin.storage.from("app-downloads");
          const data =
            (await bucket.download("winflux-connect.apk")).data ??
            (await bucket.download("winstone-pulse.apk")).data;
          if (!data) {
            return new Response("App file is not available right now", {
              status: 404,
              headers: { "Content-Type": "text/plain; charset=utf-8" },
            });
          }
          return new Response(data, {
            headers: {
              "Content-Type": "application/vnd.android.package-archive",
              "Content-Disposition": 'attachment; filename="winflux-connect.apk"',
              "Cache-Control": "public, max-age=300",
            },
          });
        }, "download/apk"),
    },
  },
});
