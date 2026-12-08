// Seedable random number generator (mulberry32).
// random(n) mirrors PureBasic's Random(n): an integer from 0 to n inclusive.

let state = (Date.now() ^ 0x9e3779b9) >>> 0;

export function seed(s) {
  state = s >>> 0;
}

function next() {
  state = (state + 0x6d2b79f5) >>> 0;
  let t = state;
  t = Math.imul(t ^ (t >>> 15), t | 1);
  t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
}

/** PureBasic Random(max[, min]): integer in [min, max], inclusive. */
export function random(max, min = 0) {
  return min + Math.floor(next() * (max - min + 1));
}

/** PureBasic RandomizeArray(). */
export function shuffle(arr) {
  for (let i = arr.length - 1; i > 0; i--) {
    const j = random(i);
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
}
