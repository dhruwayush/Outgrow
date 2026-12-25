import { clamp, lerp, Easing, TAU } from "/core/runtime/motion.js";
export const LOGO = "M 262 25.131 C 154.736 36.051, 59.176 118.774, 32.101 224.146 C 22.668 260.860, 21.173 305.336, 28.140 342 C 47.704 444.967, 126.972 528.577, 227.772 552.569 C 270.207 562.670, 317.353 562.481, 358.971 552.044 C 375.930 547.791, 403.625 537.189, 416.222 530.128 C 445.932 513.474, 460.278 503.008, 480.107 483.520 C 548.461 416.344, 575.576 318.561, 551.905 224.597 C 543.914 192.874, 528.406 160.283, 508.677 133.750 C 500.259 122.429, 499 121.371, 499 125.624 C 499 131.114, 493.742 153.989, 489.835 165.500 L 485.761 177.500 493.330 193 C 566.384 342.610, 457.846 517.094, 291.789 516.992 C 203.626 516.937, 146.806 471.278, 149.309 402.500 C 151.560 340.653, 191.559 309.499, 295 289.023 C 419.591 264.360, 484.349 194.294, 481.716 87 C 481.066 60.496, 481.585 61.359, 472.075 70.985 C 459.324 83.891, 445.853 91.825, 418.572 102.495 C 384.152 115.956, 373.819 121.546, 361.001 133.638 C 344.603 149.107, 334.408 167.667, 329.505 190.978 C 328.121 197.556, 327.372 215, 328.474 215 C 330.142 215, 346.454 207.825, 357.145 202.388 C 380.925 190.297, 403.835 172.955, 419.710 155.031 C 424.545 149.572, 428.646 145.522, 428.825 146.029 C 429.479 147.883, 417.604 169.066, 410.815 178.157 C 383.170 215.179, 347.002 234.198, 278.020 247.988 C 161.714 271.237, 108.797 318.351, 105.095 401.948 L 104.500 415.395 99.359 406.948 C 26.059 286.513, 84.165 126.133, 217.973 79.558 C 231.435 74.872, 232.156 75.373, 221.404 81.944 C 197.404 96.609, 164.373 125.605, 145.117 148.910 C 138.950 156.373, 138.901 156.296, 150.909 157.886 C 184.059 162.276, 215.772 154.904, 239.536 137.284 C 255.264 125.622, 264.141 113.328, 278.918 82.738 C 293.544 52.462, 301.720 40.267, 314.100 30.263 L 319.993 25.500 316.247 24.808 C 311.051 23.847, 272.341 24.078, 262 25.131";
export const C = {
  wall: "#DDEBDE", wallLight: "#EAF3E8", wallShade: "#CBDDCD", post: "#FBFDF9", postShade: "#DCE7DA", floor: "#3B6A50", floorDark: "#315A44",
  forest: "#1C4531", track: "#356149", leaf: "#8CCBA3", clean: "#459F6E", primary: "#2C6B48", ink: "#17291F", muted: "#52665A",
  onForest: "#F2F8F1", onForestMuted: "#BCD6C4", amber: "#E8B75A", amberDeep: "#C98F2B", cream: "#FFF8E8", surface: "#F2F6EF", slipSoft: "#FAEBCB",
};
const P = (d) => new Path2D(d);

/* A child's high-top, 200 wide, heel at x=0, sole on y=0, facing right. */
const shoeUpper = P("M14 -20C5 -50 7 -92 13 -120Q42 -131 73 -120C77 -99 92 -83 113 -74C143 -63 184 -60 195 -31Q198 -20 192 -20Z");
const shoeSole = P("M8 -24H193Q203 -23 201 -11Q199 0 187 0H17Q5 0 5 -12Q5 -23 8 -24Z");
const shoeToe = P("M150 -24C149 -45 160 -61 172 -57C187 -50 197 -38 195 -24Z");
const shoeHeel = P("M13 -120C7 -92 5 -50 14 -24H36C28 -56 28 -92 32 -125Z");
const shoeTongue = P("M66 -118C70 -140 84 -146 92 -138C94 -120 98 -100 112 -80C94 -86 78 -98 73 -120Z");
export function shoe(ctx, x, y, s, { main, deep, sole = C.cream, lace = C.cream, inside = "#7A5410" }) {
  ctx.save(); ctx.translate(x, y); ctx.scale(s, s);
  ctx.fillStyle = "rgba(14,36,23,.22)"; ctx.beginPath(); ctx.ellipse(104, 2, 112, 9, 0, 0, TAU); ctx.fill();
  ctx.fillStyle = deep; ctx.fill(shoeTongue);
  ctx.fillStyle = inside; ctx.beginPath(); ctx.ellipse(43, -121, 30, 7, 0, 0, TAU); ctx.fill();
  ctx.fillStyle = main; ctx.fill(shoeUpper);
  ctx.fillStyle = deep; ctx.fill(shoeHeel);
  ctx.fillStyle = sole; ctx.fill(shoeToe); ctx.fill(shoeSole);
  ctx.fillStyle = "rgba(23,41,31,.13)"; ctx.fillRect(7, -8, 193, 3.5);
  ctx.strokeStyle = lace; ctx.lineWidth = 6; ctx.lineCap = "round";
  for (const [ax, ay, bx, by] of [[80, -108, 62, -98], [89, -94, 70, -82], [101, -83, 84, -68], [117, -76, 103, -59]]) { ctx.beginPath(); ctx.moveTo(ax, ay); ctx.lineTo(bx, by); ctx.stroke(); }
  ctx.fillStyle = sole; ctx.beginPath(); ctx.arc(46, -74, 12, 0, TAU); ctx.fill();
  ctx.restore();
}
export const kid = { main: C.amber, deep: C.amberDeep };
export const grown = { main: C.primary, deep: C.forest, inside: "#0E2417" };

/* A grown-up's leg, on the same drawing at a grown-up's size. */
export function leg(ctx, x, y, s, c = grown) {
  ctx.save(); ctx.translate(x, y); ctx.scale(s, s);
  ctx.fillStyle = "#2A3F36"; ctx.beginPath(); ctx.moveTo(4, -900); ctx.lineTo(4, -112); ctx.quadraticCurveTo(44, -100, 88, -112); ctx.lineTo(100, -900); ctx.fill();
  ctx.fillStyle = "#223530"; ctx.fillRect(4, -124, 83, 9);
  ctx.restore();
}

export function leafShape(ctx, x, y, angle, len, wid, color, vein = null) {
  ctx.save(); ctx.translate(x, y); ctx.rotate(angle);
  ctx.beginPath(); ctx.moveTo(0, 0); ctx.quadraticCurveTo(len * 0.35, -wid, len, 0); ctx.quadraticCurveTo(len * 0.35, wid, 0, 0);
  ctx.fillStyle = color; ctx.fill();
  if (vein) { ctx.strokeStyle = vein; ctx.lineWidth = Math.max(1, wid * 0.06); ctx.beginPath(); ctx.moveTo(len * 0.06, 0); ctx.lineTo(len * 0.8, 0); ctx.stroke(); }
  ctx.restore();
}

/* The app's ring (lib/core/widgets/growth_ring.dart). marks: 1 clean, 2 slip. tip counts days. */
export function ring(ctx, cx, cy, s, marks, tip, { track = C.track, clean = C.leaf, slip = C.amber, lag = 2.2 } = {}) {
  const r = s * 0.41, step = TAU / 30, root = Math.PI / 2;
  ctx.lineCap = "round"; ctx.lineWidth = s * 0.02;
  ctx.strokeStyle = track; ctx.beginPath(); ctx.arc(cx, cy, r, 0, TAU); ctx.stroke();
  const end = Math.min(tip, marks.length);
  if (end <= 0) return;
  ctx.strokeStyle = clean; ctx.beginPath(); ctx.arc(cx, cy, r, root, root + step * end); ctx.stroke();
  marks.forEach((m, i) => {
    const g = Easing.easeOutBack(clamp((tip - i) / lag), 1.6);
    if (tip <= i) return;
    const a = root + step * (i + 0.5), out = i % 2 === 0 ? -1 : 1, ok = m === 1;
    leafShape(ctx, cx + r * Math.cos(a), cy + r * Math.sin(a), a + Math.PI / 2 + out * (ok ? 0.75 : 2.2), s * (ok ? 0.125 : 0.1) * g, s * (ok ? 0.055 : 0.05) * g, ok ? clean : slip);
  });
}

/* The room. Floor is y=0; the measuring post is x 0..150; the doorway is x 150..1010. */
export function room(ctx, t, { door = 0, light = 0 } = {}) {
  ctx.fillStyle = C.wall; ctx.fillRect(-4000, -5200, 9000, 5200);
  // window light, drifting very slowly
  ctx.save(); ctx.fillStyle = C.wallLight; const lx = -1150 + t * 7 + light;
  for (let r = 0; r < 2; r++) for (let c = 0; c < 2; c++) {
    const x = lx + c * 320 + r * 95, y = -1010 + r * 400;
    ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x + 290, y - 60); ctx.lineTo(x + 380, y + 310); ctx.lineTo(x + 90, y + 370); ctx.fill();
  }
  ctx.restore();
  // doorway and what's beyond it
  ctx.fillStyle = "#F6F4DE"; ctx.fillRect(150, -2100, 860, 2100);
  ctx.fillStyle = "#E9EFD3"; ctx.fillRect(150, -330, 860, 330);
  ctx.fillStyle = "#CFE2C6"; ctx.beginPath(); ctx.moveTo(150, -300); ctx.quadraticCurveTo(430, -520, 720, -350); ctx.quadraticCurveTo(880, -270, 1010, -360); ctx.lineTo(1010, 0); ctx.lineTo(150, 0); ctx.fill();
  // floor and skirting
  ctx.fillStyle = C.floor; ctx.fillRect(-4000, 0, 9000, 1600);
  ctx.strokeStyle = C.floorDark; ctx.lineWidth = 4;
  for (const y of [70, 170, 310]) { ctx.beginPath(); ctx.moveTo(-4000, y); ctx.lineTo(5000, y); ctx.stroke(); }
  for (const [x, a, b] of [[-900, 0, 70], [-260, 0, 70], [520, 0, 70], [-620, 70, 170], [210, 70, 170], [980, 70, 170], [-1000, 170, 310], [-90, 170, 310], [700, 170, 310]]) { ctx.beginPath(); ctx.moveTo(x, a); ctx.lineTo(x, b); ctx.stroke(); }
  ctx.fillStyle = C.post; ctx.fillRect(-4000, -78, 4000, 78); ctx.fillRect(1160, -78, 3000, 78);
  ctx.fillStyle = C.postShade; ctx.fillRect(-4000, -78, 4000, 6); ctx.fillRect(1160, -78, 3000, 6);
  if (door > 0) {
    // hinged on the far side, swinging towards us
    const w = 860 * door, skew = 150 * (1 - door), L = 1010 - w;
    ctx.fillStyle = "rgba(14,36,23,.14)"; ctx.fillRect(150, -2100, 860 - w, 2100);
    ctx.fillStyle = C.forest; ctx.beginPath(); ctx.moveTo(1010, -2100); ctx.lineTo(L, -2100 - skew); ctx.lineTo(L, skew * 0.6); ctx.lineTo(1010, 0); ctx.fill();
    if (door > 0.98) {
      ctx.strokeStyle = C.track; ctx.lineWidth = 7; ctx.strokeRect(245, -1990, 670, 800); ctx.strokeRect(245, -330, 670, 250);
      ctx.fillStyle = C.amber; ctx.beginPath(); ctx.arc(206, -440, 24, 0, TAU); ctx.fill(); ctx.fillStyle = C.amberDeep; ctx.beginPath(); ctx.arc(206, -440, 11, 0, TAU); ctx.fill();
    }
  }
  // posts and header, drawn last so the door sits behind them
  for (const x of [0, 1010]) {
    ctx.fillStyle = C.post; ctx.fillRect(x, -5200, 150, 5200);
    ctx.fillStyle = C.postShade; ctx.fillRect(x + 132, -5200, 18, 5200); ctx.fillRect(x, -5200, 5, 5200);
  }
}

export function pencilMark(ctx, y, p, label, alpha = 1) {
  if (p <= 0 || alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.strokeStyle = "#3C4F45"; ctx.lineWidth = 4.5; ctx.lineCap = "round";
  ctx.beginPath(); ctx.moveTo(10, y); ctx.lineTo(10 + 62 * p, y - 1.5 * p); ctx.stroke();
  ctx.restore();
}
export function pencil(ctx, x, y, lift = 0) {
  ctx.save(); ctx.translate(x + lift * 26, y - lift * 20); ctx.rotate(-0.62);
  ctx.fillStyle = "#3C4F45"; ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(9, -4); ctx.lineTo(9, 4); ctx.fill();
  ctx.fillStyle = "#F1DDB4"; ctx.beginPath(); ctx.moveTo(9, -4); ctx.lineTo(32, -12); ctx.lineTo(32, 12); ctx.lineTo(9, 4); ctx.fill();
  ctx.fillStyle = C.clean; ctx.fillRect(32, -12, 190, 24); ctx.fillStyle = C.primary; ctx.fillRect(32, 3, 190, 9);
  ctx.fillStyle = "#DCE7DA"; ctx.fillRect(222, -12, 16, 24); ctx.fillStyle = C.amber; ctx.beginPath(); ctx.roundRect(238, -12, 26, 24, [0, 10, 10, 0]); ctx.fill();
  ctx.restore();
}

/* A plant rooted in the little shoe, climbing the post. u runs 0..1. */
export function plantPoint(u) {
  const s = u * 1500;
  if (s < 330) { const k = s / 330, e = k * k * (3 - 2 * k); return [lerp(-254, 126, e), lerp(-122, -330, Math.pow(k, 0.75))]; }
  const q = s - 330; return [126 + Math.sin(q / 85) * 20 * Math.min(1, q / 120), -330 - q];
}
export function plant(ctx, grow) {
  if (grow <= 0) return;
  ctx.lineCap = "round"; ctx.lineJoin = "round"; ctx.strokeStyle = C.primary; ctx.lineWidth = 8;
  ctx.beginPath(); const N = 220;
  for (let i = 0; i <= N * grow; i++) { const [x, y] = plantPoint(i / N); i ? ctx.lineTo(x, y) : ctx.moveTo(x, y); }
  ctx.stroke();
  for (let i = 1; i < 34; i++) {
    const u = i / 34, g = Easing.easeOutBack(clamp((grow - u) / 0.07), 1.5); if (grow <= u) continue;
    const [x, y] = plantPoint(u), [x2, y2] = plantPoint(u + 0.004), a = Math.atan2(y2 - y, x2 - x);
    leafShape(ctx, x, y, a + (i % 2 ? 0.85 : -0.85), 66 * g, 30 * g, i % 3 ? C.clean : "#5DB384");
  }
}

export function phone(ctx, img, x, y, w, { dark = false, taps = [], time = 0, noBar = false, rot = 0 } = {}) {
  const k = w / 390, h = 844 * k, b = 11 * k, R = 46 * k;
  ctx.save(); ctx.translate(x, y); ctx.rotate(rot);
  ctx.save(); ctx.shadowColor = "rgba(14,36,23,.34)"; ctx.shadowBlur = 70; ctx.shadowOffsetY = 34; ctx.fillStyle = C.ink;
  ctx.beginPath(); ctx.roundRect(-w / 2 - b, -h / 2 - b, w + 2 * b, h + 2 * b, R + b); ctx.fill(); ctx.restore();
  ctx.save(); ctx.beginPath(); ctx.roundRect(-w / 2, -h / 2, w, h, R); ctx.clip();
  ctx.imageSmoothingQuality = "high"; ctx.drawImage(img, -w / 2, -h / 2, w, h);
  if (!noBar) {
    ctx.translate(-w / 2, -h / 2); ctx.scale(k, k); ctx.fillStyle = dark ? "#F2F8F1" : C.ink;
    ctx.font = '700 14px Manrope'; ctx.textBaseline = "middle"; ctx.fillText("8:00", 26, 22);
    ctx.beginPath(); ctx.roundRect(340, 16, 22, 12, 3.5); ctx.fill(); ctx.fillRect(363, 20, 2, 4);
    ctx.beginPath(); ctx.moveTo(318, 28); ctx.lineTo(332, 28); ctx.lineTo(332, 15); ctx.fill();
    for (const [at, tx, ty] of taps) {
      const d = time - at; if (d < -0.3 || d > 0.32) continue;
      const a = d < 0 ? (d + 0.3) / 0.3 : 1 - d / 0.32, r = d < 0 ? 30 - 8 * a : 22 + 40 * Easing.easeOutCubic(d / 0.32);
      ctx.globalAlpha = 0.42 * a; ctx.fillStyle = "#17291F"; ctx.beginPath(); ctx.arc(tx, ty, r, 0, TAU); ctx.fill(); ctx.globalAlpha = 1;
    }
  }
  ctx.restore(); ctx.restore();
}
