// Scene lengths in seconds. `base` is the length each scene was written for; a cut can run it faster or slower.
export const BASE = { shoes: 4.8, marks: 4.4, nomark: 4.0, leaf: 6.4, ring: 5.0, urge: 7.6, slip: 5.6, amber: 4.8, insights: 3.4, door: 4.6, plant: 7.0, end: 5.0 };
const film = Object.entries({ ...BASE, ring: 4.4, urge: 7.0, slip: 5.2, amber: 4.4, insights: 3.0, plant: 6.6 });
export const CUTS = {
  film,
  play: [["shoes", 3.6], ["checkin", 4.4], ["ring", 3.8], ["urge", 6.0], ["slip", 4.4], ["amber", 3.2], ["door", 3.0], ["endplay", 2.6]],
};
BASE.checkin = 4.8; BASE.endplay = 2.8;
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
  for (const [id, dur] of CUTS[cut]) { out.push({ id, t0: t, dur, k: BASE[id] / dur }); t += dur; }
  return { scenes: out, total: Math.round(t * 1000) / 1000 };
}
