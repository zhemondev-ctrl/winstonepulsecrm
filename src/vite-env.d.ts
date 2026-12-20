/// <reference types="vite/client" />

/**
 * Environment flags that are read at build time and inlined into both bundles.
 *
 * `VITE_WINFLUX_DEMO` is the only one that changes behaviour in a way a user can see:
 * it turns the app into a read-only demo with fixture data (see `src/lib/demo/demo-mode.ts`).
 * It is declared here so the flag is read with dot access — Vite can only inline a
 * statically-known property, and a bracket lookup silently leaves the runtime object,
 * which is how the first demo build shipped with the flag inert.
 */
interface ImportMetaEnv {
  readonly VITE_WINFLUX_DEMO?: string;
}
