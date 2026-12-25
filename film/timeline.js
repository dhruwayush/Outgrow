// Scene lengths in seconds. BASE is the length each scene was written for; a cut can run it faster or slower.
export const BASE = { shoes: 4.8, marks: 4.4, shelf: 5.6, nomark: 4.0, start: 3.9, leave: 5.9, rings: 3.4, urge: 7.6, slip: 5.6, zero: 3.1, amber: 4.8, insights: 2.4, going: 3.4, door: 4.6, plant: 7.0, end: 5.0, endplay: 2.8, hook: 4, tap: 4.3, qr: 6, marks41: 16, after: 4.2, pause: 15.4, same: 4.6, ride: 4.3, flats: 9.6, list: 4 };
// [scene, seconds it lasts, seconds its action was squeezed into (when that differs)]
export const CUTS = {
  film: [["shoes", 4.6, 4.8], ["marks", 4.2, 4.4], ["shelf", 5.6], ["nomark", 4.0], ["start", 3.9], ["leave", 5.9], ["rings", 3.4], ["urge", 6.3, 7.0], ["slip", 4.6, 5.0], ["zero", 3.1], ["amber", 4.5, 4.8], ["insights", 2.4], ["going", 3.4], ["door", 4.5, 4.6], ["plant", 6.6], ["end", 5.4, 5.0]],
  play: [["shoes", 3.6], ["shelf", 5.4, 5.6], ["leave", 5.7], ["urge", 5.7, 6.0], ["slip", 3.9, 4.4], ["zero", 2.8], ["amber", 3.9, 4.0], ["door", 4.0, 3.6], ["endplay", 4.4, 2.8]],
  reel: [["hook", 4], ["shoes", 3.4, 4.8], ["shelf", 5.2, 5.6], ["tap", 4.3], ["amber", 3.7, 4.0], ["door", 4.4, 3.6], ["qr", 6]],
  day41: [["marks41", 16], ["after", 4.2], ["qr", 5.4]],
  wave: [["pause", 15.4], ["same", 4.6], ["ride", 4.3], ["qr", 5.2]],
  clap: [["flats", 9.6], ["list", 4], ["tap", 4.1], ["qr", 5.4]],
};
// Where each phrase sits in voice.mp3, in seconds.
export const PHRASES = {
  quit: [0.05, 1.6, "You never quit these shoes."], outgrew: [2.1, 3.15, "You outgrew them."],
  habits: [3.74, 5.32, "Habits can go the same way."], aday: [5.88, 6.92, "A day at a time."],
  scrolling: [7.42, 8.16, "Scrolling."], sugar: [8.42, 8.97, "Sugar."], smoking: [9.2, 10.0, "Smoking."], late: [10.17, 10.96, "Late nights."], yours: [11.43, 12.3, "Whatever yours is."],
  days: [12.92, 14.1, "But the days you didn\u2019t"], nomark: [14.6, 15.28, "leave no mark."],
  most: [16.02, 18.88, "Most habit trackers are for habits you want to start."], leave: [19.55, 21.78, "Outgrow is for the ones you want to leave."],
  didnt: [22.45, 23.7, "Every day you didn\u2019t,"], aleaf: [24.08, 24.46, "a leaf."],
  urge: [25.1, 26.22, "When an urge hits,"], ride: [26.4, 27.05, "ride it out."], breath: [27.57, 29.27, "One slow breath at a time."],
  slip: [29.82, 31.06, "Some days, you\u2019ll slip."], okay: [31.4, 32.05, "That\u2019s okay."],
  zero: [32.45, 34.45, "Many trackers send you back to zero."], keep: [34.88, 37.3, "Here, you keep every day you\u2019ve grown."],
  learn: [37.65, 39.0, "You learn what sets it off."], going: [39.45, 40.36, "And you keep going."], counts: [40.67, 41.4, "That\u2019s what counts."],
  account: [42.0, 42.8, "No account."], net: [42.95, 44.68, "No ads. No internet access."],
  while: [45.47, 48.28, "One day you\u2019ll notice you haven\u2019t thought about it in a while."], thats: [48.7, 49.78, "That\u2019s outgrowing it."],
  name: [50.26, 50.86, "Outgrow."], beat: [51.2, 52.4, "You don\u2019t beat a habit."], it: [52.75, 53.68, "You outgrow it."],
};
// The same for voice-reel.mp3.
export const REEL = {
  said: [0.04, 1.75, "You said \u201cone more video.\u201d"], hour: [2.15, 3.1, "An hour ago."],
  quit: [3.63, 5.1, "You never quit these shoes."], outgrew: [5.53, 6.45, "You outgrew them."],
  scrolling: [6.92, 8.66, "You can outgrow scrolling, too."], sugar: [9.07, 9.8, "Or sugar."], smoking: [10.03, 10.76, "Or smoking."], yours: [11.13, 12.03, "Whatever yours is."],
  every: [12.58, 13.78, "Every day you don\u2019t,"], tap: [14.1, 14.7, "tap once."], leaf: [15.25, 16.07, "It grows a leaf."],
  slip: [16.62, 17.27, "If you slip,"], okay: [17.66, 18.3, "that\u2019s okay."], stay: [18.61, 19.5, "Your leaves stay."],
  feed: [20.0, 20.75, "No feed."], ads: [20.92, 21.68, "No ads."], online: [21.88, 23.27, "It can\u2019t even go online."],
  get: [23.68, 24.52, "Get Outgrow."], free: [24.84, 25.4, "It\u2019s free."], down: [25.83, 27.35, "Then, put the phone down."],
};
export const DAY41 = {
  days: [0, 1.1, "Forty-one days."], night: [1.33, 3.65, "Then, one bad night."], zero: [3.9, 5.9, "And your streak says: zero."],
  still: [6.28, 8.25, "But you still did forty-one days."], happened: [8.6, 9.38, "They happened."], keep: [9.65, 11.32, "So Outgrow keeps them."],
  slip: [11.72, 13.78, "A slip is one amber leaf."], stay: [13.97, 15.32, "The green ones stay."],
  write: [15.8, 17.58, "Write down what set it off."], tomorrow: [17.74, 19.22, "Tomorrow, keep going."], get: [19.49, 20.35, "Get Outgrow."], free: [20.53, 21.35, "It\u2019s free."],
};
export const WAVE = {
  dont: [0, 0.98, "Don\u2019t do it yet."], ten: [1.25, 2.3, "Give me ten seconds."], in: [2.77, 3.65, "Breathe in."], out: [4.49, 6.3, "And slowly, out."],
  wave: [6.95, 8.6, "An urge is like a wave."], fight: [9.01, 10.15, "You don\u2019t have to fight it."], ride: [10.53, 11.35, "Just ride it."],
  scrolling: [11.79, 12.6, "Scrolling."], sugar: [12.94, 13.48, "Sugar."], cigarette: [13.76, 14.5, "A cigarette."], same: [14.89, 15.65, "Same wave."],
  next: [15.94, 17.35, "Next time, tap here."], with: [17.65, 19.25, "Outgrow will ride it with you."], free: [19.45, 20.12, "It\u2019s free."], save: [20.47, 21.45, "Save this for later."],
};
export const CLAP = {
  nobody: [0, 1.65, "Nobody clapped for you today."], bed: [2.04, 3.45, "You didn\u2019t scroll in bed."], dessert: [3.78, 5.2, "You didn\u2019t order dessert."], light: [5.46, 6.52, "You didn\u2019t light one."],
  saw: [6.87, 8.2, "And nobody saw."], box: [8.58, 10.8, "Your to-do list has no box for that."], does: [11.3, 12.28, "Outgrow does."],
  every: [12.75, 14.1, "Every day you didn\u2019t"], leaf: [14.3, 15.05, "grows a leaf."], get: [15.5, 16.32, "Get Outgrow."], free: [16.49, 17.17, "It\u2019s free."], well: [17.4, 18.88, "And, well done today."],
};
// Which recording each cut speaks from.
export const VOICES = { film: ["voice.mp3", PHRASES], play: ["voice.mp3", PHRASES], reel: ["voice-reel.mp3", REEL], day41: ["voice-day41.mp3", DAY41], wave: ["voice-wave.mp3", WAVE], clap: ["voice-clap.mp3", CLAP] };
// When each phrase is spoken, and when each line of text appears with it: seconds into the scene.
export const VOICE = {
  film: {
    shoes: { say: [["quit", 0.25], ["outgrew", 2.45]], text: [0.05, 0.35, 2.4] },
    marks: { say: [["habits", 0.25], ["aday", 2.2]], text: [0.15, 0.75, 2.15] },
    shelf: { say: [["scrolling", 0.35], ["sugar", 1.25], ["smoking", 2.05], ["late", 3.0], ["yours", 4.2]], text: [4.15] },
    nomark: { say: [["days", 0.35], ["nomark", 2.1]], text: [0.25, 0.85, 2.05] },
    start: { say: [["most", 0.3]], text: [0.25, 1.35, 2.05] },
    leave: { say: [["leave", 0.3], ["didnt", 2.95], ["aleaf", 4.6]], text: [0.1, 1.35, 2.9, 4.55] },
    rings: { say: [], text: [0.15, 0.7] },
    urge: { say: [["urge", 0.3], ["ride", 1.6], ["breath", 3.4]], text: [0, 1.55, 3.35, 4.15] },
    slip: { say: [["slip", 0.3], ["okay", 1.95]], text: [0, 0.9, 1.9] },
    zero: { say: [["zero", 0.35]], text: [0.1, 0.95, 1.65] },
    amber: { say: [["keep", 0.6]], text: [0.55, 1.6, 2.2] },
    insights: { say: [["learn", 0.35]], text: [0, 1.0] },
    going: { say: [["going", 0.4], ["counts", 1.75]], text: [0.3, 1.7] },
    door: { say: [["account", 1.1], ["net", 2.1]], text: [1.05, 2.05, 2.95] },
    plant: { say: [["while", 0.4], ["thats", 4.35]], text: [0.35, 1.35, 2.35, 4.3, 4.6] },
    end: { say: [["name", 0.4], ["beat", 1.3], ["it", 2.75]], text: [0.25, 1.25, 2.7, 3.2] },
  },
  play: {
    shoes: { say: [["quit", 0.15], ["outgrew", 2.05]], text: [0.03, 0.25, 2.0] },
    shelf: { say: [["scrolling", 0.3], ["sugar", 1.2], ["smoking", 2.0], ["late", 2.95], ["yours", 4.1]], text: [4.05] },
    leave: { say: [["leave", 0.3], ["didnt", 2.95], ["aleaf", 4.6]], text: [0, 1.35, 2.9, 4.55] },
    urge: { say: [["urge", 0.25], ["ride", 1.5], ["breath", 3.15]], text: [0, 1.45, 3.05, 3.9] },
    slip: { say: [["slip", 0.25], ["okay", 1.8]], text: [0, 0.85, 1.75] },
    zero: { say: [["zero", 0.25]], text: [0.05, 0.85, 1.55] },
    amber: { say: [["keep", 0.45]], text: [0.4, 1.45, 2.05] },
    door: { say: [["account", 0.85], ["net", 1.8]], text: [0.8, 1.75, 2.65] },
    endplay: { say: [["name", 0.35], ["beat", 1.15], ["it", 2.55]], text: [0.2, 1.1, 2.5, 9] },
  },
  reel: {
    hook: { say: [["said", 0.12], ["hour", 2.05]], text: [-1, -1, 2.0] },
    shoes: { say: [["quit", 0.1], ["outgrew", 1.85]], text: [0, 0.2, 1.8] },
    shelf: { say: [["scrolling", 0.15], ["sugar", 2.15], ["smoking", 3.05], ["yours", 4.0]], text: [3.95, 0.1] },
    tap: { say: [["every", 0.2], ["tap", 1.75], ["leaf", 2.75]], text: [0, 0.65, 1.7, 2.7] },
    amber: { say: [["slip", 0.2], ["okay", 1.15], ["stay", 2.15]], text: [0, 1.1, 2.1] },
    door: { say: [["feed", 0.8], ["ads", 1.7], ["online", 2.65]], text: [0.75, 1.65, 2.6] },
    qr: { say: [["get", 0.35], ["free", 1.45], ["down", 2.6]], text: [0.1, 1.4, 2.55] },
  },
  day41: {
    marks41: { say: [["days", 0.1], ["night", 1.4], ["zero", 4.1], ["still", 6.55], ["happened", 8.85], ["keep", 10.05], ["slip", 12.05], ["stay", 14.4]], text: [-1, 1.6, 5.6, 6.5, 8.8, 10.2, 12.0, 14.35] },
    after: { say: [["write", 0.1], ["tomorrow", 2.15]], text: [0.05, 0.65, 2.1, 2.9] },
    qr: { say: [["get", 0.35], ["free", 1.45]], text: [0.1, 1.4, 2.6] },
  },
  wave: {
    pause: { say: [["dont", 0.1], ["ten", 1.35], ["in", 2.95], ["out", 6.8], ["wave", 10.3], ["fight", 12.4], ["ride", 14.05]], text: [-1, 1.3, 2.9, 6.9, 10.25, 12.35, 14.0] },
    same: { say: [["scrolling", 0.15], ["sugar", 1.2], ["cigarette", 2.0], ["same", 3.15]], text: [0.1, 1.15, 1.95, 3.1] },
    ride: { say: [["next", 0.15], ["with", 2.05]], text: [0.05, 0.8, 2.0, 2.65] },
    qr: { say: [["free", 0.5], ["save", 1.6]], text: [0.05, 0.45, 1.55] },
  },
  clap: {
    flats: { say: [["nobody", 0.1], ["bed", 2.15], ["dessert", 3.95], ["light", 5.8], ["saw", 7.4]], text: [-1, 2.1, 3.9, 5.75, 7.35] },
    list: { say: [["box", 0.15], ["does", 2.98]], text: [0, 0.9, 1.35, 3.08] },
    tap: { say: [["every", 0.15], ["leaf", 1.95]], text: [0, 0.5, 9, 1.9] },
    qr: { say: [["get", 0.35], ["free", 1.4], ["well", 2.4]], text: [0.1, 1.35, 2.35] },
  },
};
// Sound cues, in each scene's own base time.
export const CUES = {
  shoes: [[1.75, "step", 1], [2.2, "step", .8]],
  marks: [0.35, 1.0, 1.6, 2.15, 2.65, 3.1].map((t) => [t, "marker", .5]),
  shelf: [[0.05, "whoosh", .3], [0.95, "whoosh", .25], [1.75, "whoosh", .25], [2.7, "whoosh", .25], [3.75, "whoosh", .45]],
  nomark: [[0.55, "marker", .45], [2.0, "marker", .4]],
  start: [[0.9, "marker", .5], [1.5, "marker", .5], [2.1, "marker", .5], [2.95, "leaf", 1], [3.35, "whoosh", .5]],
  leave: [[3.5, "click", .8], [3.62, "leaf", .9], [4.4, "click", .8], [4.52, "leaf", 1]],
  rings: [], urge: [[0.8, "click", .7], [3.6, "whoosh", .45]],
  slip: [[0.6, "click", .7], [1.9, "click", .6], [2.5, "click", .6], [3.6, "click", .7]],
  zero: [[0, "whoosh", .3], [2.2, "step", .7]],
  amber: [[0.75, "whoosh", .25], [1.35, "amber", 1], [2.5, "leaf", .7], [3.0, "leaf", .8]],
  insights: [[0, "whoosh", .3]], going: [[0.9, "amber", .6], [1.7, "leaf", .6], [2.4, "leaf", .7]],
  door: [[0.95, "door", 1]], plant: [], end: [[0, "whoosh", .4]], endplay: [[0, "whoosh", .4]],
  hook: [...[0.3, 0.65, 0.95, 1.2, 1.45, 1.68, 1.9, 2.1].map((t) => [t, "flick", .8]), [2.95, "whoosh", .6]],
  tap: [[2.0, "click", .9], [2.12, "leaf", 1.2]], qr: [[0, "whoosh", .4], [0.35, "leaf", .8]],
  marks41: [[0.1, "marker", .7], [0.32, "marker", .7], [0.54, "marker", .7], [1.6, "whoosh", .5], [5.3, "whoosh", .8], [5.65, "step", 1.1], ...[6.65, 6.95, 7.25, 7.55, 7.85].map((t) => [t, "marker", .6]), [9.95, "whoosh", .6], ...[10.35, 10.55, 10.75, 10.95].map((t) => [t, "leaf", .5]), [13.15, "amber", 1.2]],
  after: [[1.05, "click", .6], [1.65, "click", .6], [1.9, "whoosh", .4], [2.85, "click", .9], [2.97, "leaf", 1.1]],
  pause: [[0.55, "step", .8], [2.35, "whoosh", .6], [2.9, "inhale", 1], [6.9, "exhale", 1], [12.9, "leaf", .9]],
  same: [[0.15, "drop", .8], [1.2, "drop", .8], [2.0, "drop", .8]], ride: [[0, "whoosh", .4], [1.05, "click", .9]],
  flats: [[1.85, "whoosh", .5], [3.6, "whoosh", .5], [5.4, "whoosh", .5], [6.95, "whoosh", .5], ...[7.45, 7.63, 7.77, 7.9, 8.03, 8.15].map((t) => [t, "click", .55])],
  list: [[0.35, "marker", .5], [0.7, "marker", .5], [1.05, "marker", .5], [2.3, "leaf", 1], [2.65, "whoosh", .5]],
};
export function layout(cut) {
  let t = 0; const out = [];
  for (const [id, dur, squeezed = dur] of CUTS[cut]) { out.push({ id, t0: t, dur, k: BASE[id] / squeezed, ...VOICE[cut][id] }); t += dur; }
  return { scenes: out, total: Math.round(t * 1000) / 1000 };
}
