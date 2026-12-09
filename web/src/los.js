// Port of los.pbi and the light-radius part of the visibility code in procs_graphics.pbi.
//
// The view is a 13x13 matrix (indices 1..13) with the player at 7,7.
// Each tile has 16 check points along its border; for every possible wall
// position a precomputed table tells which check points of which tiles it hides.
// A tile counts as hidden when all 16 points are blocked.

export const MATRIX_SIZE = 13;
export const HALF = 7;
const TILE_SHRINK = 0.05;
const N = MATRIX_SIZE + 1; // arrays are indexed 0..13

const checkpoints = [];
// lostable[i][j][x][y] -> bitmask, stored flat
const lostable = new Uint16Array(N * N * N * N);
const lidx = (i, j, x, y) => ((i * N + j) * N + x) * N + y;

function isOverLine(ox, oy, dx, dy, px, py) {
  const slope = (dy - oy) / (dx - ox);
  const v = oy + slope * (px - ox);
  if (py > v) return -1;
  if (py < v) return 1;
  return 0;
}

function initLOS() {
  for (let i = 0; i <= 4; i++) {
    checkpoints[i] = { x: -1 + i * 0.5, y: -1 };
    checkpoints[i + 11] = { x: -1 + i * 0.5, y: 1 };
  }
  for (let i = 5; i <= 9; i += 2) {
    checkpoints[i] = { x: -1, y: (i - 7) * 0.25 };
    checkpoints[i + 1] = { x: 1, y: (i - 7) * 0.25 };
  }
  checkpoints.forEach((c, k) => (c.flag = 1 << k));

  const o = HALF + 0.5;
  const cs = 0.49;

  // mark(i, j, x, y, dx1, dy1, dx2, dy2, s1, s2): checkpoint hidden if
  // isOverLine(line1) has sign s1 and isOverLine(line2) has sign s2
  const mark = (i, j, x, y, dx1, dy1, dx2, dy2, s1, s2) => {
    for (const cp of checkpoints) {
      const px = x + 0.5 + cp.x * cs;
      const py = y + 0.5 + cp.y * cs;
      const a = isOverLine(o, o, dx1, dy1, px, py);
      const b = isOverLine(o, o, dx2, dy2, px, py);
      if ((s1 > 0 ? a > 0 : a < 0) && (s2 > 0 ? b > 0 : b < 0)) {
        lostable[lidx(i, j, x, y)] |= cp.flag;
      }
    }
  };

  const S = TILE_SHRINK;
  // upper left quadrant
  for (let i = 1; i <= HALF - 1; i++)
    for (let j = 1; j <= HALF; j++)
      for (let x = 1; x <= HALF; x++)
        for (let y = 1; y <= HALF; y++) {
          if (x > i || y > j || (x === i && y === j)) continue;
          mark(i, j, x, y, i + S, j + 1 - S, i + 1 - S, j + S, 1, -1);
        }
  // lower left quadrant
  for (let i = 1; i <= HALF - 1; i++)
    for (let j = HALF; j <= MATRIX_SIZE; j++)
      for (let x = 1; x <= HALF; x++)
        for (let y = HALF; y <= MATRIX_SIZE; y++) {
          if (x > i || y < j || (x === i && y === j)) continue;
          mark(i, j, x, y, i + 1 - S, j + 1 - S, i + S, j + S, 1, -1);
        }
  // upper right quadrant
  for (let i = HALF + 1; i <= MATRIX_SIZE; i++)
    for (let j = 1; j <= HALF; j++)
      for (let x = HALF; x <= MATRIX_SIZE; x++)
        for (let y = 1; y <= HALF; y++) {
          if (x < i || y > j || (x === i && y === j)) continue;
          mark(i, j, x, y, i + 1 - S, j + 1 - S, i + S, j + S, 1, -1);
        }
  // lower right quadrant
  for (let i = HALF + 1; i <= MATRIX_SIZE; i++)
    for (let j = HALF; j <= MATRIX_SIZE; j++)
      for (let x = HALF; x <= MATRIX_SIZE; x++)
        for (let y = HALF; y <= MATRIX_SIZE; y++) {
          if (x < i || y < j || (x === i && y === j)) continue;
          mark(i, j, x, y, i + S, j + 1 - S, i + 1 - S, j + S, 1, -1);
        }
  // column below player
  {
    const i = HALF;
    for (let j = HALF + 1; j <= MATRIX_SIZE; j++)
      for (let x = 1; x <= MATRIX_SIZE; x++)
        for (let y = j; y <= MATRIX_SIZE; y++) {
          if (x === i && y === j) continue;
          mark(i, j, x, y, i + S, j + S, i + 1 - S, j + S, -1, -1);
        }
  }
  // column above player
  {
    const i = HALF;
    for (let j = 1; j <= HALF - 1; j++)
      for (let x = 1; x <= MATRIX_SIZE; x++)
        for (let y = 1; y <= j; y++) {
          if (x === i && y === j) continue;
          mark(i, j, x, y, i + S, j + 1 - S, i + 1 - S, j + 1 - S, 1, 1);
        }
  }
}
initLOS();

const popcount16 = (v) => {
  let c = 0;
  while (v) { c += v & 1; v >>= 1; }
  return c;
};

/** los_matrix(): number of blocked check points per matrix cell (0..16). */
function losMatrix(level, plX, plY) {
  const m2 = new Uint16Array(N * N);
  for (let i = 1; i <= MATRIX_SIZE; i++) {
    const px = plX - HALF + i;
    for (let j = 1; j <= MATRIX_SIZE; j++) {
      const py = plY - HALF + j;
      if (!level.blocksSight(px, py)) continue;
      for (let x = 1; x <= MATRIX_SIZE; x++)
        for (let y = 1; y <= MATRIX_SIZE; y++) m2[x * N + y] |= lostable[lidx(i, j, x, y)];
    }
  }
  for (let k = 0; k < m2.length; k++) m2[k] = popcount16(m2[k]);
  return m2;
}

/**
 * Builds the visibility matrix: 0 = dark, 1 = barely visible,
 * 2 = visible enough for targeting, 3 = fully visible.
 * @param sight light radius in pixels (PlayerGetVision)
 * @param trueLight the true light spell: nothing blocks the sight
 * @returns {{get(x,y):number}} indexed 1..13
 */
export function computeVisibility(level, plX, plY, sight, alwaysVisible = false, trueLight = false) {
  const m = new Uint8Array(N * N);
  const at = (x, y) => x * N + y;

  // Light radius. The player tile spans [(HALF-1)*32, HALF*32]; centre ppx/ppy.
  const ppx = HALF * 32 - 16;
  const ppy = HALF * 32 - 16;
  const rsq = sight * sight;
  const rsq16 = (sight + 16) * (sight + 16);

  for (let x = 1; x <= MATRIX_SIZE; x++) {
    for (let y = 1; y <= MATRIX_SIZE; y++) {
      if (alwaysVisible) { m[at(x, y)] = 3; continue; }
      // far and near edges of the tile relative to the player centre
      const left = (x - 1) * 32, right = x * 32, top = (y - 1) * 32, bottom = y * 32;
      const fx = Math.max(Math.abs(ppx - left), Math.abs(ppx - right));
      const fy = Math.max(Math.abs(ppy - top), Math.abs(ppy - bottom));
      const nx = x === HALF ? 0 : Math.min(Math.abs(ppx - left), Math.abs(ppx - right));
      const ny = y === HALF ? 0 : Math.min(Math.abs(ppy - top), Math.abs(ppy - bottom));
      const far = fx * fx + fy * fy;
      const near = nx * nx + ny * ny;
      if (rsq > far) m[at(x, y)] = 3;
      else if (rsq16 > far) m[at(x, y)] = 2;
      else if (rsq > near) m[at(x, y)] = 1;
    }
  }
  m[at(HALF, HALF)] = Math.max(m[at(HALF, HALF)], 2);

  // true light (and the aurora): walls do not block the sight (los_matrix returns early)
  if (trueLight) return { get: (x, y) => (x < 1 || y < 1 || x > MATRIX_SIZE || y > MATRIX_SIZE ? 0 : m[at(x, y)]) };
  const m2 = losMatrix(level, plX, plY);
  for (let x = 1; x <= MATRIX_SIZE; x++)
    for (let y = 1; y <= MATRIX_SIZE; y++)
      if (m2[x * N + y] > 15) m[at(x, y)] = 0;

  return { get: (x, y) => (x < 1 || y < 1 || x > MATRIX_SIZE || y > MATRIX_SIZE ? 0 : m[at(x, y)]) };
}
