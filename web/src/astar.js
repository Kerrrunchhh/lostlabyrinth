// Port of astar.pbi: 4-directional A* (uniform cost, as in the original).

import { NEIGHBOUR } from "./neighbour.js";

/**
 * @param {Level} level
 * @param {(x:number,y:number)=>boolean} [isRoutable] optional extra filter
 *        (TileIsRoutable for players). Defaults to "not impassable".
 * @returns {Array<{x,y}>|null} path excluding the start, including the target
 */
export function aStar(sx, sy, tx, ty, level, isRoutable = null) {
  if (sx === tx && sy === ty) return [];

  // With a routable filter (TileIsRoutable) the filter alone decides, so it may
  // allow e.g. a door as target. Without one, impassable tiles are excluded.
  const routable = isRoutable ?? ((x, y) => !level.isImpassable(x, y));
  if (!routable(tx, ty)) return null;

  const key = (x, y) => x * 65536 + y;
  const open = [{ x: sx, y: sy, cost: 0, px: sx, py: sy }];
  const closed = new Map();
  const detected = new Set();

  while (open.length) {
    const node = open.shift();
    const k = key(node.x, node.y);
    const prev = closed.get(k);
    if (!prev || prev.cost > node.cost) closed.set(k, node);

    if (node.x === tx && node.y === ty) {
      const path = [];
      let n = closed.get(k);
      while (n.x !== sx || n.y !== sy) {
        path.unshift({ x: n.x, y: n.y });
        n = closed.get(key(n.px, n.py));
      }
      return path;
    }

    for (let i = 1; i <= 4; i++) {
      const x = node.x + NEIGHBOUR[i].x;
      const y = node.y + NEIGHBOUR[i].y;
      const nk = key(x, y);
      if (closed.has(nk) || detected.has(nk)) continue;
      detected.add(nk);
      if (!level.inBounds(x, y)) continue;
      if (routable(x, y)) {
        const cost = node.cost + 10;
        // keep open list sorted by cost (stable insert, like SortStructuredList)
        let at = open.length;
        while (at > 0 && open[at - 1].cost > cost) at--;
        open.splice(at, 0, { x, y, cost, px: node.x, py: node.y });
      }
    }
  }
  return null;
}
