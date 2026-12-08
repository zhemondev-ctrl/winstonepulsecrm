/**
 * The product identity, in one place.
 *
 * Before this module the name was typed out 142 times across routes, PDF exports,
 * email templates and the Android strings, which meant any rename was a
 * search-and-replace with 142 chances to mangle a sentence. Two of these values are
 * load-bearing beyond display and must never move:
 *
 *   - ANDROID_PACKAGE stays `com.winstone.connect`. Changing it makes the store
 *     treat the new build as a different app: no update path for anyone who already
 *     installed it.
 *   - ANDROID_SIGNER stays `CN=Winstone Connect, O=Winstone, C=BD`. The APK install
 *     flow verifies this exact subject against the published certificate; a rename
 *     would make every future release fail its own signature check.
 *
 * Both are pinned by tests/apk-release.test.ts. The display names are free to change.
 */

/** Shown in the product, headers, the browser tab and documents. */
export const BRAND_NAME = "WinFlux";

/** Long form for page titles and store listings. */
export const BRAND_TITLE = "WinFlux — Beyond CRM. Built for Execution.";

/** One line of positioning, for sign-in screens and empty states. */
export const BRAND_TAGLINE = "Beyond CRM. Built for Execution.";

/** The organisation the software is built for. Not the product name. */
export const COMPANY_NAME = "Winstone Properties Ltd.";

/** Android app display name. The package id and signer subject are unrelated. */
export const ANDROID_APP_NAME = "WinFlux Connect";
export const ANDROID_PACKAGE = "com.winstone.connect";
export const ANDROID_SIGNER = "CN=Winstone Connect, O=Winstone, C=BD";

/**
 * Brand colours, sampled from the supplied logo rather than estimated:
 * the wordmark's "Win" is #002161 and "Flux" is #0063FE.
 */
export const BRAND_COLORS = {
  midnightNavy: "#002161",
  electricBlue: "#0063FE",
  white: "#FFFFFF",
} as const;
