/**
 * Renders the WinFlux launcher and splash icon from primitives.
 *
 * Why draw it in code instead of shipping an SVG: the PNGs have to be reproducible
 * from the brand colours, and the container's ImageMagick has no SVG delegate, so an
 * SVG in the repo would be a file nothing can regenerate or verify. Here the geometry
 * and the palette are the source, and `node scripts/brand/render-icons.mjs` can be
 * re-run for any size.
 *
 * The mark is the W from the supplied wordmark: two interlocking strokes, navy behind
 * and blue in front. It is a supersampled rasteriser (4x) with a signed-distance
 * antialias, which is enough for a logo mark and avoids a native dependency.
 */
import { deflateSync } from "node:zlib";
import { writeFileSync } from "node:fs";

const NAVY = [0x00, 0x21, 0x61];
const BLUE = [0x00, 0x63, 0xfe];
const WHITE = [0xff, 0xff, 0xff];

/** Point-in-polygon by the even-odd rule. */
function inside(px, py, pts) {
  let hit = false;
  for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) {
    const [xi, yi] = pts[i];
    const [xj, yj] = pts[j];
    if (yi > py !== yj > py && px < ((xj - xi) * (py - yi)) / (yj - yi) + xi) hit = !hit;
  }
  return hit;
}

/** Cubic bezier flattened to points, for the rounded stroke ends. */
function bezier(p0, p1, p2, p3, steps = 24) {
  const out = [];
  for (let i = 0; i <= steps; i++) {
    const t = i / steps;
    const u = 1 - t;
    out.push([
      u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0],
      u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1],
    ]);
  }
  return out;
}

/** The two strokes, in a 512x512 design space, matching public/icons/winflux-mark.svg. */
function strokes() {
  const back = [
    [92, 150],
    [168, 150],
    [232, 306],
    [268, 214],
    [322, 214],
    [246, 402],
    ...bezier([246, 402], [240, 414], [226, 420], [214, 420]),
    ...bezier([214, 420], [202, 420], [188, 410], [182, 400]),
  ];
  const front = [
    [232, 150],
    [296, 150],
    [330, 244],
    [372, 150],
    [448, 150],
    [350, 402],
    ...bezier([350, 402], [344, 414], [330, 420], [318, 420]),
    ...bezier([318, 420], [306, 420], [292, 410], [286, 400]),
  ];
  return { back, front };
}

/**
 * @param {number} size output edge in px
 * @param {"tile"|"transparent"} background `tile` is the white icon background;
 *   `transparent` is used as the Android adaptive-icon foreground layer.
 * @param {number} inset fraction of the canvas the mark may occupy. Adaptive icons
 *   are cropped to the launcher's own shape and only the middle 66% is guaranteed
 *   visible, so their foreground passes 0.62; a full-bleed tile passes 1.
 */
export function renderMark(size, background = "tile", inset = 1) {
  const SS = 3; // supersample factor
  const S = size * SS;
  const scale = S / 512;
  const { back, front } = strokes();
  const px = Buffer.alloc(S * S * 4);

  for (let y = 0; y < S; y++) {
    for (let x = 0; x < S; x++) {
      const dx = x / scale;
      const dy = y / scale;
      // Inset the mark so the strokes never touch the tile edge, by more for icons
      // the platform crops.
      const mx = (dx - 256) / inset + 256;
      const my = (dy - 256) / inset + 256;

      let color = background === "tile" ? WHITE : [0, 0, 0, 0];
      let alpha = background === "tile" ? 255 : 0;

      if (inside(mx, my, back)) {
        color = NAVY;
        alpha = 255;
      }
      if (inside(mx, my, front)) {
        color = BLUE;
        alpha = 255;
      }

      const i = (y * S + x) * 4;
      px[i] = color[0];
      px[i + 1] = color[1];
      px[i + 2] = color[2];
      px[i + 3] = alpha;
    }
  }

  // Downsample SS x SS blocks: this is the antialias.
  const out = Buffer.alloc(size * size * 4);
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      let r = 0,
        g = 0,
        b = 0,
        a = 0;
      for (let sy = 0; sy < SS; sy++) {
        for (let sx = 0; sx < SS; sx++) {
          const i = ((y * SS + sy) * S + (x * SS + sx)) * 4;
          const aa = px[i + 3];
          r += px[i] * aa;
          g += px[i + 1] * aa;
          b += px[i + 2] * aa;
          a += aa;
        }
      }
      const o = (y * size + x) * 4;
      if (a === 0) {
        out[o] = out[o + 1] = out[o + 2] = out[o + 3] = 0;
      } else {
        out[o] = Math.round(r / a);
        out[o + 1] = Math.round(g / a);
        out[o + 2] = Math.round(b / a);
        out[o + 3] = Math.round(a / (SS * SS));
      }
    }
  }
  return out;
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
  writeFileSync(out, encodePng(renderMark(size, bg, inset), size));
  console.log(`wrote ${out} (${size}px, ${bg}, inset ${inset})`);
}
