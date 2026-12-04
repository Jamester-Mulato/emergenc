/* EmergenC — Ignite Venture Milestone
   Native PowerPoint redesign. 16:9. Built from the Modules 8–11 study.
   Run: node design/pitch/build-pptx.mjs
*/
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pptxgen from 'pptxgenjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const OUT_DIR = __dirname;
const ICON = path.resolve(__dirname, '..', 'assets', 'brand', 'emergenc_app_icon.svg');

const P = new pptxgen();
P.defineLayout({ name: 'EMERGENC_WIDE', width: 13.333, height: 7.5 });
P.layout = 'EMERGENC_WIDE';
P.author = 'EmergenC';
P.company = 'EmergenC';
P.subject = 'Ignite Venture Milestone — Modules 8–11';
P.title = 'EmergenC — The right door, verified.';
P.lang = 'en-PH';
P.theme = { headFontFace: 'Plus Jakarta Sans', bodyFontFace: 'Inter', lang: 'en-PH' };
P.rtlMode = false;

/* ------------------------------------------------------------------ tokens */
const PAPER = 'F2F5EE';
const PAPER_2 = 'E6EDE3';
const WHITE = 'FFFFFF';
const INK = '0A1F15';
const FOREST = '072B1D';
const FOREST_2 = '0B3A27';
const EMERALD = '0A6B3D';
const MINT = 'CFE6D6';
const MINT_2 = 'E2EFE5';
const LIME = 'C7F26A';
const SIGNAL = 'D9432F';
const AMBER = 'D99538';
const MUTED = '5F7468';
const FAINT = '8CA095';
const LINE = 'C9D6CC';
const LINE_SOFT = 'DCE6DC';
const DISPLAY = 'Plus Jakarta Sans';
const BODY = 'Inter';
const SERIF = 'Georgia';

const TOTAL = 14;
const inch = (n) => Number(n.toFixed(3));

/* ------------------------------------------------------------------ helpers */
function bg(s, color = PAPER) {
  s.background = { color };
}

function chrome(s, n, section, dark = false) {
  const ruleColor = dark ? 'DDE9E0' : LINE;
  const textColor = dark ? 'A9BFB2' : MUTED;
  s.addShape(P.ShapeType.rect, {
    x: 0.6, y: 0.46, w: 12.13, h: 0.008,
    fill: { color: ruleColor, transparency: dark ? 72 : 15 },
    line: { color: ruleColor, transparency: 100 },
  });
  s.addShape(P.ShapeType.rect, {
    x: 0.6, y: 0.37, w: 0.19, h: 0.19,
    fill: { color: dark ? LIME : FOREST },
    line: { color: dark ? LIME : FOREST, transparency: 100 },
  });
  s.addText(String(n).padStart(2, '0'), {
    x: 0.88, y: 0.34, w: 0.35, h: 0.24,
    fontFace: BODY, fontSize: 6.4, bold: true, color: textColor,
    charSpacing: 0.8, margin: 0, valign: 'middle',
  });
  s.addText(section.toUpperCase(), {
    x: 1.23, y: 0.34, w: 5.2, h: 0.24,
    fontFace: BODY, fontSize: 6.4, bold: true, color: textColor,
    charSpacing: 1.2, margin: 0, valign: 'middle',
  });
  s.addText('EmergenC', {
    x: 9.7, y: 0.34, w: 1.5, h: 0.24,
    fontFace: DISPLAY, fontSize: 7.2, bold: true, color: dark ? PAPER : FOREST,
    charSpacing: -0.2, margin: 0, align: 'right', valign: 'middle',
  });
  s.addText('Ignite Venture Milestone', {
    x: 11.22, y: 0.34, w: 1.5, h: 0.24,
    fontFace: BODY, fontSize: 5.6, color: textColor,
    margin: 0, align: 'right', valign: 'middle',
  });
  s.addText(`${String(n).padStart(2, '0')} / ${TOTAL}`, {
    x: 11.9, y: 7.16, w: 0.83, h: 0.16,
    fontFace: BODY, fontSize: 5.8, bold: true, color: dark ? '8FA99A' : FAINT,
    align: 'right', margin: 0, charSpacing: 0.4,
  });
  s.addText('Caraga, Philippines', {
    x: 0.6, y: 7.16, w: 2.5, h: 0.16,
    fontFace: BODY, fontSize: 5.8, color: dark ? '8FA99A' : FAINT,
    margin: 0, charSpacing: 0.3,
  });
}

function titleBlock(s, title, sub, dark = false, opts = {}) {
  const y = opts.y ?? 0.82;
  const w = opts.w ?? 7.6;
  s.addText(title, {
    x: 0.6, y, w, h: opts.h ?? 1.2,
    fontFace: DISPLAY, fontSize: opts.size ?? 32, bold: true,
    color: dark ? PAPER : INK, lineSpacingMultiple: 0.92,
    charSpacing: -1.1, margin: 0, valign: 'top',
  });
  if (sub) {
    s.addShape(P.ShapeType.rect, {
      x: 0.6, y: y + (opts.subRule ?? 1.23), w: 0.34, h: 0.01,
      fill: { color: dark ? LIME : EMERALD },
      line: { color: dark ? LIME : EMERALD, transparency: 100 },
    });
    s.addText(sub, {
      x: 0.6, y: y + (opts.subY ?? 1.32), w: opts.subW ?? 7.7, h: 0.62,
      fontFace: BODY, fontSize: opts.subSize ?? 9.5, color: dark ? 'C3D6C9' : MUTED,
      lineSpacingMultiple: 1.3, margin: 0, valign: 'top',
    });
  }
}

function label(s, text, x, y, w, opts = {}) {
  s.addText(text.toUpperCase(), {
    x, y, w, h: opts.h ?? 0.16,
    fontFace: BODY, fontSize: opts.size ?? 6.2, bold: true,
    color: opts.color ?? MUTED, charSpacing: opts.tracking ?? 1.0,
    margin: 0, valign: 'middle',
  });
}

function body(s, text, x, y, w, h, opts = {}) {
  s.addText(text, {
    x, y, w, h,
    fontFace: opts.face ?? BODY, fontSize: opts.size ?? 9.2,
    color: opts.color ?? MUTED, bold: opts.bold ?? false,
    italic: opts.italic ?? false, lineSpacingMultiple: opts.lh ?? 1.32,
    align: opts.align ?? 'left', valign: opts.valign ?? 'top',
    charSpacing: opts.tracking ?? 0, margin: 0,
    fit: opts.fit ?? 'none',
  });
}

function rule(s, x, y, w, opts = {}) {
  s.addShape(P.ShapeType.rect, {
    x, y, w, h: opts.h ?? 0.008,
    fill: { color: opts.color ?? LINE, transparency: opts.transparency ?? 0 },
    line: { color: opts.color ?? LINE, transparency: 100 },
  });
}

function tag(s, text, x, y, w, opts = {}) {
  label(s, text, x, y, w, {
    color: opts.color ?? MUTED,
    size: opts.size ?? 6.2,
    tracking: opts.tracking ?? 1.0,
  });
}

function chip(s, text, x, y, w, h, opts = {}) {
  const fill = opts.fill ?? MINT_2;
  const line = opts.line ?? MINT;
  const color = opts.color ?? EMERALD;
  s.addShape(P.ShapeType.roundRect, {
    x, y, w, h, rectRadius: h / 2,
    fill: { color: fill, transparency: opts.fillTransparency ?? 0 },
    line: { color: line, width: opts.width ?? 0.5, transparency: opts.lineTransparency ?? 0 },
  });
  s.addText(text, {
    x, y, w, h,
    fontFace: BODY, fontSize: opts.size ?? 5.8, bold: true, color,
    align: 'center', valign: 'middle', margin: 0, charSpacing: 0.3,
  });
}

function sharpPanel(s, x, y, w, h, opts = {}) {
  s.addShape(P.ShapeType.rect, {
    x, y, w, h,
    fill: { color: opts.fill ?? WHITE, transparency: opts.fillTransparency ?? 0 },
    line: { color: opts.line ?? LINE, width: opts.width ?? 0.6, transparency: opts.lineTransparency ?? 0 },
  });
}

function pin(s, x, y, size, color = SIGNAL, inner = PAPER) {
  s.addShape(P.ShapeType.ellipse, {
    x, y, w: size, h: size,
    fill: { color }, line: { color, transparency: 100 },
  });
  s.addShape(P.ShapeType.ellipse, {
    x: x + size * 0.3, y: y + size * 0.3, w: size * 0.4, h: size * 0.4,
    fill: { color: inner }, line: { color: inner, transparency: 100 },
  });
  s.addShape(P.ShapeType.triangle, {
    x: x + size * 0.28, y: y + size * 0.76, w: size * 0.44, h: size * 0.45,
    fill: { color }, line: { color, transparency: 100 }, rotate: 180,
  });
}

function route(s, pts, color = SIGNAL, width = 1.15) {
  for (let i = 0; i < pts.length - 1; i += 1) {
    const [x1, y1] = pts[i];
    const [x2, y2] = pts[i + 1];
    s.addShape(P.ShapeType.line, {
      x: Math.min(x1, x2), y: Math.min(y1, y2),
      w: Math.abs(x2 - x1), h: Math.abs(y2 - y1),
      flipH: x2 < x1, flipV: y2 < y1,
      line: { color, width, dash: 'sysDash', beginArrowType: 'none', endArrowType: 'none' },
    });
  }
}

function contour(s, cx, cy, rx, ry, color, transparency = 88) {
  s.addShape(P.ShapeType.ellipse, {
    x: cx - rx, y: cy - ry, w: rx * 2, h: ry * 2,
    fill: { color, transparency: 100 },
    line: { color, width: 0.6, transparency },
  });
}

function devicePhone(s, x, y, w, h) {
  const frame = '0A1F15';
  const screen = 'F4F8F2';
  s.addShape(P.ShapeType.roundRect, {
    x, y, w, h, rectRadius: 0.28,
    fill: { color: frame }, line: { color: '3B5144', width: 0.8 },
    shadow: { type: 'outer', color: '000000', blur: 18, offset: 5, angle: 90, opacity: 0.28 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x: x + 0.07, y: y + 0.1, w: w - 0.14, h: h - 0.2, rectRadius: 0.23,
    fill: { color: screen }, line: { color: screen, transparency: 100 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x: x + w / 2 - 0.26, y: y + 0.14, w: 0.52, h: 0.1, rectRadius: 0.05,
    fill: { color: frame }, line: { color: frame, transparency: 100 },
  });

  const sx = x + 0.16;
  const sw = w - 0.32;
  const top = y + 0.34;

  s.addShape(P.ShapeType.ellipse, {
    x: sx, y: top, w: 0.24, h: 0.24,
    fill: { color: EMERALD }, line: { color: EMERALD, transparency: 100 },
  });
  s.addText('+', {
    x: sx, y: top - 0.01, w: 0.24, h: 0.24,
    fontFace: BODY, fontSize: 8, bold: true, color: WHITE, align: 'center', valign: 'middle', margin: 0,
  });
  s.addText('EmergenC', {
    x: sx + 0.32, y: top - 0.01, w: 1.1, h: 0.16,
    fontFace: DISPLAY, fontSize: 8.4, bold: true, color: INK, charSpacing: -0.3, margin: 0,
  });
  s.addText('Care', {
    x: sx + 0.32, y: top + 0.13, w: 1.0, h: 0.13,
    fontFace: BODY, fontSize: 4.6, color: MUTED, margin: 0,
  });
  s.addText('Cabadbaran City', {
    x: sx, y: top + 0.3, w: 1.3, h: 0.12,
    fontFace: BODY, fontSize: 4.4, color: MUTED, margin: 0,
  });
  s.addText('updated 12 min ago', {
    x: sx, y: top + 0.4, w: 1.3, h: 0.12,
    fontFace: BODY, fontSize: 4.2, color: FAINT, margin: 0,
  });

  s.addShape(P.ShapeType.roundRect, {
    x: sx, y: top + 0.56, w: sw, h: 0.25, rectRadius: 0.06,
    fill: { color: WHITE }, line: { color: LINE_SOFT, width: 0.5 },
  });
  s.addText('Search facility or service', {
    x: sx + 0.09, y: top + 0.56, w: sw - 0.18, h: 0.25,
    fontFace: BODY, fontSize: 4.3, color: FAINT, valign: 'middle', margin: 0,
  });

  s.addShape(P.ShapeType.roundRect, {
    x: sx, y: top + 0.9, w: sw, h: 0.92, rectRadius: 0.06,
    fill: { color: WHITE }, line: { color: LINE_SOFT, width: 0.5 },
  });
  s.addText('Cabadbaran City\nHealth Office', {
    x: sx + 0.1, y: top + 0.98, w: sw - 0.2, h: 0.3,
    fontFace: DISPLAY, fontSize: 6.4, bold: true, color: INK, lineSpacingMultiple: 0.95, charSpacing: -0.2, margin: 0,
  });
  s.addText('ER open  ·  1.2 km  ·  Gate B', {
    x: sx + 0.1, y: top + 1.32, w: sw - 0.2, h: 0.12,
    fontFace: BODY, fontSize: 4.0, color: MUTED, margin: 0,
  });
  chip(s, 'VERIFIED', sx + 0.1, top + 1.47, 0.57, 0.13, {
    fill: MINT_2, line: MINT, color: EMERALD, size: 3.3,
  });
  s.addText('›', {
    x: sx + sw - 0.24, y: top + 1.0, w: 0.16, h: 0.2,
    fontFace: BODY, fontSize: 8, color: FAINT, align: 'right', margin: 0,
  });

  const my = top + 1.92;
  s.addShape(P.ShapeType.rect, {
    x: sx, y: my, w: sw, h: 1.02,
    fill: { color: 'E4EDE2' }, line: { color: 'E4EDE2', transparency: 100 },
  });
  s.addShape(P.ShapeType.line, {
    x: sx - 0.1, y: my + 0.58, w: sw + 0.2, h: 0.18,
    line: { color: EMERALD, width: 2.4, transparency: 78 },
  });
  s.addShape(P.ShapeType.line, {
    x: sx + 0.18, y: my + 0.2, w: 0.7, h: 0.62,
    line: { color: 'FFFFFF', width: 3.2, transparency: 35 },
  });
  route(s, [[sx + 0.22, my + 0.86], [sx + 0.62, my + 0.62], [sx + 0.98, my + 0.42]], EMERALD, 1.1);
  pin(s, sx + 0.94, my + 0.3, 0.12, EMERALD, WHITE);
  s.addText('1.2 km  ·  4 min', {
    x: sx + 0.52, y: my + 0.82, w: 0.9, h: 0.12,
    fontFace: BODY, fontSize: 3.8, bold: true, color: EMERALD, margin: 0,
  });

  s.addShape(P.ShapeType.roundRect, {
    x: sx, y: top + 3.04, w: sw, h: 0.3, rectRadius: 0.05,
    fill: { color: SIGNAL }, line: { color: SIGNAL, transparency: 100 },
  });
  s.addText('SOS  ·  CALL 911', {
    x: sx, y: top + 3.04, w: sw, h: 0.3,
    fontFace: BODY, fontSize: 5.2, bold: true, color: WHITE, align: 'center', valign: 'middle', charSpacing: 0.6, margin: 0,
  });

  const navY = y + h - 0.44;
  s.addShape(P.ShapeType.roundRect, {
    x: sx, y: navY, w: sw, h: 0.3, rectRadius: 0.08,
    fill: { color: WHITE }, line: { color: LINE_SOFT, width: 0.5 },
  });
  ['Care', 'Map', 'Aid', 'You'].forEach((t, i) => {
    s.addText(t, {
      x: sx + i * (sw / 4), y: navY + 0.02, w: sw / 4, h: 0.26,
      fontFace: BODY, fontSize: 3.8, bold: i === 0, color: i === 0 ? EMERALD : FAINT,
      align: 'center', valign: 'middle', margin: 0,
    });
  });
}

function deviceConsole(s, x, y, w, h) {
  s.addShape(P.ShapeType.roundRect, {
    x, y, w, h, rectRadius: 0.06,
    fill: { color: '0A1F15' }, line: { color: '3B5144', width: 0.7 },
    shadow: { type: 'outer', color: '000000', blur: 16, offset: 5, angle: 90, opacity: 0.22 },
  });
  s.addShape(P.ShapeType.rect, {
    x: x + 0.06, y: y + 0.06, w: w - 0.12, h: 0.26,
    fill: { color: '10291C' }, line: { color: '10291C', transparency: 100 },
  });
  [0.16, 0.25, 0.34].forEach((dx, i) => {
    s.addShape(P.ShapeType.ellipse, {
      x: x + dx, y: y + 0.15, w: 0.055, h: 0.055,
      fill: { color: ['D9432F', 'D99538', '6FAF7F'][i] }, line: { color: '10291C', transparency: 100 },
    });
  });
  s.addShape(P.ShapeType.roundRect, {
    x: x + 0.42, y: y + 0.12, w: 2.2, h: 0.14, rectRadius: 0.03,
    fill: { color: 'FFFFFF', transparency: 90 }, line: { color: 'FFFFFF', transparency: 100 },
  });
  s.addText('cho.cabadbaran.gov.ph', {
    x: x + 0.48, y: y + 0.12, w: 2.0, h: 0.14,
    fontFace: BODY, fontSize: 3.7, color: '9FB4A6', valign: 'middle', margin: 0,
  });
  s.addText('LIVE', {
    x: x + w - 0.55, y: y + 0.12, w: 0.4, h: 0.14,
    fontFace: BODY, fontSize: 3.7, bold: true, color: LIME, align: 'right', valign: 'middle', margin: 0,
  });

  const bx = x + 0.06;
  const by = y + 0.32;
  const bw = w - 0.12;
  const bh = h - 0.38;
  s.addShape(P.ShapeType.rect, {
    x: bx, y: by, w: bw, h: bh,
    fill: { color: 'F4F8F2' }, line: { color: 'F4F8F2', transparency: 100 },
  });

  const railW = 1.02;
  s.addShape(P.ShapeType.rect, {
    x: bx, y: by, w: railW, h: bh,
    fill: { color: FOREST }, line: { color: FOREST, transparency: 100 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x: bx + 0.1, y: by + 0.12, w: 0.18, h: 0.18, rectRadius: 0.04,
    fill: { color: LIME }, line: { color: LIME, transparency: 100 },
  });
  s.addText('CABADBARAN', {
    x: bx + 0.1, y: by + 0.36, w: 0.82, h: 0.1,
    fontFace: BODY, fontSize: 3.3, bold: true, color: 'A8C4B2', charSpacing: 0.4, margin: 0,
  });
  ['Facilities', 'Assistance', 'Settings'].forEach((t, i) => {
    const yy = by + 0.56 + i * 0.25;
    if (i === 0) {
      s.addShape(P.ShapeType.roundRect, {
        x: bx + 0.08, y: yy - 0.03, w: railW - 0.16, h: 0.2, rectRadius: 0.03,
        fill: { color: 'E7F2E9' }, line: { color: 'E7F2E9', transparency: 100 },
      });
    }
    s.addText(t, {
      x: bx + 0.15, y: yy, w: railW - 0.24, h: 0.14,
      fontFace: BODY, fontSize: 4.0, bold: i === 0, color: i === 0 ? FOREST : '9DB6A6', valign: 'middle', margin: 0,
    });
  });
  s.addShape(P.ShapeType.roundRect, {
    x: bx + 0.08, y: by + bh - 0.52, w: railW - 0.16, h: 0.34, rectRadius: 0.04,
    fill: { color: 'FFFFFF', transparency: 92 }, line: { color: LIME, transparency: 82, width: 0.4 },
  });
  s.addText('Verified source\nof truth', {
    x: bx + 0.14, y: by + bh - 0.48, w: railW - 0.28, h: 0.26,
    fontFace: BODY, fontSize: 3.5, bold: true, color: LIME, lineSpacingMultiple: 1.0, margin: 0,
  });

  const mx = bx + railW + 0.15;
  const mw = bw - railW - 0.3;
  s.addText('Facilities workspace', {
    x: mx, y: by + 0.12, w: 2.1, h: 0.16,
    fontFace: DISPLAY, fontSize: 6.3, bold: true, color: INK, charSpacing: -0.2, margin: 0,
  });
  s.addText('City Health Office registry  ·  demo data', {
    x: mx, y: by + 0.28, w: 3.2, h: 0.1,
    fontFace: BODY, fontSize: 3.4, color: MUTED, margin: 0,
  });

  const stats = [
    ['42', 'published'],
    ['3', 'need review'],
    ['96.4%', 'fresh'],
  ];
  stats.forEach(([v, l], i) => {
    const sx = mx + i * 1.08;
    s.addShape(P.ShapeType.roundRect, {
      x: sx, y: by + 0.46, w: 1.0, h: 0.42, rectRadius: 0.04,
      fill: { color: WHITE }, line: { color: LINE_SOFT, width: 0.4 },
    });
    s.addText(v, {
      x: sx + 0.07, y: by + 0.49, w: 0.55, h: 0.2,
      fontFace: DISPLAY, fontSize: 9.5, bold: true, color: i === 1 ? AMBER : FOREST, margin: 0,
    });
    s.addText(l, {
      x: sx + 0.07, y: by + 0.69, w: 0.86, h: 0.1,
      fontFace: BODY, fontSize: 3.1, color: MUTED, margin: 0,
    });
  });

  const tableY = by + 1.0;
  s.addShape(P.ShapeType.rect, {
    x: mx, y: tableY, w: mw, h: 0.16,
    fill: { color: 'E7EFE6' }, line: { color: 'E7EFE6', transparency: 100 },
  });
  const headerOffsets = [0, 2.5, 3.3];
  ['FACILITY', 'STATUS', 'FRESHNESS'].forEach((t, i) => {
    s.addText(t, {
      x: mx + 0.06 + headerOffsets[i], y: tableY, w: i === 0 ? 2.2 : 0.8, h: 0.16,
      fontFace: BODY, fontSize: 3.0, bold: true, color: '6E8375', valign: 'middle', margin: 0,
    });
  });
  const rows = [
    ['Cabadbaran City Health Office', 'Verified', '12 days', 'ok'],
    ['Agusan del Norte Provincial Hospital', 'Verified', '18 days', 'ok'],
    ['Barangay 4 Health Station', 'Review', '2 days late', 'warn'],
    ['Nasipit Community Clinic', 'Draft', 'not public', 'muted'],
  ];
  rows.forEach(([name, status, fresh, tone], i) => {
    const ry = tableY + 0.19 + i * 0.28;
    s.addShape(P.ShapeType.rect, {
      x: mx, y: ry, w: mw, h: 0.27,
      fill: { color: i % 2 === 0 ? WHITE : 'EEF4EC' }, line: { color: i % 2 === 0 ? WHITE : 'EEF4EC', transparency: 100 },
    });
    s.addText(name, {
      x: mx + 0.06, y: ry, w: 2.4, h: 0.27,
      fontFace: BODY, fontSize: 3.6, bold: true, color: INK, valign: 'middle', margin: 0,
    });
    const chipW = status === 'Verified' ? 0.51 : 0.4;
    chip(s, status.toUpperCase(), mx + 2.55, ry + 0.075, chipW, 0.12, {
      fill: tone === 'ok' ? MINT_2 : tone === 'warn' ? 'F8EBD6' : 'E7EFE6',
      line: tone === 'ok' ? MINT : tone === 'warn' ? 'EED6AF' : LINE_SOFT,
      color: tone === 'ok' ? EMERALD : tone === 'warn' ? AMBER : FAINT,
      size: 2.7,
    });
    s.addText(fresh, {
      x: mx + 3.25, y: ry, w: 0.9, h: 0.27,
      fontFace: BODY, fontSize: 3.4, color: tone === 'warn' ? AMBER : MUTED, valign: 'middle', margin: 0,
    });
  });

  const deepY = by + 2.35;
  s.addShape(P.ShapeType.roundRect, {
    x: mx, y: deepY, w: mw, h: 0.3, rectRadius: 0.04,
    fill: { color: FOREST }, line: { color: FOREST, transparency: 100 },
  });
  s.addShape(P.ShapeType.ellipse, {
    x: mx + 0.08, y: deepY + 0.09, w: 0.12, h: 0.12,
    fill: { color: LIME }, line: { color: LIME, transparency: 100 },
  });
  s.addText('DeepSearch  ·  DOH registry + CSWDO programmes', {
    x: mx + 0.26, y: deepY, w: mw - 0.34, h: 0.3,
    fontFace: BODY, fontSize: 3.8, bold: true, color: 'E9F5EC', valign: 'middle', margin: 0,
  });
}

function deviceLabels(s, xPhone, yPhone, xConsole, yConsole) {
  s.addText('Citizen app  /  design mockup', {
    x: xPhone, y: yPhone, w: 2.1, h: 0.14,
    fontFace: BODY, fontSize: 5.2, color: MUTED, margin: 0,
  });
  s.addText('LGU console  /  demo data', {
    x: xConsole, y: yConsole, w: 2.6, h: 0.14,
    fontFace: BODY, fontSize: 5.2, color: MUTED, margin: 0,
  });
}

function stat(s, x, y, w, h, value, text, opts = {}) {
  s.addText(value, {
    x, y, w, h: opts.valueH ?? 0.45,
    fontFace: DISPLAY, fontSize: opts.valueSize ?? 22, bold: true,
    color: opts.valueColor ?? FOREST, charSpacing: -0.8, margin: 0, valign: 'bottom',
  });
  s.addText(text, {
    x, y: y + (opts.valueH ?? 0.45) + 0.03, w, h: 0.3,
    fontFace: BODY, fontSize: opts.textSize ?? 6.4, color: opts.textColor ?? MUTED,
    lineSpacingMultiple: 1.12, margin: 0,
  });
}

/* ================================================================== 01 COVER */
{
  const s = P.addSlide();
  bg(s, FOREST);
  contour(s, 9.6, 3.5, 3.1, 2.4, MINT, 90);
  contour(s, 9.6, 3.5, 4.3, 3.3, MINT, 92);
  contour(s, 9.6, 3.5, 5.6, 4.3, MINT, 94);
  contour(s, 9.6, 3.5, 7.0, 5.4, MINT, 95);

  route(s, [[7.15, 6.65], [8.55, 5.55], [10.45, 4.95], [11.2, 3.72]], SIGNAL, 1.4);
  pin(s, 11.06, 3.26, 0.22, SIGNAL, PAPER);
  s.addText('YOU', {
    x: 6.86, y: 6.45, w: 0.4, h: 0.12,
    fontFace: BODY, fontSize: 4.8, bold: true, color: 'B8CBBE', charSpacing: 0.8, margin: 0,
  });
  s.addText('CARE', {
    x: 11.38, y: 3.32, w: 0.6, h: 0.12,
    fontFace: BODY, fontSize: 4.8, bold: true, color: LIME, charSpacing: 0.8, margin: 0,
  });
  s.addText('1.2 km  ·  4 min', {
    x: 9.1, y: 5.66, w: 1.1, h: 0.12,
    fontFace: BODY, fontSize: 4.8, color: 'B8CBBE', margin: 0,
  });

  s.addImage({ path: ICON, x: 0.62, y: 0.55, w: 0.34, h: 0.34 });
  s.addText('EmergenC', {
    x: 1.04, y: 0.54, w: 2.0, h: 0.36,
    fontFace: DISPLAY, fontSize: 15, bold: true, color: PAPER, charSpacing: -0.7, valign: 'middle', margin: 0,
  });
  s.addText('IGNITE VENTURE MILESTONE  /  2026', {
    x: 9.2, y: 0.55, w: 3.55, h: 0.18,
    fontFace: BODY, fontSize: 5.8, bold: true, color: 'A8BFB1', charSpacing: 1.1, align: 'right', margin: 0,
  });

  s.addText('The right door,\nverified.', {
    x: 0.62, y: 1.78, w: 7.1, h: 2.35,
    fontFace: DISPLAY, fontSize: 55, bold: true, color: PAPER,
    lineSpacingMultiple: 0.88, charSpacing: -2.5, margin: 0, valign: 'top',
  });
  s.addText('A verified registry of emergency care and aid for every resident of Caraga, with 911 one tap away.', {
    x: 0.64, y: 4.26, w: 5.3, h: 0.72,
    fontFace: BODY, fontSize: 11.2, color: 'C7D9CD', lineSpacingMultiple: 1.42, margin: 0,
  });

  rule(s, 0.62, 6.35, 5.15, { color: PAPER, transparency: 78 });
  s.addText('Prepared for the Ignite Venture Milestone panel', {
    x: 0.62, y: 6.48, w: 4.4, h: 0.16,
    fontFace: BODY, fontSize: 5.8, color: 'A8BFB1', margin: 0,
  });
  s.addText('Modules 8–11', {
    x: 9.9, y: 6.48, w: 2.8, h: 0.16,
    fontFace: BODY, fontSize: 5.8, color: '8FA99A', align: 'right', margin: 0,
  });
  s.addText('Caraga, Philippines', {
    x: 0.62, y: 6.9, w: 2.8, h: 0.14,
    fontFace: BODY, fontSize: 5.4, color: '8FA99A', margin: 0,
  });

  s.addNotes('Open on the human moment, not the software. In an emergency, the nearest building is not the same as the right door. EmergenC is the city health office’s verified answer, on every phone, with 911 one tap away. This deck is the commercial and operating plan from Modules 8–11: the market, the pilot, the money, the team, and the ask.');
}

/* ================================================================== 02 PROBLEM */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 2, 'The problem');

  s.addText('02:14', {
    x: 0.6, y: 0.86, w: 2.2, h: 0.72,
    fontFace: DISPLAY, fontSize: 52, bold: true, color: SIGNAL,
    charSpacing: -2.2, margin: 0, valign: 'middle',
  });
  s.addText('A call in the middle of the night.', {
    x: 2.82, y: 1.02, w: 3.0, h: 0.2,
    fontFace: BODY, fontSize: 8.2, color: MUTED, margin: 0,
  });

  s.addText('The nearest door is not\nalways the right one.', {
    x: 0.6, y: 1.86, w: 7.5, h: 1.18,
    fontFace: DISPLAY, fontSize: 31, bold: true, color: INK,
    lineSpacingMultiple: 0.94, charSpacing: -1.0, margin: 0,
  });
  body(s, 'A map can find a building. It cannot tell you whether the ER is open, which entrance to use, or whether the number still works.', 0.62, 3.1, 5.55, 0.7, {
    size: 9.8, lh: 1.45, color: MUTED,
  });

  const rows = [
    ['HOURS', 'The map says open. The gate is closed.'],
    ['NUMBERS', 'The listed line rings out.'],
    ['ENTRANCES', 'The ER is on the other side of the building.'],
  ];
  rows.forEach(([k, v], i) => {
    const y = 4.05 + i * 0.73;
    rule(s, 0.62, y, 7.25, { color: LINE, transparency: 10 });
    label(s, k, 0.62, y + 0.12, 1.1, { color: SIGNAL, size: 5.8, tracking: 1.0 });
    s.addText(v, {
      x: 1.82, y: y + 0.08, w: 5.9, h: 0.34,
      fontFace: BODY, fontSize: 10.8, color: INK, margin: 0, valign: 'middle',
    });
  });
  rule(s, 0.62, 6.24, 7.25, { color: LINE, transparency: 10 });
  s.addText('Illustrative scenario. Problem framing from Modules 8 and 11.', {
    x: 0.62, y: 6.36, w: 5.2, h: 0.14,
    fontFace: BODY, fontSize: 5.6, color: FAINT, margin: 0,
  });

  s.addShape(P.ShapeType.line, {
    x: 8.2, y: 1.92, w: 0.008, h: 3.55,
    line: { color: LINE, width: 0.7, transparency: 20 },
  });
  s.addShape(P.ShapeType.rect, {
    x: 8.55, y: 1.92, w: 0.16, h: 0.16,
    fill: { color: SIGNAL }, line: { color: SIGNAL, transparency: 100 },
  });
  s.addText('Uncertainty costs time.\nTime costs lives.', {
    x: 8.55, y: 2.28, w: 4.15, h: 1.35,
    fontFace: SERIF, fontSize: 18, italic: true, color: FOREST,
    lineSpacingMultiple: 1.18, margin: 0,
  });
  s.addText('Every minute spent checking is a minute not spent moving.', {
    x: 8.55, y: 3.88, w: 3.6, h: 0.46,
    fontFace: BODY, fontSize: 8.4, color: MUTED, lineSpacingMultiple: 1.4, margin: 0,
  });
  s.addNotes('Start with the stakes. This is not a navigation problem; it is a trust problem. The map knows the building. It does not know whether the ER is open, which entrance to use, or whether the phone number still works. That uncertainty costs time, and time costs lives. The study’s problem framing is the source; the 2:14 a.m. scene is illustrative.');
}

/* ================================================================== 03 ANSWER */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 3, 'The answer');

  s.addText("The city's answer,\non every phone.", {
    x: 0.6, y: 0.82, w: 4.4, h: 1.25,
    fontFace: DISPLAY, fontSize: 31, bold: true, color: INK,
    lineSpacingMultiple: 0.94, charSpacing: -1.0, margin: 0,
  });
  body(s, 'The health office verifies each facility once. Every resident sees the same record: who is open, which entrance, who to call.', 0.62, 2.18, 4.15, 0.8, {
    size: 9.8, lh: 1.45, color: MUTED,
  });

  const proofs = [
    ['911 stays the call.', 'A call shortcut, not dispatch.'],
    ['No diagnosis.', 'Guidance only; the clinician decides.'],
    ['Nothing publishes unverified.', 'The LGU controls the record.'],
  ];
  proofs.forEach(([b, t], i) => {
    const y = 3.55 + i * 0.66;
    s.addShape(P.ShapeType.rect, {
      x: 0.62, y: y + 0.04, w: 0.1, h: 0.1,
      fill: { color: EMERALD }, line: { color: EMERALD, transparency: 100 },
    });
    s.addText(b, {
      x: 0.86, y: y - 0.02, w: 3.55, h: 0.22,
      fontFace: BODY, fontSize: 9.2, bold: true, color: INK, margin: 0,
    });
    s.addText(t, {
      x: 0.86, y: y + 0.2, w: 3.55, h: 0.2,
      fontFace: BODY, fontSize: 7.4, color: MUTED, margin: 0,
    });
  });

  s.addShape(P.ShapeType.line, {
    x: 4.75, y: 1.3, w: 0.01, h: 4.9,
    line: { color: LINE, width: 0.8, transparency: 20 },
  });
  s.addText('Two surfaces, one record.', {
    x: 4.98, y: 1.12, w: 2.4, h: 0.2,
    fontFace: BODY, fontSize: 6.4, bold: true, color: EMERALD, charSpacing: 0.9, margin: 0,
  });
  s.addText('The resident sees the answer. The health office keeps it true.', {
    x: 4.98, y: 1.32, w: 2.9, h: 0.44,
    fontFace: BODY, fontSize: 7.6, color: MUTED, lineSpacingMultiple: 1.35, margin: 0,
  });

  deviceConsole(s, 5.75, 1.8, 6.85, 3.55);
  devicePhone(s, 4.78, 2.95, 2.12, 4.12);
  deviceLabels(s, 4.78, 7.16, 7.6, 5.45);

  s.addNotes('The product is one verified record with two surfaces. The resident gets a calm, readable answer: the facility, the entrance, the contact, and 911 one tap away. The City Health Office gets the console that verifies, publishes, and keeps the record fresh. DeepSearch can discover candidates, but it never publishes on its own. The designs are end-to-end; they are still designs, and the screens here use demo data.');
}

/* ================================================================== 04 SYSTEM */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 4, 'The system');

  titleBlock(s, 'Truth has a\nmaintenance schedule.', 'A map listing is a snapshot. A registry is a routine: verify, publish, watch, re-verify.', false, {
    w: 6.2, h: 1.25, subW: 4.5, subY: 2.24, subRule: 2.12, size: 31,
  });

  const cx = 3.25;
  const cy = 4.5;
  const r = 1.5;
  s.addShape(P.ShapeType.ellipse, {
    x: cx - r, y: cy - r, w: r * 2, h: r * 2,
    fill: { color: 'FFFFFF', transparency: 100 },
    line: { color: FOREST, width: 0.9, transparency: 45 },
  });
  s.addShape(P.ShapeType.ellipse, {
    x: cx - r + 0.16, y: cy - r + 0.16, w: (r - 0.16) * 2, h: (r - 0.16) * 2,
    fill: { color: 'FFFFFF', transparency: 100 },
    line: { color: FOREST, width: 0.6, transparency: 82, dash: 'dash' },
  });
  s.addShape(P.ShapeType.ellipse, {
    x: cx - 0.52, y: cy - 0.52, w: 1.04, h: 1.04,
    fill: { color: LIME }, line: { color: LIME, transparency: 100 },
  });
  s.addText('ONE\nRECORD', {
    x: cx - 0.5, y: cy - 0.4, w: 1.0, h: 0.8,
    fontFace: DISPLAY, fontSize: 8.6, bold: true, color: FOREST,
    align: 'center', valign: 'middle', lineSpacingMultiple: 0.9, charSpacing: 0.4, margin: 0,
  });

  const nodes = [
    { x: cx, y: cy - r, title: 'LGU verifies', n: '1', dx: -0.8, dy: -0.42, align: 'center', w: 1.6 },
    { x: cx + r, y: cy, title: 'Residents use', n: '2', dx: 0.18, dy: -0.16, align: 'left', w: 1.6 },
    { x: cx, y: cy + r, title: 'Freshness report', n: '3', dx: -0.8, dy: 0.2, align: 'center', w: 1.6 },
    { x: cx - r, y: cy, title: 'Renew / refer', n: '4', dx: -1.4, dy: -0.16, align: 'right', w: 1.2 },
  ];
  nodes.forEach((node) => {
    s.addShape(P.ShapeType.ellipse, {
      x: node.x - 0.12, y: node.y - 0.12, w: 0.24, h: 0.24,
      fill: { color: FOREST }, line: { color: PAPER, width: 1.2 },
    });
    s.addText(node.n, {
      x: node.x - 0.12, y: node.y - 0.12, w: 0.24, h: 0.24,
      fontFace: BODY, fontSize: 5.2, bold: true, color: PAPER, align: 'center', valign: 'middle', margin: 0,
    });
    s.addText(node.title, {
      x: node.x + node.dx, y: node.y + node.dy, w: node.w, h: 0.2,
      fontFace: BODY, fontSize: 7.2, bold: true, color: INK, align: node.align, margin: 0,
    });
  });

  const rules = [
    ['30 days', 'Every published record is re-verified.'],
    ['60 min', 'Bed status expires, then falls back to “call ahead.”'],
    ['Never', 'An unverified record goes public.'],
    ['911', 'Stays the emergency call. No dispatch, no diagnosis.'],
  ];
  const rx = 6.55;
  label(s, 'The rules that make it true', rx, 2.12, 3.2, { color: EMERALD });
  rules.forEach(([v, t], i) => {
    const y = 2.48 + i * 0.98;
    rule(s, rx, y, 5.95, { color: LINE, transparency: 8 });
    s.addText(v, {
      x: rx, y: y + 0.1, w: 1.44, h: 0.38,
      fontFace: DISPLAY, fontSize: 17, bold: true, color: i === 0 ? FOREST : i === 1 ? FOREST : i === 2 ? SIGNAL : FOREST,
      charSpacing: -0.6, margin: 0, valign: 'middle',
    });
    s.addText(t, {
      x: rx + 1.58, y: y + 0.1, w: 4.3, h: 0.48,
      fontFace: BODY, fontSize: 8.6, color: MUTED, lineSpacingMultiple: 1.32, margin: 0, valign: 'middle',
    });
  });
  s.addText('This is the difference from a map: not more places, a maintained answer.', {
    x: rx, y: 6.5, w: 5.95, h: 0.2,
    fontFace: SERIF, fontSize: 9.6, italic: true, color: FOREST, margin: 0,
  });

  s.addNotes('The moat is not the app; it is the routine behind it. The health office verifies each record, publishes it, watches usage and freshness, and re-verifies every 30 days. Bed status is short-lived by design, expiring after 60 minutes so a stale number never looks current. Unverified records never publish. 911 remains the emergency call; EmergenC does not dispatch or diagnose. This loop is what a generic map cannot copy.');
}

/* ================================================================== 05 PILOT */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 5, 'The pilot');

  s.addText('One city. Ninety days.\nOne proof.', {
    x: 0.6, y: 0.82, w: 4.6, h: 1.2,
    fontFace: DISPLAY, fontSize: 31, bold: true, color: INK,
    lineSpacingMultiple: 0.94, charSpacing: -1.0, margin: 0,
  });
  body(s, 'A free pilot on the LGU’s own facility data. No procurement risk; a proof report at the end.', 0.62, 2.08, 4.1, 0.6, {
    size: 9.6, lh: 1.45, color: MUTED,
  });

  const steps = [
    ['DAY 0', 'MOA signed.', 'One cluster named.'],
    ['DAYS 1–30', 'Registry loaded.', 'Facilities verified.'],
    ['DAYS 31–90', 'Residents use it.', 'Freshness is measured.'],
    ['DAY 90', 'Proof report.', 'Go / no-go.'],
  ];
  const startX = 0.62;
  const colW = 3.0;
  s.addShape(P.ShapeType.rect, {
    x: startX, y: 3.18, w: 12.1, h: 0.012,
    fill: { color: FOREST }, line: { color: FOREST, transparency: 100 },
  });
  steps.forEach(([d, b, t], i) => {
    const x = startX + i * colW;
    s.addShape(P.ShapeType.ellipse, {
      x: x, y: 3.11, w: 0.16, h: 0.16,
      fill: { color: i === 0 ? SIGNAL : i === 3 ? LIME : FOREST },
      line: { color: PAPER, width: 1.2 },
    });
    s.addText(d, {
      x: x + 0.24, y: 2.86, w: 1.6, h: 0.18,
      fontFace: BODY, fontSize: 6.2, bold: true, color: i === 0 ? SIGNAL : EMERALD, charSpacing: 1.0, margin: 0,
    });
    s.addText(b, {
      x, y: 3.42, w: colW - 0.3, h: 0.24,
      fontFace: DISPLAY, fontSize: 11.2, bold: true, color: INK, charSpacing: -0.4, margin: 0,
    });
    s.addText(t, {
      x, y: 3.68, w: colW - 0.3, h: 0.34,
      fontFace: BODY, fontSize: 7.6, color: MUTED, lineSpacingMultiple: 1.25, margin: 0,
    });
  });

  label(s, 'The path after the pilot', 0.62, 4.52, 3.2, { color: EMERALD });
  const path = ['Proof report', 'Small-value quotation', 'Signed MOA', 'Renewal'];
  path.forEach((t, i) => {
    const x = 0.62 + i * 3.04;
    s.addText(t, {
      x, y: 4.82, w: 2.55, h: 0.24,
      fontFace: BODY, fontSize: 8.4, bold: true, color: INK, margin: 0,
    });
    if (i < path.length - 1) {
      s.addText('→', {
        x: x + 2.58, y: 4.8, w: 0.28, h: 0.24,
        fontFace: BODY, fontSize: 9, color: EMERALD, margin: 0,
      });
    }
    s.addText(['The evidence', 'Inside small-value limits', 'The contract', 'The referral'][i], {
      x, y: 5.06, w: 2.5, h: 0.2,
      fontFace: BODY, fontSize: 6.4, color: FAINT, margin: 0,
    });
  });

  s.addShape(P.ShapeType.rect, {
    x: 0.62, y: 5.68, w: 12.1, h: 0.86,
    fill: { color: WHITE }, line: { color: LINE, width: 0.6 },
  });
  label(s, 'What the pilot proves', 0.82, 5.82, 2.0, { color: MUTED });
  const proofItems = [
    ['Verified records', 'The registry is complete and owned.'],
    ['Fresh data', 'The 30-day cycle is real.'],
    ['Resident use', 'People open it, not just praise it.'],
    ['A signed MOA', 'The next step is a contract.'],
  ];
  proofItems.forEach(([b, t], i) => {
    const x = 2.75 + i * 2.48;
    s.addText('✓', {
      x, y: 5.82, w: 0.16, h: 0.16,
      fontFace: BODY, fontSize: 7, bold: true, color: EMERALD, margin: 0,
    });
    s.addText(b, {
      x: x + 0.18, y: 5.79, w: 2.1, h: 0.18,
      fontFace: BODY, fontSize: 7.2, bold: true, color: INK, margin: 0,
    });
    s.addText(t, {
      x: x + 0.18, y: 5.98, w: 2.15, h: 0.3,
      fontFace: BODY, fontSize: 5.8, color: MUTED, lineSpacingMultiple: 1.2, margin: 0,
    });
  });
  s.addText('First pilot LGU to be confirmed with the city health office.', {
    x: 0.62, y: 6.78, w: 6.0, h: 0.14,
    fontFace: BODY, fontSize: 5.6, color: FAINT, margin: 0,
  });

  s.addNotes('The pilot is deliberately small: one city, one cluster, ninety days, free. That removes the procurement risk for the LGU and gives us the only thing that matters at this stage: proof on its own data. Day 0 is the MOA. Days 1–30 load and verify the registry. Days 31–90 measure use and freshness. Day 90 is a proof report and a go/no-go. If it works, the path is a small-value quotation, a signed MOA, and a renewal. If it does not, we have learned cheaply.');
}

/* ================================================================== 06 MARKET */
{
  const s = P.addSlide();
  bg(s, FOREST);
  chrome(s, 6, 'The market', true);

  s.addText('Caraga is the\nbeachhead.', {
    x: 0.6, y: 0.82, w: 6.4, h: 1.2,
    fontFace: DISPLAY, fontSize: 34, bold: true, color: PAPER,
    lineSpacingMultiple: 0.94, charSpacing: -1.2, margin: 0,
  });
  body(s, 'Five provinces. One buyer. A referral motion that compounds from one LGU to the next.', 0.62, 2.12, 4.8, 0.6, {
    size: 9.6, lh: 1.45, color: 'C3D6C9',
  });

  s.addText('2.43M', {
    x: 0.6, y: 2.92, w: 4.2, h: 1.05,
    fontFace: DISPLAY, fontSize: 62, bold: true, color: PAPER,
    charSpacing: -2.8, margin: 0, valign: 'middle',
  });
  s.addText('residents across five provinces', {
    x: 0.66, y: 3.98, w: 3.8, h: 0.2,
    fontFace: BODY, fontSize: 8.6, color: 'B8CCBE', margin: 0,
  });
  s.addText('PSA 2020, as cited in the study', {
    x: 0.66, y: 4.18, w: 3.4, h: 0.14,
    fontFace: BODY, fontSize: 5.4, color: '7F9B8A', margin: 0,
  });

  const provinces = ['Agusan del Norte', 'Agusan del Sur', 'Dinagat Islands', 'Surigao del Norte', 'Surigao del Sur'];
  provinces.forEach((p, i) => {
    const col = i % 2;
    const row = Math.floor(i / 2);
    const x = 0.62 + col * 2.18;
    const y = 4.66 + row * 0.48;
    s.addShape(P.ShapeType.rect, {
      x, y: y + 0.03, w: 0.07, h: 0.07,
      fill: { color: LIME }, line: { color: LIME, transparency: 100 },
    });
    s.addText(p, {
      x: x + 0.16, y, w: 1.95, h: 0.18,
      fontFace: BODY, fontSize: 7.2, color: 'D9E8DE', margin: 0,
    });
  });

  s.addShape(P.ShapeType.line, {
    x: 6.35, y: 1.18, w: 0.008, h: 5.2,
    line: { color: PAPER, width: 0.7, transparency: 78 },
  });

  const blocks = [
    ['THE BUYER', 'City and municipal health offices.', 'The CHO owns the record and the pilot.'],
    ['THE PARTNERS', 'DRRMO, DILG, DOH, CSWDO.', 'Open doors, seed data, and the local 911 link.'],
    ['THE MOTION', 'One LGU. One proof report. A referral.', 'Neighbours buy what a peer has already verified.'],
  ];
  blocks.forEach(([k, b, t], i) => {
    const y = 1.45 + i * 1.62;
    label(s, k, 6.75, y, 2.2, { color: LIME, size: 5.8, tracking: 1.1 });
    s.addText(b, {
      x: 6.75, y: y + 0.22, w: 5.5, h: 0.38,
      fontFace: DISPLAY, fontSize: 12.4, bold: true, color: PAPER, charSpacing: -0.4, margin: 0,
    });
    s.addText(t, {
      x: 6.75, y: y + 0.64, w: 5.4, h: 0.38,
      fontFace: BODY, fontSize: 7.6, color: 'AFC5B7', lineSpacingMultiple: 1.3, margin: 0,
    });
    if (i < blocks.length - 1) {
      s.addShape(P.ShapeType.line, {
        x: 6.75, y: y + 1.25, w: 5.3, h: 0.008,
        line: { color: PAPER, width: 0.6, transparency: 82 },
      });
    }
  });

  s.addText('Residents pay nothing. The LGU pays for a maintained record.', {
    x: 0.62, y: 6.48, w: 7.4, h: 0.22,
    fontFace: SERIF, fontSize: 11, italic: true, color: LIME, margin: 0,
  });

  s.addNotes('Caraga is the beachhead: five provinces and about 2.43 million residents, with the city or municipal health office as the buyer. The buyer is not a generic “government”; it is the health office that owns the facility record and can approve a pilot. The partners are DRRMO for response, DILG and DOH for regional doors, and CSWDO for assistance programmes. The motion is referral-led: one LGU proves it, then neighbours buy what a peer has already verified. Residents never pay.');
}

/* ================================================================== 07 MODEL */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 7, 'The model');

  s.addText('A price a health office\ncan approve.', {
    x: 0.6, y: 0.82, w: 6.4, h: 1.2,
    fontFace: DISPLAY, fontSize: 31, bold: true, color: INK,
    lineSpacingMultiple: 0.94, charSpacing: -1.0, margin: 0,
  });
  body(s, 'Residents pay nothing. LGUs pay for a maintained record, priced inside small-value procurement.', 0.62, 2.08, 5.2, 0.6, {
    size: 9.6, lh: 1.45, color: MUTED,
  });

  const cards = [
    { kicker: 'MUNICIPALITY', price: '₱10,000', unit: '/ month', body: 'One health office.\nOne registry.', fill: FOREST },
    { kicker: 'CITY', price: '₱20,000', unit: '/ month', body: 'More facilities,\nmore clusters.', fill: EMERALD },
    { kicker: 'ONBOARDING', price: '₱25,000', unit: 'once', body: 'Load, verify,\ntrain.', fill: PAPER_2 },
  ];
  cards.forEach((card, i) => {
    const x = 0.62 + i * 4.02;
    const y = 2.98;
    s.addShape(P.ShapeType.rect, {
      x, y, w: 3.82, h: 2.02,
      fill: { color: WHITE }, line: { color: LINE, width: 0.7 },
    });
    s.addShape(P.ShapeType.rect, {
      x, y, w: 3.82, h: 0.36,
      fill: { color: card.fill }, line: { color: card.fill, transparency: 100 },
    });
    s.addText(card.kicker, {
      x: x + 0.2, y: y + 0.1, w: 2.6, h: 0.16,
      fontFace: BODY, fontSize: 6.2, bold: true, color: i === 2 ? FOREST : PAPER,
      charSpacing: 1.1, margin: 0,
    });
    s.addText(card.price, {
      x: x + 0.2, y: y + 0.58, w: 2.6, h: 0.48,
      fontFace: DISPLAY, fontSize: 26, bold: true, color: i === 2 ? FOREST : INK,
      charSpacing: -1.0, margin: 0, valign: 'middle',
    });
    s.addText(card.unit, {
      x: x + 2.55, y: y + 0.74, w: 1.1, h: 0.2,
      fontFace: BODY, fontSize: 7.4, color: MUTED, margin: 0,
    });
    s.addText(card.body, {
      x: x + 0.2, y: y + 1.2, w: 3.3, h: 0.6,
      fontFace: BODY, fontSize: 8.8, color: MUTED, lineSpacingMultiple: 1.35, margin: 0,
    });
    if (i < 2) {
      s.addText('Residents  /  ₱0', {
        x: x + 0.2, y: y + 1.78, w: 2.0, h: 0.14,
        fontFace: BODY, fontSize: 5.6, bold: true, color: EMERALD, charSpacing: 0.5, margin: 0,
      });
    } else {
      s.addText('One-time  /  onboarding', {
        x: x + 0.2, y: y + 1.78, w: 2.4, h: 0.14,
        fontFace: BODY, fontSize: 5.6, bold: true, color: EMERALD, charSpacing: 0.5, margin: 0,
      });
    }
  });

  s.addShape(P.ShapeType.rect, {
    x: 0.62, y: 5.28, w: 12.1, h: 1.38,
    fill: { color: FOREST }, line: { color: FOREST, transparency: 100 },
  });
  s.addText('UNIT ECONOMICS  /  MUNICIPALITY PLAN', {
    x: 0.84, y: 5.44, w: 3.0, h: 0.16,
    fontFace: BODY, fontSize: 5.8, bold: true, color: LIME, charSpacing: 1.1, margin: 0,
  });
  const eq = [
    ['₱10,000', 'monthly plan'],
    ['− ₱1,800', 'cloud, maps, SMS'],
    ['₱8,200', 'margin  /  82%'],
  ];
  eq.forEach(([v, l], i) => {
    const x = 0.84 + i * 2.55;
    s.addText(v, {
      x, y: 5.68, w: 2.2, h: 0.4,
      fontFace: DISPLAY, fontSize: 19, bold: true, color: i === 2 ? LIME : PAPER,
      charSpacing: -0.7, margin: 0,
    });
    s.addText(l, {
      x, y: 6.08, w: 2.2, h: 0.16,
      fontFace: BODY, fontSize: 6.2, color: i === 2 ? 'D9E8DE' : 'AFC5B7', margin: 0,
    });
    if (i < 2) {
      s.addText('→', {
        x: x + 2.12, y: 5.74, w: 0.28, h: 0.24,
        fontFace: BODY, fontSize: 10, color: LIME, margin: 0,
      });
    }
  });
  s.addShape(P.ShapeType.line, {
    x: 8.65, y: 5.52, w: 0.008, h: 0.9,
    line: { color: PAPER, width: 0.7, transparency: 76 },
  });
  s.addText('₱31,200', {
    x: 8.9, y: 5.62, w: 1.4, h: 0.32,
    fontFace: DISPLAY, fontSize: 16, bold: true, color: PAPER, charSpacing: -0.5, margin: 0,
  });
  s.addText('cost to win one LGU', {
    x: 8.9, y: 5.94, w: 1.8, h: 0.16,
    fontFace: BODY, fontSize: 6.2, color: 'AFC5B7', margin: 0,
  });
  s.addText('80%', {
    x: 10.85, y: 5.62, w: 1.0, h: 0.32,
    fontFace: DISPLAY, fontSize: 16, bold: true, color: LIME, charSpacing: -0.5, margin: 0,
  });
  s.addText('recovered by the onboarding fee', {
    x: 10.85, y: 5.94, w: 1.9, h: 0.3,
    fontFace: BODY, fontSize: 5.8, color: 'AFC5B7', lineSpacingMultiple: 1.2, margin: 0,
  });

  s.addText('Planning assumptions, to be validated in the pilot. No resident fees, ever.', {
    x: 0.62, y: 6.82, w: 6.8, h: 0.14,
    fontFace: BODY, fontSize: 5.6, color: FAINT, margin: 0,
  });

  s.addNotes('The model is deliberately simple. Residents pay nothing. A municipality pays ten thousand pesos a month; a city pays twenty thousand; onboarding is twenty-five thousand once. The municipality plan carries about an eighty-two percent margin after cloud, maps and SMS: roughly eight thousand two hundred pesos of ten thousand. It costs about thirty-one thousand two hundred pesos to win one LGU, and the onboarding fee recovers eighty percent of that. The price is designed to sit inside small-value procurement, not to require a long council fight.');
}

/* ================================================================== 08 NUMBERS */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 8, 'The numbers');

  s.addText('Lean by design.\nBreak-even in Q3.', {
    x: 0.6, y: 0.82, w: 5.0, h: 1.2,
    fontFace: DISPLAY, fontSize: 31, bold: true, color: INK,
    lineSpacingMultiple: 0.94, charSpacing: -1.0, margin: 0,
  });
  body(s, 'Quarterly break-even arrives in Q3. The year still ends ₱175,000 behind. Both are true.', 0.62, 2.08, 5.0, 0.5, {
    size: 9.6, lh: 1.45, color: MUTED,
  });

  /* custom chart */
  const chartX = 0.62;
  const chartY = 2.92;
  const chartW = 7.25;
  const chartH = 2.95;
  const baseY = chartY + chartH;
  const maxVal = 250000;
  const scale = chartH / maxVal;
  const tickVals = [0, 50000, 100000, 150000, 200000, 250000];
  tickVals.forEach((v) => {
    const y = baseY - v * scale;
    s.addShape(P.ShapeType.line, {
      x: chartX, y, w: chartW, h: 0.006,
      line: { color: LINE, width: 0.6, transparency: v === 0 ? 0 : 55 },
    });
    s.addText(v === 0 ? '0' : `${v / 1000}k`, {
      x: chartX - 0.42, y: y - 0.07, w: 0.34, h: 0.14,
      fontFace: BODY, fontSize: 5.2, color: FAINT, align: 'right', margin: 0,
    });
  });

  const quarters = [
    { q: 'Q1', rev: 0, cost: 174900, note: 'Build' },
    { q: 'Q2', rev: 85000, cost: 151800, note: 'Pilot ends' },
    { q: 'Q3', rev: 170000, cost: 161700, note: 'First profit' },
    { q: 'Q4', rev: 230000, cost: 171600, note: 'Five LGUs' },
  ];
  const groupW = chartW / 4;
  quarters.forEach((d, i) => {
    const gx = chartX + i * groupW;
    const revH = d.rev * scale;
    const costH = d.cost * scale;
    const barW = 0.48;
    const gap = 0.12;
    s.addShape(P.ShapeType.rect, {
      x: gx + 0.46, y: baseY - costH, w: barW, h: costH,
      fill: { color: 'B8C9BC' }, line: { color: 'B8C9BC', transparency: 100 },
    });
    s.addShape(P.ShapeType.rect, {
      x: gx + 0.46 + barW + gap, y: baseY - revH, w: barW, h: Math.max(0.02, revH),
      fill: { color: i === 2 ? EMERALD : FOREST }, line: { color: i === 2 ? EMERALD : FOREST, transparency: 100 },
    });
    s.addText(d.q, {
      x: gx + 0.3, y: baseY + 0.08, w: 1.2, h: 0.2,
      fontFace: DISPLAY, fontSize: 8.2, bold: true, color: INK, align: 'center', margin: 0,
    });
    if (d.rev > 0) {
      s.addText(`${Math.round(d.rev / 1000)}k`, {
        x: gx + 0.42 + barW + gap, y: baseY - revH - 0.18, w: 0.55, h: 0.14,
        fontFace: BODY, fontSize: 5.4, bold: true, color: FOREST, margin: 0,
      });
    }
    s.addText(`${Math.round(d.cost / 1000)}k`, {
      x: gx + 0.4, y: baseY - costH - 0.18, w: 0.55, h: 0.14,
      fontFace: BODY, fontSize: 5.2, color: MUTED, margin: 0,
    });
  });

  s.addShape(P.ShapeType.ellipse, {
    x: chartX + 2 * groupW + 1.33, y: baseY - 170000 * scale - 0.34, w: 0.09, h: 0.09,
    fill: { color: LIME }, line: { color: FOREST, width: 0.5 },
  });
  s.addText('Q3  +₱8,300', {
    x: chartX + 2 * groupW + 1.45, y: baseY - 170000 * scale - 0.46, w: 0.9, h: 0.18,
    fontFace: BODY, fontSize: 5.8, bold: true, color: FOREST, margin: 0,
  });
  s.addText('Revenue', {
    x: chartX, y: chartY - 0.24, w: 0.8, h: 0.14,
    fontFace: BODY, fontSize: 5.6, bold: true, color: FOREST, margin: 0,
  });
  s.addShape(P.ShapeType.rect, {
    x: chartX + 0.62, y: chartY - 0.2, w: 0.1, h: 0.1,
    fill: { color: FOREST }, line: { color: FOREST, transparency: 100 },
  });
  s.addText('Costs', {
    x: chartX + 0.82, y: chartY - 0.24, w: 0.6, h: 0.14,
    fontFace: BODY, fontSize: 5.6, bold: true, color: MUTED, margin: 0,
  });
  s.addShape(P.ShapeType.rect, {
    x: chartX + 1.31, y: chartY - 0.2, w: 0.1, h: 0.1,
    fill: { color: 'B8C9BC' }, line: { color: 'B8C9BC', transparency: 100 },
  });

  /* table */
  const tx = 8.25;
  s.addShape(P.ShapeType.rect, {
    x: tx, y: 2.42, w: 4.47, h: 3.55,
    fill: { color: WHITE }, line: { color: LINE, width: 0.7 },
  });
  s.addText('YEAR 1  /  BASE CASE', {
    x: tx + 0.2, y: 2.56, w: 2.8, h: 0.16,
    fontFace: BODY, fontSize: 5.8, bold: true, color: EMERALD, charSpacing: 1.1, margin: 0,
  });
  const rows = [
    ['Revenue', '₱485,000', INK],
    ['Costs', '₱660,000', INK],
    ['Net result', '(₱175,000)', SIGNAL],
    ['Peak cash need', '₱241,700', FOREST],
  ];
  rows.forEach(([k, v, c], i) => {
    const y = 2.9 + i * 0.52;
    s.addShape(P.ShapeType.line, {
      x: tx + 0.2, y: y + 0.42, w: 4.07, h: 0.006,
      line: { color: LINE, width: 0.6, transparency: 30 },
    });
    s.addText(k, {
      x: tx + 0.2, y, w: 2.0, h: 0.22,
      fontFace: BODY, fontSize: 6.6, color: MUTED, margin: 0,
    });
    s.addText(v, {
      x: tx + 2.05, y: y - 0.03, w: 2.0, h: 0.26,
      fontFace: DISPLAY, fontSize: 11.4, bold: true, color: c, align: 'right', charSpacing: -0.3, margin: 0,
    });
  });
  s.addText('0% churn in year 1', {
    x: tx + 0.2, y: 5.08, w: 2.2, h: 0.14,
    fontFace: BODY, fontSize: 5.2, color: FAINT, margin: 0,
  });
  s.addText('Five paying LGUs by month 10', {
    x: tx + 2.1, y: 5.08, w: 2.1, h: 0.14,
    fontFace: BODY, fontSize: 5.2, color: FAINT, align: 'right', margin: 0,
  });
  s.addText('Residents free. Stipends ₱8,000. Legal ₱30,000. Ten percent contingency.', {
    x: tx + 0.2, y: 5.32, w: 4.0, h: 0.42,
    fontFace: BODY, fontSize: 5.2, color: MUTED, lineSpacingMultiple: 1.25, margin: 0,
  });

  const stripY = 6.25;
  const strip = [
    ['₱485k', 'revenue'],
    ['₱660k', 'costs'],
    ['(₱175k)', 'net result'],
    ['₱241.7k', 'peak cash need'],
  ];
  strip.forEach(([v, l], i) => {
    const x = 0.62 + i * 3.05;
    s.addShape(P.ShapeType.rect, {
      x, y: stripY, w: 2.92, h: 0.64,
      fill: { color: i === 3 ? FOREST : WHITE },
      line: { color: i === 3 ? FOREST : LINE, width: 0.6 },
    });
    s.addText(v, {
      x: x + 0.16, y: stripY + 0.09, w: 1.3, h: 0.26,
      fontFace: DISPLAY, fontSize: 13.4, bold: true, color: i === 3 ? PAPER : (i === 2 ? SIGNAL : FOREST),
      charSpacing: -0.4, margin: 0,
    });
    s.addText(l, {
      x: x + 0.16, y: stripY + 0.36, w: 2.5, h: 0.14,
      fontFace: BODY, fontSize: 5.4, color: i === 3 ? 'AFC5B7' : MUTED, margin: 0,
    });
  });
  s.addText('Monthly costs stay between ₱47,300 and ₱80,300. The peak is month 2, from one-time legal costs.', {
    x: 0.62, y: 7.0, w: 9.0, h: 0.14,
    fontFace: BODY, fontSize: 5.2, color: FAINT, margin: 0,
  });

  s.addNotes('The financial shape is lean and honest. Revenue is four hundred eighty-five thousand pesos; costs are six hundred sixty thousand; the year ends one hundred seventy-five thousand behind. But the quarterly path crosses in Q3: a small profit of eight thousand three hundred pesos. Q4 is stronger. The peak cash need is two hundred forty-one thousand seven hundred, reached around month six. Five paying LGUs by month ten is the stretch, not the guarantee. The plan assumes zero churn and student-level stipends.');
}

/* ================================================================== 09 BRIDGE */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 9, 'The bridge');

  s.addText('A ₱450,000 bridge\nbuys the proof.', {
    x: 0.6, y: 0.82, w: 6.0, h: 1.2,
    fontFace: DISPLAY, fontSize: 31, bold: true, color: INK,
    lineSpacingMultiple: 0.94, charSpacing: -1.0, margin: 0,
  });
  body(s, 'Non-dilutive. Released at the pilot MOA and the first paid contract.', 0.62, 2.08, 5.0, 0.5, {
    size: 9.6, lh: 1.45, color: MUTED,
  });

  const bars = [
    ['Base case peak need', 241700, FOREST],
    ['3-month slip case', 405000, SIGNAL],
    ['Bridge', 450000, EMERALD],
  ];
  const bx = 0.62;
  const bw = 6.5;
  bars.forEach(([k, v, c], i) => {
    const y = 2.95 + i * 0.78;
    s.addText(k, {
      x: bx, y, w: 2.0, h: 0.18,
      fontFace: BODY, fontSize: 6.6, color: MUTED, margin: 0,
    });
    s.addText(`₱${v.toLocaleString('en-PH')}`, {
      x: bx + 2.02, y: y - 0.04, w: 1.3, h: 0.22,
      fontFace: DISPLAY, fontSize: 9.8, bold: true, color: i === 2 ? EMERALD : INK, align: 'right', margin: 0,
    });
    s.addShape(P.ShapeType.rect, {
      x: bx, y: y + 0.26, w: (v / 450000) * bw, h: 0.3,
      fill: { color: c }, line: { color: c, transparency: 100 },
    });
  });
  s.addShape(P.ShapeType.line, {
    x: bx + (405000 / 450000) * bw, y: 3.1, w: 0.006, h: 1.9,
    line: { color: SIGNAL, width: 0.8, dash: 'dash', transparency: 35 },
  });
  s.addText('₱45k cushion', {
    x: bx + (405000 / 450000) * bw + 0.08, y: 5.14, w: 0.95, h: 0.16,
    fontFace: BODY, fontSize: 5.8, bold: true, color: FOREST, margin: 0,
  });
  s.addText('The bridge is sized to the stress case, not the plan.', {
    x: 0.62, y: 5.72, w: 6.3, h: 0.22,
    fontFace: SERIF, fontSize: 10.4, italic: true, color: FOREST, margin: 0,
  });

  const tx = 7.55;
  s.addShape(P.ShapeType.rect, {
    x: tx, y: 2.4, w: 5.2, h: 3.75,
    fill: { color: WHITE }, line: { color: LINE, width: 0.7 },
  });
  s.addText('THE 12-MONTH COST BASE', {
    x: tx + 0.2, y: 2.56, w: 3.6, h: 0.16,
    fontFace: BODY, fontSize: 5.8, bold: true, color: EMERALD, charSpacing: 1.1, margin: 0,
  });
  const costs = [
    ['Team stipends', '288,000'],
    ['Cloud, maps, SMS', '126,000'],
    ['Field data checks', '60,000'],
    ['LGU engagement', '96,000'],
    ['Legal and privacy', '30,000'],
    ['Contingency (10%)', '60,000'],
  ];
  costs.forEach(([k, v], i) => {
    const y = 2.94 + i * 0.38;
    s.addShape(P.ShapeType.line, {
      x: tx + 0.2, y: y + 0.3, w: 4.8, h: 0.005,
      line: { color: LINE, width: 0.5, transparency: 40 },
    });
    s.addText(k, {
      x: tx + 0.2, y, w: 3.4, h: 0.2,
      fontFace: BODY, fontSize: 6.4, color: MUTED, margin: 0,
    });
    s.addText(v, {
      x: tx + 3.6, y, w: 1.4, h: 0.2,
      fontFace: BODY, fontSize: 6.4, bold: true, color: INK, align: 'right', margin: 0,
    });
  });
  s.addShape(P.ShapeType.line, {
    x: tx + 0.2, y: 5.24, w: 4.8, h: 0.008,
    line: { color: FOREST, width: 1 },
  });
  s.addText('Total', {
    x: tx + 0.2, y: 5.34, w: 2.0, h: 0.2,
    fontFace: BODY, fontSize: 6.8, bold: true, color: INK, margin: 0,
  });
  s.addText('₱660,000', {
    x: tx + 3.2, y: 5.3, w: 1.8, h: 0.24,
    fontFace: DISPLAY, fontSize: 10.6, bold: true, color: FOREST, align: 'right', charSpacing: -0.4, margin: 0,
  });
  s.addText('Revenue covers the rest in the base case.', {
    x: tx + 0.2, y: 5.64, w: 4.4, h: 0.16,
    fontFace: BODY, fontSize: 5.4, color: FAINT, margin: 0,
  });
  s.addText('Sources in development: grants, competitions, incubators.', {
    x: 0.62, y: 6.78, w: 6.2, h: 0.14,
    fontFace: BODY, fontSize: 5.6, color: FAINT, margin: 0,
  });

  s.addNotes('The raise is four hundred fifty thousand pesos, non-dilutive. It is not sized to the base case; it is sized to the stress case. The base case peaks at two hundred forty-one thousand seven hundred. If contracts slip three months, the peak is four hundred five thousand. The bridge covers the slip case and leaves a forty-five thousand peso cushion. Funds release at the pilot MOA and the first paid contract, so the money follows evidence. The sources are still in development: grants, competitions and incubators.');
}

/* ================================================================== 10 ROADMAP */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 10, 'The next 12 months');

  s.addText('Twelve months.\nFour proofs.', {
    x: 0.6, y: 0.82, w: 4.4, h: 1.2,
    fontFace: DISPLAY, fontSize: 31, bold: true, color: INK,
    lineSpacingMultiple: 0.94, charSpacing: -1.0, margin: 0,
  });
  body(s, 'Each quarter closes one risk: readiness, use, repeatability, durability.', 0.62, 2.08, 4.1, 0.5, {
    size: 9.6, lh: 1.45, color: MUTED,
  });

  const qs = [
    { q: 'Q1', name: 'Ready', items: ['Sign pilot MOA; run the free 90-day pilot.', 'Load and verify the registry.', 'Finish legal and privacy setup.'], proof: 'Proof: ready to deploy' },
    { q: 'Q2', name: 'Used', items: ['Month 4: first paid city plan.', 'Proof report: freshness and usage.', 'Gather resident feedback.'], proof: 'Proof: citizens use it' },
    { q: 'Q3', name: 'Repeatable', items: ['Month 7: two municipalities sign.', 'SMS fallback and offline pack live.', 'Quarterly review with each LGU.'], proof: 'Proof: it repeats' },
    { q: 'Q4', name: 'Durable', items: ['Month 10: two more municipalities.', 'Subscriptions cover monthly costs.', 'Plan the next province.'], proof: 'Proof: the model renews' },
  ];
  qs.forEach((d, i) => {
    const x = 0.62 + i * 3.06;
    s.addShape(P.ShapeType.rect, {
      x, y: 2.78, w: 2.84, h: 0.05,
      fill: { color: i === 0 ? SIGNAL : FOREST }, line: { color: i === 0 ? SIGNAL : FOREST, transparency: 100 },
    });
    s.addText(d.q, {
      x, y: 2.94, w: 0.8, h: 0.34,
      fontFace: DISPLAY, fontSize: 18, bold: true, color: i === 0 ? SIGNAL : FOREST, charSpacing: -0.5, margin: 0,
    });
    s.addText(d.name, {
      x: x + 0.78, y: 2.99, w: 1.8, h: 0.22,
      fontFace: BODY, fontSize: 7.4, bold: true, color: INK, margin: 0,
    });
    d.items.forEach((item, j) => {
      s.addShape(P.ShapeType.rect, {
        x: x, y: 3.52 + j * 0.54, w: 0.07, h: 0.07,
        fill: { color: EMERALD }, line: { color: EMERALD, transparency: 100 },
      });
      s.addText(item, {
        x: x + 0.16, y: 3.46 + j * 0.54, w: 2.5, h: 0.38,
        fontFace: BODY, fontSize: 7.4, color: MUTED, lineSpacingMultiple: 1.25, margin: 0,
      });
    });
    s.addText(d.proof, {
      x, y: 5.18, w: 2.6, h: 0.16,
      fontFace: BODY, fontSize: 5.8, bold: true, color: EMERALD, margin: 0,
    });
    if (i < qs.length - 1) {
      s.addShape(P.ShapeType.line, {
        x: x + 2.9, y: 2.82, w: 0.008, h: 2.5,
        line: { color: LINE, width: 0.6, transparency: 30 },
      });
    }
  });

  s.addShape(P.ShapeType.rect, {
    x: 0.62, y: 5.58, w: 12.1, h: 1.05,
    fill: { color: WHITE }, line: { color: LINE, width: 0.6 },
  });
  label(s, 'Named risks', 0.82, 5.7, 1.6, { color: SIGNAL });
  const risks = [
    ['Slow LGU decisions', 'Bridge cushion; MOA first.'],
    ['Privacy load', '₱30k legal; privacy officer.'],
    ['Google Maps is free', 'Verified, fresh, entrance-level.'],
    ['Demand is unproven', 'Interviews; pilot baseline.'],
  ];
  risks.forEach(([b, t], i) => {
    const x = 2.55 + i * 2.54;
    s.addText(b, {
      x, y: 5.7, w: 2.3, h: 0.18,
      fontFace: BODY, fontSize: 6.7, bold: true, color: INK, margin: 0,
    });
    s.addText(t, {
      x, y: 5.91, w: 2.3, h: 0.3,
      fontFace: BODY, fontSize: 5.8, color: MUTED, lineSpacingMultiple: 1.2, margin: 0,
    });
  });
  s.addText('Assumes the first pilot LGU is confirmed in Q1.', {
    x: 0.62, y: 6.78, w: 5.0, h: 0.14,
    fontFace: BODY, fontSize: 5.6, color: FAINT, margin: 0,
  });

  s.addNotes('The next twelve months are four proofs, one per quarter. Q1 is readiness: the pilot MOA, the registry, legal and privacy. Q2 is use: the first paid city plan, a proof report, resident feedback. Q3 is repeatability: two municipalities, SMS fallback and the offline pack, quarterly reviews. Q4 is durability: two more municipalities, subscriptions covering monthly costs, and a plan for the next province. The named risks are real: slow LGU decisions, privacy load, free maps, and unproven demand. Each has a mitigation.');
}

/* ================================================================== 11 TEAM */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 11, 'The team');

  s.addText('One founder. Two hires.\nFive mentor seats.', {
    x: 0.6, y: 0.82, w: 6.2, h: 1.2,
    fontFace: DISPLAY, fontSize: 31, bold: true, color: INK,
    lineSpacingMultiple: 0.94, charSpacing: -1.0, margin: 0,
  });
  body(s, 'A lean team with clear ownership, and the gaps we are closing before the pilot.', 0.62, 2.08, 5.0, 0.5, {
    size: 9.6, lh: 1.45, color: MUTED,
  });

  const cards = [
    { initials: 'JM', name: 'Jamester C. Mulato', role: 'Founder & lead developer', status: 'Confirmed', tone: 'ok', proof: 'FareFair, Libreng Sakay 2.0, Tahanan, Iskolarship.' },
    { initials: '?', name: 'Health & LGU liaison', role: 'To recruit', status: 'Open', tone: 'open', proof: 'CHO, DOH and DRRMO workflows; can open pilot doors.' },
    { initials: '?', name: 'Data & field verification', role: 'To recruit', status: 'Open', tone: 'open', proof: 'Facility mapping, data quality checks, barangay visits.' },
  ];
  cards.forEach((card, i) => {
    const x = 0.62 + i * 2.55;
    const y = 2.8;
    s.addShape(P.ShapeType.rect, {
      x, y, w: 2.38, h: 3.05,
      fill: { color: WHITE }, line: { color: LINE, width: 0.7 },
    });
    s.addShape(P.ShapeType.rect, {
      x, y, w: 2.38, h: 1.0,
      fill: { color: i === 0 ? FOREST : PAPER_2 }, line: { color: i === 0 ? FOREST : PAPER_2, transparency: 100 },
    });
    s.addText(card.initials, {
      x, y: y + 0.14, w: 2.38, h: 0.6,
      fontFace: DISPLAY, fontSize: 26, bold: true, color: i === 0 ? PAPER : FAINT,
      align: 'center', valign: 'middle', charSpacing: -0.8, margin: 0,
    });
    s.addText(card.name, {
      x: x + 0.16, y: y + 1.14, w: 2.06, h: 0.38,
      fontFace: DISPLAY, fontSize: 9.2, bold: true, color: INK, lineSpacingMultiple: 0.98, charSpacing: -0.3, margin: 0,
    });
    s.addText(card.role, {
      x: x + 0.16, y: y + 1.52, w: 2.06, h: 0.16,
      fontFace: BODY, fontSize: 6.2, color: MUTED, margin: 0,
    });
    chip(s, card.status.toUpperCase(), x + 0.16, y + 1.74, card.status === 'Confirmed' ? 0.62 : 0.4, 0.15, {
      fill: card.tone === 'ok' ? MINT_2 : 'F8EBD6',
      line: card.tone === 'ok' ? MINT : 'EED6AF',
      color: card.tone === 'ok' ? EMERALD : AMBER,
      size: 3.3,
    });
    s.addText(card.proof, {
      x: x + 0.16, y: y + 2.0, w: 2.06, h: 0.8,
      fontFace: BODY, fontSize: 6.2, color: MUTED, lineSpacingMultiple: 1.3, margin: 0,
    });
  });

  s.addText('Gap: no one yet with LGU health-office experience or field verification capacity.', {
    x: 0.62, y: 6.0, w: 7.2, h: 0.18,
    fontFace: BODY, fontSize: 6.6, color: SIGNAL, margin: 0,
  });
  s.addText('Two stipend slots at ₱8,000/month are in the cost model. Full-time hires wait until five LGUs pay.', {
    x: 0.62, y: 6.22, w: 7.2, h: 0.3,
    fontFace: BODY, fontSize: 6.6, color: MUTED, lineSpacingMultiple: 1.3, margin: 0,
  });

  s.addShape(P.ShapeType.line, {
    x: 8.15, y: 2.8, w: 0.008, h: 3.1,
    line: { color: LINE, width: 0.7, transparency: 20 },
  });
  s.addText('MENTOR SEATS  /  5', {
    x: 8.4, y: 2.8, w: 3.0, h: 0.16,
    fontFace: BODY, fontSize: 5.8, bold: true, color: EMERALD, charSpacing: 1.1, margin: 0,
  });
  const mentors = [
    ['Ignite programme mentor', 'Current'],
    ['LGU health governance', 'Potential'],
    ['Emergency response / 911', 'Potential'],
    ['Data privacy / DPO', 'Potential'],
    ['Procurement & finance', 'Potential'],
  ];
  mentors.forEach(([m, st], i) => {
    const y = 3.12 + i * 0.48;
    s.addShape(P.ShapeType.line, {
      x: 8.4, y: y + 0.4, w: 4.35, h: 0.005,
      line: { color: LINE, width: 0.5, transparency: 30 },
    });
    s.addText(m, {
      x: 8.4, y, w: 2.7, h: 0.18,
      fontFace: BODY, fontSize: 6.8, color: INK, margin: 0,
    });
    s.addText(st, {
      x: 11.15, y, w: 1.5, h: 0.18,
      fontFace: BODY, fontSize: 5.4, bold: true, color: st === 'Current' ? EMERALD : FAINT, align: 'right', margin: 0,
    });
  });
  s.addText('One 30-minute call a month per mentor.', {
    x: 8.4, y: 5.66, w: 4.2, h: 0.16,
    fontFace: BODY, fontSize: 5.8, color: MUTED, margin: 0,
  });

  s.addNotes('The team is one confirmed founder and two open roles. Jamester Mulato is the founder and lead developer; he has built FareFair, Libreng Sakay 2.0, Tahanan and Iskolarship. The two hires are a health and LGU liaison who knows CHO, DOH and DRRMO workflows, and a data and field verification lead for facility mapping and barangay visits. Both are stipend slots at eight thousand pesos a month; full-time hires wait until five LGUs pay. The honest gap: no one on the team yet has LGU health-office experience or field verification capacity. That is also where the five mentor seats help.');
}

/* ================================================================== 12 ASK */
{
  const s = P.addSlide();
  bg(s, FOREST);
  chrome(s, 12, 'The ask', true);

  s.addText('Help us verify\nthe first city.', {
    x: 0.6, y: 0.9, w: 7.2, h: 1.65,
    fontFace: DISPLAY, fontSize: 41, bold: true, color: PAPER,
    lineSpacingMultiple: 0.9, charSpacing: -1.4, margin: 0,
  });
  body(s, 'A pilot, a bridge, and the people to run it.', 0.62, 2.62, 5.0, 0.3, {
    size: 11, color: 'C3D6C9',
  });

  const asks = [
    { k: 'A PILOT', v: 'One Caraga LGU.\n90 days. Free.', t: 'Sign an MOA and name one cluster.' },
    { k: 'A BRIDGE', v: '₱450,000\nnon-dilutive.', t: 'Released at the pilot MOA and first paid contract.' },
    { k: 'PEOPLE', v: 'Two stipend\nteammates.', t: 'Five mentor seats. One call a month.' },
  ];
  asks.forEach((a, i) => {
    const x = 0.62 + i * 4.05;
    s.addShape(P.ShapeType.rect, {
      x, y: 3.34, w: 3.78, h: 0.04,
      fill: { color: i === 1 ? LIME : PAPER, transparency: i === 1 ? 0 : 65 },
      line: { color: i === 1 ? LIME : PAPER, transparency: 100 },
    });
    s.addText(a.k, {
      x, y: 3.52, w: 3.5, h: 0.16,
      fontFace: BODY, fontSize: 5.8, bold: true, color: i === 1 ? LIME : 'AFC5B7', charSpacing: 1.1, margin: 0,
    });
    s.addText(a.v, {
      x, y: 3.78, w: 3.5, h: 0.72,
      fontFace: DISPLAY, fontSize: 18, bold: true, color: PAPER, lineSpacingMultiple: 0.96, charSpacing: -0.5, margin: 0,
    });
    s.addText(a.t, {
      x, y: 4.62, w: 3.3, h: 0.56,
      fontFace: BODY, fontSize: 7.2, color: 'AFC5B7', lineSpacingMultiple: 1.3, margin: 0,
    });
  });

  s.addText('Every resident deserves the city’s verified answer. 911 one tap away.', {
    x: 0.62, y: 5.72, w: 8.4, h: 0.4,
    fontFace: SERIF, fontSize: 14, italic: true, color: PAPER, margin: 0,
  });
  s.addShape(P.ShapeType.line, {
    x: 0.62, y: 6.58, w: 12.1, h: 0.008,
    line: { color: PAPER, width: 0.6, transparency: 78 },
  });
  s.addText('Jamester C. Mulato  /  Founder & Lead Developer', {
    x: 0.62, y: 6.74, w: 4.2, h: 0.18,
    fontFace: BODY, fontSize: 5.8, color: 'AFC5B7', margin: 0,
  });
  s.addText('EmergenC  /  2026', {
    x: 9.0, y: 6.74, w: 3.7, h: 0.18,
    fontFace: BODY, fontSize: 5.8, color: 'AFC5B7', align: 'right', margin: 0,
  });

  s.addNotes('Close on three specific asks. One: a pilot. One Caraga LGU, ninety days, free; sign an MOA and name one cluster. Two: a four hundred fifty thousand peso non-dilutive bridge, released at the pilot MOA and the first paid contract. Three: people. Two stipend teammates and five mentor seats, one thirty-minute call a month. The closing line is the whole venture: every resident deserves the city’s verified answer, with 911 one tap away.');
}

/* ================================================================== 13 APPENDIX A */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 13, 'Appendix A');

  s.addText('Milestone coverage', {
    x: 0.6, y: 0.82, w: 6.0, h: 0.5,
    fontFace: DISPLAY, fontSize: 24, bold: true, color: INK, charSpacing: -0.7, margin: 0,
  });
  s.addText('Modules 8–11  /  how the deck maps to the study', {
    x: 0.62, y: 1.32, w: 6.4, h: 0.2,
    fontFace: BODY, fontSize: 8, color: MUTED, margin: 0,
  });

  const rows = [
    ['8.1', 'Go-to-market', 'Slides 5–6'],
    ['8.2', 'Sales and service', 'Slide 5'],
    ['8.3', 'Sales pitch', 'Slides 2–3, 12'],
    ['9.1', 'Planning assumptions', 'Slides 7–8, Appendix B'],
    ['9.2', 'Financial projections', 'Slide 8'],
    ['9.3', 'Financial health', 'Slide 9'],
    ['10.1', 'Team profiles', 'Slide 11'],
    ['11.1', 'Viability', 'Slide 10'],
    ['11.2', 'Next steps and resources', 'Slides 9–10'],
    ['11.3', 'Pitch readiness', 'Appendix A'],
    ['11.4', 'Mentor information', 'Slide 11'],
  ];
  const tableX = 0.62;
  const tableY = 1.78;
  const colW = [0.75, 3.65, 2.4];
  s.addShape(P.ShapeType.rect, {
    x: tableX, y: tableY, w: 6.8, h: 0.28,
    fill: { color: FOREST }, line: { color: FOREST, transparency: 100 },
  });
  ['CODE', 'ACTIVITY', 'WHERE'].forEach((h, i) => {
    s.addText(h, {
      x: tableX + 0.1 + colW.slice(0, i).reduce((a, b) => a + b, 0), y: tableY, w: colW[i], h: 0.28,
      fontFace: BODY, fontSize: 5.4, bold: true, color: PAPER, charSpacing: 1.0, valign: 'middle', margin: 0,
    });
  });
  rows.forEach(([c, a, w], i) => {
    const y = tableY + 0.3 + i * 0.38;
    s.addShape(P.ShapeType.rect, {
      x: tableX, y, w: 6.8, h: 0.38,
      fill: { color: i % 2 === 0 ? WHITE : 'EDF3EB' }, line: { color: i % 2 === 0 ? WHITE : 'EDF3EB', transparency: 100 },
    });
    s.addText(c, {
      x: tableX + 0.1, y, w: colW[0], h: 0.38,
      fontFace: BODY, fontSize: 6.2, bold: true, color: EMERALD, valign: 'middle', margin: 0,
    });
    s.addText(a, {
      x: tableX + 0.1 + colW[0], y, w: colW[1], h: 0.38,
      fontFace: BODY, fontSize: 6.6, color: INK, valign: 'middle', margin: 0,
    });
    s.addText(w, {
      x: tableX + 0.1 + colW[0] + colW[1], y, w: colW[2], h: 0.38,
      fontFace: BODY, fontSize: 6.2, color: MUTED, valign: 'middle', margin: 0,
    });
  });

  s.addShape(P.ShapeType.rect, {
    x: 7.9, y: 1.78, w: 4.85, h: 4.55,
    fill: { color: WHITE }, line: { color: LINE, width: 0.7 },
  });
  s.addText('OPEN ITEMS TO CONFIRM', {
    x: 8.1, y: 1.94, w: 3.5, h: 0.16,
    fontFace: BODY, fontSize: 5.8, bold: true, color: SIGNAL, charSpacing: 1.1, margin: 0,
  });
  const open = [
    ['First pilot LGU', 'A named city or municipality and one cluster.'],
    ['Data sharing', 'DOH facility registry and CSWDO programmes.'],
    ['Live build', 'Designs are end-to-end; coded build is next.'],
    ['Privacy', 'Privacy officer and RA 10173 documents.'],
    ['Mentors', 'Five seat names and commitments.'],
  ];
  open.forEach(([b, t], i) => {
    const y = 2.3 + i * 0.74;
    s.addShape(P.ShapeType.rect, {
      x: 8.1, y: y + 0.03, w: 0.08, h: 0.08,
      fill: { color: AMBER }, line: { color: AMBER, transparency: 100 },
    });
    s.addText(b, {
      x: 8.3, y, w: 4.1, h: 0.2,
      fontFace: BODY, fontSize: 7.4, bold: true, color: INK, margin: 0,
    });
    s.addText(t, {
      x: 8.3, y: y + 0.2, w: 4.1, h: 0.32,
      fontFace: BODY, fontSize: 6.4, color: MUTED, lineSpacingMultiple: 1.25, margin: 0,
    });
  });
  s.addText('Status: 5 areas ready, 3 in progress, 2 gaps. Close the gaps before the final pitch.', {
    x: 8.1, y: 5.98, w: 4.4, h: 0.3,
    fontFace: BODY, fontSize: 5.6, color: MUTED, lineSpacingMultiple: 1.2, margin: 0,
  });

  s.addNotes('This appendix is for the panel’s reference, not the spoken pitch. It maps each activity in Modules 8–11 to the slide where it appears. The open items are the same ones the study names: the first pilot LGU, the DOH and CSWDO data-sharing confirmations, the live build, privacy documentation, and the mentor names. The study’s own readiness check is five ready, three in progress, two gaps.');
}

/* ================================================================== 14 APPENDIX B */
{
  const s = P.addSlide();
  bg(s, PAPER);
  chrome(s, 14, 'Appendix B');

  s.addText('Financial build', {
    x: 0.6, y: 0.82, w: 6.0, h: 0.5,
    fontFace: DISPLAY, fontSize: 24, bold: true, color: INK, charSpacing: -0.7, margin: 0,
  });
  s.addText('The assumptions behind the Year 1 plan  /  month 1 = January 2027', {
    x: 0.62, y: 1.32, w: 6.4, h: 0.2,
    fontFace: BODY, fontSize: 8, color: MUTED, margin: 0,
  });

  const costRows = [
    ['Team stipends', '3 × ₱8,000', '₱288,000'],
    ['Cloud, maps, SMS', '₱6k–₱15k / month', '₱126,000'],
    ['Field data checks', '₱5,000 / month', '₱60,000'],
    ['LGU engagement', '₱8,000 / month', '₱96,000'],
    ['Legal and privacy', 'Once, month 2', '₱30,000'],
    ['Contingency', '10%', '₱60,000'],
  ];
  const tx = 0.62;
  const ty = 1.8;
  s.addShape(P.ShapeType.rect, {
    x: tx, y: ty, w: 6.1, h: 0.28,
    fill: { color: FOREST }, line: { color: FOREST, transparency: 100 },
  });
  ['COST LINE', 'BASIS', '12 MONTHS'].forEach((h, i) => {
    const x = tx + 0.1 + [0, 2.55, 4.55][i];
    s.addText(h, {
      x, y: ty, w: [2.4, 1.9, 1.4][i], h: 0.28,
      fontFace: BODY, fontSize: 5.4, bold: true, color: PAPER, charSpacing: 1.0, valign: 'middle', margin: 0,
    });
  });
  costRows.forEach(([a, b, c], i) => {
    const y = ty + 0.3 + i * 0.38;
    s.addShape(P.ShapeType.rect, {
      x: tx, y, w: 6.1, h: 0.38,
      fill: { color: i % 2 === 0 ? WHITE : 'EDF3EB' }, line: { color: i % 2 === 0 ? WHITE : 'EDF3EB', transparency: 100 },
    });
    s.addText(a, { x: tx + 0.1, y, w: 2.35, h: 0.38, fontFace: BODY, fontSize: 6.4, color: INK, valign: 'middle', margin: 0 });
    s.addText(b, { x: tx + 2.65, y, w: 1.8, h: 0.38, fontFace: BODY, fontSize: 6.1, color: MUTED, valign: 'middle', margin: 0 });
    s.addText(c, { x: tx + 4.55, y, w: 1.4, h: 0.38, fontFace: BODY, fontSize: 6.4, bold: true, color: INK, align: 'right', valign: 'middle', margin: 0 });
  });
  s.addShape(P.ShapeType.line, {
    x: tx, y: ty + 2.62, w: 6.1, h: 0.008,
    line: { color: FOREST, width: 1 },
  });
  s.addText('Total 12-month cost', { x: tx + 0.1, y: ty + 2.7, w: 3.2, h: 0.22, fontFace: BODY, fontSize: 6.8, bold: true, color: INK, margin: 0 });
  s.addText('₱660,000', { x: tx + 4.3, y: ty + 2.66, w: 1.65, h: 0.28, fontFace: DISPLAY, fontSize: 11.6, bold: true, color: FOREST, align: 'right', charSpacing: -0.4, margin: 0 });

  const rx = 7.0;
  s.addShape(P.ShapeType.rect, {
    x: rx, y: ty, w: 5.7, h: 2.05,
    fill: { color: WHITE }, line: { color: LINE, width: 0.7 },
  });
  s.addText('REVENUE BUILD', {
    x: rx + 0.2, y: ty + 0.14, w: 3.0, h: 0.16,
    fontFace: BODY, fontSize: 5.8, bold: true, color: EMERALD, charSpacing: 1.1, margin: 0,
  });
  const revRows = [
    ['Month 4', '1 city plan', '₱180,000'],
    ['Month 7', '2 municipalities', '₱120,000'],
    ['Month 10', '2 municipalities', '₱60,000'],
    ['Onboarding', '5 new LGUs × ₱25,000', '₱125,000'],
  ];
  revRows.forEach(([a, b, c], i) => {
    const y = ty + 0.4 + i * 0.34;
    s.addText(a, { x: rx + 0.2, y, w: 1.0, h: 0.2, fontFace: BODY, fontSize: 6.2, bold: true, color: INK, margin: 0 });
    s.addText(b, { x: rx + 1.25, y, w: 2.5, h: 0.2, fontFace: BODY, fontSize: 6.2, color: MUTED, margin: 0 });
    s.addText(c, { x: rx + 3.9, y, w: 1.55, h: 0.2, fontFace: BODY, fontSize: 6.2, bold: true, color: INK, align: 'right', margin: 0 });
  });
  s.addShape(P.ShapeType.line, {
    x: rx + 0.2, y: ty + 1.78, w: 5.25, h: 0.008,
    line: { color: LINE, width: 0.7 },
  });
  s.addText('Year 1 revenue', { x: rx + 0.2, y: ty + 1.84, w: 2.4, h: 0.18, fontFace: BODY, fontSize: 6.2, bold: true, color: INK, margin: 0 });
  s.addText('₱485,000', { x: rx + 4.0, y: ty + 1.8, w: 1.45, h: 0.24, fontFace: DISPLAY, fontSize: 9.6, bold: true, color: FOREST, align: 'right', charSpacing: -0.3, margin: 0 });

  s.addShape(P.ShapeType.rect, {
    x: rx, y: ty + 2.25, w: 5.7, h: 2.3,
    fill: { color: FOREST }, line: { color: FOREST, transparency: 100 },
  });
  s.addText('THE STRESS TEST', {
    x: rx + 0.2, y: ty + 2.4, w: 3.0, h: 0.16,
    fontFace: BODY, fontSize: 5.8, bold: true, color: LIME, charSpacing: 1.1, margin: 0,
  });
  const stress = [
    ['Revenue', '₱485,000', '₱255,000'],
    ['Net result', '(₱175,000)', '(₱405,000)'],
    ['Peak cash need', '₱241,700', '₱405,000'],
  ];
  s.addText('BASE', { x: rx + 2.6, y: ty + 2.38, w: 0.8, h: 0.14, fontFace: BODY, fontSize: 5.0, bold: true, color: 'AFC5B7', align: 'right', margin: 0 });
  s.addText('3-MONTH SLIP', { x: rx + 3.55, y: ty + 2.38, w: 1.9, h: 0.14, fontFace: BODY, fontSize: 5.0, bold: true, color: 'AFC5B7', align: 'right', margin: 0 });
  stress.forEach(([a, b, c], i) => {
    const y = ty + 2.64 + i * 0.36;
    s.addText(a, { x: rx + 0.2, y, w: 2.1, h: 0.2, fontFace: BODY, fontSize: 6.3, color: 'C3D6C9', margin: 0 });
    s.addText(b, { x: rx + 2.4, y, w: 0.9, h: 0.2, fontFace: BODY, fontSize: 6.3, bold: true, color: PAPER, align: 'right', margin: 0 });
    s.addText(c, { x: rx + 3.55, y, w: 1.9, h: 0.2, fontFace: BODY, fontSize: 6.3, bold: true, color: i === 1 ? 'F0B3A9' : PAPER, align: 'right', margin: 0 });
  });
  s.addText('₱450,000 bridge = ₱405,000 slip case + ₱45,000 cushion.', {
    x: rx + 0.2, y: ty + 4.1, w: 5.2, h: 0.3,
    fontFace: BODY, fontSize: 6.2, color: LIME, lineSpacingMultiple: 1.2, margin: 0,
  });

  s.addText('Proposed planning assumptions, to be validated in the pilot. No contracts signed, no audited figures.', {
    x: 0.62, y: 6.9, w: 8.5, h: 0.14,
    fontFace: BODY, fontSize: 5.4, color: FAINT, margin: 0,
  });

  s.addNotes('This is the audit trail. The cost base is two hundred eighty-eight thousand for three stipends, one hundred twenty-six thousand for cloud, maps and SMS, sixty thousand for field checks, ninety-six thousand for LGU engagement, thirty thousand for legal and privacy, and sixty thousand contingency. Total six hundred sixty thousand. Revenue builds from one city plan in month four and four municipalities by month ten, plus onboarding fees: four hundred eighty-five thousand. The stress test assumes a three-month slip: revenue falls to two hundred fifty-five thousand, the net loss deepens to four hundred five thousand, and the bridge covers it with a forty-five thousand cushion.');
}

/* ------------------------------------------------------------------ write */
fs.mkdirSync(OUT_DIR, { recursive: true });
const outFile = path.join(OUT_DIR, 'EmergenC_Ignite_Venture_Milestone.pptx');
await P.writeFile({ fileName: outFile });
console.log(`Wrote ${outFile}`);
