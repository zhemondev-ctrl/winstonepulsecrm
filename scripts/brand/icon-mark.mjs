/**
 * Draws the WinFlux mark: every icon, launcher image and share card comes from here.
 *
 * Why draw it in code instead of shipping a bitmap: the PNGs have to be reproducible
 * from the brand colours, and the container's ImageMagick has no SVG delegate, so an
 * SVG would be a file nothing here can regenerate or verify. The geometry below is the
 * source; `node scripts/brand/render-icons.mjs` (and render-social.mjs) re-emit every
 * size from it.
 *
 * The shape: an electric-blue bolt rising out of two ascending navy steps. Bolt =
 * flux, steps = execution — the deal moving up the pipeline. It replaced a two-stroke
 * "W" that turned to mush below 32px: two long diagonals plus a crossing leave fewer
 * than half the pixels solid, so the detail has to be bold and simple to survive a
 * favicon. Each piece is a filled polygon and coverage is measured by clipping the
 * polygon to the pixel square, so edges antialias exactly at any size with no
 * supersampling grid to blow up on a 432px launcher asset.
 */
import { deflateSync } from "node:zlib";
import { writeFileSync } from "node:fs";

const NAVY = [0x00, 0x21, 0x61];
const BLUE = [0x00, 0x63, 0xfe];
const WHITE = [0xff, 0xff, 0xff];

/**
 * The mark, in a 512x512 design space, back to front.
 *
 * `role` picks the paint: on the navy tile the steps are white tints (navy on navy
 * would disappear) and the bolt is electric blue; on a transparent foreground — the
 * Android adaptive icon, which composites over its own light background layer — the
 * steps are navy so they still separate from the white behind them.
 */
function shapes() {
  return [
    // Two steps descending to the lower left, like a staircase the bolt just cleared.
    // The far step is dimmer, which reads as depth without a second colour.
    {
      role: "step",
      alpha: 0.42,
      pts: [
        [89, 412],
        [223, 412],
        [223, 450],
        [89, 450],
      ],
    },
    {
      role: "step",
      alpha: 0.92,
      pts: [
        [169, 352],
        [323, 352],
        [323, 390],
        [169, 390],
      ],
    },
    // The bolt: shaft leaning up-right with the notch on its trailing edge. Its foot
    // sits on the upper step, so the two shapes read as one action.
    {
      role: "bolt",
      alpha: 1,
      pts: [
        [355, 40],
        [223, 250],
        [289, 250],
        [243, 344],
        [423, 182],
        [321, 182],
        [355, 40],
      ],
    },
  ];
}

/**
 * Area of a polygon inside an axis-aligned box, as a 0..1 fraction of the box.
 *
 * Sutherland–Hodgman clips the polygon against the four box edges, then the shoelace
 * formula gives the area. Exact for straight edges, which is why the 32px favicon is
 * crisp instead of grey — and cheap enough to run per pixel at 512px.
 */
function coverageIn(x, y, half, pts) {
  let poly = pts;
  const edges = [
    (p) => p[0] - (x - half),
    (p) => x + half - p[0],
    (p) => p[1] - (y - half),
    (p) => y + half - p[1],
  ];
  for (const inside of edges) {
    const next = [];
    for (let i = 0; i < poly.length; i++) {
      const p = poly[i];
      const q = poly[(i + 1) % poly.length];
      const fp = inside(p);
      const fq = inside(q);
      if (fp >= 0) next.push(p);
      if (fp >= 0 !== fq >= 0) {
        const t = fp / (fp - fq);
        next.push([p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t]);
      }
    }
    poly = next;
    if (poly.length === 0) return 0;
  }
  let area = 0;
  for (let i = 0; i < poly.length; i++) {
    const p = poly[i];
    const q = poly[(i + 1) % poly.length];
    area += p[0] * q[1] - q[0] * p[1];
  }
  return Math.min(1, Math.abs(area) / 2 / (2 * half * 2 * half));
}

/**
 * @param {number} size output edge in px
 * @param {"tile"|"tileLight"|"transparent"} background `tile` fills the brand navy, so
 *   the mark reads as a badge on any surface; `tileLight` is the same badge in white,
 *   for placement on navy (the share card); `transparent` is the adaptive-icon
 *   foreground, which the launcher composites over its own light layer.
 * @param {number} inset fraction of the canvas the art may occupy. Adaptive icons are
 *   cropped to the launcher's shape and only the middle 66% is guaranteed visible, so
 *   their foreground passes 0.62; a full-bleed tile passes 1.
 */
export function renderMark(size, background = "tile", inset = 1) {
  const px = Buffer.alloc(size * size * 4);
  const list = shapes();
  // One output pixel covers this much of the design space; using it as the clip box
  // is a box-filter downsample, so nothing needs a supersampling grid.
  const unit = 512 / inset / size;
  const paint = (role) => {
    if (role === "bolt") return BLUE;
    // On the navy tile the steps must be lighter than the background or they vanish;
    // on white they stay navy. Transparent is composited over a light layer, so navy.
    return background === "tile" ? WHITE : NAVY;
  };
  const base = background === "tile" ? NAVY : background === "tileLight" ? WHITE : null;

  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const cx = ((x + 0.5) / size - 0.5) * (512 / inset) + 256;
      const cy = ((y + 0.5) / size - 0.5) * (512 / inset) + 256;

      let r = base ? base[0] : 0;
      let g = base ? base[1] : 0;
      let b = base ? base[2] : 0;
      let a = base ? 1 : 0;

      for (const shape of list) {
        const c = coverageIn(cx, cy, unit / 2, shape.pts);
        if (c === 0) continue;
        const ink = paint(shape.role);
        const amount = c * shape.alpha;
        // Alpha-composite over what is already there.
        r = r * (1 - amount) + ink[0] * amount;
        g = g * (1 - amount) + ink[1] * amount;
        b = b * (1 - amount) + ink[2] * amount;
        a = a + (1 - a) * amount;
      }

      const o = (y * size + x) * 4;
      px[o] = Math.round(r);
      px[o + 1] = Math.round(g);
      px[o + 2] = Math.round(b);
      px[o + 3] = Math.round(a * 255);
    }
  }
  return px;
}

/**
 * Minimal PNG encoder: 8-bit RGBA, no filtering.
 *
 * `height` defaults to `size`, so every square caller is unchanged; the 1200x630
 * social card passes it explicitly. Assuming a square here is what crashed the first
 * card render with an out-of-range buffer copy.
 */
export function encodePng(rgba, size, height = size) {
  const stride = size * 4;
  const raw = Buffer.alloc(height * (stride + 1));
  for (let y = 0; y < height; y++) {
    raw[y * (stride + 1)] = 0; // filter: none
    rgba.copy(raw, y * (stride + 1) + 1, y * stride, (y + 1) * stride);
  }
  const chunk = (type, data) => {
    const len = Buffer.alloc(4);
    len.writeUInt32BE(data.length);
    const body = Buffer.concat([Buffer.from(type, "ascii"), data]);
    const crcBuf = Buffer.alloc(4);
    crcBuf.writeUInt32BE(crc32(body) >>> 0);
    return Buffer.concat([len, body, crcBuf]);
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(size, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8; // bit depth
  ihdr[9] = 6; // RGBA
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk("IHDR", ihdr),
    chunk("IDAT", deflateSync(raw, { level: 9 })),
    chunk("IEND", Buffer.alloc(0)),
  ]);
}

const hex = (rgb) => "#" + rgb.map((v) => v.toString(16).padStart(2, "0")).join("").toUpperCase();

/**
 * The same mark as a vector, for places a bitmap cannot go: print, the PDF manual, a
 * README, a partner's slide.
 *
 * It is generated from `shapes()` rather than drawn by hand, because the file it
 * replaces was a hand-traced "W" that survived the rebrand and kept the old logo alive
 * in `public/icons/winflux-mark.svg` — a stale asset nothing imported, so nothing
 * complained. `tests/brand-mark.test.ts` now compares this output with the committed
 * file, so the two cannot drift again.
 *
 * @param {object} [options]
 * @param {"tile"|"tileLight"|"transparent"} [options.background]
 * @param {number} [options.inset] same meaning as in `renderMark`
 * @param {number} [options.size] the `width`/`height` attributes; the viewBox is 512
 */
export function markSvg({ background = "tile", inset = 1, size = 512 } = {}) {
  const paint = (role) => (role === "bolt" ? BLUE : background === "tile" ? WHITE : NAVY);
  const base = background === "tile" ? NAVY : background === "tileLight" ? WHITE : null;
  const body = shapes()
    .map((shape) => {
      const points = shape.pts.map(([x, y]) => `${x},${y}`).join(" ");
      const alpha = shape.alpha === 1 ? "" : ` fill-opacity="${shape.alpha}"`;
      return `  <polygon points="${points}" fill="${hex(paint(shape.role))}"${alpha}/>`;
    })
    .join("\n");
  const backdrop = base ? `  <rect width="512" height="512" fill="${hex(base)}"/>\n` : "";
  // Inset is a scale about the centre, the same transform `renderMark` applies when it
  // maps a pixel back into the 512 design space.
  const transform =
    inset === 1 ? "" : ` transform="translate(256 256) scale(${1 / inset}) translate(-256 -256)"`;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="${size}" height="${size}" role="img" aria-label="WinFlux">
${backdrop}  <g${transform}>
${body}
  </g>
</svg>
`;
}

let CRC_TABLE;
function crc32(buf) {
  if (!CRC_TABLE) {
    CRC_TABLE = new Int32Array(256);
    for (let n = 0; n < 256; n++) {
      let c = n;
      for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
      CRC_TABLE[n] = c;
    }
  }
  let c = -1;
  for (let i = 0; i < buf.length; i++) c = CRC_TABLE[(c ^ buf[i]) & 0xff] ^ (c >>> 8);
  return c ^ -1;
}

if (process.argv[1]?.endsWith("icon-mark.mjs")) {
  const out = process.argv[2] ?? "/tmp/mark.png";
  const size = Number(process.argv[3] ?? 512);
  const bg = process.argv[4] ?? "tile";
  const inset = Number(process.argv[5] ?? 1);
  if (out.endsWith(".svg")) {
    writeFileSync(out, markSvg({ background: bg, inset, size }));
    console.log(`wrote ${out} (${size}px vector, ${bg}, inset ${inset})`);
  } else {
    writeFileSync(out, encodePng(renderMark(size, bg, inset), size));
    console.log(`wrote ${out} (${size}px, ${bg}, inset ${inset})`);
  }
}
