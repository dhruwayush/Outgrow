import { ExplainerStage } from "/core/runtime/stage.js";
import { clamp, lerp, Easing, smoothstep, spring, TAU } from "/core/runtime/motion.js";
import { C, LOGO, room, shoe, kid, grown, leg, pencil, pencilMark, plant, ring, leafShape, phone } from "./art.js";
import { layout } from "./timeline.js";

const q = new URLSearchParams(location.search), cut = q.get("cut") || "film";
const { scenes, total } = layout(cut);
const st = new ExplainerStage({ id: "outgrow-" + cut, title: "Outgrow", duration: total, fps: 30, bg: C.forest });
const { ctx } = st, V = st.isPortrait, W = st.W, H = st.H;

/* ---------- footage ---------- */
const clips = {}, frames = { checkin: 150, urge: 255, slip: 210, breathe: 240 }, waits = [];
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
const kidShoes = () => { shoe(ctx, -262, -7, 1, { main: C.amberDeep, deep: "#A87317" }); shoe(ctx, -300, 14, 1, kid); };

/* ---------- scenes: t is scene time in its own base seconds ---------- */
const S = {
  shoes(t) {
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
    const ink = V ? C.onForest : C.ink;
    say(t, [["You never quit", cue[0], ink], ["these shoes.", cue[1], ink], ["You outgrew them.", cue[2], V ? "#F3CF8A" : C.primary]], { y: V ? 1390 : 235, size: V ? 112 : 104 });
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
  night(t, sprout) {
    world(V ? 75 : 60, lerp(-790, -880, clamp(t / 5.4)), V ? W * 0.86 : W * 0.77, V ? 1000 : 600, 1.95, () => {
      room(ctx, 9); drawMarks(99);
      for (const at of [0.55, 2.0]) {
        const a = clamp((t - at) / 0.45), fade = 1 - smoothstep(at + 0.35, at + 1.0, t); pencilMark(ctx, -935, a, "", fade);
      }
      const at = t < 1.6 ? 0.55 : 2.0, a = clamp((t - at) / 0.45);
      if (t < 4) pencil(ctx, 12 + 62 * a, -935, clamp((t - at - 0.6) / 0.4) + clamp((at - t) / 0.3) + smoothstep(3.2, 3.9, t) * 9);
    });
    ctx.save(); ctx.globalCompositeOperation = "multiply"; ctx.globalAlpha = smoothstep(0, 0.45, t); ctx.fillStyle = "#2B5B43"; ctx.fillRect(0, 0, W, H); ctx.restore();
    if (sprout !== undefined) {
      const z = 1.95, sx = (V ? W * 0.86 : W * 0.77) + (12 - (V ? 75 : 60)) * z, sy = (V ? 1000 : 600) + (-935 + lerp(790, 880, clamp(t / 5.4))) * z;
      const g = spring(sprout - 0.3, { stiffness: 150, damping: 13 }), wipe = Easing.easeInCubic((sprout - 1.0) / 0.55);
      leafShape(ctx, sx, sy, lerp(-0.75, -0.2, wipe), 150 * g + wipe * 9000, 68 * g + wipe * 8200, wipe > 0.55 ? C.wall : C.leaf, wipe > 0 ? null : "#5FAE80");
    }
  },
  nomark(t) { S.night(t); say(t, [["But a day", cue[0], C.onForest], ["you didn\u2019t smoke", cue[1], C.onForest], ["leaves no mark.", cue[2], C.onForestMuted]], { y: V ? 640 : 400 }); },
  leaf(t) {
    if (t < 1.56) { S.night(4 + t, t); say(t, [["So Outgrow", cue[0], C.onForest]], { y: V ? 330 : 500 }); return; }
    S.checkin(t - 1.56, true);
  },
  checkin(t, joined) {
    bg(C.wall);
    const ct = clamp(t - (joined ? 0.44 : 0.4), 0, 5), z = Easing.easeInOutCubic((t - 0.55) / 1.1) * 1, e = spring(t + 0.22, { stiffness: 150, damping: 19 });
    // push in on the card the thumb is about to touch
    const w = V ? 660 : 450, px = V ? W / 2 : W * 0.72, py = V ? 1290 : H / 2 + 20, k = 1 + z * (V ? 0.32 : 0.62);
    ctx.save(); const fx = px, fy = V ? py - w * 1.082 : py - w * 0.26;
    ctx.translate(fx, V ? fy : lerp(fy, H / 2, z)); ctx.scale(k, k); ctx.translate(-fx, -fy);
    phone(ctx, clip("checkin", ct), px, py + (1 - e) * 900, w, { taps: [[1.0, 277, 390]], time: ct });
    ctx.restore();
    say(t, joined ? [["So Outgrow", -1, C.muted], ["gives it a leaf.", cue[1] - 1.56, C.ink]] : [["Every day you", cue[0] - 0.15, C.muted], ["didn\u2019t, a leaf.", cue[1], C.ink]], { y: V ? 330 : 500 });
  },
  ring(t) {
    bg(C.forest);
    const grow = lerp(4, 27, clamp(t / 4.1)), s = V ? 940 : 900, cx = V ? W / 2 : W * 0.7, cy = V ? 1130 : H / 2, k = lerp(1.12, 1, Easing.easeOutCubic(t / 4.4));
    ctx.save(); ctx.translate(cx, cy); ctx.scale(k, k);
    ring(ctx, 0, 0, s, Array(27).fill(1), grow + (t > 4 ? (t - 4) * 4 : 0));
    ctx.restore();
    const day = Math.min(27, Math.floor(grow));
    st.drawText(String(day), cx, cy + 50, { size: 250, weight: 700, family: "Gabarito", color: C.onForest, align: "center", letterSpacing: -6 });
    st.drawText("clean days", cx, cy + 122, { size: 46, weight: 600, family: "Manrope", color: C.onForestMuted, align: "center" });
    say(t, cut === "play" ? [["Every clean day,", cue[0] - 0.15, C.onForestMuted], ["the vine grows.", cue[1], C.onForest]] : [["Every day you", cue[0], C.onForestMuted], ["didn\u2019t, a leaf.", cue[1], C.onForest]], { y: V ? 330 : 505, size: V ? 100 : 92 });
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
    phone(ctx, clip("slip", ct), V ? W / 2 : W * 0.72, (V ? 1250 : H / 2) + (1 - e) * 900, V ? 640 : 450, { taps: [[0.7, 114, 390], [2.0, 63, 337], [2.6, 219, 387], [3.7, 195, 802]], time: ct });
    say(t, [["And if you slip,", cue[0] - 0.15, "#7A6236"], ["that\u2019s a leaf too.", cue[1], C.ink]], { y: V ? 330 : 505 });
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
    say(t, [["All you\u2019ve grown", cue[0], C.onForestMuted], ["is still there.", cue[1], C.onForest]], { y: V ? 330 : 505, size: V ? 100 : 92 });
  },
  insights(t) {
    bg(C.surface);
    const e = spring(t + 0.22, { stiffness: 150, damping: 19 }), k = 1 + t * 0.03;
    ctx.save(); const px = V ? W / 2 : W * 0.72, py = V ? 1260 : H / 2 + 120; const top = V ? 540 : py; ctx.translate(px, top); ctx.scale(k, k);
    phone(ctx, insights, 0, (V ? 640 * 1.082 + 18 : 0) + (1 - e) * 900, V ? 640 : 560, { noBar: true }); ctx.restore();
    say(t, [["You start to see", cue[0] - 0.15, C.muted], ["what sets it off.", cue[1], C.ink]], { y: V ? 330 : 505 });
  },
  door(t) {
    const d = t < 0.95 ? Easing.easeInCubic(clamp((t - 0.1) / 0.85)) * 0.93 + 0.07 : 1, hit = t > 0.95 ? Math.exp(-(t - 0.95) * 11) * 8 : 0, z = (V ? 1.12 : 1.02) * (1 + t * 0.008);
    world(580, V ? -900 : -640, W / 2 + hit * Math.cos(t * 70), H / 2, z, () => room(ctx, 14 + t, { door: d }));
    const size = V ? 96 : 90, y = V ? 830 : 340;
    [["No account.", cue[0]], ["No ads.", cue[1]], ["No internet access.", cue[2]]].forEach(([s, at], i) => {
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
  endplay(t) { S.end(t, true); },
};
await Promise.all([...waits, document.fonts.load("700 40px Gabarito"), document.fonts.load("700 40px Manrope"), document.fonts.load("600 40px Manrope"), document.fonts.load("700 40px Caveat")]);
st.start((t) => {
  const sc = scenes.findLast((s) => t >= s.t0 - 1e-6) || scenes[0];
  cue = (sc.text || []).map((v) => v * sc.k);
  ctx.globalAlpha = 1; S[sc.id]((t - sc.t0) * sc.k);
});
