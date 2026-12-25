// Scenes used only by the three later reels: day41, wave and clap.
import { clamp, lerp, Easing, smoothstep, spring, TAU } from "/core/runtime/motion.js";
import { C, leafShape, phone } from "./art.js";

export function reelScenes({ st, ctx, W, H, clip, say, bg, cue, drawList, mix }) {
  const box = (x, y, w, h, r, c) => { ctx.fillStyle = c; ctx.beginPath(); ctx.roundRect(x, y, w, h, r); ctx.fill(); };
  const dot = (x, y, r, c) => { ctx.fillStyle = c; ctx.beginPath(); ctx.arc(x, y, r, 0, TAU); ctx.fill(); };
  const touch = (x, y, a, r = 46) => { ctx.save(); ctx.globalAlpha *= a; dot(x, y, r, "rgba(23,41,31,.34)"); ctx.strokeStyle = "rgba(255,255,255,.85)"; ctx.lineWidth = 5; ctx.stroke(); ctx.restore(); };

  /* ---------- day41: a wall of tally marks that turn into leaves ---------- */
  // 41 marks in groups of five, three groups to a row
  const spot = (i) => { const g = Math.floor(i / 5), n = i % 5; return { x: 124 + (g % 3) * 286, y: 690 + Math.floor(g / 3) * 280, n }; };
  const wobble = (i) => Math.sin(i * 12.9898) * 6;
  function tally(i, p, color, alpha = 1) {
    if (p <= 0 || alpha <= 0) return; const { x, y, n } = spot(i), slash = n === 4;
    const a = slash ? [x - 22, y + 150] : [x + n * 50 + wobble(i), y + wobble(i + 3)], b = slash ? [x + 184, y + 34] : [x + n * 50 + wobble(i + 7) * 0.6, y + 184 + wobble(i + 5)];
    ctx.save(); ctx.globalAlpha *= alpha; ctx.strokeStyle = color; ctx.lineWidth = 13; ctx.lineCap = "round"; ctx.beginPath(); ctx.moveTo(...a); ctx.lineTo(lerp(a[0], b[0], p), lerp(a[1], b[1], p)); ctx.stroke(); ctx.restore();
  }
  function marks41(t) {
    const [, tNight, tZero, tStill, tHappened, tKeep, tSlip, tStay] = cue();
    const night = smoothstep(tNight, tNight + 0.8, t) * (1 - smoothstep(tStill - 0.1, tStill + 0.5, t)), grow = smoothstep(tKeep - 0.25, tKeep + 0.35, t);
    bg(C.wall); ctx.globalAlpha = night; bg("#14261C"); ctx.globalAlpha = 1;
    // forest green rises behind the marks as they turn into leaves
    if (grow > 0) { ctx.fillStyle = C.forest; ctx.fillRect(0, H * (1 - grow), W, H * grow + 1); }
    const wiped = (t - tZero + 0.25) / 0.75, ink = night > 0.5 ? "#8FA698" : "#3C4F45";
    for (let i = 0; i < 41; i++) {
      const { x, y, n } = spot(i), order = i / 41, cx = x + (n === 4 ? 82 : n * 50);
      const drawn = t < 1.2 ? (i < 38 ? 1 : clamp((t - 0.1 - (i - 38) * 0.22) / 0.18)) : 1;
      const gone = clamp((wiped - (cx / W) * 0.7) / 0.3), back = clamp((t - tStill - 0.1 - order * 1.35) / 0.16), leaf = spring(t - tKeep - 0.1 - order * 0.55, { stiffness: 170, damping: 14 });
      const turning = t > tKeep + 0.1 + order * 0.55;
      if (!turning) { if (gone < 1) tally(i, drawn, ink, 1 - gone); else tally(i, back, "#3C4F45"); if (gone >= 1 && back < 1) tally(i, 1, "#8FA698", 0.1 * night); }
      else { const sway = Math.sin(t * 1.6 + i) * 0.05, slash = n === 4;
        ctx.save(); if (slash) leafShape(ctx, x - 22, y + 158, -0.5 + sway, 226 * leaf, 46 * leaf, "#A9DDBB", C.clean); else leafShape(ctx, x + n * 50, y + 190, -Math.PI / 2 + wobble(i) * 0.02 + sway, 190 * leaf, 44 * leaf, C.leaf, C.clean); ctx.restore(); }
    }
    // the streak counter
    const z = spring(t - tZero, { stiffness: 190, damping: 15 }), zOut = 1 - smoothstep(tStill - 0.15, tStill + 0.1, t);
    if (t > tZero && zOut > 0) { st.drawText("0", W / 2, 1230, { size: 640 * (0.7 + 0.3 * z), weight: 700, family: "Gabarito", color: "#E7E9E7", align: "center", alpha: zOut * clamp((t - tZero) / 0.12), letterSpacing: -12 }); st.drawText("day streak", W / 2, 1350, { size: 58, weight: 600, family: "Manrope", color: "#A9B9AF", align: "center", alpha: zOut }); }
    // one amber leaf comes down beside them
    if (t > tSlip) {
      const f = clamp((t - tSlip) / 1.15), fall = Easing.easeInOutCubic(f), s = spot(41);
      leafShape(ctx, lerp(W + 40, s.x + s.n * 50 + 4, fall) + Math.sin(f * 9) * 70 * (1 - f), lerp(330, s.y + 190, fall), -Math.PI / 2 + (1 - f) * Math.sin(f * 10) * 1.5 + (1 - fall) * 2.4, lerp(270, 190, fall), lerp(76, 52, fall), C.amber, C.amberDeep);
    }
    const o = { y: 305, size: 118, gap: 1.02 };
    say(t, [["41 days clean.", cue()[0], C.ink]], { ...o, out: tNight - 0.1 });
    say(t, [["Then one", tNight, C.onForest], ["bad night.", tNight + 0.25, C.onForest]], { ...o, out: tZero - 1.8 });
    say(t, [["Your streak says", tZero - 1.5, C.onForest]], { ...o, size: 108, out: tStill - 0.25 });
    say(t, [["But you still", tStill, C.ink], ["did 41 days.", tStill + 0.45, C.ink]], { ...o, out: tKeep - 0.35 });
    say(t, [["They happened.", tHappened, C.primary]], { ...o, y: 305 + 2 * 118 * 1.02, size: 104, out: tKeep - 0.35 });
    say(t, [["Outgrow", tKeep, C.onForest], ["keeps them.", tKeep + 0.3, C.onForest]], { ...o, out: tSlip - 0.3 });
    say(t, [["A slip is one", tSlip, C.onForestMuted], ["amber leaf.", tSlip + 0.7, C.amber]], { ...o, size: 106, out: 1e9 });
    say(t, [["The green ones stay.", tStay, C.leaf]], { ...o, y: 305 + 2 * 106 * 1.06, size: 96 });
  }
  // logging the slip, then the next day
  function after(t) {
    bg(C.slipSoft); const day = spring(t - cue()[2] + 0.3, { stiffness: 95, damping: 17 }), p = smoothstep(0, 1, day);
    ctx.globalAlpha = clamp(p); bg(C.wall); ctx.globalAlpha = 1;
    const e = spring(t + 0.22, { stiffness: 150, damping: 19 }), y = 1260, w = 640, ct = t + 0.95, nt = t - cue()[2];
    if (day < 0.995) phone(ctx, clip("slip", ct), W / 2 - day * 1100, y + (1 - e) * 900, w, { taps: [[2.0, 167, 337], [2.6, 219, 387]], time: ct });
    if (t > cue()[2] - 0.3) phone(ctx, clip("checkin", Math.min(nt + 0.25, 1.75)), W / 2 + (1 - day) * 1100, y, w, { taps: [[1.0, 277, 390]], time: nt + 0.25 });
    say(t, [["Write down", cue()[0], C.ink], ["what set it off.", cue()[1], C.ink]], { y: 305, size: 112, gap: 1.02, out: cue()[2] - 0.3 });
    say(t, [["Tomorrow,", cue()[2], C.muted], ["keep going.", cue()[3], C.primary]], { y: 305, size: 112, gap: 1.02 });
  }

  /* ---------- wave: ten seconds of breathing over the app's own wave ---------- */
  const sea = (x, base, t, i, amp) => base + [0, 95][i] + Math.sin(x * [0.00115, 0.0015][i] * TAU + t * [0.9, 1.25][i] + i * 2) * amp;
  function water(t, base, amp) {
    ["#2C6B48", "#1C4531"].forEach((c, i) => { ctx.fillStyle = c; ctx.beginPath(); ctx.moveTo(0, H); for (let x = 0; x <= W; x += 12) ctx.lineTo(x, sea(x, base, t, i, amp)); ctx.lineTo(W, H); ctx.fill(); });
  }
  const IN = 4, OUT = 6, sine = (p) => 0.5 - 0.5 * Math.cos(Math.PI * clamp(p));
  function pause(t) {
    const [, , t0, tOut, tWave, tFight, tRide] = cue(), s = t - t0;
    const air = s < 0 ? 0 : s < IN ? sine(s / IN) : 1 - sine(clamp((s - IN) / OUT));
    bg("#DCEBE0"); const after = smoothstep(t0 + IN + OUT - 0.3, t0 + IN + OUT + 1, t);
    const front = () => water(t, lerp(lerp(1560, 1130, air), 1180, after), lerp(lerp(34, 60, air), 74, after)); front();
    // a button that's about to be pressed, and then isn't
    const m = Easing.easeInOutCubic((t - t0 + 0.55) / 0.6), drop = Easing.easeInOutCubic((t - t0 - IN - OUT + 0.1) / 0.9), done = 1, level = lerp(lerp(1560, 1130, air), 1180, after);
    const cy = lerp(1010, sea(W / 2, level, t, 0, lerp(lerp(34, 60, air), 74, after)) - 62, drop);
    {
      const r = lerp(lerp(150, 300, air), 74, drop), w = lerp(700, 2 * r, m), h = lerp(210, 2 * r, m), near = Easing.easeOutCubic(clamp(t / 0.55)), stop = t > 0.55 ? Math.sin((t - 0.55) * 26) * 9 * Math.exp(-(t - 0.55) * 5) : 0;
      ctx.save(); ctx.globalAlpha = done; ctx.save(); ctx.shadowColor = "rgba(14,36,23,.28)"; ctx.shadowBlur = 50; ctx.shadowOffsetY = 22; ctx.fillStyle = mixHex("#D9683F", "#8CCBA3", m); ctx.beginPath(); ctx.roundRect(W / 2 - w / 2, cy - h / 2, w, h, h / 2); ctx.fill(); ctx.restore();
      if (m < 0.5) st.drawText("Just one more", W / 2, cy + 28, { size: 82, weight: 700, family: "Gabarito", color: "#FFFFFF", align: "center", alpha: (1 - m * 2) * done, letterSpacing: -1.4 });
      if (m > 0.6 && s < IN + OUT) st.drawText(String(Math.ceil(clamp(IN + OUT - Math.max(0, s), 0.01, 10))), W / 2, cy + 62, { size: 190, weight: 700, family: "Gabarito", color: C.forest, align: "center", alpha: clamp((m - 0.6) / 0.4) * done, letterSpacing: -4 });
      ctx.restore();
      const back = smoothstep(t0 - 0.7, t0 - 0.2, t); if (back < 1) touch(W / 2 + 190 + back * 200, lerp(cy + 520, cy + 165, near) + stop + back * 420, 1 - back, 62);
    }
    if (drop > 0.98) front();
    const o = { y: 330, size: 128, gap: 1.02 };
    say(t, [["Don\u2019t do it yet.", cue()[0], C.ink]], { ...o, out: t0 - 0.35 });
    say(t, [["Give me 10 seconds.", cue()[1], C.primary]], { ...o, y: 455, size: 94, out: t0 - 0.35 });
    say(t, [["Breathe in.", t0, C.ink]], { ...o, out: tOut - 0.3 });
    say(t, [["And slowly, out.", tOut, C.ink]], { ...o, size: 122, out: tWave - 0.3 });
    say(t, [["An urge", tWave, C.muted], ["is like a wave.", tWave + 0.35, C.ink]], { ...o, size: 122, out: tFight - 0.3 });
    say(t, [["Don\u2019t fight it.", tFight, C.muted], ["Just ride it.", tRide, C.primary]], { ...o, size: 122 });
  }
  const hex = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
  const mixHex = (a, b, p) => { const x = hex(a), y = hex(b); return `rgb(${x.map((v, i) => Math.round(lerp(v, y[i], clamp(p)))).join(",")})`; };
  const things = [
    () => { box(-62, -118, 124, 236, 24, "#17291F"); box(-52, -106, 104, 212, 16, "#7FB0B5"); box(-34, -78, 68, 78, 12, "#DDEBF2"); box(-34, 18, 68, 14, 7, "#DDEBF2"); box(-34, 46, 44, 14, 7, "#DDEBF2"); },
    () => { dot(0, 0, 108, "#C98F5A"); dot(0, -6, 98, "#E39A9A"); dot(0, 0, 38, "#C98F5A"); dot(0, 4, 32, "#DCEBE0"); [[-60, -40, .5], [-20, -72, -.6], [40, -62, .9], [68, -14, .1], [52, 48, -.8], [-8, 68, .3], [-66, 30, 1.2]].forEach(([x, y, a], i) => { ctx.save(); ctx.translate(x, y); ctx.rotate(a); box(-13, -4, 26, 9, 4, ["#FFF8E8", "#E8B75A", "#7FB0B5"][i % 3]); ctx.restore(); }); },
    () => { ctx.save(); ctx.rotate(-0.32); box(-130, -21, 260, 42, 8, "#FFFEFA"); box(62, -21, 68, 42, 8, "#D9A35A"); box(50, -21, 12, 42, 0, "#C98F2B"); ctx.restore(); },
  ];
  function same(t) {
    bg("#DCEBE0"); const lift = smoothstep(0, 1.2, t), base = lerp(1180, 1130, lift), amp = lerp(74, 96, lift);
    const [a, b, c, d] = cue(), gone = 1 - smoothstep(0, 0.35, t);
    if (gone > 0) { ctx.globalAlpha = gone; dot(W / 2, sea(W / 2, base, t + 15.4, 0, amp) - 62, 74, "#8CCBA3"); ctx.globalAlpha = 1; }
    [[a, 215], [b, 540], [c, 850]].forEach(([at, x], i) => { if (t < at) return; const g = spring(t - at, { stiffness: 150, damping: 13 }), y = sea(x, base, t + 15.4, 0, amp), slope = (sea(x + 20, base, t + 15.4, 0, amp) - y) / 20;
      ctx.save(); ctx.translate(x, y - [118, 118, 62][i] - (1 - g) * 500); ctx.rotate(slope * 1.1); ctx.scale(1.12, 1.12); things[i](); ctx.restore(); });
    water(t + 15.4, base, amp);
    const o = { y: 330, size: 118, gap: 1.02, out: d - 0.3 };
    say(t, [["Scrolling.", a, C.ink], ["Sugar.", b, C.ink], ["A cigarette.", c, C.ink]], o); say(t, [["Same wave.", d, C.primary]], { y: 420, size: 158 });
  }
  function ride(t) {
    bg("#DCEBE0"); water(t + 20, lerp(1130, 1240, smoothstep(0, 1.5, t)), 70);
    const e = spring(t + 0.1, { stiffness: 150, damping: 19 }), tap = cue()[1] + 0.25, ct = Math.max(0, t - tap + 0.8);
    phone(ctx, clip("urge", ct), W / 2, 1265 + (1 - e) * 900, 640, { taps: [[0.8, 204, 190]], time: ct });
    say(t, [["Next time,", cue()[0], C.muted], ["tap here.", cue()[1], C.ink]], { y: 305, size: 118, gap: 1.02, out: cue()[2] - 0.3 });
    say(t, [["Outgrow will", cue()[2], C.muted], ["ride it with you.", cue()[3], C.primary]], { y: 305, size: 118, gap: 1.02 });
  }

  /* ---------- clap: a block of flats at night ---------- */
  const PX = 440, PY = 640, cols = [0, 1, 2], rows = [0, 1, 2, 3];
  const LIT = { "1,1": 0, "0,2": 1, "2,2": 2 }, off = { "0,0": 0.1, "2,0": 0.28, "1,2": 0.42, "0,3": 0.55, "2,1": 0.68, "1,3": 0.8 };
  function windowArt(k) {
    // drawn inside a 300 by 380 window, origin at its middle
    if (k === 0) { box(-150, -190, 300, 380, 0, "#F0CF8A"); box(60, 6, 8, 60, 0, "#8A5A2B"); ctx.fillStyle = "#FFF3D2"; ctx.beginPath(); ctx.moveTo(34, 8); ctx.lineTo(94, 8); ctx.lineTo(80, -40); ctx.lineTo(48, -40); ctx.fill(); box(20, 62, 110, 128, 6, "#9A6A3A"); box(32, 84, 86, 34, 4, "#84582E");
      box(26, 50, 62, 12, 5, "#17291F"); // the phone, face down
      box(-150, 92, 150, 98, 0, "#7A4F2A"); box(-150, 62, 146, 62, 26, "#5C8C92"); box(-146, 40, 78, 40, 18, "#FFF8E8"); dot(-104, 34, 26, "#3A2A24"); dot(-98, 38, 22, "#C98F6B"); ctx.strokeStyle = "#3A2A24"; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(-94, 35, 6, 0.3, Math.PI - 0.3); ctx.stroke(); box(-150, 74, 150, 56, 24, "#5C8C92"); }
    if (k === 1) { box(-150, -190, 300, 380, 0, "#EBC27C"); ctx.strokeStyle = "#8A5A2B"; ctx.lineWidth = 5; ctx.beginPath(); ctx.moveTo(0, -190); ctx.lineTo(0, -120); ctx.stroke(); ctx.fillStyle = "#B7472F"; ctx.beginPath(); ctx.arc(0, -90, 56, Math.PI, 0); ctx.fill();
      box(-150, 96, 300, 16, 4, "#7A4F2A"); box(-120, 112, 14, 80, 0, "#7A4F2A"); box(106, 112, 14, 80, 0, "#7A4F2A");
      ctx.save(); ctx.translate(-62, 96); ctx.rotate(-0.06); box(-46, -128, 92, 128, 6, "#FFFEFA"); ctx.fillStyle = "#3C4F45"; ctx.font = "700 27px Caveat"; ctx.textAlign = "center"; ctx.fillText("Dessert", 0, -88); ctx.textAlign = "left"; for (const y of [-68, -50, -32]) box(-28, y, 56, 5, 2, "#C9D3CB"); ctx.restore();
      box(42, 46, 62, 50, 14, "#FFF8E8"); ctx.strokeStyle = "#FFF8E8"; ctx.lineWidth = 9; ctx.beginPath(); ctx.arc(106, 68, 14, -1.3, 1.3); ctx.stroke(); box(30, 92, 88, 7, 3, "#FFF8E8"); }
    if (k === 2) { box(-150, -190, 300, 380, 0, "#F3D79B"); box(-150, 100, 300, 90, 0, "#8A5A2B"); box(-150, 92, 300, 14, 0, "#A9733C");
      ctx.save(); ctx.translate(-40, 92); [[-34, -150], [-11, -176], [12, -158]].forEach(([x, y]) => { box(x, y, 19, 90, 3, "#FFFEFA"); box(x, y, 19, 34, 3, "#D9A35A"); box(x, y + 32, 19, 5, 0, "#B7472F"); }); box(-48, -112, 96, 112, 6, "#FFFEFA"); box(-48, -112, 96, 34, 4, "#B7472F"); box(-48, -84, 96, 8, 0, "#8E3320"); ctx.restore();
      box(44, 34, 30, 58, 6, "#5C8C92"); box(46, 22, 26, 14, 3, "#C9D3CB"); dot(112, 40, 0, "#fff"); }
    if (k === 3) { box(-150, -190, 300, 380, 0, "#D9B876"); box(-150, -190, 92, 380, 0, "#C79F5E"); box(58, -190, 92, 380, 0, "#C79F5E"); }
  }
  function flats(t) {
    const [, tBed, tFood, tLight, tSaw] = cue(); bg("#101E2B");
    for (let i = 0; i < 26; i++) { const x = (i * 397) % W, y = (i * 211) % 560; ctx.globalAlpha = 0.35 + 0.3 * Math.sin(t * 1.3 + i); dot(x, y, 2 + (i % 3), "#DDE6EE"); } ctx.globalAlpha = 1;
    const wide = [440, 1010, 0.7, 1400], out = [440, 1010, 0.7, 1400], at = (c, r) => [c * PX, r * PY + 20, 2.42, 1120];
    let v = mix([440, 1010, 0.66, 1400], wide, clamp(t / 1.8)); const go = (to, a, d = 0.55) => { v = mix(v, to, Easing.easeInOutCubic((t - a) / d)); };
    go(at(1, 1), tBed - 0.35, 0.6); go(at(0, 2), tFood - 0.4); go(at(2, 2), tLight - 0.4); go(out, tSaw - 0.45, 0.8);
    ctx.save(); ctx.translate(W / 2, v[3]); ctx.scale(v[2], v[2]); ctx.translate(-v[0], -v[1]);
    box(-290, -330, 1460, 40, 6, "#33485A"); box(-270, -292, 1420, 4000, 0, "#26394A"); box(60, -430, 110, 104, 4, "#22333F"); box(620, -400, 70, 76, 4, "#22333F");
    for (const r of rows) { box(-270, r * PY + 262, 1420, 10, 0, "#2E4354");
      for (const c of cols) { const key = `${c},${r}`, k = LIT[key], lit = k !== undefined ? 1 : key in off ? 1 - smoothstep(tSaw + off[key], tSaw + off[key] + 0.12, t) : 0;
        ctx.save(); ctx.translate(c * PX, r * PY); box(-168, -208, 336, 416, 8, "#3C5366"); ctx.save(); ctx.beginPath(); ctx.rect(-150, -190, 300, 380); ctx.clip(); box(-150, -190, 300, 380, 0, "#182835"); if (lit > 0) { ctx.globalAlpha = lit; windowArt(k ?? 3); ctx.globalAlpha = 1; } ctx.restore();
        box(-4, -190, 8, 380, 0, k !== undefined ? "rgba(60,83,102,0)" : "#3C5366"); box(-180, 200, 360, 22, 4, "#4A6478"); ctx.restore(); } }
    ctx.restore();
    // keep the words readable where the wall passes behind them
    const veil = ctx.createLinearGradient(0, 180, 0, 640); veil.addColorStop(0, "rgba(16,30,43,.82)"); veil.addColorStop(0.7, "rgba(16,30,43,.72)"); veil.addColorStop(1, "rgba(16,30,43,0)"); ctx.fillStyle = "rgba(16,30,43,.82)"; ctx.globalAlpha = smoothstep(tBed - 0.3, tBed, t); ctx.fillRect(0, 0, W, 181); ctx.fillStyle = veil; ctx.fillRect(0, 180, W, 460); ctx.globalAlpha = 1;
    const o = { y: 305, size: 118, gap: 1.02 }, lines = [["Nobody clapped", "for you today."], ["You didn\u2019t", "scroll in bed."], ["You didn\u2019t", "order dessert."], ["You didn\u2019t", "light one."]], ts = [...cue(), 1e9];
    lines.forEach(([a, b], i) => { if (t < ts[i + 1] - 0.1) say(t, [[a, ts[i], i ? "#B9C8D4" : "#F4F7F9"], [b, i ? ts[i] + 0.2 : ts[i], i ? "#F3CF8A" : "#F4F7F9"]], { ...o, out: ts[i + 1] - 0.4 }); });
    say(t, [["And nobody saw.", tSaw, "#F4F7F9"]], o);
  }
  function list(t) {
    drawList(t, ["Groceries", "Gym", "Call mum", ""], [0.35, 0.7, 1.05], 2.3); if (t > 3.1) { ctx.globalAlpha = clamp((t - 3.1) / 0.2); bg(C.wall); ctx.globalAlpha = 1; }
    if (t < 3.05) say(t, [["Your to-do list", cue()[0], C.ink], ["has no box", cue()[1], C.ink], ["for that.", cue()[2], C.muted]], { y: 305, size: 112, gap: 1.02, out: 2.45 });
    say(t, [["Outgrow does.", cue()[3], C.primary]], { y: 420, size: 136 });
  }
  return { marks41, after, pause, same, ride, flats, list };
}
