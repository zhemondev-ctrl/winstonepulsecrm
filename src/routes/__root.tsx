import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import {
  Outlet,
  Link,
  createRootRouteWithContext,
  useRouter,
  useRouterState,
  HeadContent,
  Scripts,
  type ErrorComponentProps,
} from "@tanstack/react-router";
import { useEffect, type ReactNode } from "react";

import { Toaster } from "@/components/ui/sonner";
import { Button } from "@/components/ui/button";
import { MustChangePasswordGate } from "@/components/crm/MustChangePasswordGate";
import { FloorLockGate } from "@/components/crm/FloorLockGate";
import { MaintenanceGate } from "@/components/crm/MaintenanceNotice";
import { TemporaryClosureNotice } from "@/components/crm/TemporaryClosureNotice";
import { supabase } from "@/integrations/supabase/client";
import appCss from "../styles.css?url";
import { reportLovableError } from "../lib/lovable-error-reporting";
import { isModuleLoadError, MODULE_LOAD_ERROR_PATTERN } from "../lib/module-load-error";
import { describeFailure, isRetryable } from "../lib/network-error";
import { buildDeployRecoveryScript } from "../lib/deploy-recovery-script";
import { BRAND_COLORS, BRAND_NAME, BRAND_TITLE } from "@/lib/brand";
import { DemoRibbon } from "@/components/crm/DemoRibbon";
import { DEMO_MODE, installDemoGuards } from "@/lib/demo/demo-mode";

const DEPLOY_RECOVERY_SCRIPT = buildDeployRecoveryScript({
  dev: import.meta.env.DEV,
  pattern: MODULE_LOAD_ERROR_PATTERN,
});

function NotFoundComponent() {
  return (
    <div className="flex min-h-screen items-center justify-center bg-background px-4">
      <div className="max-w-md text-center">
        <h1 className="text-7xl font-bold text-foreground">404</h1>
        <h2 className="mt-4 text-xl font-semibold text-foreground">Page not found</h2>
        <p className="mt-2 text-sm text-muted-foreground">
          The page you're looking for doesn't exist or has been moved.
        </p>
        <div className="mt-6">
          <Button asChild>
            <Link to="/">Go home</Link>
          </Button>
        </div>
      </div>
    </div>
  );
}

function ErrorComponent({ error, reset }: ErrorComponentProps) {
  const appError = error instanceof Error ? error : new Error(String(error));
  const moduleFailure = isModuleLoadError(appError);
  const router = useRouter();
  // A network failure and a crash used to look identical: both said "This page
  // didn't load" and both offered "Try again", even when there was no connection to
  // try with. Naming the cause is the difference between waiting and panicking.
  const failure = describeFailure(
    appError,
    typeof navigator !== "undefined" && navigator.onLine === false,
  );
  useEffect(() => {
    // Router-caught lazy-import errors do not necessarily reach window.onerror
    // or Vite's preload event. Feed them into the same bounded recovery path.
    if (moduleFailure) {
      window.dispatchEvent(
        new CustomEvent("winstone:module-load-error", { detail: appError.message }),
      );
      return;
    }
    console.error(appError);
    reportLovableError(appError, { boundary: "tanstack_root_error_component" });
  }, [appError, moduleFailure]);

  return (
    <div className="flex min-h-screen items-center justify-center bg-background px-4">
      <div className="max-w-md text-center">
        <h1 className="text-xl font-semibold tracking-tight text-foreground">
          {moduleFailure ? "Loading the latest version" : failure.title}
        </h1>
        <p className="mt-2 text-sm text-muted-foreground">
          {moduleFailure
            ? "Your saved work is unchanged. Please wait, or refresh this page."
            : failure.body}
        </p>
        <div className="mt-6 flex flex-wrap justify-center gap-2">
          {(moduleFailure || isRetryable(failure.kind)) && (
            <Button
              onClick={() => {
                if (moduleFailure) {
                  window.location.reload();
                  return;
                }
                router.invalidate();
                reset();
              }}
            >
              Try again
            </Button>
          )}
          <a
            href="/"
            className="inline-flex items-center justify-center rounded-md border border-input bg-background px-4 py-2 text-sm font-medium text-foreground transition-colors hover:bg-accent"
          >
            Go home
          </a>
        </div>
      </div>
    </div>
  );
}

export const Route = createRootRouteWithContext<{ queryClient: QueryClient }>()({
  head: () => ({
    meta: [
      { charSet: "utf-8" },
      { name: "google-site-verification", content: "pUD5ufdP9fb3xS36_ge0Nh6wa0gj1bYVww3jofy2f10" },
      {
        name: "viewport",
        content: "width=device-width, initial-scale=1, viewport-fit=cover",
      },
      { title: BRAND_TITLE },
      {
        name: "description",
        content: "উইনস্টোন টিমের কল, লিড ও রিপোর্ট — ফোনের হোম স্ক্রিন থেকেই চলবে।",
      },
      { property: "og:title", content: BRAND_TITLE },
      {
        property: "og:description",
        content: "উইনস্টোন টিমের কল, লিড ও রিপোর্ট — ফোনের হোম স্ক্রিন থেকেই চলবে।",
      },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary" },
      // Home-screen install (manifest-only; no offline caching).
      // The browser chrome tint must match the app background, and the installed
      // app's splash must match the brand. Both were hardcoded here while the
      // manifest carried an unrelated green (#1f9d55) left over from an earlier
      // palette, so an installed app flashed the wrong colour on every launch.
      { name: "theme-color", content: BRAND_COLORS.midnightNavy },
      { name: "mobile-web-app-capable", content: "yes" },
      { name: "apple-mobile-web-app-capable", content: "yes" },
      { name: "apple-mobile-web-app-status-bar-style", content: "default" },
      { name: "apple-mobile-web-app-title", content: BRAND_NAME },
    ],
    links: [
      { rel: "manifest", href: "/manifest.webmanifest" },
      // Self-hosted fonts (see @font-face in styles.css): preloading the two
      // first-paint faces removes the external Google Fonts round-trip that
      // used to block rendering.
      {
        rel: "preload",
        as: "font",
        type: "font/woff2",
        href: "/fonts/inter-400-latin.woff2",
        crossOrigin: "anonymous",
      },
      {
        rel: "preload",
        as: "font",
        type: "font/woff2",
        href: "/fonts/hind-siliguri-400-bengali.woff2",
        crossOrigin: "anonymous",
      },
      {
        rel: "stylesheet",
        href: appCss,
      },
      { rel: "icon", type: "image/png", sizes: "32x32", href: "/icons/favicon-32.png" },
      { rel: "icon", type: "image/png", href: "/favicon.png" },
      { rel: "apple-touch-icon", href: "/icons/apple-touch-icon.png" },
    ],
  }),
  shellComponent: RootShell,
  component: RootComponent,
  notFoundComponent: NotFoundComponent,
  errorComponent: ErrorComponent,
});

function RootShell({ children }: { children: ReactNode }) {
  const developmentCacheReset = import.meta.env.DEV
    ? `
      (() => {
        if (!("serviceWorker" in navigator) || sessionStorage.getItem("winstone-dev-cache-reset-v2")) return;
        sessionStorage.setItem("winstone-dev-cache-reset-v2", "1");
        Promise.all([
          navigator.serviceWorker.getRegistrations().then((items) => Promise.all(items.map((item) => item.unregister()))),
          "caches" in window
            ? caches.keys().then((keys) => Promise.all(keys.filter((key) => key.startsWith("winstone-shell-")).map((key) => caches.delete(key))))
            : Promise.resolve(),
        ]).then(() => {
          if (navigator.serviceWorker.controller) window.location.reload();
        });
      })();
    `
    : "";

  return (
    <html lang="en">
      <head>
        <HeadContent />
        {/* Keep both account tags: router metadata deduplicates matching names. */}
        <meta
          name="google-site-verification"
          content="tU1YnZ0DLOJD9UE-0F2T0SsLpryTRQddNltnpVWANvQ"
        />
        {/* Recover from stale/failed script downloads (see deploy-recovery-script.ts):
            probe page + assets before reloading, at most three backed-off reloads,
            then a fallback screen with Try again. The flag clears once the app boots. */}
        <script
          dangerouslySetInnerHTML={{
            __html: DEPLOY_RECOVERY_SCRIPT,
          }}
        />
      </head>
      <body>
        {developmentCacheReset ? (
          <script dangerouslySetInnerHTML={{ __html: developmentCacheReset }} />
        ) : null}
        {/* Keyboard users land on the first nav control on every page and had no
            way past it; hidden until focused, then the first thing tab reaches. */}
        <a href="#main-content" className="skip-link">
          Skip to main content
        </a>
        {children}
        <Scripts />
      </body>
    </html>
  );
}

/**
 * Give the page's own `<main>` the id the skip link targets.
 *
 * Pages are written independently (18 page-level <main> elements today), so a
 * per-file attribute would be forgotten by the next page. This runs once after
 * mount and only tags the first visible <main>; it does not touch markup,
 * classes or routing.
 */
function useMainContentAnchor() {
  useEffect(() => {
    const tag = () => {
      if (document.getElementById("main-content")) return;
      const main = document.querySelector("main");
      if (!main) return;
      main.id = "main-content";
      if (!main.hasAttribute("data-skip-anchor")) {
        main.setAttribute("tabindex", "-1");
        main.setAttribute("data-skip-anchor", "");
      }
    };
    tag();
    const observer = new MutationObserver(tag);
    observer.observe(document.body, { childList: true, subtree: true });
    return () => observer.disconnect();
  }, []);
}

function RootComponent() {
  const { queryClient } = Route.useRouteContext();
  const router = useRouter();
  const sandboxOnly = useRouterState({
    select: (state) => state.location.pathname === "/call-sandbox",
  });
  useMainContentAnchor();

  // Demo builds refuse the server-function transport; without this, every panel in the
  // demo would try to reach a database that the demo does not use.
  useEffect(() => {
    installDemoGuards();
  }, []);

  // The app booted — clear the one-time deployment reload flag so the next
  // deployment can recover normally again.
  useEffect(() => {
    (window as unknown as { __clearDeployReloadFlag?: () => void }).__clearDeployReloadFlag?.();
  }, []);

  // One Appwrite connectivity ping per page load (guarded inside the module, so
  // re-renders and navigation never repeat it). Loaded lazily; failures are
  // swallowed into a result shown in IT Console → Health and never block startup.
  useEffect(() => {
    void import("../lib/appwrite-startup")
      .then((m) => m.runAppwriteStartupPing())
      .catch(() => {
        /* connectivity check unavailable — the app keeps working */
      });
  }, []);

  // One place that reacts to sign-in / sign-out so every board refetches with
  // the new identity.
  useEffect(() => {
    const { data } = supabase.auth.onAuthStateChange((event) => {
      if (event !== "SIGNED_IN" && event !== "SIGNED_OUT" && event !== "USER_UPDATED") return;
      void router.invalidate();
      if (event !== "SIGNED_OUT") void queryClient.invalidateQueries();
    });
    return () => data.subscription.unsubscribe();
  }, [queryClient, router]);

  // Offline shell: lets an installed CRM open and keep working without internet.
  // Writes still go through the local queue and only sync when the network is back.
  useEffect(() => {
    if (typeof navigator === "undefined" || !("serviceWorker" in navigator)) return;

    // A service worker must never cache Vite's development module graph. Mixing
    // modules from two HMR revisions can load two incompatible React runtimes.
    if (import.meta.env.DEV) {
      void navigator.serviceWorker
        .getRegistrations()
        .then((registrations) =>
          Promise.all(registrations.map((registration) => registration.unregister())),
        );
      if (typeof caches !== "undefined") {
        void caches
          .keys()
          .then((keys) =>
            Promise.all(
              keys
                .filter((key) => key.startsWith("winstone-shell-"))
                .map((key) => caches.delete(key)),
            ),
          );
      }
      return;
    }

    void navigator.serviceWorker.register("/sw.js", { updateViaCache: "none" }).catch(() => {
      /* offline shell unavailable — the app still works online */
    });
  }, []);

  return (
    <QueryClientProvider client={queryClient}>
      {/* Required: nested routes render here. Removing <Outlet /> breaks all child routes. */}
      <Outlet />
      {/* The floor notice must cover every signed-in route, including the home page. */}
      {/* These four gates are server answers about the real floor — a forced password
          change, a floor lock, maintenance, an IT closure. A demo has no floor, so they
          are not asked: they would either block the screen with a lock nobody can lift
          or leave an error toast on every page. */}
      {!sandboxOnly && !DEMO_MODE && <MustChangePasswordGate />}
      {!sandboxOnly && !DEMO_MODE && <FloorLockGate />}
      {/* Monthly maintenance banner / lock screen — the server enforces the lock itself. */}
      {!sandboxOnly && !DEMO_MODE && <MaintenanceGate />}
      {/* Temporary IT closure covers home, agent, coordinator, HQ and IT surfaces. */}
      {!sandboxOnly && !DEMO_MODE && <TemporaryClosureNotice />}
      <DemoRibbon />
      <Toaster position="top-right" />
    </QueryClientProvider>
  );
}
