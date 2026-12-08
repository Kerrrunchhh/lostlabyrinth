// Port of InitializeNeighbourTable() (structures.pbi).
// NEIGHBOUR[0] is the centre, 1..4 the cardinal directions (up, right, down, left),
// 5..8 the diagonals, then rings of growing distance.

export const NEIGHBOUR = [
  [0, 0],
  [0, -1], [1, 0], [0, 1], [-1, 0],
  [1, -1], [1, 1], [-1, 1], [-1, -1],
  [0, -2], [2, 0], [0, 2], [-2, 0],
  [1, -2], [2, -1], [2, 1], [1, 2], [-1, 2], [-2, 1], [-2, -1], [-1, -2],
  [2, -2], [2, 2], [-2, 2], [-2, -2],
].map(([x, y]) => ({ x, y }));

// Remaining entries, sorted by distance, same ordering rules as the original.
(function buildRings() {
  const bdist = [];
  for (let i = 3; i <= 80; i++) {
    for (let j = 0; j <= i; j++) {
      if (i * i + j * j < 81 * 81) bdist.push({ o1: i, o2: j, d: i * i + j * j });
    }
  }
  bdist.sort((a, b) => a.d - b.d);
  const push = (x, y) => NEIGHBOUR.push({ x, y });
  for (const { o1, o2 } of bdist) {
    if (o2 === 0) {
      push(o1, 0); push(-o1, 0); push(0, o1); push(0, -o1);
    } else if (o2 === o1) {
      push(o2, o2); push(-o2, o2); push(o2, -o2); push(-o2, -o2);
    } else {
      push(o2, o1); push(-o2, o1); push(o2, -o1); push(-o2, -o1);
      push(o1, o2); push(-o1, o2); push(o1, -o2); push(-o1, -o2);
    }
  }
})();

export const DIR = Object.freeze({ UP: 1, RIGHT: 2, DOWN: 3, LEFT: 4 });

// Sprite facing index used by the character sheets (movement.pbi).
export const FACE = Object.freeze({ 1: 0, 2: 1, 3: 2, 4: 3 });
