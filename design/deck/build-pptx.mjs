/* EmergenC — Ignite Venture Milestone
   Native PowerPoint builder. 12 slides, 16:9, one per activity.
   Run: node design/deck/build-pptx.mjs
*/
import pptxgen from 'pptxgenjs';

const P = new pptxgen();
P.defineLayout({ name: 'EMERGENC', width: 13.333, height: 7.5 });
P.layout = 'EMERGENC';
P.author = 'EmergenC';
P.company = 'EmergenC';
P.subject = 'Ignite Venture Milestone — Modules 8–11';
P.title = 'EmergenC — One verified record. Two calm surfaces.';
P.lang = 'en-PH';
P.theme = { headFontFace: 'Plus Jakarta Sans', bodyFontFace: 'Inter', lang: 'en-PH' };
P.rtlMode = false;

/* ---------------------------------------------------------------- tokens */
const BG = '04110A';
const PANEL = '0A1D13';
const PANEL_2 = '0C2317';
const LINE = '1D3A2B';
const INK = 'F1FAF3';
const INK_2 = 'D7E9DC';
const MUTED = '93AE9E';
const FAINT = '6D8878';
const LIME = 'C7F26A';
const LIME_DIM = '9FD455';
const EMERALD = '0A6B3D';
const AMBER = 'E7AD4E';
const RED = 'E8796C';
const DISPLAY = 'Plus Jakarta Sans';
const BODY = 'Inter';
const TOTAL = 12;

const ICON = 'design/assets/brand/emergenc_app_icon.svg';
const GLOW = 'design/deck/glow.svg';

/* ---------------------------------------------------------------- helpers */
const inch = (n) => Number(n.toFixed(3));
const pad = (n) => String(n).padStart(2, '0');

function addBg(s, variant = 0) {
  s.background = { color: BG };
  s.addImage({
    path: GLOW,
    x: variant === 1 ? 8.0 : 8.8, y: -3.1, w: 8.4, h: 8.4,
  });
  s.addImage({
    path: GLOW,
    x: -3.2, y: 4.2, w: 6.4, h: 6.4,
  });
}

function chrome(s, n) {
  s.addShape(P.ShapeType.rect, {
    x: 0, y: 0, w: 13.333, h: 0.014,
    fill: { color: LIME, transparency: 68 },
    line: { color: LIME, transparency: 100 },
  });
  s.addText('EmergenC', {
    x: 0.62, y: 7.14, w: 2.2, h: 0.18,
    fontFace: DISPLAY, fontSize: 6.6, bold: true, color: FAINT, charSpacing: 0.3, margin: 0,
  });
  s.addText('Ignite Venture Milestone', {
    x: 1.38, y: 7.14, w: 3.2, h: 0.18,
    fontFace: BODY, fontSize: 6.2, color: '526D5C', charSpacing: 0.4, margin: 0,
  });
  s.addText([
    { text: pad(n), options: { color: LIME, bold: true } },
    { text: `  /  ${TOTAL}`, options: { color: FAINT } },
  ], {
    x: 11.8, y: 7.14, w: 0.92, h: 0.18,
    fontFace: DISPLAY, fontSize: 6.8, align: 'right', charSpacing: 0.3, margin: 0,
  });
}

function header(s, code, activity, title, sub) {
  s.addShape(P.ShapeType.roundRect, {
    x: 0.62, y: 0.43, w: 0.46, h: 0.21, rectRadius: 0.03,
    fill: { color: LIME, transparency: 90 },
    line: { color: LIME, transparency: 70, width: 0.5 },
  });
  s.addText(code, {
    x: 0.62, y: 0.43, w: 0.46, h: 0.21,
    fontFace: BODY, fontSize: 6.5, bold: true, color: LIME,
    align: 'center', valign: 'middle', charSpacing: 0.4, margin: 0,
  });
  s.addText(activity.toUpperCase(), {
    x: 1.16, y: 0.43, w: 7.3, h: 0.21,
    fontFace: BODY, fontSize: 6.7, bold: true, color: 'A8C0B1',
    valign: 'middle', charSpacing: 1.3, margin: 0,
  });
  s.addText(title, {
    x: 0.6, y: 0.72, w: 7.6, h: 1.08,
    fontFace: DISPLAY, fontSize: 30, bold: true, color: INK,
    lineSpacingMultiple: 0.88, charSpacing: -1.1, valign: 'top', margin: 0,
  });
  s.addShape(P.ShapeType.rect, {
    x: 9.36, y: 0.86, w: 0.34, h: 0.012,
    fill: { color: LIME }, line: { color: LIME, transparency: 100 },
  });
  s.addText(sub, {
    x: 9.36, y: 0.96, w: 3.36, h: 0.96,
    fontFace: BODY, fontSize: 9.1, color: MUTED,
    lineSpacingMultiple: 1.35, valign: 'top', margin: 0,
  });
}

function panel(s, x, y, w, h, opts = {}) {
  s.addShape(P.ShapeType.roundRect, {
    x, y, w, h, rectRadius: opts.radius ?? 0.07,
    fill: {
      color: opts.fill ?? 'FFFFFF',
      transparency: opts.fillTransparency ?? 95,
    },
    line: {
      color: opts.line ?? 'DFF5E6',
      transparency: opts.lineTransparency ?? 87,
      width: opts.lineWidth ?? 0.6,
    },
  });
}

function featurePanel(s, x, y, w, h, opts = {}) {
  s.addShape(P.ShapeType.roundRect, {
    x, y, w, h, rectRadius: opts.radius ?? 0.08,
    fill: { color: opts.fill ?? '0A2B1C', transparency: opts.fillTransparency ?? 0 },
    line: { color: opts.line ?? LIME, transparency: opts.lineTransparency ?? 76, width: 0.7 },
  });
}

function txt(s, text, x, y, w, h, opts = {}) {
  s.addText(text, {
    x, y, w, h,
    fontFace: opts.face ?? BODY,
    fontSize: opts.size ?? 8.5,
    color: opts.color ?? MUTED,
    bold: opts.bold ?? false,
    italic: opts.italic ?? false,
    align: opts.align ?? 'left',
    valign: opts.valign ?? 'top',
    lineSpacingMultiple: opts.lh ?? 1.2,
    charSpacing: opts.tracking ?? 0,
    margin: opts.margin ?? 0,
    fit: opts.fit ?? 'none',
  });
}

function tag(s, text, x, y, w, opts = {}) {
  s.addText(text.toUpperCase(), {
    x, y, w, h: 0.16,
    fontFace: BODY, fontSize: opts.size ?? 6.1, bold: true,
    color: opts.color ?? LIME, charSpacing: 1.2, margin: 0,
  });
}

function rule(s, x, y, w, opts = {}) {
  s.addShape(P.ShapeType.rect, {
    x, y, w, h: 0.008,
    fill: { color: opts.color ?? LINE, transparency: opts.transparency ?? 0 },
    line: { color: opts.color ?? LINE, transparency: 100 },
  });
}

function bar(s, x, y, w, h, pct, opts = {}) {
  s.addShape(P.ShapeType.roundRect, {
    x, y, w, h, rectRadius: h / 2,
    fill: { color: 'FFFFFF', transparency: 94 },
    line: { color: 'FFFFFF', transparency: 100 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x, y, w: Math.max(0.02, w * pct), h, rectRadius: h / 2,
    fill: { color: opts.color ?? LIME, transparency: opts.transparency ?? 0 },
    line: { color: opts.color ?? LIME, transparency: 100 },
  });
}

function art(s, text, x, y, w, h, opts = {}) {
  s.addText(text, {
    x, y, w, h,
    fontFace: opts.face ?? DISPLAY, fontSize: opts.size ?? 20, bold: true,
    color: opts.color ?? LIME, align: opts.align ?? 'left', valign: 'middle',
    charSpacing: opts.tracking ?? -0.6, margin: 0,
  });
}

function table(s, rows, x, y, w, colW, opts = {}) {
  const headerFill = opts.headerFill ?? '0B2115';
  const bodyFill = opts.bodyFill ?? '081A11';
  const altFill = opts.altFill ?? '0A1D13';
  const fontSize = opts.fontSize ?? 7.8;
  const rowH = opts.rowH ?? 0.38;
  const headerH = opts.headerH ?? 0.3;
  const border = { type: 'solid', color: opts.borderColor ?? LINE, pt: 0.5 };
  const data = rows.map((row, ri) => row.map((cell) => {
    const obj = typeof cell === 'object' && cell !== null && !Array.isArray(cell) ? cell : { text: cell };
    return {
      text: obj.text ?? '',
      options: {
        fontFace: obj.face ?? BODY,
        fontSize: obj.size ?? fontSize,
        bold: obj.bold ?? (ri === 0),
        color: obj.color ?? (ri === 0 ? FAINT : INK_2),
        fill: { color: obj.fill ?? (ri === 0 ? headerFill : (ri % 2 === 0 ? altFill : bodyFill)) },
        align: obj.align ?? 'left',
        valign: obj.valign ?? 'middle',
        border,
        margin: obj.margin ?? [3, 5, 3, 5],
        charSpacing: obj.tracking ?? 0,
      },
    };
  }));
  s.addTable(data, {
    x, y, w, colW,
    rowH: [headerH, ...Array(rows.length - 1).fill(rowH)],
    border,
    autoPage: false,
    margin: 0,
  });
}

function chip(s, text, x, y, w, h, opts = {}) {
  s.addShape(P.ShapeType.roundRect, {
    x, y, w, h, rectRadius: h / 2,
    fill: { color: opts.fill ?? LIME, transparency: opts.fillTransparency ?? 90 },
    line: { color: opts.line ?? LIME, transparency: opts.lineTransparency ?? 78, width: 0.5 },
  });
  s.addText(text, {
    x, y, w, h,
    fontFace: BODY, fontSize: opts.size ?? 6.2, bold: true,
    color: opts.color ?? LIME, align: 'center', valign: 'middle',
    charSpacing: 0.7, margin: 0,
  });
}

function deviceMock(s) {
  /* browser */
  s.addShape(P.ShapeType.roundRect, {
    x: 7.08, y: 1.42, w: 5.6, h: 3.62, rectRadius: 0.1,
    fill: { color: '1A2B20' }, line: { color: '3A5142', width: 0.8 },
    shadow: { type: 'outer', color: '000000', blur: 18, offset: 6, angle: 90, opacity: 0.45 },
  });
  s.addShape(P.ShapeType.rect, {
    x: 7.16, y: 1.5, w: 5.44, h: 0.28,
    fill: { color: '0E1B13' }, line: { color: '0E1B13', transparency: 100 },
  });
  [7.28, 7.36, 7.44].forEach((cx, i) => {
    s.addShape(P.ShapeType.ellipse, {
      x: cx, y: 1.585, w: 0.055, h: 0.055,
      fill: { color: ['FF5F57', 'FEBC2E', '28C840'][i] }, line: { color: 'FFFFFF', transparency: 100 },
    });
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 7.57, y: 1.56, w: 2.2, h: 0.16, rectRadius: 0.03,
    fill: { color: 'FFFFFF', transparency: 92 }, line: { color: 'FFFFFF', transparency: 100 },
  });
  txt(s, 'cho.pasig.gov.ph', 7.63, 1.56, 2.0, 0.16, { size: 4.5, color: '8CA696', valign: 'middle' });
  txt(s, 'LIVE', 11.9, 1.56, 0.4, 0.16, { size: 4, color: LIME, bold: true, align: 'right', valign: 'middle' });

  s.addShape(P.ShapeType.rect, {
    x: 7.16, y: 1.78, w: 5.44, h: 3.18,
    fill: { color: 'F2F6F1' }, line: { color: 'F2F6F1', transparency: 100 },
  });
  /* rail */
  s.addShape(P.ShapeType.rect, {
    x: 7.16, y: 1.78, w: 1.12, h: 3.18,
    fill: { color: '08251A' }, line: { color: '08251A', transparency: 100 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 7.27, y: 1.9, w: 0.2, h: 0.2, rectRadius: 0.05,
    fill: { color: LIME }, line: { color: LIME, transparency: 100 },
  });
  txt(s, 'CABADBARAN', 7.27, 2.18, 0.86, 0.12, { size: 3.6, bold: true, color: '8FB6A0', tracking: 0.5 });
  const navs = ['Facilities', 'Assistance', 'Settings'];
  navs.forEach((label, i) => {
    const yy = 2.36 + i * 0.24;
    if (i === 0) {
      s.addShape(P.ShapeType.roundRect, {
        x: 7.23, y: yy - 0.03, w: 0.96, h: 0.2, rectRadius: 0.04,
        fill: { color: 'EAF6EE' }, line: { color: 'EAF6EE', transparency: 100 },
      });
    }
    txt(s, label, 7.32, yy, 0.82, 0.14, {
      size: 4.4, bold: true, color: i === 0 ? '08251A' : '8FAE9C', valign: 'middle',
    });
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 7.23, y: 4.45, w: 0.96, h: 0.36, rectRadius: 0.05,
    fill: { color: LIME, transparency: 90 }, line: { color: LIME, transparency: 85, width: 0.4 },
  });
  txt(s, 'Record verified', 7.28, 4.5, 0.86, 0.26, { size: 3.5, color: LIME, bold: true, align: 'center' });

  /* main */
  txt(s, 'Facility registry', 8.42, 1.9, 1.9, 0.2, { face: DISPLAY, size: 7, bold: true, color: '0B1F16' });
  txt(s, '3 published', 11.55, 1.9, 0.85, 0.2, { size: 4, color: '6A7F73', align: 'right' });
  const rows = [
    ['Pasig City General Hospital', 'Verified'],
    ['Rosario Health Station', 'Verified'],
    ['Barangay 9 Birthing Home', 'Review'],
  ];
  rows.forEach(([name, state], i) => {
    const yy = 2.18 + i * 0.34;
    s.addShape(P.ShapeType.roundRect, {
      x: 8.38, y: yy, w: 4.02, h: 0.29, rectRadius: 0.04,
      fill: { color: 'FFFFFF' }, line: { color: 'E1E9E3', width: 0.5 },
    });
    s.addShape(P.ShapeType.ellipse, {
      x: 8.46, y: yy + 0.105, w: 0.07, h: 0.07,
      fill: { color: '0A6B3D' }, line: { color: 'FFFFFF', transparency: 100 },
    });
    txt(s, name, 8.59, yy, 2.8, 0.29, { size: 4.4, bold: true, color: '21382A', valign: 'middle' });
    s.addShape(P.ShapeType.roundRect, {
      x: 11.62, y: yy + 0.07, w: 0.58, h: 0.15, rectRadius: 0.07,
      fill: { color: state === 'Verified' ? 'E7F4EC' : 'FFF4E5' },
      line: { color: state === 'Verified' ? 'E7F4EC' : 'FFF4E5', transparency: 100 },
    });
    txt(s, state, 11.63, yy + 0.07, 0.56, 0.15, {
      size: 3.3, bold: true, align: 'center', valign: 'middle',
      color: state === 'Verified' ? '0A6B3D' : '9A5C0A',
    });
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 8.38, y: 3.3, w: 4.02, h: 0.42, rectRadius: 0.05,
    fill: { color: '0B2B1D' }, line: { color: '12432F', width: 0.5 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 8.48, y: 3.38, w: 0.26, h: 0.26, rectRadius: 0.05,
    fill: { color: LIME, transparency: 84 }, line: { color: LIME, transparency: 100 },
  });
  txt(s, 'DeepSearch both registries', 8.84, 3.3, 2.6, 0.42, { size: 4.6, bold: true, color: 'DFF3E6', valign: 'middle' });
  txt(s, 'VERIFICATION QUEUE · 12 PENDING', 8.42, 3.92, 3.9, 0.14, { size: 4.1, bold: true, color: '7E9486', tracking: 0.7 });
  rule(s, 8.42, 4.12, 3.96, { color: 'DDE7DF', transparency: 0 });
  txt(s, 'Sources: DOH NHFR · PhilHealth · OpenStreetMap', 8.42, 4.5, 3.9, 0.14, { size: 4, color: '8A9C91' });

  /* phone */
  s.addShape(P.ShapeType.roundRect, {
    x: 6.22, y: 2.7, w: 2.08, h: 4.28, rectRadius: 0.3,
    fill: { color: '111D15' }, line: { color: '405446', width: 0.8 },
    shadow: { type: 'outer', color: '000000', blur: 22, offset: 7, angle: 90, opacity: 0.5 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 6.3, y: 2.78, w: 1.92, h: 4.12, rectRadius: 0.24,
    fill: { color: 'F4F8F4' }, line: { color: 'F4F8F4', transparency: 100 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 7.0, y: 2.86, w: 0.52, h: 0.1, rectRadius: 0.05,
    fill: { color: '050A07' }, line: { color: '050A07', transparency: 100 },
  });
  txt(s, 'CARE NEAR YOU', 6.44, 3.08, 1.4, 0.12, { size: 4.1, bold: true, color: '0A6B3D', tracking: 0.7 });
  s.addText([
    { text: 'Verified', options: { color: '0B1F16', breakLine: true } },
    { text: 'emergency care.', options: { color: '0B1F16' } },
  ], {
    x: 6.44, y: 3.23, w: 1.64, h: 0.55,
    fontFace: DISPLAY, fontSize: 11.5, bold: true, lineSpacingMultiple: 0.88,
    charSpacing: -0.5, margin: 0,
  });
  txt(s, 'Pasig City · updated 12 min ago', 6.44, 3.8, 1.62, 0.14, { size: 3.9, color: '6A7F73' });

  s.addShape(P.ShapeType.roundRect, {
    x: 6.44, y: 4.0, w: 1.64, h: 0.42, rectRadius: 0.06,
    fill: { color: 'FFFFFF' }, line: { color: 'E1E9E3', width: 0.5 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 6.51, y: 4.08, w: 0.26, h: 0.26, rectRadius: 0.06,
    fill: { color: 'E7F4EC' }, line: { color: 'E7F4EC', transparency: 100 },
  });
  s.addShape(P.ShapeType.ellipse, {
    x: 6.58, y: 4.15, w: 0.11, h: 0.11,
    fill: { color: '0A6B3D' }, line: { color: 'FFFFFF', transparency: 100 },
  });
  txt(s, 'Pasig City General', 6.82, 4.03, 1.1, 0.13, { face: DISPLAY, size: 4.3, bold: true, color: '0B1F16' });
  txt(s, 'ER open · 1.2 km · Gate B', 6.82, 4.16, 1.1, 0.11, { size: 3.4, color: '6A7F73' });
  txt(s, '›', 7.94, 4.03, 0.1, 0.2, { size: 7, color: '8FA296' });

  s.addShape(P.ShapeType.rect, {
    x: 6.3, y: 4.55, w: 1.92, h: 1.66,
    fill: { color: 'E5EDE5' }, line: { color: 'E5EDE5', transparency: 100 },
  });
  s.addShape(P.ShapeType.rect, {
    x: 6.3, y: 5.38, w: 1.92, h: 0.07,
    fill: { color: '0A6B3D', transparency: 86 }, line: { color: '0A6B3D', transparency: 100 },
  });
  s.addShape(P.ShapeType.ellipse, {
    x: 7.05, y: 5.12, w: 0.17, h: 0.17,
    fill: { color: LIME }, line: { color: 'FFFFFF', width: 1.3 },
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 6.42, y: 6.26, w: 1.68, h: 0.36, rectRadius: 0.09,
    fill: { color: 'FFFFFF' }, line: { color: 'E1E9E3', width: 0.4 },
  });
  [6.61, 6.96, 7.31, 7.66].forEach((cx, i) => {
    s.addShape(P.ShapeType.roundRect, {
      x: cx, y: 6.37, w: 0.12, h: 0.12, rectRadius: 0.03,
      fill: { color: i === 0 ? '0A6B3D' : 'C9D6CB' }, line: { color: 'FFFFFF', transparency: 100 },
    });
  });
  chip(s, 'One record', 10.55, 5.06, 0.95, 0.24, { fill: '08180F', fillTransparency: 25, line: LIME, lineTransparency: 78, size: 5.2 });
}

/* ---------------------------------------------------------------- slide 1 */
{
  const s = P.addSlide();
  addBg(s, 1);
  deviceMock(s);

  s.addImage({ path: ICON, x: 0.62, y: 0.42, w: 0.38, h: 0.38 });
  txt(s, 'EmergenC', 1.08, 0.43, 2.4, 0.36, {
    face: DISPLAY, size: 16.5, bold: true, color: INK, tracking: -0.8, valign: 'middle',
  });
  rule(s, 10.16, 0.6, 0.45, { color: 'DFF5E6', transparency: 76 });
  txt(s, 'IGNITE VENTURE MILESTONE', 10.72, 0.52, 2.0, 0.18, {
    size: 6.2, bold: true, color: '8FA99A', tracking: 1.35, align: 'right', valign: 'middle',
  });

  txt(s, 'CIVIC HEALTH INFORMATION PLATFORM · B2G SAAS', 0.64, 2.02, 5.8, 0.2, {
    size: 6.6, bold: true, color: LIME, tracking: 1.6,
  });
  s.addText([
    { text: 'One verified record.', options: { color: INK, breakLine: true } },
    { text: 'Two calm surfaces.', options: { color: LIME } },
  ], {
    x: 0.64, y: 2.28, w: 6.0, h: 1.72,
    fontFace: DISPLAY, fontSize: 43, bold: true, lineSpacingMultiple: 0.94,
    charSpacing: -2.2, margin: 0,
  });
  txt(s, 'Residents get the city’s answer in an emergency. The city gets one console to keep that answer true.', 0.66, 4.12, 4.8, 0.72, {
    size: 10, color: 'A9C2B3', lh: 1.5,
  });

  const meta = [
    ['PILOT', 'Pasig City'],
    ['TEAM', '[Team Name TBD]'],
    ['DATE', '[Month 2026]'],
  ];
  meta.forEach(([label, value], i) => {
    const x = 0.66 + i * 1.98;
    txt(s, label, x, 5.16, 1.6, 0.16, { size: 5.8, bold: true, color: FAINT, tracking: 1.2 });
    txt(s, value, x, 5.32, 1.8, 0.22, { face: DISPLAY, size: 7.6, bold: true, color: INK_2, tracking: -0.2 });
  });
  rule(s, 0.66, 5.02, 5.45, { color: 'DFF5E6', transparency: 88 });

  rule(s, 0.62, 7.0, 12.1, { color: 'DFF5E6', transparency: 92 });
  txt(s, 'Modules 8–11 · Go-to-market, finance, team, scaling', 0.62, 7.08, 5.4, 0.16, { size: 5.9, color: FAINT });
  txt(s, 'Prepared for the Ignite Venture Milestone', 8.7, 7.08, 3.9, 0.16, { size: 5.9, color: 'A3B9AA', align: 'right' });

  s.addNotes('Open with the problem, not the product. “In an emergency, the nearest door is not always the right one.” EmergenC is the city’s verified answer on two surfaces. This deck covers the commercial plan: go-to-market, sales, financials, team, viability, and the ask.');
}

/* ---------------------------------------------------------------- slide 2 · 8.1 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 2);
  header(s, '08.1', 'Build your Go-to-Market Strategy', 'Sell the city\nits own truth.', 'A GTM built on one champion, one governed record, and a 90-day pilot that proves both.');

  const L = 0.62, C = 4.56, R = 8.9;
  const LW = 3.76, CW = 4.2, RW = 3.8;

  txt(s, 'WHO & WHY', L, 1.96, LW, 0.16, { size: 5.8, bold: true, color: FAINT, tracking: 1.5 });
  txt(s, 'THE CORE', C, 1.96, CW, 0.16, { size: 5.8, bold: true, color: '97B3A2', tracking: 1.5, align: 'center' });
  txt(s, 'HOW IT MOVES', R, 1.96, RW, 0.16, { size: 5.8, bold: true, color: FAINT, tracking: 1.5, align: 'right' });

  const card = (x, y, w, h, label, title, body, opts = {}) => {
    panel(s, x, y, w, h, { fill: opts.fill ?? 'FFFFFF', fillTransparency: opts.ft ?? 95, line: opts.line ?? 'DFF5E6', lineTransparency: opts.lt ?? 87 });
    tag(s, label, x + 0.14, y + 0.12, w - 0.28, { color: opts.tag ?? '8AA695' });
    txt(s, title, x + 0.14, y + 0.29, w - 0.28, 0.38, {
      face: DISPLAY, size: opts.ts ?? 10.6, bold: true, color: INK, lh: 0.98, tracking: -0.35,
    });
    if (body) txt(s, body, x + 0.14, y + 0.67, w - 0.28, h - 0.75, { size: opts.bs ?? 7.6, color: MUTED, lh: 1.25 });
  };

  card(L, 2.18, LW, 1.16, 'ICP', 'Pasig City Health Office', 'One champion, five pilot facilities, thirty barangays. Then 17 Metro Manila LGUs.');
  card(L, 3.44, LW, 1.14, 'Problem', 'Care is near. The right door is not.', 'Hours live in posts, services in memory, entrances in guesswork.');
  card(L, 4.68, LW, 1.05, 'Channels & partnerships', 'Referred, not advertised.', 'CHO champion, DOH networks, LGU leagues, peer-city referrals.');

  featurePanel(s, C, 2.18, CW, 2.4, { fill: '0A2B1C' });
  tag(s, 'Value proposition', C + 0.3, 2.34, CW - 0.6, { color: LIME });
  s.addText([
    { text: 'One verified record.', options: { color: INK, breakLine: true } },
    { text: 'Two calm surfaces.', options: { color: LIME } },
  ], {
    x: C + 0.24, y: 2.62, w: CW - 0.48, h: 0.78,
    fontFace: DISPLAY, fontSize: 17, bold: true, lineSpacingMultiple: 0.94,
    charSpacing: -0.9, align: 'center', margin: 0,
  });
  txt(s, 'The LGU verifies and publishes. The resident sees the same truth — console and phone.', C + 0.34, 3.52, CW - 0.68, 0.82, {
    size: 7.8, color: 'A9C8B6', lh: 1.35, align: 'center',
  });
  card(C, 4.68, CW, 1.05, 'Sales motion', 'Pilot to procurement.', '90-day pilot, defined metrics, annual license, renewal. Six to nine months per LGU.');

  card(R, 2.18, RW, 1.16, 'Offer', 'City Core', 'PHP 900,000 annual license\n+ PHP 300,000 implementation\nPasig pilot at 50% for year one.');
  card(R, 3.44, RW, 1.14, 'Positioning', 'Not another map.', 'The LGU’s own answer. No ads, no patient-data sale, 911 stays the call.');
  panel(s, R, 4.68, RW, 1.05, { fill: 'FFFFFF', fillTransparency: 97 });
  tag(s, 'Success metrics', R + 0.14, 4.8, RW - 0.28, { color: '8AA695' });
  const metrics = [['3', 'LGU deployments'], ['60', 'facilities published'], ['95%', 'records verified']];
  metrics.forEach(([v, l], i) => {
    art(s, v, R + 0.14, 5.0 + i * 0.235, 0.5, 0.2, { size: 10.5 });
    txt(s, l, R + 0.64, 5.0 + i * 0.235, 2.9, 0.18, { size: 6.6, color: '9EB7A8', valign: 'middle' });
  });

  panel(s, 0.62, 5.94, 12.09, 0.62, { fill: 'FFFFFF', fillTransparency: 97 });
  txt(s, 'BEACHHEAD', 0.78, 6.12, 0.9, 0.16, { size: 5.6, bold: true, color: FAINT, tracking: 1.2 });
  rule(s, 1.62, 6.04, 0.008, { color: LINE });
  s.addShape(P.ShapeType.rect, { x: 1.62, y: 6.06, w: 0.008, h: 0.34, fill: { color: LINE }, line: { color: LINE, transparency: 100 } });
  const steps = [
    ['Pasig City', 'Year 1 · 5 facilities', true],
    ['17 NCR LGUs', 'Year 2 · repeatable playbook', false],
    ['High-capacity LGUs', 'Year 3+ · nationwide', false],
  ];
  steps.forEach(([t, sub, now], i) => {
    const x = 1.82 + i * 3.65;
    txt(s, t, x, 6.03, 2.4, 0.18, { face: DISPLAY, size: 8.2, bold: true, color: now ? LIME : INK_2, tracking: -0.2 });
    txt(s, sub, x, 6.21, 2.5, 0.16, { size: 6.2, color: now ? 'A3BFae' : '789382' });
    if (i < 2) txt(s, '→', x + 2.95, 6.02, 0.25, 0.2, { size: 8, color: '4F6A59', align: 'center' });
  });

  s.addNotes('GTM is not a funnel diagram; it is a system. The record is the product, the CHO is the channel, and the pilot is the proof. Price at City Core: PHP 900,000 annual license plus PHP 300,000 implementation. The Pasig pilot is discounted 50% in year one to remove procurement friction. Success is three LGUs, 60 facilities, and 95% verified records in 12 months.');
}

/* ---------------------------------------------------------------- slide 3 · 8.2 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 3);
  header(s, '08.2', 'Build your Sales & Service Approach', 'From a cold visit\nto a renewal.', 'A six-to-nine-month public-sector motion, wrapped in a service model that keeps the record true.');

  const stages = [
    ['01', 'Lead', '6–9 months', 'CHO briefing · problem walkthrough · facility sample', 7.9],
    ['02', '90-day pilot', '5 facilities', 'Agree success metrics · publish first records · baseline', 7.28],
    ['03', 'Procurement', 'PHP 1.2M year one', 'City Core license · implementation · council approval', 6.66],
    ['04', 'Annual contract', 'PHP 1.2M ACV', 'Go-live · training · quarterly impact review', 6.04],
    ['05', 'Renewal', 'PHP 900k · 75% GM', 'Evidence of use · expansion to new facilities', 5.42],
  ];
  stages.forEach(([num, title, value, desc, width], i) => {
    const y = 2.02 + i * 0.79;
    const end = i === 4;
    s.addShape(P.ShapeType.roundRect, {
      x: 0.62, y, w: width, h: 0.71, rectRadius: 0.06,
      fill: { color: end ? '0C2B1C' : 'FFFFFF', transparency: end ? 0 : 95 },
      line: { color: end ? LIME : 'DFF5E6', transparency: end ? 76 : 87, width: 0.6 },
    });
    txt(s, num, 0.76, y + 0.1, 0.22, 0.16, { size: 5.6, bold: true, color: FAINT, tracking: 0.4 });
    txt(s, title, 0.98, y + 0.08, 2.0, 0.2, { face: DISPLAY, size: 9.2, bold: true, color: INK, tracking: -0.25 });
    txt(s, value, 2.9, y + 0.1, width - 2.4, 0.16, { size: 6.3, bold: true, color: LIME, align: 'right' });
    txt(s, desc, 0.98, y + 0.34, width - 0.5, 0.24, { size: 6.5, color: '8EA899' });
  });

  featurePanel(s, 8.78, 2.02, 3.93, 3.9);
  tag(s, 'Service model', 8.98, 2.16, 2.2, { color: '9DB7A7' });
  s.addText('Delight is\na maintained record.', {
    x: 8.98, y: 2.34, w: 3.3, h: 0.62,
    fontFace: DISPLAY, fontSize: 14.5, bold: true, color: INK,
    lineSpacingMultiple: 0.95, charSpacing: -0.7, margin: 0,
  });
  const loop = [
    ['01', 'Onboard', '2 weeks'],
    ['02', 'Verify', 'facility by facility'],
    ['03', 'Train', 'records team'],
    ['04', 'Support', '48-hour response'],
    ['05', 'Review', 'quarterly impact'],
    ['06', 'Expand', 'programmes + sites'],
  ];
  loop.forEach(([n, t, d], i) => {
    const y = 3.08 + i * 0.4;
    rule(s, 8.98, y + 0.34, 3.52, { color: 'DFF5E6', transparency: 90 });
    txt(s, n, 8.98, y + 0.08, 0.22, 0.16, { size: 5.4, bold: true, color: '5F7C6B' });
    txt(s, t, 9.26, y + 0.05, 1.1, 0.18, { size: 7.4, bold: true, color: 'E4F4E9' });
    txt(s, d, 10.4, y + 0.06, 2.05, 0.16, { size: 6.3, color: '8AA695', align: 'right' });
  });
  s.addShape(P.ShapeType.ellipse, { x: 9.0, y: 5.55, w: 0.05, h: 0.05, fill: { color: LIME }, line: { color: LIME, transparency: 100 } });
  txt(s, 'One named implementation lead per LGU.', 9.12, 5.48, 3.3, 0.2, { size: 6.4, color: 'B8D2C2' });

  panel(s, 0.62, 6.06, 12.09, 0.72, { fill: 'FFFFFF', fillTransparency: 97 });
  const metrics = [
    ['95%', 'published records verified'],
    ['90%', 'ER statuses fresher than 45 min'],
    ['2', 'assistance programmes per LGU'],
    ['4×', 'impact reviews per year'],
  ];
  metrics.forEach(([v, l], i) => {
    const x = 0.78 + i * 2.42;
    art(s, v, x, 6.16, 0.55, 0.32, { size: 14.5 });
    txt(s, l, x + 0.6, 6.12, 1.72, 0.38, { size: 6.4, color: '89A493', lh: 1.2, valign: 'middle' });
    if (i < 3) s.addShape(P.ShapeType.rect, { x: x + 2.32, y: 6.14, w: 0.008, h: 0.42, fill: { color: LINE }, line: { color: LINE, transparency: 100 } });
  });
  txt(s, 'DELIGHT METRIC', 10.46, 6.12, 1.4, 0.14, { size: 5.2, bold: true, color: FAINT, tracking: 1 });
  txt(s, 'Would the CHO refer the next city?', 10.46, 6.27, 2.1, 0.36, { face: DISPLAY, size: 7.6, bold: true, color: INK_2, tracking: -0.2 });

  s.addNotes('The sales motion mirrors public-sector reality. Start with a CHO briefing, not a demo. Convert to a 90-day pilot with five facilities and pre-agreed success metrics. Procurement follows evidence, not enthusiasm. Service is the moat: onboarding, verification, training, support, quarterly impact reviews, expansion. Our delight metric is simple: would the CHO refer the next city?');
}

/* ---------------------------------------------------------------- slide 4 · 8.3 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 4);
  header(s, '08.3', 'Build your Sales Pitch', 'The stakes.\nThe record. The ask.', 'A three-act pitch that makes the city the hero and the 90-day pilot the next step.');

  const x1 = 0.62, x2 = 4.71, x3 = 8.8;
  const W = 3.91, Y = 2.0, H = 3.94;

  panel(s, x1, Y, W, H);
  tag(s, 'Act I  ·  The stakes', x1 + 0.16, Y + 0.14, W - 0.32, { color: '8AA695' });
  txt(s, 'In an emergency, the nearest door is not always the right one.', x1 + 0.16, Y + 0.38, W - 0.32, 0.78, {
    face: DISPLAY, size: 13.5, bold: true, color: INK, lh: 1.06, tracking: -0.55,
  });
  const stakes = ['Hours live in Facebook posts.', 'Services live in memory.', 'The entrance is a guess.'];
  stakes.forEach((t, i) => {
    const yy = Y + 1.4 + i * 0.3;
    s.addShape(P.ShapeType.ellipse, { x: x1 + 0.17, y: yy + 0.06, w: 0.05, h: 0.05, fill: { color: AMBER }, line: { color: AMBER, transparency: 100 } });
    txt(s, t, x1 + 0.31, yy, W - 0.5, 0.2, { size: 7.6, color: 'A2BCAB' });
  });
  rule(s, x1 + 0.16, Y + H - 0.66, W - 0.32, { color: 'DFF5E6', transparency: 88 });
  txt(s, 'Uncertainty costs time.', x1 + 0.16, Y + H - 0.54, W - 0.32, 0.18, { face: DISPLAY, size: 8.4, bold: true, color: INK });
  txt(s, 'Time costs lives.', x1 + 0.16, Y + H - 0.35, W - 0.32, 0.18, { size: 7, color: '879F90' });

  featurePanel(s, x2, Y, W, H, { fill: '0C3322' });
  tag(s, 'Act II  ·  The record', x2 + 0.16, Y + 0.14, W - 0.32, { color: LIME });
  txt(s, 'The city’s answer, on every phone.', x2 + 0.16, Y + 0.38, W - 0.32, 0.6, {
    face: DISPLAY, size: 16, bold: true, color: INK, lh: 1.02, tracking: -0.7,
  });
  const benefits = [
    'LGU-owned truth', 'Entrance-level routing',
    'Offline saved pack', 'No ads, no data sale',
    '911 stays the call', 'DeepSearch both registries',
  ];
  benefits.forEach((t, i) => {
    const col = i % 2, row = Math.floor(i / 2);
    const bx = x2 + 0.16 + col * 1.8;
    const by = Y + 1.1 + row * 0.42;
    s.addShape(P.ShapeType.roundRect, {
      x: bx, y: by, w: 1.72, h: 0.34, rectRadius: 0.05,
      fill: { color: 'FFFFFF', transparency: 94 }, line: { color: 'FFFFFF', transparency: 92, width: 0.4 },
    });
    txt(s, '✓', bx + 0.07, by + 0.04, 0.16, 0.22, { size: 6.5, color: LIME, bold: true, valign: 'middle' });
    txt(s, t, bx + 0.21, by + 0.04, 1.44, 0.26, { size: 6.1, bold: true, color: 'D9ECDF', valign: 'middle', lh: 1.0 });
  });
  rule(s, x2 + 0.16, Y + H - 0.66, W - 0.32, { color: 'DFF5E6', transparency: 86 });
  txt(s, 'Boundary: a call shortcut, not dispatch or a tracked case.', x2 + 0.16, Y + H - 0.52, W - 0.32, 0.32, { size: 6.8, color: '97B3A2', lh: 1.3 });

  panel(s, x3, Y, W, H);
  tag(s, 'Act III  ·  The ask', x3 + 0.16, Y + 0.14, W - 0.32, { color: '8AA695' });
  s.addText([
    { text: '90', options: { color: LIME, fontSize: 42 } },
    { text: '  days', options: { color: '8FAE9B', fontSize: 6.5 } },
  ], {
    x: x3 + 0.14, y: Y + 0.38, w: 2.0, h: 0.7,
    fontFace: DISPLAY, bold: true, charSpacing: -1.8, margin: 0, valign: 'middle',
  });
  txt(s, 'Five facilities. One proof.', x3 + 0.16, Y + 1.08, W - 0.32, 0.26, { face: DISPLAY, size: 10.4, bold: true, color: INK, tracking: -0.4 });
  const ask = [
    'Pasig CHO names five facilities',
    'We publish and verify in 30 days',
    'We measure use for 60 days',
    'Go / no-go for annual contract',
  ];
  ask.forEach((t, i) => {
    const yy = Y + 1.44 + i * 0.32;
    s.addShape(P.ShapeType.ellipse, { x: x3 + 0.17, y: yy + 0.025, w: 0.14, h: 0.14, fill: { color: LIME, transparency: 88 }, line: { color: LIME, transparency: 100 } });
    txt(s, String(i + 1), x3 + 0.17, yy + 0.025, 0.14, 0.14, { size: 4.4, bold: true, color: LIME, align: 'center', valign: 'middle' });
    txt(s, t, x3 + 0.4, yy, W - 0.56, 0.26, { size: 6.9, color: 'A5BFAE', lh: 1.15 });
  });
  s.addShape(P.ShapeType.roundRect, {
    x: x3 + 0.16, y: Y + H - 0.56, w: W - 0.32, h: 0.38, rectRadius: 0.06,
    fill: { color: LIME }, line: { color: LIME, transparency: 100 },
  });
  txt(s, 'Start the Pasig pilot', x3 + 0.16, Y + H - 0.56, W - 0.32, 0.38, { face: DISPLAY, size: 7.8, bold: true, color: '0B2416', align: 'center', valign: 'middle' });

  panel(s, 0.62, 6.08, 12.09, 0.66, { fill: 'FFFFFF', fillTransparency: 97 });
  tag(s, '30-second pitch', 0.78, 6.18, 1.5, { color: '8FA999' });
  txt(s, '“In an emergency, people don’t need another map. They need the city’s answer: which facility is open, what it can treat, and which entrance to use. EmergenC is that answer — one verified record, two calm surfaces, owned by the LGU. Give us 90 days and five facilities in Pasig, and we will prove it.”', 2.48, 6.16, 10.02, 0.5, {
    face: DISPLAY, size: 6.9, color: 'C9DDCF', lh: 1.32, tracking: -0.05,
  });

  s.addNotes('The 90-second version adds three beats. One: the citizen app works offline and routes to the entrance, not just the building. Two: the LGU console lets the City Health Office verify, publish, and correct records, including DeepSearch across facilities and assistance. Three: the business model is a City Core license plus implementation, with a discounted Pasig pilot that converts on evidence. Close on the ask: 90 days, five facilities, agreed metrics, then a go/no-go for the annual contract.');
}

/* ---------------------------------------------------------------- slide 5 · 9.1 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 5);
  header(s, '09.1', 'Document your Financial Planning Assumptions', 'Every peso\nis an assumption.', 'A twelve-month plan built bottom-up from a lean five-person team and three LGU deployments.');

  txt(s, 'YEAR 1 OPERATING COSTS', 0.64, 1.96, 3.0, 0.16, { size: 5.8, bold: true, color: FAINT, tracking: 1.3 });
  txt(s, 'PHP 4,350,000', 6.3, 1.94, 2.3, 0.2, { face: DISPLAY, size: 8.4, bold: true, color: LIME, align: 'right', tracking: -0.3 });

  const rows = [
    [{ text: 'Cost line' }, { text: 'Assumption' }, { text: 'PHP', align: 'right' }, { text: 'Share', align: 'right' }],
    ['People', '4 full-time, 1 part-time clinical, design/QA contract', { text: '3,060,000', align: 'right', color: INK }, { text: '70%', align: 'right' }],
    ['Cloud, maps, SMS/OTP', '3 LGUs, 15k users, monitoring', { text: '360,000', align: 'right', color: INK }, { text: '8%', align: 'right' }],
    ['Security, privacy, legal', 'DPIA, counsel, insurance', { text: '180,000', align: 'right', color: INK }, { text: '4%', align: 'right' }],
    ['Field validation', 'Travel, onboarding, facility visits', { text: '240,000', align: 'right', color: INK }, { text: '6%', align: 'right' }],
    ['Sales & marketing', 'Events, collateral, LGU outreach', { text: '180,000', align: 'right', color: INK }, { text: '4%', align: 'right' }],
    ['Admin & tools', 'Accounting, software, bank', { text: '120,000', align: 'right', color: INK }, { text: '3%', align: 'right' }],
    ['Contingency', 'Scope and collection buffer', { text: '210,000', align: 'right', color: INK }, { text: '5%', align: 'right' }],
    [{ text: 'Total', bold: true, color: INK }, { text: '12-month operating plan', size: 6.6 }, { text: '4,350,000', bold: true, align: 'right', color: LIME }, { text: '100%', bold: true, align: 'right', color: LIME }],
  ];
  table(s, rows, 0.64, 2.16, 7.96, [1.88, 3.46, 1.72, 0.9], {
    fontSize: 7.6, headerH: 0.3, rowH: 0.37, headerFill: '0B2115', bodyFill: '081A11', altFill: '0A1D13',
  });
  bar(s, 0.64, 5.72, 7.96, 0.06, 0.7, { color: LIME });
  txt(s, 'Illustrative planning assumptions. No contracts signed, no audited figures, no confirmed grants.', 0.64, 5.9, 7.4, 0.34, { size: 6.2, color: '6F8B7A', lh: 1.35 });

  const cardY = 2.0;
  panel(s, 8.82, cardY, 3.9, 2.12, { fill: 'FFFFFF', fillTransparency: 96 });
  tag(s, 'Pricing', 8.98, cardY + 0.14, 2.0, { color: '8FA999' });
  const pricing = [
    ['City Core license', '900,000'],
    ['Implementation', '300,000'],
    ['Larger LGU tier', '1,800,000'],
    ['Pasig pilot, year one', '600,000'],
    ['Renewal ACV', '900,000'],
  ];
  pricing.forEach(([l, v], i) => {
    const yy = cardY + 0.42 + i * 0.3;
    txt(s, l, 8.98, yy, 1.9, 0.16, { size: 7.1, color: '92AC9B', valign: 'middle' });
    txt(s, v, 11.2, yy, 1.34, 0.16, { face: DISPLAY, size: 7.4, bold: true, color: INK, align: 'right', valign: 'middle', tracking: -0.15 });
    rule(s, 8.98, yy + 0.24, 3.56, { color: 'DFF5E6', transparency: 91 });
  });

  panel(s, 8.82, 4.26, 3.9, 1.92, { fill: 'FFFFFF', fillTransparency: 96 });
  tag(s, 'Sales assumptions', 8.98, 4.4, 2.4, { color: '8FA999' });
  const sales = [
    ['Contracts in year one', '3 LGUs'],
    ['Sales cycle', '6–9 months'],
    ['Collections', 'Quarterly, in arrears'],
    ['Year 1 revenue', '2,400,000'],
    ['Funding', '2,500,000'],
  ];
  sales.forEach(([l, v], i) => {
    const yy = 4.68 + i * 0.28;
    txt(s, l, 8.98, yy, 1.85, 0.15, { size: 7.1, color: '92AC9B', valign: 'middle' });
    txt(s, v, 10.8, yy, 1.74, 0.15, { face: DISPLAY, size: 7.4, bold: true, color: INK, align: 'right', valign: 'middle', tracking: -0.15 });
    rule(s, 8.98, yy + 0.22, 3.56, { color: 'DFF5E6', transparency: 91 });
  });
  txt(s, 'Pilot discount is 50% in year one. Collections lag revenue; the raise lands in Q1.', 8.98, 6.32, 3.6, 0.36, { size: 6.1, color: '6F8B7A', lh: 1.35 });

  s.addNotes('Every number here is an assumption, not a result. Costs are bottom-up: 70% people, then cloud, security, field validation, sales, admin, and a 210,000 contingency. Revenue assumes three LGU deployments: Pasig at a 50% pilot discount, a second LGU at full City Core, and a third at pilot pricing. Collections are quarterly in arrears, so cash lags revenue. The 2.5 million peso grant or pre-seed lands in Q1.');
}

/* ---------------------------------------------------------------- slide 6 · 9.2 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 6);
  header(s, '09.2', 'Review Your Financial Projections', 'The year the model\nproves itself.', 'Three deployments, PHP 2.4M revenue, PHP 1.95M planned burn, PHP 550k ending buffer.');

  panel(s, 0.62, 2.0, 7.12, 4.2, { fill: 'FFFFFF', fillTransparency: 96 });
  txt(s, 'REVENUE VS OPERATING COSTS', 0.82, 2.14, 3.6, 0.16, { size: 5.7, bold: true, color: FAINT, tracking: 1.2 });
  txt(s, 'PHP, quarterly', 5.8, 2.14, 1.72, 0.16, { size: 5.7, color: '607B6A', align: 'right' });

  s.addChart(P.ChartType.bar, [
    { name: 'Revenue', labels: ['Q1', 'Q2', 'Q3', 'Q4'], values: [0, 600000, 1200000, 600000] },
    { name: 'Operating costs', labels: ['Q1', 'Q2', 'Q3', 'Q4'], values: [1050000, 1080000, 1100000, 1120000] },
  ], {
    x: 0.78, y: 2.36, w: 6.8, h: 3.24,
    barDir: 'col',
    barGapWidthPct: 75,
    chartColors: [LIME, '245B3F'],
    showLegend: true, legendPos: 't', legendFontFace: BODY, legendFontSize: 6.6, legendColor: MUTED,
    catAxisLabelColor: MUTED, catAxisLabelFontFace: BODY, catAxisLabelFontSize: 6.8,
    catAxisLineShow: false,
    valAxisLabelColor: FAINT, valAxisLabelFontFace: BODY, valAxisLabelFontSize: 5.8,
    valAxisLineShow: false,
    valGridLine: { color: '173326', style: 'solid', size: 0.5 },
    valAxisMaxVal: 1300000, valAxisMinVal: 0, valAxisMajorUnit: 260000,
    showValue: false,
    border: { color: '0F2A1C' },
    showTitle: false,
  });

  rule(s, 0.82, 5.7, 6.72, { color: 'DFF5E6', transparency: 90 });
  s.addShape(P.ShapeType.ellipse, { x: 0.84, y: 5.82, w: 0.055, h: 0.055, fill: { color: LIME }, line: { color: LIME, transparency: 100 } });
  txt(s, 'Break-even at 6–7 City Core contracts, around months 18–24.', 0.98, 5.76, 6.3, 0.22, { size: 7.1, color: '93AC9C' });

  panel(s, 7.94, 2.0, 4.77, 4.2, { fill: 'FFFFFF', fillTransparency: 96 });
  txt(s, 'THE PLAN', 8.12, 2.14, 2.0, 0.16, { size: 5.7, bold: true, color: FAINT, tracking: 1.2 });
  txt(s, 'PHP 550k ending cash', 9.6, 2.12, 2.95, 0.18, { size: 6.4, bold: true, color: LIME, align: 'right' });

  const qRows = [
    [{ text: '' }, { text: 'Revenue', align: 'right' }, { text: 'Costs', align: 'right' }, { text: 'Net', align: 'right' }, { text: 'Cash', align: 'right' }],
    [{ text: [{ text: 'Q1', options: { bold: true, color: INK, fontSize: 8, breakLine: true } }, { text: 'Build + raise', options: { color: FAINT, fontSize: 5.8 } }] }, { text: '0', align: 'right' }, { text: '1,050,000', align: 'right' }, { text: '(1,050,000)', align: 'right', color: RED }, { text: '1,450,000', align: 'right' }],
    [{ text: [{ text: 'Q2', options: { bold: true, color: INK, fontSize: 8, breakLine: true } }, { text: 'Pasig pilot', options: { color: FAINT, fontSize: 5.8 } }] }, { text: '600,000', align: 'right' }, { text: '1,080,000', align: 'right' }, { text: '(480,000)', align: 'right', color: RED }, { text: '970,000', align: 'right' }],
    [{ text: [{ text: 'Q3', options: { bold: true, color: INK, fontSize: 8, breakLine: true } }, { text: 'Second LGU', options: { color: FAINT, fontSize: 5.8 } }] }, { text: '1,200,000', align: 'right' }, { text: '1,100,000', align: 'right' }, { text: '100,000', align: 'right', color: LIME }, { text: '1,070,000', align: 'right' }],
    [{ text: [{ text: 'Q4', options: { bold: true, color: INK, fontSize: 8, breakLine: true } }, { text: 'Third LGU', options: { color: FAINT, fontSize: 5.8 } }] }, { text: '600,000', align: 'right' }, { text: '1,120,000', align: 'right' }, { text: '(520,000)', align: 'right', color: RED }, { text: '550,000', align: 'right' }],
    [{ text: 'FY', bold: true, color: INK }, { text: '2,400,000', align: 'right', bold: true, color: INK }, { text: '4,350,000', align: 'right', bold: true, color: INK }, { text: '(1,950,000)', align: 'right', bold: true, color: RED }, { text: '550,000', align: 'right', bold: true, color: LIME }],
  ];
  table(s, qRows, 8.12, 2.42, 4.4, [1.02, 0.92, 0.92, 0.84, 0.7], {
    fontSize: 6.9, headerH: 0.28, rowH: 0.4, headerFill: '0B2115', bodyFill: '081A11', altFill: '0A1D13',
  });
  rule(s, 8.12, 5.02, 4.4, { color: 'DFF5E6', transparency: 90 });
  txt(s, 'Funding inflow', 8.12, 5.14, 1.8, 0.16, { size: 6.4, color: FAINT });
  txt(s, 'PHP 2,500,000 in Q1', 9.2, 5.14, 3.3, 0.16, { size: 6.6, bold: true, color: INK_2, align: 'right' });
  txt(s, 'Upside', 8.12, 5.42, 1.2, 0.16, { size: 6.4, color: FAINT });
  txt(s, 'A fourth LGU is upside, not plan', 9.2, 5.42, 3.3, 0.16, { size: 6.6, bold: true, color: INK_2, align: 'right' });
  txt(s, 'Pasig goes live in Q2. Full City Core contract lands in Q3.', 8.12, 5.78, 4.34, 0.3, { size: 6.1, color: '6F8B7A', lh: 1.35 });

  const stripY = 6.34;
  const strip = [
    ['Revenue', 'PHP 2.4M'],
    ['Net burn', 'PHP 1.95M'],
    ['Ending cash', 'PHP 550k'],
    ['Feasibility', 'Lean enough to pilot, too thin to coast'],
  ];
  strip.forEach(([l, v], i) => {
    const x = 0.62 + i * 3.0225;
    panel(s, x, stripY, 3.0225 - 0.02, 0.58, { fill: i === 3 ? '0A2B1C' : 'FFFFFF', fillTransparency: i === 3 ? 0 : 97, line: i === 3 ? LIME : 'DFF5E6', lineTransparency: i === 3 ? 80 : 88 });
    txt(s, l.toUpperCase(), x + 0.14, stripY + 0.1, 1.2, 0.14, { size: 5.2, bold: true, color: FAINT, tracking: 1 });
    txt(s, v, x + 0.14, stripY + 0.25, 2.7, 0.24, { face: DISPLAY, size: i === 3 ? 6.5 : 9.2, bold: true, color: i === 3 ? 'C7E5D1' : (i === 2 ? LIME : INK), tracking: -0.2 });
  });

  s.addNotes('The plan is quarterly. Q1 carries the raise and most of the build. Pasig goes live in Q2 at pilot pricing, so revenue is only 600,000. Q3 adds a full City Core contract and turns a small quarterly profit. Q4 adds the third LGU, but costs still exceed revenue, so the year ends at a 1.95 million peso burn with about 550,000 pesos of buffer. Break-even needs six to seven City Core contracts, roughly months 18 to 24.');
}

/* ---------------------------------------------------------------- slide 7 · 9.3 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 7);
  header(s, '09.3', 'Analyze Your Financial Health', 'Thin, deliberate,\nand fundable.', 'A 75% gross margin and a three-month payback — but Year 1 depends on three clients and one raise.');

  const healthMetrics = [
    ['Gross margin', '75%', 'target'],
    ['Avg monthly burn', '162.5k', 'PHP'],
    ['Runway on raise', '≈15', 'months'],
    ['CAC per LGU', '180k', 'PHP'],
    ['Payback', '<3', 'months'],
    ['Renewal ACV', '900k', 'PHP'],
  ];
  healthMetrics.forEach(([l, v, u], i) => {
    const x = 0.62 + i * 2.015;
    s.addShape(P.ShapeType.rect, {
      x, y: 2.0, w: 2.015 - 0.02, h: 0.78,
      fill: { color: i === 2 || i === 4 ? '0C2317' : '08190F' },
      line: { color: LINE, width: 0.5 },
    });
    txt(s, l.toUpperCase(), x + 0.12, 2.09, 1.76, 0.15, { size: 5.2, bold: true, color: '829D8C', tracking: 0.7 });
    s.addText([
      { text: v, options: { color: i === 2 || i === 4 ? INK : LIME, fontSize: 17, bold: true } },
      { text: `  ${u}`, options: { color: FAINT, fontSize: 5.8 } },
    ], {
      x: x + 0.12, y: 2.28, w: 1.8, h: 0.4,
      fontFace: DISPLAY, charSpacing: -0.9, margin: 0, valign: 'middle',
    });
  });

  const py = 2.96, ph = 2.78;
  panel(s, 0.62, py, 4.26, ph, { fill: 'FFFFFF', fillTransparency: 96 });
  tag(s, 'Use of the PHP 2.5M', 0.78, py + 0.14, 2.4, { color: '8FA999' });
  txt(s, '100%', 4.1, py + 0.12, 0.6, 0.18, { size: 6.4, bold: true, color: LIME, align: 'right' });
  const funds = [
    ['People', 60],
    ['Field + onboarding', 18],
    ['Cloud + security', 10],
    ['Sales + marketing', 7],
    ['Contingency', 5],
  ];
  funds.forEach(([l, v], i) => {
    const yy = py + 0.46 + i * 0.37;
    txt(s, l, 0.78, yy, 1.24, 0.16, { size: 6.8, color: '9DB6A6', valign: 'middle' });
    bar(s, 2.05, yy + 0.06, 2.1, 0.05, v / 100, { color: LIME });
    txt(s, `${v}%`, 4.2, yy, 0.5, 0.16, { size: 6.6, bold: true, color: INK_2, align: 'right', valign: 'middle' });
  });
  rule(s, 0.78, py + 2.1, 3.92, { color: 'DFF5E6', transparency: 90 });
  txt(s, 'Implied buffer before tax', 0.78, py + 2.2, 2.2, 0.18, { size: 6.3, color: '7D9787' });
  txt(s, 'PHP 550,000', 3.2, py + 2.16, 1.5, 0.22, { face: DISPLAY, size: 8.2, bold: true, color: LIME, align: 'right' });

  panel(s, 5.02, py, 3.86, ph, { fill: 'FFFFFF', fillTransparency: 96 });
  tag(s, 'What must be true', 5.18, py + 0.14, 2.4, { color: '8FA999' });
  const truths = [
    ['01', 'Three LGUs signed by Q4.', 'Pasig plus two repeatable deployments.'],
    ['02', 'Two renewals at PHP 900k.', 'Evidence, not goodwill.'],
    ['03', 'Verification under two officer-hours', 'per facility per month.'],
    ['04', 'Implementation stays under three weeks.', 'No custom forks.'],
  ];
  truths.forEach(([n, b, s2], i) => {
    const yy = py + 0.48 + i * 0.55;
    txt(s, n, 5.18, yy + 0.02, 0.22, 0.16, { size: 5.4, bold: true, color: LIME });
    txt(s, b, 5.46, yy, 3.2, 0.19, { size: 7.3, bold: true, color: INK, lh: 1.1 });
    txt(s, s2, 5.46, yy + 0.19, 3.2, 0.18, { size: 6.2, color: '91AB9A' });
  });

  panel(s, 9.02, py, 3.69, ph, { fill: 'FFFFFF', fillTransparency: 96 });
  tag(s, 'Risks we name', 9.18, py + 0.14, 2.4, { color: '8FA999' });
  const risks = [
    ['Concentration', 'Top client is 50% of Year 1 revenue.'],
    ['Grant dependency', 'The raise covers 104% of Year 1 revenue.'],
    ['Cycle', 'Every quarter of delay pushes break-even one quarter.'],
  ];
  risks.forEach(([t, d], i) => {
    const yy = py + 0.46 + i * 0.72;
    chip(s, t.toUpperCase(), 9.18, yy, 1.08, 0.2, {
      fill: AMBER, fillTransparency: 91, line: AMBER, lineTransparency: 80, color: AMBER, size: 4.9,
    });
    txt(s, d, 9.18, yy + 0.25, 3.3, 0.32, { size: 6.6, color: '91AB9A', lh: 1.25 });
    if (i < 2) rule(s, 9.18, yy + 0.62, 3.36, { color: 'DFF5E6', transparency: 92 });
  });

  panel(s, 0.62, 5.94, 12.09, 0.66, { fill: '0A2B1C', fillTransparency: 0, line: LIME, lineTransparency: 80 });
  txt(s, 'VERDICT', 0.8, 6.12, 0.8, 0.16, { size: 5.6, bold: true, color: LIME, tracking: 1.2 });
  s.addText([
    { text: 'Fundable for a pilot. Not yet financeable for scale. ', options: { color: INK, bold: true } },
    { text: 'The raise buys evidence; renewals buy the company.', options: { color: 'A9C2B2' } },
  ], {
    x: 1.65, y: 6.06, w: 10.85, h: 0.38,
    fontFace: BODY, fontSize: 8.2, valign: 'middle', margin: 0,
  });

  s.addNotes('Financial health is mixed by design. Gross margin is strong at 75%, CAC is 180,000 per LGU, and payback lands under three months after contract. But Year 1 is concentrated: the top client is half of revenue, and the 2.5 million peso raise is slightly larger than total revenue. Runway is about 15 months at the planned burn. The verdict: fundable for a pilot, not yet financeable for scale. Renewals are the proof that changes the story.');
}

/* ---------------------------------------------------------------- slide 8 · 10.1 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 8);
  header(s, '10.1', 'Team Member Profiles', 'Five roles.\nOne accountable city.', 'A lean team with clear ownership — and three gaps to close before the Pasig pilot.');

  const teamRows = [
    [{ text: 'Role' }, { text: 'Owns' }, { text: 'Proof of capability' }, { text: 'Gap to close' }],
    [
      { text: [{ text: 'Founder & CEO', options: { bold: true, color: INK, fontSize: 8.2, breakLine: true } }, { text: '[Name TBD]', options: { color: LIME, fontSize: 6.4 } }] },
      'Product direction, LGU partnerships, fundraising',
      'Civic product discovery with the City Health Office; prototype shipped',
      { text: 'No signed LGU contract yet', color: 'C2A78A' },
    ],
    [
      { text: [{ text: 'Co-founder & CTO', options: { bold: true, color: INK, fontSize: 8.2, breakLine: true } }, { text: '[Name TBD]', options: { color: LIME, fontSize: 6.4 } }] },
      'Flutter app, web console, offline architecture, security',
      'Dual-surface prototype runs offline; same record on both surfaces',
      { text: 'Production hardening and penetration test', color: 'C2A78A' },
    ],
    [
      { text: [{ text: 'Implementation & Health Ops Lead', options: { bold: true, color: INK, fontSize: 8.2, breakLine: true } }, { text: '[Name TBD]', options: { color: LIME, fontSize: 6.4 } }] },
      'LGU onboarding, verification workflows, training',
      'Mapped the facility verification and publishing workflow end to end',
      { text: 'Not yet full-time; hire before pilot', color: 'C2A78A' },
    ],
    [
      { text: [{ text: 'Growth & Partnerships Lead', options: { bold: true, color: INK, fontSize: 8.2, breakLine: true } }, { text: '[Name TBD]', options: { color: LIME, fontSize: 6.4 } }] },
      'LGU sales, procurement, pilot expansion',
      'Public-sector relationships across Metro Manila',
      { text: 'Procurement track record to prove', color: 'C2A78A' },
    ],
    [
      { text: [{ text: 'Clinical Advisor', options: { bold: true, color: INK, fontSize: 8.2, breakLine: true } }, { text: '[Name TBD]', options: { color: LIME, fontSize: 6.4 } }] },
      'Emergency medicine, CPR protocol, verification standards',
      'ER and prehospital practice; clinical review of guidance',
      { text: 'Part-time; advisory agreement pending', color: 'C2A78A' },
    ],
  ];
  table(s, teamRows, 0.62, 2.0, 10.06, [2.0, 2.35, 3.16, 2.55], {
    fontSize: 7.2, headerH: 0.3, rowH: 0.7, headerFill: '0B2115', bodyFill: '081A11', altFill: '0A1D13',
  });

  const sx = 10.82, sw = 1.89;
  const stat = (y, v, l) => {
    panel(s, sx, y, sw, 0.44, { fill: 'FFFFFF', fillTransparency: 97 });
    art(s, v, sx + 0.12, y + 0.06, 0.7, 0.3, { size: 12.5 });
    txt(s, l, sx + 0.72, y + 0.05, 1.05, 0.34, { size: 5.8, color: '8DA797', align: 'right', lh: 1.15, valign: 'middle' });
  };
  stat(2.0, '5', 'roles in the core team');
  stat(2.5, '4', 'full-time equivalents');
  stat(3.0, '70%', 'of costs are people');

  panel(s, sx, 3.62, sw, 1.12, { fill: AMBER, fillTransparency: 95, line: AMBER, lineTransparency: 82 });
  tag(s, 'Hiring gap', sx + 0.12, 3.72, sw - 0.24, { color: AMBER });
  txt(s, 'Full-time implementation lead and a signed clinical advisor before Pasig go-live.', sx + 0.12, 3.94, sw - 0.24, 0.72, { size: 6.1, color: 'C9B191', lh: 1.35 });

  panel(s, sx, 4.9, sw, 1.02, { fill: 'FFFFFF', fillTransparency: 97 });
  tag(s, 'Advisory bench', sx + 0.12, 5.0, sw - 0.24, { color: '8FA999' });
  txt(s, 'Public health, B2G sales, privacy, impact finance — slide 12.', sx + 0.12, 5.2, sw - 0.24, 0.62, { size: 6.1, color: '91AB9A', lh: 1.35 });

  s.addNotes('We are deliberately small. The CEO owns the city relationship, the CTO owns the dual-surface build, the implementation lead owns verification and training, growth owns procurement, and the clinical advisor owns the medical standard. The honest gaps: the implementation lead is not yet full-time, the clinical advisor is not yet under agreement, and we do not have a signed LGU contract. Those are the three hires or commitments to close before the pilot.');
}

/* ---------------------------------------------------------------- slide 9 · 11.1 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 9);
  header(s, '11.1', 'Venture Viability Assessment & Analysis', 'Urgent problem.\nUnproven machine.', 'Strong problem–solution fit; the risk sits in public-sector sales and verification at scale.');

  /* left · viability score */
  panel(s, 0.62, 1.96, 3.62, 4.96, { fill: 'FFFFFF', fillTransparency: 96 });
  tag(s, 'Viability score', 0.8, 2.1, 2.8, { color: '8FA999' });
  s.addChart(P.ChartType.doughnut, [
    { name: 'Viability', labels: ['Score', 'Gap'], values: [67, 33] },
  ], {
    x: 0.8, y: 2.2, w: 1.72, h: 1.72,
    holeSize: 66,
    chartColors: [LIME, '163326'],
    dataBorder: { color: '0A1D13', pt: 1.5 },
    showLegend: false,
    showValue: false,
    showPercent: false,
    firstSliceAng: 0,
  });
  art(s, '67', 1.12, 2.63, 1.08, 0.52, { size: 26, align: 'center' });
  txt(s, '/ 100', 1.12, 3.15, 1.08, 0.16, { size: 6.2, color: FAINT, align: 'center', tracking: 0.3 });
  txt(s, 'Viability score', 2.62, 2.5, 1.46, 0.36, {
    face: DISPLAY, size: 9.4, bold: true, color: INK, tracking: -0.3, lh: 1.0,
  });
  txt(s, 'Problem-led, pilot-ready,\nproof-thin.', 2.62, 2.94, 1.46, 0.72, {
    size: 6.8, color: 'A5BFAE', lh: 1.3,
  });

  const scores = [
    ['Problem urgency', 9],
    ['Product readiness', 7],
    ['GTM feasibility', 6],
    ['Financial viability', 5],
    ['Team fit', 7],
    ['Regulatory readiness', 6],
  ];
  scores.forEach(([label, value], i) => {
    const y = 4.02 + i * 0.32;
    const c = value >= 7 ? LIME : value === 6 ? LIME_DIM : AMBER;
    txt(s, label, 0.8, y, 2.6, 0.16, { size: 6.5, color: '9DB6A6', valign: 'middle' });
    txt(s, String(value), 3.52, y, 0.52, 0.16, {
      face: DISPLAY, size: 7.2, bold: true, color: c, align: 'right', valign: 'middle', tracking: -0.15,
    });
    bar(s, 0.8, y + 0.185, 3.22, 0.045, value / 10, { color: c });
  });
  rule(s, 0.8, 6.28, 3.24, { color: 'DFF5E6', transparency: 90 });
  txt(s, 'Weighted self-assessment, not an external audit.', 0.8, 6.4, 3.22, 0.3, {
    size: 6.1, color: '6F8B7A', lh: 1.35,
  });

  /* right · SWOT */
  const swot = [
    { x: 4.42, y: 1.96, label: 'S · Strengths', color: LIME, items: [
      'LGU-owned truth, not a scraper',
      'Working dual-surface prototype',
      'Offline + entrance-level routing',
    ] },
    { x: 8.63, y: 1.96, label: 'W · Weaknesses', color: AMBER, items: [
      'No signed pilot or contract',
      'Manual verification burden',
      'Single-city evidence',
    ] },
    { x: 4.42, y: 3.44, label: 'O · Opportunities', color: LIME_DIM, items: [
      '17 Metro Manila LGUs',
      'DOH digital health push',
      'Assistance registries are fragmented',
    ] },
    { x: 8.63, y: 3.44, label: 'T · Threats', color: RED, items: [
      '6–9 month procurement cycles',
      'Privacy compliance load',
      'Maps and hospital directories',
    ] },
  ];
  swot.forEach((q) => {
    panel(s, q.x, q.y, 4.08, 1.38, { fill: 'FFFFFF', fillTransparency: 96 });
    s.addShape(P.ShapeType.rect, {
      x: q.x, y: q.y + 0.02, w: 0.032, h: 1.34,
      fill: { color: q.color, transparency: 25 }, line: { color: q.color, transparency: 100 },
    });
    tag(s, q.label, q.x + 0.16, q.y + 0.12, 3.2, { color: q.color, size: 5.9 });
    q.items.forEach((item, i) => {
      const yy = q.y + 0.38 + i * 0.29;
      s.addShape(P.ShapeType.ellipse, {
        x: q.x + 0.17, y: yy + 0.06, w: 0.045, h: 0.045,
        fill: { color: q.color, transparency: 20 }, line: { color: q.color, transparency: 100 },
      });
      txt(s, item, q.x + 0.29, yy, 3.64, 0.22, { size: 6.6, color: 'AAC3B3', valign: 'middle' });
    });
  });

  /* bottom-right · mitigations */
  featurePanel(s, 4.42, 5.0, 8.29, 1.94, { fill: '0A2B1C' });
  tag(s, 'Top three mitigations', 4.6, 5.12, 4.0, { color: LIME });
  const fixes = [
    ['01', 'Sign before build', 'Convert the Pasig MOU before build: facility list and success metrics signed first.'],
    ['02', 'Cap the manual load', 'Checklist plus SLA: two officer-hours per facility, per month, no exceptions.'],
    ['03', 'Start the DPIA in Q1', 'Data-sharing agreement in place before any live record.'],
  ];
  fixes.forEach(([n, t, b], i) => {
    const x = 4.6 + i * 2.67;
    s.addShape(P.ShapeType.roundRect, {
      x, y: 5.38, w: 2.56, h: 1.34, rectRadius: 0.06,
      fill: { color: 'FFFFFF', transparency: 96 }, line: { color: 'FFFFFF', transparency: 92, width: 0.4 },
    });
    txt(s, n, x + 0.14, 5.49, 0.26, 0.16, { size: 5.4, bold: true, color: LIME, tracking: 0.4 });
    txt(s, t, x + 0.14, 5.66, 2.28, 0.2, { face: DISPLAY, size: 8.2, bold: true, color: INK, tracking: -0.3 });
    txt(s, b, x + 0.14, 5.9, 2.28, 0.74, { size: 6.4, color: '9FBAAA', lh: 1.3 });
  });

  s.addNotes('The score is honest, not flattering: 67 out of 100. Problem urgency is a 9 because the failure is observed and specific. Product readiness is a 7 because the dual-surface prototype works. GTM feasibility is a 6, financial viability a 5, team fit a 7, regulatory readiness a 6. The SWOT names the real risks: no signed pilot, manual verification, single-city evidence, six-to-nine-month procurement, and privacy load. The three mitigations are sign the Pasig MOU before build, cap verification at two officer-hours per facility per month, and start the DPIA in Q1 before any live record.');
}

/* ---------------------------------------------------------------- slide 10 · 11.2 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 10);
  header(s, '11.2', 'Next Steps and Resources Needed', 'Twelve months,\nfour proofs.', 'Each quarter closes one risk: product, pilot, repeatability, renewal.');

  const quarters = [
    { q: 'Q1', theme: 'Harden', items: ['Privacy impact assessment', 'Offline pack + security fixes', 'Pasig MOU and facility list'], proof: 'Ready to deploy.' },
    { q: 'Q2', theme: 'Prove', items: ['Pasig pilot live, 5 facilities', 'Usage and trust baseline', 'Two assistance programmes'], proof: 'Citizens use it.' },
    { q: 'Q3', theme: 'Repeat', items: ['Second LGU deployment', 'DeepSearch in both registries', 'Implementation playbook'], proof: 'It is repeatable.' },
    { q: 'Q4', theme: 'Compound', items: ['Third LGU deployment', 'Renewal evidence + LOIs', 'Seed-ready metrics pack'], proof: 'The model renews.' },
  ];

  /* timeline */
  rule(s, 0.64, 2.42, 7.72, { color: 'DFF5E6', transparency: 78 });
  quarters.forEach((q, i) => {
    const x = 0.62 + i * 1.95;
    art(s, q.q, x, 1.96, 0.47, 0.24, { size: 12.5 });
    txt(s, q.theme, x + 0.5, 2.01, 1.3, 0.2, {
      face: DISPLAY, size: 8.6, bold: true, color: INK, tracking: -0.25,
    });
    s.addShape(P.ShapeType.ellipse, {
      x: x + 0.86, y: 2.375, w: 0.09, h: 0.09,
      fill: { color: LIME }, line: { color: BG, width: 1.4 },
    });

    panel(s, x, 2.56, 1.85, 3.16, { fill: 'FFFFFF', fillTransparency: 96 });
    q.items.forEach((item, j) => {
      const yy = 2.76 + j * 0.72;
      txt(s, `0${j + 1}`, x + 0.13, yy + 0.01, 0.22, 0.14, { size: 5.0, bold: true, color: FAINT, tracking: 0.3 });
      txt(s, item, x + 0.13, yy + 0.16, 1.6, 0.42, { size: 6.2, color: 'A5BFAE', lh: 1.25 });
      if (j < 2) rule(s, x + 0.13, yy + 0.62, 1.59, { color: 'DFF5E6', transparency: 93 });
    });
    rule(s, x + 0.13, 4.78, 1.59, { color: 'DFF5E6', transparency: 88 });
    tag(s, 'Proof', x + 0.13, 4.87, 1.4, { color: '6F8B7A', size: 4.9 });
    txt(s, q.proof, x + 0.13, 5.03, 1.6, 0.46, {
      face: DISPLAY, size: 8.1, bold: true, color: LIME, lh: 1.1, tracking: -0.25,
    });
  });

  /* resources */
  featurePanel(s, 8.62, 1.96, 4.09, 3.76, { fill: '0A2B1C' });
  tag(s, 'Critical resources', 8.8, 2.08, 3.0, { color: LIME });
  art(s, 'PHP 2.5M', 8.8, 2.24, 2.7, 0.38, { size: 20 });
  txt(s, 'grant or pre-seed · 15 months runway', 8.8, 2.62, 3.6, 0.16, { size: 6.6, color: 'A5BFAE' });
  rule(s, 8.8, 2.9, 3.7, { color: 'DFF5E6', transparency: 84 });

  const resources = [
    ['Clinical advisor', 'ER + CPR standards'],
    ['LGU champion', 'Pasig CHO sponsor'],
    ['Implementation support', 'Verification at facility level'],
    ['Legal + privacy counsel', 'DPIA and data sharing'],
  ];
  resources.forEach(([t, d], i) => {
    const yy = 3.04 + i * 0.57;
    s.addShape(P.ShapeType.ellipse, {
      x: 8.82, y: yy + 0.065, w: 0.05, h: 0.05,
      fill: { color: LIME, transparency: 15 }, line: { color: LIME, transparency: 100 },
    });
    txt(s, t, 8.98, yy, 2.8, 0.17, { size: 7.0, bold: true, color: 'E0F1E5' });
    txt(s, d, 8.98, yy + 0.18, 3.4, 0.16, { size: 6.0, color: '8CA796' });
  });
  s.addShape(P.ShapeType.roundRect, {
    x: 8.8, y: 5.34, w: 3.7, h: 0.24, rectRadius: 0.04,
    fill: { color: AMBER, transparency: 94 }, line: { color: AMBER, transparency: 100 },
  });
  txt(s, 'Hire or contract before Q2 go-live.', 8.9, 5.35, 3.5, 0.22, {
    size: 6.2, bold: true, color: AMBER, valign: 'middle',
  });

  /* targets strip */
  panel(s, 0.62, 5.94, 12.09, 1.0, { fill: 'FFFFFF', fillTransparency: 96 });
  tag(s, 'Twelve-month targets', 0.78, 6.06, 1.5, { color: '8FA999' });
  const targets = [
    ['3', 'LGU deployments'],
    ['60', 'facilities published'],
    ['15,000', 'registered users'],
    ['2,000', 'high-intent actions'],
    ['95%', 'records verified'],
    ['90%', 'ER statuses <45 min'],
  ];
  targets.forEach(([v, l], i) => {
    const x = 2.58 + i * 1.67;
    art(s, v, x, 6.08, 1.2, 0.3, { size: 12.6 });
    txt(s, l, x, 6.38, 1.53, 0.34, { size: 5.7, color: '89A493', lh: 1.15 });
    if (i > 0) s.addShape(P.ShapeType.rect, {
      x: x - 0.13, y: 6.06, w: 0.008, h: 0.66,
      fill: { color: LINE }, line: { color: LINE, transparency: 100 },
    });
  });

  s.addNotes('The next twelve months are four proofs, one per quarter. Q1 is readiness: finish the privacy impact assessment, harden the offline pack and security, and convert the Pasig MOU with a named facility list. Q2 is use: Pasig pilot live in five facilities, a usage and trust baseline, and two assistance programmes. Q3 is repeatability: a second LGU, DeepSearch in both registries, and an implementation playbook. Q4 is renewal: a third LGU, renewal evidence and LOIs, and a seed-ready metrics pack. The resources must be in place before the Q2 go-live: 2.5 million pesos, a clinical advisor, an LGU champion, implementation support, and privacy counsel.');
}

/* ---------------------------------------------------------------- slide 11 · 11.3 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 11);
  header(s, '11.3', 'Pitch Readiness', 'Ready to pitch.\nNot yet ready to promise.', 'The story is complete; three proof gaps remain before the final round.');

  const checks = [
    ['Problem', 'Ready', 'Specific, urgent, observed.'],
    ['Solution', 'Ready', 'Working dual-surface prototype.'],
    ['Market', 'Ready', '17 NCR LGUs, clear beachhead.'],
    ['Go-to-market', 'Partial', 'Motion defined; no referral evidence.'],
    ['Sales', 'Partial', 'Funnel and pricing set; no closed deal.'],
    ['Financials', 'Partial', 'Internally consistent, still illustrative.'],
    ['Team', 'Partial', 'Roles clear; two commitments pending.'],
    ['Risks', 'Ready', 'Named with mitigations.'],
    ['Traction', 'Gap', 'Prototype only; no pilot users.'],
    ['Ask', 'Ready', '90-day pilot, PHP 2.5M, 3 LGUs.'],
  ];
  const statusColor = { Ready: LIME, Partial: AMBER, Gap: RED };
  checks.forEach(([title, status, detail], i) => {
    const col = i % 2;
    const row = Math.floor(i / 2);
    const x = 0.62 + col * 3.8;
    const y = 1.96 + row * 0.7;
    const c = statusColor[status];
    chip(s, status.toUpperCase(), x, y + 0.02, 0.82, 0.19, {
      fill: c, fillTransparency: status === 'Ready' ? 90 : 92,
      line: c, lineTransparency: 78, color: c, size: 5.0,
    });
    txt(s, title, x + 0.94, y, 2.6, 0.2, {
      face: DISPLAY, size: 8.2, bold: true, color: INK, tracking: -0.25,
    });
    txt(s, detail, x + 0.94, y + 0.21, 2.56, 0.36, { size: 6.2, color: '92AC9B', lh: 1.25 });
    rule(s, x, y + 0.63, 3.6, { color: 'DFF5E6', transparency: 93 });
  });

  /* right · score and gaps */
  featurePanel(s, 8.2, 1.96, 4.51, 3.52, { fill: '0A2B1C' });
  tag(s, 'Pitch score', 8.4, 2.1, 2.2, { color: LIME });
  s.addText([
    { text: '78', options: { color: LIME, fontSize: 34, bold: true } },
    { text: '  / 100', options: { color: '7D9787', fontSize: 9 } },
  ], {
    x: 8.38, y: 2.26, w: 2.2, h: 0.64,
    fontFace: DISPLAY, charSpacing: -1.2, margin: 0, valign: 'middle',
  });
  txt(s, 'Strong narrative. Thin proof.', 8.4, 2.92, 3.9, 0.24, {
    face: DISPLAY, size: 9.4, bold: true, color: INK_2, tracking: -0.3,
  });
  rule(s, 8.4, 3.22, 4.1, { color: 'DFF5E6', transparency: 86 });
  tag(s, 'Three gaps before the final round', 8.4, 3.34, 3.8, { color: '8FA999', size: 5.6 });

  const gaps = [
    ['01', 'Signed Pasig MOU with a named facility list.'],
    ['02', 'Privacy impact assessment and data-sharing agreement.'],
    ['03', 'One proof of demand: LOI, waitlist, or pilot baseline.'],
  ];
  gaps.forEach(([n, t], i) => {
    const y = 3.6 + i * 0.62;
    txt(s, n, 8.4, y + 0.01, 0.26, 0.16, { size: 5.6, bold: true, color: LIME, tracking: 0.3 });
    txt(s, t, 8.7, y, 3.78, 0.5, { size: 6.8, color: 'B7D0C0', lh: 1.28 });
  });

  /* closing */
  featurePanel(s, 0.62, 5.7, 12.09, 1.18, { fill: '0A2B1C' });
  tag(s, 'The path to 90+', 0.82, 5.84, 2.4, { color: LIME });
  txt(s, 'Close these three and the deck moves from 78 to 90+.', 0.82, 6.04, 8.5, 0.62, {
    face: DISPLAY, size: 15, bold: true, color: INK, tracking: -0.55, lh: 1.05,
  });
  ['MOU', 'DPIA', 'DEMAND'].forEach((t, i) => {
    chip(s, t, 9.16 + i * 1.16, 5.92, 1.02, 0.22, {
      fill: LIME, fillTransparency: 88, line: LIME, lineTransparency: 74, size: 5.6,
    });
  });
  txt(s, 'Three artifacts. One credible ask.', 9.16, 6.24, 3.34, 0.24, {
    size: 6.8, color: '9DB8A8', align: 'right',
  });

  s.addNotes('Pitch readiness is 78 out of 100. The problem, solution, market, risks, and ask are ready. Go-to-market, sales, financials, and team are partial: the motion exists, but there is no referral evidence, no closed deal, no signed commitments, and the financials are still illustrative. Traction is the real gap — the prototype exists, but there are no pilot users. Three fixes move this to 90-plus: a signed Pasig MOU with a named facility list, a completed DPIA and data-sharing agreement, and one proof of demand — an LOI, a waitlist, or a pilot baseline.');
}

/* ---------------------------------------------------------------- slide 12 · 11.4 */
{
  const s = P.addSlide();
  addBg(s);
  chrome(s, 12);
  header(s, '11.4', 'Mentor Information', 'The right\nfour rooms.', 'Mentors who can open LGU doors, sharpen the model, and keep the record lawful.');

  const mentor = (role, why, cadence, support) => [
    {
      text: [
        { text: role, options: { bold: true, color: INK, fontSize: 7.8, breakLine: true } },
        { text: '[Mentor Name TBD]', options: { color: LIME, fontSize: 6.2 } },
      ],
    },
    why,
    cadence,
    support,
  ];
  const mentorRows = [
    [{ text: 'Mentor profile' }, { text: 'Why EmergenC needs it' }, { text: 'Cadence' }, { text: 'Specific support' }],
    mentor('Public health & LGU operations',
      'Knows how a City Health Office verifies, publishes, and trains.',
      'Monthly working session',
      'Review the verification workflow and pilot success metrics.'),
    mentor('B2G SaaS & government sales',
      'Has closed Philippine LGU or national-agency contracts.',
      'Biweekly deal review',
      'Pressure-test the 90-day pilot and procurement sequence.'),
    mentor('Health informatics, privacy & regulation',
      'Data Privacy Act, NPC compliance, health information exchange.',
      'Milestone review',
      'Review the DPIA, consent language, and data-sharing terms.'),
    mentor('Impact finance & fundraising',
      'Civic-tech or health pre-seed investing in the Philippines.',
      'Quarterly + introductions',
      'Challenge assumptions and open grant or pre-seed conversations.'),
  ];
  table(s, mentorRows, 0.62, 1.96, 12.09, [3.32, 3.87, 1.78, 3.12], {
    fontSize: 6.7, headerH: 0.3, rowH: 0.8, headerFill: '0B2115', bodyFill: '081A11', altFill: '0A1D13',
  });

  /* ask */
  featurePanel(s, 0.62, 5.56, 12.09, 0.84, { fill: '0A2B1C' });
  tag(s, 'The ask', 0.8, 5.72, 1.0, { color: LIME });
  s.addText([
    { text: 'A 90-day Pasig pilot with five facilities, and ', options: { color: 'D8EADF' } },
    { text: 'PHP 2.5M', options: { color: LIME, bold: true } },
    { text: ' in grant or pre-seed support to reach ', options: { color: 'D8EADF' } },
    { text: 'three LGU deployments in twelve months.', options: { color: 'D8EADF', bold: true } },
  ], {
    x: 1.92, y: 5.61, w: 10.58, h: 0.74,
    fontFace: BODY, fontSize: 8.4, lineSpacingMultiple: 1.25, margin: 0, valign: 'middle',
  });

  /* brand lock */
  rule(s, 0.62, 6.52, 12.09, { color: 'DFF5E6', transparency: 84 });
  s.addImage({ path: ICON, x: 0.62, y: 6.62, w: 0.27, h: 0.27 });
  txt(s, 'EmergenC', 0.98, 6.58, 1.7, 0.32, {
    face: DISPLAY, size: 11.5, bold: true, color: INK, tracking: -0.5, valign: 'middle',
  });
  s.addText([
    { text: 'One verified record. ', options: { color: INK } },
    { text: 'Two calm surfaces.', options: { color: LIME } },
  ], {
    x: 2.86, y: 6.55, w: 8.2, h: 0.38,
    fontFace: DISPLAY, fontSize: 15, bold: true, charSpacing: -0.6, margin: 0, valign: 'middle',
  });
  txt(s, 'Thank you.', 11.55, 6.6, 1.16, 0.26, {
    size: 7.4, color: '8FA999', align: 'right', valign: 'middle', tracking: 0.2,
  });

  s.addNotes('These are not generic mentors. Four specific rooms: public health and LGU operations, B2G government sales, health informatics and privacy, and impact finance. Each has a defined cadence and a specific job. The public-health mentor reviews verification and pilot metrics monthly. The government-sales mentor pressure-tests the pilot and procurement sequence biweekly. The privacy mentor reviews the DPIA, consent language, and data-sharing terms at each milestone. The finance mentor challenges assumptions and opens grant or pre-seed conversations quarterly. Close on the ask: a 90-day Pasig pilot with five facilities, and 2.5 million pesos to reach three LGU deployments in twelve months.');
}

P.writeFile({ fileName: 'design/deck/EmergenC_Ignite_Venture_Milestone.pptx' })
  .then((file) => console.log('WROTE', file))
  .catch((err) => { console.error(err); process.exit(1); });
