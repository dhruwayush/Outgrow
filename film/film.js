import { ExplainerStage } from "/core/runtime/stage.js";
import { clamp, lerp, Easing, smoothstep, spring, TAU } from "/core/runtime/motion.js";
import { C, LOGO, room, shoe, kid, grown, leg, pencil, pencilMark, plant, ring, leafShape, phone } from "./art.js";
import { layout } from "./timeline.js";
import { QR } from "./qr.js";
import { reelScenes } from "./reels.js";

const q = new URLSearchParams(location.search), cut = q.get("cut") || "film";
const { scenes, total } = layout(cut);
const st = new ExplainerStage({ id: "outgrow-" + cut, title: "Outgrow", duration: total, fps: 30, bg: C.forest });
const { ctx } = st, V = st.isPortrait, W = st.W, H = st.H;

/* ---------- footage ---------- */
const clips = {}, frames = { checkin: 84, urge: 255, slip: 210, breathe: 240 }, waits = [];
const load = (src) => { const i = new Image(); i.src = src; waits.push(new Promise((ok, no) => { i.onload = ok; i.onerror = () => no(new Error(src)); })); return i; };
for (const [n, c] of Object.entries(frames)) clips[n] = Array.from({ length: c }, (_, i) => load(`clips/${n}/${String(i).padStart(4, "0")}.jpg`));
const insights = load("clips/insights.jpg");
const clip = (n, t) => clips[n][clamp(Math.round(t * 30), 0, frames[n] - 1)];

/* ---------- words ---------- */
const X = V ? 84 : 130;
// lines: [text, time, colour]. Each rises into place when it's said.
function say(t, lines, { x = X, y, size = V ? 100 : 104, gap = 1.06, out = 1e9 } = {}) {
  lines.forEach(([text, at, color], i) => {
    const p = Easing.easeOutQuart((t - at) / 0.5); if (t < at) return;
    st.drawText(text, x, y + i * size * gap + (1 - p) * 34, { size, weight: 700, family: "Gabarito", color, letterSpacing: -size * 0.018, alpha: p * (1 - smoothstep(out, out + 0.25, t)) });
  });
}
// When this scene's lines of text appear, in the scene's own time.
let cue = [];
const bg = (c) => { ctx.fillStyle = c; ctx.fillRect(0, 0, W, H); };
// world point (wx, wy) sits at screen point (sx, sy)
function world(wx, wy, sx, sy, z, fn) { ctx.save(); ctx.translate(sx, sy); ctx.scale(z, z); ctx.translate(-wx, -wy); fn(); ctx.restore(); }
const mix = (a, b, p) => a.map((v, i) => lerp(v, b[i], p));

const marks = [[-250, "Day 1"], [-335, "Day 2"], [-425, "Day 3"], [-530, "Day 5"], [-660, "Day 9"], [-800, "Day 14"]], times = [0.35, 1.0, 1.6, 2.15, 2.65, 3.1];
function drawMarks(p) {
  marks.forEach(([y, label], i) => {
    const a = clamp((p - times[i]) / 0.3); pencilMark(ctx, y, a);
    if (a > 0) { ctx.save(); ctx.globalAlpha *= clamp((p - times[i] - 0.15) / 0.2); ctx.font = "700 34px Caveat"; ctx.fillStyle = "#3C4F45"; ctx.textBaseline = "alphabetic"; ctx.fillText(label, 14, y - 11); ctx.restore(); }
  });
}
const shade = (hex) => "#" + [1, 3, 5].map((i) => Math.round(parseInt(hex.slice(i, i + 2), 16) * 0.72).toString(16).padStart(2, "0")).join("");
const TAGS = [["Scrolling", "#7FB0B5", "#5C8C92"], ["Sugar", "#E39A7B", "#BF7455"], ["Smoking", "#9DA79A", "#778274"], ["Late nights", "#7E8DB8", "#5D6B96"], ["Gaming", "#D9BE58", "#B2973A"], ["Shopping", "#D48BA0", "#AF667C"], ["Nail biting", "#8CCBA3", "#5FA079"], ["", C.amber, C.amberDeep]];
const RINGS = [["Scrolling", 22, [7, 14]], ["Sugar", 12, [6]], ["Smoking", 27, [7]], ["Late nights", 8, []]];
// What's on the phone in the hook. Drawn round (0, 0) for a 610 by 1320 screen.
function feed(i) {
  const dot = (x, y, r, c) => { ctx.fillStyle = c; ctx.beginPath(); ctx.arc(x, y, r, 0, TAU); ctx.fill(); };
  const poly = (c, ...p) => { ctx.fillStyle = c; ctx.beginPath(); p.forEach(([x, y], n) => (n ? ctx.lineTo(x, y) : ctx.moveTo(x, y))); ctx.closePath(); ctx.fill(); };
  const box = (x, y, w, h, r, c) => { ctx.fillStyle = c; ctx.beginPath(); ctx.roundRect(x, y, w, h, r); ctx.fill(); };
  const back = ["#E39A7B", "#5D6B96", "#D9BE58", "#5C8C92", "#D48BA0", "#7E8DB8", "#C98F2B", "#5FA079"][i]; box(-700, -1000, 1400, 2000, 0, back);
  [
    () => { poly("#3A2A24", [-150, -60], [-130, -260], [-20, -150]); poly("#3A2A24", [150, -60], [130, -260], [20, -150]); dot(0, 0, 175, "#3A2A24"); dot(-65, -20, 30, "#F6E7A8"); dot(65, -20, 30, "#F6E7A8"); dot(-65, -20, 12, "#17120F"); dot(65, -20, 12, "#17120F"); poly("#E39A9A", [-18, 40], [18, 40], [0, 62]); },
    () => { box(-230, -34, 460, 68, 20, "#DDE3F2"); [-1, 1].forEach((s) => { box(s * 170 - 38, -150, 76, 300, 22, "#1F2740"); box(s * 245 - 28, -105, 56, 210, 18, "#1F2740"); }); },
    () => { ctx.fillStyle = "#B7472F"; ctx.beginPath(); ctx.arc(0, 0, 215, 0, Math.PI); ctx.fill(); box(-235, -26, 470, 52, 26, "#FFF8E8"); for (let n = -3; n < 4; n++) dot(n * 54, -36 - (n % 2 ? 18 : 0), 36, "#F6E0A0"); ctx.strokeStyle = "#5B3A22"; ctx.lineWidth = 16; ctx.lineCap = "round"; for (const d of [0, 46]) { ctx.beginPath(); ctx.moveTo(30 + d, -40); ctx.lineTo(190 + d, -290); ctx.stroke(); } },
    () => { dot(0, -60, 130, "#F6D27A"); poly("#2E4F54", [-420, 330], [-120, -40], [140, 330]); poly("#234044", [-120, 330], [170, 20], [470, 330]); box(-700, 320, 1400, 700, 0, "#1B3337"); },
    () => { dot(0, -30, 190, "#FFF1E0"); dot(-65, -60, 20, "#4A2630"); dot(65, -60, 20, "#4A2630"); ctx.strokeStyle = "#4A2630"; ctx.lineWidth = 18; ctx.lineCap = "round"; ctx.beginPath(); ctx.arc(0, -20, 95, 0.25, Math.PI - 0.25); ctx.stroke(); },
    () => { box(-240, -80, 480, 150, 50, "#E8B75A"); box(-150, -170, 290, 130, 50, "#E8B75A"); box(-120, -145, 105, 80, 16, "#DDEBF2"); box(10, -145, 105, 80, 16, "#DDEBF2"); dot(-135, 75, 52, "#1F2740"); dot(135, 75, 52, "#1F2740"); },
    () => { box(-150, -200, 300, 400, 30, "#FFF8E8"); box(-105, -140, 210, 26, 13, "#C98F2B"); box(-105, -80, 170, 26, 13, "#E8CF9B"); box(-105, -20, 190, 26, 13, "#E8CF9B"); box(-105, 40, 130, 26, 13, "#E8CF9B"); },
    () => { ctx.strokeStyle = "#1C4531"; ctx.lineWidth = 18; ctx.beginPath(); ctx.moveTo(0, 200); ctx.lineTo(0, -140); ctx.stroke(); box(-90, 170, 180, 150, 20, "#F2F8F1"); },
  ][i]();
  // likes, comments, sends
  for (const y of [180, 290, 400]) dot(245, y, 34, "rgba(255,255,255,.85)");
  box(-265, 480, 300, 26, 13, "rgba(255,255,255,.8)"); box(-265, 526, 210, 22, 11, "rgba(255,255,255,.55)");
}
// A to-do list with an empty box at the end, and a leaf that grows out of it.
function drawList(t, items, ticks, sprout) {
  bg(C.surface);
  const e = spring(t + 0.15, { stiffness: 130, damping: 18 }), s = V ? 1.22 : 1.2, x = V ? W / 2 : W * 0.73, y = V ? 1190 : H / 2;
  ctx.save(); ctx.translate(x, y + (1 - e) * 900); ctx.rotate(-0.025); ctx.scale(s, s);
  ctx.fillStyle = "rgba(14,36,23,.13)"; ctx.fillRect(-262, -322, 540, 680); ctx.fillStyle = "#FFFEFA"; ctx.fillRect(-270, -335, 540, 680);
  items.forEach((name, i) => {
    const ly = -215 + i * 145, p = clamp((t - ticks[i]) / 0.28);
    ctx.strokeStyle = C.postShade; ctx.lineWidth = 3; ctx.beginPath(); ctx.moveTo(-215, ly + 62); ctx.lineTo(215, ly + 62); ctx.stroke();
    ctx.strokeStyle = "#3C4F45"; ctx.lineWidth = 5; ctx.lineJoin = ctx.lineCap = "round"; ctx.strokeRect(-205, ly - 28, 56, 56);
    ctx.fillStyle = "#3C4F45"; ctx.font = "700 76px Caveat"; ctx.textBaseline = "alphabetic"; ctx.fillText(name, -112, ly + 24);
    if (name && p > 0) { ctx.lineWidth = 9; ctx.beginPath(); ctx.moveTo(-197, ly - 4); ctx.lineTo(-197 + 18 * clamp(p * 2.5), ly - 4 + 20 * clamp(p * 2.5)); if (p > 0.4) ctx.lineTo(lerp(-179, -136, (p - 0.4) / 0.6), lerp(ly + 16, ly - 40, (p - 0.4) / 0.6)); ctx.stroke(); }
  });
  // something else grows out of the empty box, and takes over
  const g = spring(t - sprout, { stiffness: 150, damping: 13 }), wipe = Easing.easeInCubic((t - sprout - 0.35) / 0.55);
  if (t > sprout) leafShape(ctx, -177, 220, lerp(-0.75, -0.6, wipe), 150 * g + wipe * 9000, 68 * g + wipe * 8600, wipe > 0.5 ? C.wall : C.clean, wipe > 0 ? null : C.primary);
  ctx.restore();
}
const kidShoes = () => { shoe(ctx, -262, -7, 1, { main: C.amberDeep, deep: "#A87317" }); shoe(ctx, -300, 14, 1, kid); };

/* ---------- scenes: t is scene time in its own base seconds ---------- */
const S = {
  shoesArt(t) {
    const p = Easing.easeInOutCubic((t - 1.1) / 1.1), z = V ? lerp(2.35, 1.42, p) : lerp(2.2, 1.15, p);
    const from = V ? [-200, 40, W / 2, 1150] : [-190, 40, W * 0.63, 965], to = V ? [-385, 40, W / 2, 1150] : [-390, 40, W * 0.775, 960];
    const [wx, wy, sx, sy] = mix(from, to, p), hit = t > 1.75 ? Math.exp(-(t - 1.75) * 9) * 9 : 0;
    world(wx, wy, sx, sy + hit * Math.cos(t * 60), z * (1 + t * 0.006), () => {
      room(ctx, t);
      const step = (at, x, y, c) => { const d = Easing.easeInCubic((t - at + 0.55) / 0.55); if (t < at - 0.55) return; const dy = -(1 - d) * 640; leg(ctx, x, y + dy, 2.05); shoe(ctx, x, y + dy, 2.05, c); };
      step(2.2, -735, -4, { main: "#245A3C", deep: "#163726", inside: "#0E2417" });
      kidShoes();
      step(1.75, -790, 26, grown);
    });
  },
  shoes(t) {
    S.shoesArt(t);
    const ink = V ? C.onForest : C.ink;
    say(t, [["You never quit", cue[0], ink], ["these shoes.", cue[1], ink], ["You outgrew them.", cue[2], V ? "#F3CF8A" : C.primary]], { y: V ? 1300 : 235, size: V ? 108 : 104 });
  },
  // a phone at night, one video after another, until one of them is a pair of small shoes
  hook(t) {
    bg("#0F1D16");
    const px = W / 2, py = 1255, w = 610, h = (w * 844) / 390, b = 17, R = 70;
    const glow = ctx.createRadialGradient(px, py, 100, px, py, 1150); glow.addColorStop(0, "rgba(140,203,163,.34)"); glow.addColorStop(1, "rgba(140,203,163,0)"); ctx.fillStyle = glow; ctx.fillRect(0, 0, W, H);
    const flicks = [0.3, 0.65, 0.95, 1.2, 1.45, 1.68, 1.9, 2.1], pos = flicks.reduce((a, at) => a + Easing.easeOutCubic(clamp((t - at) / 0.24)), 0);
    const z = Easing.easeInOutCubic((t - 2.95) / 0.95), k = lerp(1, W / w, z), cy = lerp(py, H / 2, z);
    const rw = lerp(w, W, z), rh = lerp(h, H, z), rr = R * (1 - z);
    ctx.save(); ctx.shadowColor = "rgba(0,0,0,.6)"; ctx.shadowBlur = 90; ctx.shadowOffsetY = 40; ctx.fillStyle = "#050B08"; ctx.beginPath(); ctx.roundRect(px - rw / 2 - b * k, cy - rh / 2 - b * k, rw + 2 * b * k, rh + 2 * b * k, rr + b * k); ctx.fill(); ctx.restore();
    ctx.save(); ctx.beginPath(); ctx.roundRect(px - rw / 2, cy - rh / 2, rw, rh, rr); ctx.clip();
    for (let i = Math.floor(pos); i <= Math.floor(pos) + 1 && i <= flicks.length; i++) {
      const y = cy - rh / 2 + (i - pos) * rh;
      ctx.save(); ctx.beginPath(); ctx.rect(px - rw / 2, y, rw, rh); ctx.clip();
      if (i === flicks.length) { const s = rh / H; ctx.translate(px - (W * s) / 2, y); ctx.scale(s, s); S.shoesArt(0); }
      else { ctx.translate(px, y + rh / 2); feed(i); }
      ctx.restore();
    }
    // the clock runs on
    const mins = 11 * 60 + 48 + Math.round(60 * clamp(pos / flicks.length)), hh = Math.floor(mins / 60);
    ctx.globalAlpha = 1 - clamp(z * 4); ctx.fillStyle = "rgba(5,11,8,.72)"; ctx.beginPath(); ctx.roundRect(px - 105, cy - rh / 2 + 34, 210, 74, 37); ctx.fill();
    ctx.fillStyle = "#FFFFFF"; ctx.font = "700 46px Manrope"; ctx.textAlign = "center"; ctx.textBaseline = "middle"; ctx.fillText(`${hh}:${String(mins % 60).padStart(2, "0")}`, px, cy - rh / 2 + 73); ctx.textAlign = "left"; ctx.globalAlpha = 1;
    ctx.restore();
    // the thumb
    flicks.forEach((at) => { const d = (t - at + 0.06) / 0.28; if (d < 0 || d > 1) return; ctx.globalAlpha = 0.5 * Math.sin(Math.PI * d); ctx.fillStyle = "#FFFFFF"; ctx.beginPath(); ctx.arc(px + 150, lerp(py + 330, py - 30, Easing.easeOutCubic(d)), 52, 0, TAU); ctx.fill(); ctx.globalAlpha = 1; });
    say(t, [["You said", cue[0], C.onForest], ["\u201cone more video.\u201d", cue[1], C.onForest], ["An hour ago.", cue[2], C.amber]], { y: 305, size: 112, gap: 1.02, out: 2.95 });
  },
  marks(t) {
    const p = Easing.easeInOutCubic(t / 4.1), z = 1.95;
    world(V ? 75 : 60, lerp(-250, -760, p), V ? W * 0.86 : W * 0.77, V ? 1000 : 600, z, () => {
      room(ctx, 5 + t); kidShoes(); drawMarks(t);
      const i = Math.max(0, times.findLastIndex((a) => t >= a - 0.25)), a = clamp((t - times[i]) / 0.3), next = marks[i];
      const lift = 1 - clamp((t - times[i] + 0.25) / 0.25) + clamp((t - times[i] - 0.35) / 0.2);
      pencil(ctx, 12 + 62 * a, next[0], Math.min(1, Math.max(0, lift)));
    });
    say(t, [["Habits can go", cue[0], C.ink], ["the same way.", cue[1], C.ink], ["A day at a time.", cue[2], C.primary]], { y: V ? 640 : 400 });
  },
  // the shoes you grew out of, one pair for each habit
  shelf(t) {
    bg(C.wall);
    const cols = V ? 2 : 4, cw = 400, rh = V ? 372 : 400, at = (i) => [(i % cols) * cw + 200, Math.floor(i / cols) * rh];
    const all = V ? [400, 520, W / 2, 1010, 0.92] : [800, 150, W / 2, 560, 1.04], reel = cut === "reel", n = reel ? 3 : 4, stops = reel ? [-1, 2.1, 3.05, 3.8] : [-1, 0.95, 1.75, 2.7, 3.75];
    const view = (i) => { const [x, y] = at(i), z = V ? 2.3 : 2.35; return [x + (V ? 0 : 0), y + 10, W / 2, H / 2, z]; };
    let v = view(0);
    for (let i = 1; i <= n; i++) v = mix(v, i < n ? view(i) : all, Easing.easeInOutCubic((t - stops[i]) / (i < n ? 0.5 : V ? 0.65 : 0.95)));
    const [wx, wy, sx, sy, z] = v;
    world(wx, wy, sx, sy, z, () => {
      for (let r = 0; r < Math.ceil(TAGS.length / cols); r++) {
        const y = r * rh; ctx.fillStyle = C.wallShade; ctx.fillRect(-2000, y + 26, 5000, 16); ctx.fillStyle = C.post; ctx.fillRect(-2000, y, 5000, 28); ctx.fillStyle = C.postShade; ctx.fillRect(-2000, y + 22, 5000, 6);
      }
      TAGS.forEach(([name, main, deep], i) => {
        const [x, y] = at(i); shoe(ctx, x - 92, y - 1, 0.98, { main: deep, deep: shade(deep), inside: shade(deep) }); shoe(ctx, x - 126, y + 4, 0.98, { main, deep, inside: shade(deep) });
        const swing = Math.sin(t * 2.1 + i * 1.7) * 0.022;
        ctx.save(); ctx.translate(x, y + 14); ctx.rotate(swing); ctx.strokeStyle = C.muted; ctx.lineWidth = 2.5; ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(0, 34); ctx.stroke();
        ctx.fillStyle = "rgba(14,36,23,.12)"; ctx.beginPath(); ctx.roundRect(-118, 36, 240, 76, 12); ctx.fill();
        ctx.fillStyle = C.cream; ctx.beginPath(); ctx.roundRect(-120, 30, 240, 76, 12); ctx.fill(); ctx.fillStyle = C.muted; ctx.beginPath(); ctx.arc(0, 40, 4, 0, TAU); ctx.fill();
        if (name) { ctx.fillStyle = C.ink; ctx.font = "700 47px Caveat"; ctx.textAlign = "center"; ctx.textBaseline = "alphabetic"; ctx.fillText(name, 0, 88); ctx.textAlign = "left"; }
        ctx.restore();
      });
    });
    if (reel) say(t, [["You can outgrow", cue[1], C.primary]], { y: 330, size: 112, out: 2.85 });
    say(t, [["Whatever yours is.", cue[0] + (reel ? 0.35 : V ? 0.15 : 0), C.primary]], { y: V ? 300 : 175, x: V ? X : W / 2 - 425, size: V ? 108 : 104 });
  },
  night(t) {
    world(V ? 75 : 60, lerp(-790, -880, clamp(t / 5.4)), V ? W * 0.86 : W * 0.77, V ? 1000 : 600, 1.95, () => {
      room(ctx, 9); drawMarks(99);
      for (const at of [0.55, 2.0]) {
        const a = clamp((t - at) / 0.45), fade = 1 - smoothstep(at + 0.35, at + 1.0, t); pencilMark(ctx, -935, a, "", fade);
      }
      const at = t < 1.6 ? 0.55 : 2.0, a = clamp((t - at) / 0.45);
      pencil(ctx, 12 + 62 * a, -935, clamp((t - at - 0.6) / 0.4) + clamp((at - t) / 0.3) + smoothstep(3.2, 3.9, t) * 9);
    });
    ctx.save(); ctx.globalCompositeOperation = "multiply"; ctx.globalAlpha = smoothstep(0, 0.45, t); ctx.fillStyle = "#2B5B43"; ctx.fillRect(0, 0, W, H); ctx.restore();
  },
  nomark(t) { S.night(t); say(t, [["But the days", cue[0], C.onForest], ["you didn\u2019t", cue[1], C.onForest], ["leave no mark.", cue[2], C.onForestMuted]], { y: V ? 640 : 400 }); },
  // a list of habits to start, with one line left over
  start(t) {
    drawList(t, ["Run", "Read", "Drink water", ""], [0.9, 1.5, 2.1], 2.95);
    if (t < 3.6) say(t, [["Most habit trackers", cue[0], C.ink], ["are for habits", cue[1], C.ink], ["you want to start.", cue[2], C.muted]], { y: V ? 330 : 430, size: V ? 100 : 92 });
  },
  leave(t) {
    bg(C.wall);
    const ct = clamp(t - 2.5, 0, 2.75), z = Easing.easeInOutCubic((t - 2.1) / 1.2), e = spring(t + 0.1, { stiffness: 150, damping: 19 });
    const w = V ? 660 : 450, px = V ? W / 2 : W * 0.72, py = V ? 1330 : H / 2 + 20, k = 1 + z * (V ? 0.12 : 0.36), fy = V ? py - w * 1.082 : H / 2 + 10;
    ctx.save(); ctx.translate(px, fy); ctx.scale(k, k); ctx.translate(-px, -fy);
    phone(ctx, clip("checkin", ct), px, py + (1 - e) * 900, w, { taps: [[1.0, 277, 390], [1.9, 277, 606]], time: ct });
    ctx.restore();
    const y = V ? 330 : 500, size = V ? 100 : 92;
    say(t, [["Outgrow is for the", cue[0], C.muted], ["ones you want to leave.", cue[1], C.ink]], { y, size: V ? 92 : 86, out: cue[2] - 0.3 });
    say(t, [["Every day you", cue[2], C.muted], ["didn\u2019t, a leaf.", cue[3] - 0.95, C.ink]], { y, size: size + 10 });
  },
  tap(t) {
    bg(C.wall);
    const ct = clamp(t - 1.0, 0, 1.75), z = Easing.easeInOutCubic((t - 0.5) / 1.1), e = spring(t + 0.1, { stiffness: 150, damping: 19 }), w = 660, top = 640, k = 1 + z * 0.36;
    ctx.save(); ctx.translate(W / 2, top + 330); ctx.scale(k, k); ctx.translate(-W / 2, -top - 330 - z * 190);
    phone(ctx, clip("checkin", ct), W / 2, top + w * 1.082 + (1 - e) * 900, w, { taps: [[1.0, 277, 390]], time: ct }); ctx.restore();
    const veil = ctx.createLinearGradient(0, 590, 0, 650); veil.addColorStop(0, C.wall); veil.addColorStop(1, "rgba(221,235,222,0)"); ctx.fillStyle = C.wall; ctx.fillRect(0, 0, W, 591); ctx.fillStyle = veil; ctx.fillRect(0, 590, W, 60);
    const clap = cut === "clap";
    say(t, clap ? [["Every day", cue[0], C.muted], ["you didn\u2019t", cue[1], C.ink]] : [["Every day", cue[0], C.muted], ["you don\u2019t,", cue[1], C.muted], ["tap once.", cue[2], C.ink]], { y: 305, size: 112, gap: 1.02, out: cue[3] - 0.25 });
    say(t, [[clap ? "grows" : "It grows", cue[3], C.primary], ["a leaf.", cue[3] + 0.2, C.primary]], { y: 350, size: 136, gap: 1.02 });
  },
  rings(t) {
    bg(C.forest);
    const s = V ? 500 : 480, k = lerp(1.06, 1, Easing.easeOutCubic(t / 3)), cx = V ? W / 2 : W * 0.725, cy = V ? 1110 : H / 2;
    ctx.save(); ctx.translate(cx, cy); ctx.scale(k, k);
    RINGS.forEach(([name, days, slips], i) => {
      const x = (i % 2 ? 1 : -1) * s * 0.5, y = (i > 1 ? 1 : -1) * s * 0.51, marks = Array.from({ length: days + slips.length }, (_, d) => (slips.includes(d) ? 2 : 1));
      const grow = marks.length * Easing.easeOutCubic((t - 0.1 - i * 0.16) / 2.3) * 1.1, on = marks.slice(0, Math.floor(grow)).filter((m) => m === 1).length;
      ring(ctx, x, y, s * 0.98, marks, grow);
      st.drawText(String(on), x, y + 22, { size: 112, weight: 700, family: "Gabarito", color: C.onForest, align: "center", letterSpacing: -3 });
      st.drawText(name, x, y + 68, { size: 34, weight: 700, family: "Manrope", color: C.onForestMuted, align: "center" });
    });
    ctx.restore();
    say(t, [["Each habit gets", cue[0], C.onForestMuted], ["its own ring.", cue[1], C.onForest]], { y: V ? 330 : 505 });
  },
  urge(t) {
    bg(C.surface);
    // the app's own wave, filling the room and then settling
    const swell = smoothstep(0.6, 2.4, t) - 0.45 * smoothstep(4.2, 7.2, t), base = H * lerp(1.02, V ? 0.62 : 0.5, swell);
    [["#2C6B48", 0.00115, 0.9, 0], ["#1C4531", 0.0015, 1.25, 95]].forEach(([c, f, sp, off], i) => {
      ctx.fillStyle = c; ctx.beginPath(); ctx.moveTo(0, H);
      for (let x = 0; x <= W; x += 12) ctx.lineTo(x, base + off + Math.sin(x * f * TAU + t * sp + i * 2) * 62 * (0.35 + swell));
      ctx.lineTo(W, H); ctx.fill();
    });
    const ct = t + 0.05, swap = spring(t - 3.6, { stiffness: 95, damping: 17 }), e = spring(t + 0.22, { stiffness: 150, damping: 19 });
    const w = V ? 620 : 442, y = V ? 1230 : H / 2;
    if (V) {
      if (swap < 0.995) phone(ctx, clip("urge", ct), W / 2 - swap * 1100, y + (1 - e) * 900, w, { taps: [[0.8, 204, 190]], time: ct });
      if (swap > 0) phone(ctx, clip("breathe", (t - 3.6) * 1 + 0.45), W / 2 + (1 - swap) * 1100, y, w, { dark: true });
    } else {
      const xa = lerp(W * 0.72, W * 0.585, swap);
      phone(ctx, clip("urge", ct), xa, y + (1 - e) * 900, w, { taps: [[0.8, 204, 190]], time: ct });
      if (t > 3.6) phone(ctx, clip("breathe", t - 3.6 + 0.45), lerp(W * 1.25, W * 0.85, swap), y, w, { dark: true });
    }
    const size = V ? 100 : 92, ty = V ? 330 : 300;
    say(t, [["When an urge hits,", cue[0] - 0.15, C.muted], ["ride it out.", cue[1], C.ink]], { y: ty, size, out: 3.45 });
    say(t, [["One slow breath", cue[2], C.muted], ["at a time.", cue[3], C.ink]], { y: ty, size });
  },
  slip(t) {
    bg(C.slipSoft);
    const ct = t + 0.1, e = spring(t + 0.22, { stiffness: 150, damping: 19 });
    phone(ctx, clip("slip", ct), V ? W / 2 : W * 0.72, (V ? 1250 : H / 2) + (1 - e) * 900, V ? 640 : 450, { taps: [[0.7, 114, 390], [2.0, 167, 337], [2.6, 219, 387], [3.7, 195, 802]], time: ct });
    say(t, [["Some days,", cue[0], "#7A6236"], ["you\u2019ll slip.", cue[1], C.ink], ["That\u2019s okay.", cue[2], C.primary]], { y: V ? 260 : 450 });
  },
  // someone else's streak counter
  zero(t) {
    bg("#E7E9E7");
    const e = spring(t + 0.15, { stiffness: 140, damping: 19 }), x = V ? W / 2 : W * 0.72, y = (V ? 1150 : H / 2) + (1 - e) * 900, w = V ? 720 : 640, h = V ? 720 : 620;
    const fall = clamp((t - cue[2]) / 0.55), n = Math.round(27 * (1 - fall)), hit = t > cue[2] + 0.55 ? Math.exp(-(t - cue[2] - 0.55) * 9) * 14 : 0;
    ctx.save(); ctx.shadowColor = "rgba(40,48,44,.18)"; ctx.shadowBlur = 60; ctx.shadowOffsetY = 26; ctx.fillStyle = "#FFFFFF"; ctx.beginPath(); ctx.roundRect(x - w / 2, y - h / 2, w, h, 56); ctx.fill(); ctx.restore();
    st.drawText(String(n), x, y + 90 + hit, { size: 380, weight: 700, family: "Gabarito", color: fall < 1 ? "#4A524E" : "#A3AAA6", align: "center", letterSpacing: -10 });
    st.drawText("day streak", x, y + 196, { size: 52, weight: 600, family: "Manrope", color: "#6B736F", align: "center" });
    say(t, [["Many trackers", cue[0], "#5F6763"], ["send you back", cue[1], C.ink], ["to zero.", cue[2], C.ink]], { y: V ? 330 : 450 });
  },
  amber(t) {
    bg(C.forest);
    const s = V ? 940 : 900, cx = V ? W / 2 : W * 0.7, cy = V ? 1130 : H / 2, r = s * 0.41, land = 1.35;
    ring(ctx, cx, cy, s, Array(27).fill(1), 40);
    const step = TAU / 30, at = (i) => Math.PI / 2 + step * (i + 0.5);
    // the vine carries on past the slip
    const reach = 27 + clamp((t - land + 0.1) / 0.25) + clamp((t - 2.4) / 0.4) + clamp((t - 2.9) / 0.4);
    if (reach > 27) { ctx.strokeStyle = C.leaf; ctx.lineWidth = s * 0.02; ctx.lineCap = "round"; ctx.beginPath(); ctx.arc(cx, cy, r, at(26), Math.PI / 2 + step * reach); ctx.stroke(); }
    const a = at(27), lx = cx + r * Math.cos(a), ly = cy + r * Math.sin(a), out = 27 % 2 === 0 ? -1 : 1, rest = a + Math.PI / 2 + out * 2.2;
    const f = clamp((t - 0.2) / (land - 0.2)), fall = Easing.easeInOutCubic(f), L = s * 0.1;
    if (t > 0.2) { const settle = t > land ? Math.exp(-(t - land) * 5) * Math.sin((t - land) * 16) * 0.35 : 0;
      leafShape(ctx, lerp(lx + 250, lx, fall) + Math.sin(f * 8) * 60 * (1 - f), lerp(-120, ly, fall), rest + (1 - f) * Math.sin(f * 9) * 1.4 + (1 - fall) * 2 + settle, L * lerp(1.7, 1.12, fall), L * 0.5 * lerp(1.7, 1.12, fall), C.amber); }
    [[28, 2.5], [29, 3.0]].forEach(([i, w]) => { const g = Easing.easeOutBack((t - w) / 0.45, 1.6); if (t < w) return; const b = at(i), o = i % 2 === 0 ? -1 : 1; leafShape(ctx, cx + r * Math.cos(b), cy + r * Math.sin(b), b + Math.PI / 2 + o * 0.75, s * 0.125 * g, s * 0.055 * g, C.leaf); });
    const n = 27 + (t > 2.5 ? 1 : 0) + (t > 3.0 ? 1 : 0);
    st.drawText(String(n), cx, cy + 50, { size: 250, weight: 700, family: "Gabarito", color: C.onForest, align: "center", letterSpacing: -6 });
    st.drawText("clean days", cx, cy + 122, { size: 46, weight: 600, family: "Manrope", color: C.onForestMuted, align: "center" });
    say(t, cut === "reel" ? [["If you slip,", cue[0], C.onForestMuted], ["that\u2019s okay.", cue[1], C.onForest], ["Your leaves stay.", cue[2], C.leaf]] : [["Here, you keep", cue[0], C.onForestMuted], ["every day", cue[1], C.onForest], ["you\u2019ve grown.", cue[2], C.onForest]], { y: V ? 305 : 450, size: V ? 100 : 98 });
  },
  insights(t) {
    bg(C.surface);
    const e = spring(t + 0.22, { stiffness: 150, damping: 19 }), k = 1 + t * 0.03;
    ctx.save(); const px = V ? W / 2 : W * 0.72, py = V ? 1260 : H / 2 + 120; const top = V ? 540 : py; ctx.translate(px, top); ctx.scale(k, k);
    phone(ctx, insights, 0, (V ? 640 * 1.082 + 18 : 0) + (1 - e) * 900, V ? 640 : 560, { noBar: true }); ctx.restore();
    say(t, [["You learn", cue[0] - 0.15, C.muted], ["what sets it off.", cue[1], C.ink]], { y: V ? 330 : 505 });
  },
  // the vine, past the amber leaf and on
  going(t) {
    bg(C.wall);
    const u = 260 + 620 * t, yAt = (x) => Math.sin(x / 330) * 95 + Math.sin(x / 140) * 22, z = V ? 1.25 : 1.2;
    world(u, 0, V ? W * 0.74 : W * 0.7, V ? 1120 : 730, z, () => {
      ctx.strokeStyle = C.primary; ctx.lineWidth = 15; ctx.lineCap = ctx.lineJoin = "round"; ctx.beginPath();
      for (let x = u - 1700; x <= u; x += 10) x === u - 1700 ? ctx.moveTo(x, yAt(x)) : ctx.lineTo(x, yAt(x)); ctx.stroke();
      for (let i = -12; i < 40; i++) {
        const x = i * 92, g = Easing.easeOutBack(clamp((u - x) / 190), 1.5); if (u <= x) break; if (x < u - 1700) continue;
        const slip = i === 7, a = Math.atan2(yAt(x + 4) - yAt(x), 4);
        leafShape(ctx, x, yAt(x), a + (slip ? 1.9 : i % 2 ? 0.85 : -0.85), (slip ? 138 : 132) * g, 60 * g, slip ? C.amber : i % 3 ? C.clean : "#5DB384");
      }
    });
    say(t, [["And you keep going.", cue[0], C.ink], ["That\u2019s what counts.", cue[1], C.primary]], { y: V ? 330 : 235 });
  },
  door(t) {
    const d = t < 0.95 ? Easing.easeInCubic(clamp((t - 0.1) / 0.85)) * 0.93 + 0.07 : 1, hit = t > 0.95 ? Math.exp(-(t - 0.95) * 11) * 8 : 0, z = (V ? 1.12 : 1.02) * (1 + t * 0.008);
    world(580, V ? -900 : -640, W / 2 + hit * Math.cos(t * 70), H / 2, z, () => room(ctx, 14 + t, { door: d }));
    const size = V ? 96 : 90, y = V ? 830 : 340;
    (cut === "reel" ? [["No feed.", cue[0]], ["No ads.", cue[1]], ["It can\u2019t go online.", cue[2]]] : [["No account.", cue[0]], ["No ads.", cue[1]], ["No internet access.", cue[2]]]).forEach(([s, at], i) => {
      if (t < at) return; const p = Easing.easeOutQuart((t - at) / 0.45);
      st.drawText(s, W / 2, y + i * size * 1.22 + (1 - p) * 26, { size, weight: 700, family: "Gabarito", color: C.onForest, align: "center", alpha: p, letterSpacing: -2 });
    });
  },
  plant(t) {
    const p = Easing.easeInOutCubic(t / 4.6), z = V ? lerp(3.0, 1.42, p) : lerp(2.9, 1.12, p);
    const [wx, wy, sx, sy] = V ? mix([-190, -90, W / 2, 900], [-90, 40, W / 2, 1230], p) : mix([-150, -90, W * 0.68, 640], [-60, 40, W * 0.68, 975], p);
    world(wx, wy, sx, sy, z, () => {
      room(ctx, 22 + t, { light: 140 }); drawMarks(99);
      shoe(ctx, -262, -7, 1, { main: C.amberDeep, deep: "#A87317" }); plant(ctx, 0.05 + 0.95 * Easing.easeInOutCubic(t / 5.2)); shoe(ctx, -300, 14, 1, kid);
    });
    const size = V ? 96 : 84, y = V ? 1420 : 210, ink = V ? C.onForest : C.ink;
    say(t, [["One day you\u2019ll notice", cue[0], ink], ["you haven\u2019t thought", cue[1], ink], ["about it in a while.", cue[2], ink]], { y, size, out: cue[3] - 0.3 });
    say(t, [["That\u2019s", cue[3], V ? "#F3CF8A" : C.primary], ["outgrowing it.", cue[4], V ? "#F3CF8A" : C.primary]], { y: y + (V ? 50 : 60), size: V ? 124 : 128 });
    // hand over to the end card through a leaf
    const w = Easing.easeInCubic((t - 6.45) / 0.55); if (w > 0) leafShape(ctx, V ? W * 0.3 : W * 0.55, H * 1.05, -1.1, w * 9000, w * 8600, C.forest);
  },
  end(t, play) {
    bg(C.forest);
    const cx = W / 2, cy = V ? 780 : 370, g = spring(t - 0.05, { stiffness: 110, damping: 15 });
    ctx.save(); ctx.translate(cx, cy); ctx.scale(0.42 * g, 0.42 * g); ctx.rotate((1 - g) * -0.7); ctx.translate(-292, -292); ctx.fillStyle = C.leaf; ctx.fill(new Path2D(LOGO), "evenodd"); ctx.restore();
    const line = (s, y, size, color, at, weight = 700, family = "Gabarito") => { if (t < at) return; const p = Easing.easeOutQuart((t - at) / 0.5); st.drawText(s, cx, y + (1 - p) * 26, { size, weight, family, color, align: "center", alpha: p, letterSpacing: family === "Gabarito" ? -size * 0.018 : 0 }); };
    line("Outgrow", cy + 262, V ? 150 : 140, C.onForest, cue[0]);
    if (V) { line("You don\u2019t beat a habit.", cy + 400, 70, C.onForestMuted, cue[1]); line("You outgrow it.", cy + 482, 70, C.leaf, cue[2]); }
    else {
      // one line, in two halves
      const font = { size: 62, weight: 700, family: "Gabarito", letterSpacing: -1.1 }; ctx.font = "700 62px Gabarito"; ctx.letterSpacing = "-1.1px";
      const a = "You don\u2019t beat a habit. ", b = "You outgrow it.", wa = ctx.measureText(a).width, x = cx - (wa + ctx.measureText(b).width) / 2; ctx.letterSpacing = "0px";
      [[a, x, cue[1], C.onForestMuted], [b, x + wa, cue[2], C.leaf]].forEach(([s, sx, at, color]) => { if (t < at) return; const p = Easing.easeOutQuart((t - at) / 0.5); st.drawText(s.trim(), sx, cy + 372 + (1 - p) * 26, { ...font, color, alpha: p }); });
    }
    if (!play) line("Free for Android at outgroww.vercel.app", cy + (V ? 640 : 510), 36, C.onForest, cue[3], 700, "Manrope");
  },
  qr(t) {
    bg(C.forest);
    const cx = W / 2, g = spring(t - 0.05, { stiffness: 120, damping: 16 }), q = 540, top = 660, cell = q / QR.length, pad = cell * 4;
    ctx.save(); ctx.translate(cx, 262); ctx.scale(0.17 * g, 0.17 * g); ctx.translate(-292, -292); ctx.fillStyle = C.leaf; ctx.fill(new Path2D(LOGO), "evenodd"); ctx.restore();
    const line = (s, y, size, color, at, family = "Gabarito", x = cx, align = "center") => { if (t < at) return; const p = Easing.easeOutQuart((t - at) / 0.45); st.drawText(s, x, y + (1 - p) * 24, { size, weight: 700, family, color, align, alpha: p, letterSpacing: family === "Gabarito" ? -size * 0.018 : 0 }); };
    line("Get Outgrow.", 425, 112, C.onForest, cue[0]);
    ctx.save(); ctx.translate(cx, top + q / 2); ctx.scale(g, g); ctx.translate(-q / 2, -q / 2);
    ctx.fillStyle = "#FFFFFF"; ctx.beginPath(); ctx.roundRect(-pad, -pad, q + 2 * pad, q + 2 * pad, 44); ctx.fill();
    ctx.fillStyle = "#10241A"; QR.forEach((row, y) => [...row].forEach((c, x) => { if (c === "1") ctx.fillRect(x * cell - 0.3, y * cell - 0.3, cell + 0.6, cell + 0.6); })); ctx.restore();
    line("outgroww.vercel.app", 1365, 62, C.onForest, 0.45, "Manrope");
    line("On this phone? Screenshot it, then scan.", 1425, 36, C.onForestMuted, 0.75, "Manrope");
    line(cut === "reel" ? "It\u2019s free." : "Free for Android.", 530, 88, C.leaf, cue[1]);
    line({ reel: "Then put the phone down.", day41: "Day 42 starts tomorrow.", wave: "Save this for later.", clap: "And well done today." }[cut], 1540, 72, C.onForest, cue[2]);
  },
  endplay(t) { S.end(t, true); },
};
Object.assign(S, reelScenes({ st, ctx, W, H, clip, say, bg, drawList, mix, cue: () => cue }));
await Promise.all([...waits, document.fonts.load("700 40px Gabarito"), document.fonts.load("700 40px Manrope"), document.fonts.load("600 40px Manrope"), document.fonts.load("700 40px Caveat")]);
st.start((t) => {
  const sc = scenes.findLast((s) => t >= s.t0 - 1e-6) || scenes[0];
  cue = (sc.text || []).map((v) => v * sc.k);
  ctx.globalAlpha = 1; S[sc.id]((t - sc.t0) * sc.k);
});
