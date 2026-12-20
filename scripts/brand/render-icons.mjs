/**
 * Writes every icon the web app and the Android app need, from one mark.
 *
 * Run: node scripts/brand/render-icons.mjs
 *
 * The palette and the geometry live in icon-mark.mjs, and the same bolt renders into
 * the PWA manifest, the browser favicon, the share card and the Android launcher, so
 * the product cannot drift into two different logos.
 */
import { writeFileSync, mkdirSync } from "node:fs";
import { dirname } from "node:path";
import { renderMark, encodePng, markSvg } from "./icon-mark.mjs";

const targets = [
  // Web / PWA
  ["public/icons/icon-512.png", 512, "tile"],
  ["public/icons/icon-192.png", 192, "tile"],
  ["public/icons/favicon-32.png", 32, "tile"],
  ["public/icons/apple-touch-icon.png", 180, "tile"],
  // Maskable icons get a full-bleed tile: the launcher crops them to its own shape,
  // so any built-in padding would be cropped away unevenly.
  // A maskable icon may be cropped to a circle, so it keeps everything inside 80%.
  ["public/icons/icon-maskable-512.png", 512, "tile", 0.72],

  // Android adaptive icon foreground. Exported at the 108dp-equivalent density of
  // each bucket; the mark occupies the middle 72dp safe zone, which is why the
  // renderer insets it.
  ["android/app/src/main/res/mipmap-mdpi/ic_launcher_foreground.png", 108, "transparent", 0.62],
  ["android/app/src/main/res/mipmap-hdpi/ic_launcher_foreground.png", 162, "transparent", 0.62],
  ["android/app/src/main/res/mipmap-xhdpi/ic_launcher_foreground.png", 216, "transparent", 0.62],
  ["android/app/src/main/res/mipmap-xxhdpi/ic_launcher_foreground.png", 324, "transparent", 0.62],
  ["android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png", 432, "transparent", 0.62],

  // Legacy launcher icons for pre-Android-8 devices, which draw the icon as one bitmap.
  ["android/app/src/main/res/drawable-nodpi/winflux_logo.png", 512, "tile"],
];

for (const [path, size, bg, inset = 1] of targets) {
  mkdirSync(dirname(path), { recursive: true });
  writeFileSync(path, encodePng(renderMark(size, bg, inset), size));
  console.log(`  ${path} (${size}px, ${bg}, inset ${inset})`);
}
// The vector twin of icon-512: same geometry, same colours, for print and docs. It is
// regenerated here so the two can never disagree — the previous hand-drawn file kept
// the old "W" logo alive for a whole rebrand because nothing imported it.
writeFileSync("public/icons/winflux-mark.svg", markSvg());
console.log(`  public/icons/winflux-mark.svg (vector)`);

console.log(`\n${targets.length} icons + 1 vector written.`);
