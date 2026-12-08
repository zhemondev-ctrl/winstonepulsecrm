import { cn } from "@/lib/utils";

/**
 * The WinFlux mark, as SVG.
 *
 * The same geometry as scripts/brand/icon-mark.mjs, which draws the favicon, the PWA
 * icons, the Android launcher and the share card. Two renderers of one shape on
 * purpose: the icons must be real PNGs at exact pixel sizes, while the logo in the app
 * header has to stay sharp on every density and cost no extra request — so it is
 * inline vectors, not a bitmap.
 *
 * An electric-blue bolt rising out of two ascending steps: bolt = flux, steps =
 * execution, the deal moving up the pipeline. Deliberately bold — the previous
 * two-stroke "W" collapsed into a smudge at 32px.
 *
 * A square badge on the brand navy, so it reads on the white header, the tinted page
 * and the sign-in card without a second variant.
 */
export function BrandMark({
  className,
  title,
}: {
  className?: string;
  /** Screen-reader text. Omit when an adjacent label already names the product. */
  title?: string;
}) {
  return (
    <svg
      viewBox="0 0 512 512"
      className={cn("size-8 shrink-0", className)}
      role={title ? "img" : "presentation"}
      aria-label={title}
      aria-hidden={title ? undefined : true}
    >
      {title ? <title>{title}</title> : null}
      <rect width="512" height="512" rx="112" fill="var(--brand-navy)" />
      {/* Lower step, furthest back: dimmer, so the eye lands on the bolt. */}
      <path d="M89 412h134v38H89z" fill="var(--brand-on-navy)" opacity="0.42" />
      <path d="M169 352h154v38H169z" fill="var(--brand-on-navy)" opacity="0.92" />
      {/* The bolt, leaning up-right with the notch on its trailing edge. */}
      <path d="M355 40 223 250h66l-46 94 180-162h-102z" fill="var(--brand-blue)" />
    </svg>
  );
}
