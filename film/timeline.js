// Scene lengths in seconds. `base` is the length each scene was written for; a cut can run it faster or slower.
export const BASE = { shoes: 4.8, marks: 4.4, nomark: 4.0, leaf: 6.4, ring: 5.0, urge: 7.6, slip: 5.6, amber: 4.8, insights: 3.4, door: 4.6, plant: 7.0, end: 5.0 };
BASE.checkin = 4.8; BASE.endplay = 2.8;
// [scene, seconds it lasts, seconds its action was squeezed into (when that differs)]
export const CUTS = {
  film: [["shoes", 4.6, 4.8], ["marks", 4.2, 4.4], ["nomark", 4.0], ["leaf", 5.6, 6.4], ["ring", 4.2, 4.4], ["urge", 6.8, 7.0], ["slip", 4.9, 5.2], ["amber", 4.1, 4.4], ["insights", 2.9, 3.0], ["door", 4.5, 4.6], ["plant", 6.6], ["end", 5.4, 5.0]],
  play: [["shoes", 3.6], ["checkin", 3.9, 4.4], ["ring", 3.5, 3.8], ["urge", 5.7, 6.0], ["slip", 3.9, 4.4], ["amber", 3.0, 3.2], ["door", 4.0, 3.6], ["endplay", 4.4, 2.8]],
};
// Where each phrase sits in voice.mp3, in seconds.
export const PHRASES = {
  quit: [0, 1.579, "You never quit these shoes."], outgrew: [2.156, 3.261, "You outgrew them."],
  habits: [3.89, 5.444, "Habits can go the same way."], aday: [6.035, 7.139, "A day at a time."],
  smoke: [7.698, 9.312, "But a day you didn\u2019t smoke"], nomark: [9.715, 10.592, "leaves no mark."],
  leaf: [11.156, 12.854, "So Outgrow gives it a leaf."],
  // 13.389 to 15.647 is "Every clean day, the vine grows.", left out because "vine" sounds like "wine".
  urge: [16.147, 17.179, "When an urge hits,"], ride: [17.505, 18.198, "ride it out."], breath: [18.606, 20.451, "One slow breath at a time."],
  slip: [20.889, 21.688, "And if you slip,"], too: [22.14, 23.02, "that\u2019s a leaf too."], grown: [23.405, 25.118, "All you\u2019ve grown is still there."],
  see: [25.615, 27.39, "You start to see what sets it off."], account: [27.844, 28.579, "No account."], net: [28.825, 30.872, "No ads. No internet access."],
  while: [31.261, 34.192, "One day you\u2019ll notice you haven\u2019t thought about it in a while."], thats: [34.634, 35.82, "That\u2019s outgrowing it."],
  name: [36.241, 36.77, "Outgrow."], beat: [37.22, 38.48, "You don\u2019t beat a habit."], it: [38.792, 39.85, "You outgrow it."],
  didnt: [40.225, 41.403, "Every day you didn\u2019t,"], aleaf: [41.791, 42.215, "a leaf."],
};
// When each phrase is spoken, and when each line of text appears with it: seconds into the scene.
export const VOICE = {
  film: {
    shoes: { say: [["quit", 0.25], ["outgrew", 2.45]], text: [0.05, 0.35, 2.4] },
    marks: { say: [["habits", 0.25], ["aday", 2.2]], text: [0.15, 0.75, 2.15] },
    nomark: { say: [["smoke", 0.3], ["nomark", 2.15]], text: [0.2, 0.75, 2.1] },
    leaf: { say: [["leaf", 0.95]], text: [0.85, 1.66] },
    ring: { say: [["didnt", 0.45], ["aleaf", 1.85]], text: [0.2, 1.1] },
    urge: { say: [["urge", 0.3], ["ride", 1.5], ["breath", 3.6]], text: [0, 1.45, 3.5, 4.3] },
    slip: { say: [["slip", 0.3], ["too", 1.4]], text: [0, 1.35] },
    amber: { say: [["grown", 1.0]], text: [0.9, 1.7] },
    insights: { say: [["see", 0.35]], text: [0, 1.1] },
    door: { say: [["account", 1.1], ["net", 2.0]], text: [1.05, 1.95, 2.95] },
    plant: { say: [["while", 0.4], ["thats", 4.35]], text: [0.35, 1.35, 2.35, 4.3, 4.6] },
    end: { say: [["name", 0.4], ["beat", 1.3], ["it", 2.75]], text: [0.25, 1.25, 2.7, 3.2] },
  },
  play: {
    shoes: { say: [["quit", 0.15], ["outgrew", 2.05]], text: [0.03, 0.25, 2.0] },
    checkin: { say: [["didnt", 0.35], ["aleaf", 1.75]], text: [0, 1.0] },
    ring: { say: [], text: [0, 0.8] },
    urge: { say: [["urge", 0.25], ["ride", 1.45], ["breath", 3.15]], text: [0, 1.4, 3.05, 3.8] },
    slip: { say: [["slip", 0.25], ["too", 1.35]], text: [0, 1.3] },
    amber: { say: [["grown", 0.75]], text: [0.65, 1.45] },
    door: { say: [["account", 0.85], ["net", 1.75]], text: [0.8, 1.7, 2.7] },
    endplay: { say: [["name", 0.35], ["beat", 1.15], ["it", 2.55]], text: [0.2, 1.1, 2.5, 9] },
  },
};
// Sound cues, in each scene's own base time.
export const CUES = {
  shoes: [[1.75, "step", 1], [2.2, "step", .8]],
  marks: [0.35, 1.0, 1.6, 2.15, 2.65, 3.1].map((t) => [t, "marker", .5]),
  nomark: [[0.55, "marker", .45], [2.0, "marker", .4]],
  leaf: [[0.35, "leaf", 1], [1.3, "whoosh", .5], [3.0, "click", .8], [3.12, "leaf", .9]],
  checkin: [[0, "whoosh", .4], [1.4, "click", .8], [1.52, "leaf", .9]],
  ring: [], urge: [[0.8, "click", .7], [3.6, "whoosh", .45]],
  slip: [[0.6, "click", .7], [1.9, "click", .6], [2.5, "click", .6], [3.6, "click", .7]],
  amber: [[0.75, "whoosh", .25], [1.35, "amber", 1], [2.5, "leaf", .7], [3.0, "leaf", .8]],
  insights: [[0, "whoosh", .3]], door: [[0.95, "door", 1]], plant: [], end: [[0, "whoosh", .4]], endplay: [[0, "whoosh", .4]],
};
export function layout(cut) {
  let t = 0; const out = [];
  for (const [id, dur, squeezed = dur] of CUTS[cut]) { out.push({ id, t0: t, dur, k: BASE[id] / squeezed, ...VOICE[cut][id] }); t += dur; }
  return { scenes: out, total: Math.round(t * 1000) / 1000 };
}
