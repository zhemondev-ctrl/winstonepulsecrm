/**
 * Renders the 1200x630 social share card from the same primitives as the app icon.
 *
 * Why: the OG image was `public/social/winstone-pulse.jpg` — a 150 KB photo of the old
 * brand, served from the old domain. Every link shared on WhatsApp or Facebook
 * advertised a product name the app no longer uses.
 *
 * No text is drawn on purpose: the container has no text rasteriser, and a hand-rolled
 * one would only be faithful for a single weight. The words come from the og:title and
 * og:description tags that crawlers already read; this image carries the mark and the
 * palette.
 *
 * Run: node scripts/brand/render-social.mjs
 */
import { writeFileSync, mkdirSync } from "node:fs";
import { dirname } from "node:path";
import { renderMark, encodePng } from "./icon-mark.mjs";

const WIDTH = 1200;
const HEIGHT = 630;

const NAVY = [0x00, 0x21, 0x61];
const BLUE = [0x00, 0x63, 0xfe];
const WHITE = [0xff, 0xff, 0xff];

/** 8-bit RGBA, usable as `blob:`/`data:` input to the PDF pipeline. */
function renderCard() {
  const px = Buffer.alloc(WIDTH * HEIGHT * 4);

  // Navy field with one diagonal electric-blue band: enough to read as motion at
  // thumbnail size, which is how a share card is actually seen.
  for (let y = 0; y < HEIGHT; y++) {
    for (let x = 0; x < WIDTH; x++) {
      const edge = 780 - x + 1.4 * y;
      const color = edge > 0 && edge < 210 ? BLUE : NAVY;
      const i = (y * WIDTH + x) * 4;
      px[i] = color[0];
      px[i + 1] = color[1];
      px[i + 2] = color[2];
      px[i + 3] = 255;
    }
  }

  const MARK = 300;
  const LEFT = 110;
  const TOP = Math.round((HEIGHT - MARK) / 2);
  // A white badge: a navy tile would disappear into the navy field behind it.
  const mark = renderMark(MARK, "tileLight", 0.78);
  for (let y = 0; y < MARK; y++) {
    for (let x = 0; x < MARK; x++) {
      const src = (y * MARK + x) * 4;
      const alpha = mark[src + 3] / 255;
      if (alpha === 0) continue;
      const dst = ((TOP + y) * WIDTH + (LEFT + x)) * 4;
      for (let c = 0; c < 3; c++) {
        px[dst + c] = Math.round(mark[src + c] * alpha + px[dst + c] * (1 - alpha));
      }
      px[dst + 3] = 255;
    }
  }

  // Thin white rule under the mark, so the left side has a baseline instead of a logo
  // floating in empty navy.
  const ruleY = TOP + MARK + 34;
  for (let x = LEFT; x < LEFT + MARK; x++) {
    for (let y = ruleY; y < ruleY + 6; y++) {
      const i = (y * WIDTH + x) * 4;
      px[i] = WHITE[0];
      px[i + 1] = WHITE[1];
      px[i + 2] = WHITE[2];
    }
  }

  return px;
}

const out = "public/social/winflux-social.png";
mkdirSync(dirname(out), { recursive: true });
writeFileSync(out, encodePng(renderCard(), WIDTH, HEIGHT));
console.log(`wrote ${out} (${WIDTH}x${HEIGHT})`);
