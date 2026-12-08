// Level data: port of the World structure and the tile helpers in tiles.pbi.
// Tiles are addressed 0..size inclusive on both axes, like the original.

import { FIELDS, FIELD } from "./data/fields.js";

export class Level {
  constructor({ size, dungeonLevel = 1, floorType = FIELD.EMPTY, wallType = FIELD.WALL }) {
    this.size = size;
    this.dungeonLevel = dungeonLevel;
    this.floorType = floorType;
    this.wallType = wallType;
    this.entrance = { x: 1, y: 1 };
    this.exit = { x: 1, y: 1 };
    this.outdoor = false;

    const n = (size + 1) * (size + 1);
    this.bg = new Uint8Array(n);
    this.fg = new Uint8Array(n);
    this.stat1 = new Int16Array(n);
    this.stat2 = new Int16Array(n);
    this.explored = new Uint8Array(n); // automap
  }

  // GetTile macro: index = x * (size+1) + y
  idx(x, y) {
    return x * (this.size + 1) + y;
  }

  inBounds(x, y) {
    return x >= 0 && y >= 0 && x <= this.size && y <= this.size;
  }

  getBg(x, y) {
    return this.inBounds(x, y) ? this.bg[this.idx(x, y)] : 0;
  }

  getFg(x, y) {
    return this.inBounds(x, y) ? this.fg[this.idx(x, y)] : 0;
  }

  getStat1(x, y) {
    return this.inBounds(x, y) ? this.stat1[this.idx(x, y)] : 0;
  }

  getStat2(x, y) {
    return this.inBounds(x, y) ? this.stat2[this.idx(x, y)] : 0;
  }

  setTile(x, y, background, foreground = 0, attribute1 = 0, attribute2 = 0) {
    if (!this.inBounds(x, y)) return;
    const i = this.idx(x, y);
    this.bg[i] = background;
    this.fg[i] = foreground;
    this.stat1[i] = attribute1;
    this.stat2[i] = attribute2;
  }

  setFg(x, y, fg) {
    if (this.inBounds(x, y)) this.fg[this.idx(x, y)] = fg;
  }

  clearTile(x, y) {
    this.setTile(x, y, this.floorType);
  }

  /** TileIsImpassable: background or foreground blocks walking. */
  isImpassable(x, y) {
    if (!this.inBounds(x, y)) return true;
    const i = this.idx(x, y);
    return !!(FIELDS[this.bg[i]]?.blockWalk || FIELDS[this.fg[i]]?.blockWalk);
  }

  /** TileBlocksSight: outside the level always blocks. */
  blocksSight(x, y) {
    if (!this.inBounds(x, y)) return true;
    const i = this.idx(x, y);
    return !!(FIELDS[this.bg[i]]?.blockLos || FIELDS[this.fg[i]]?.blockLos);
  }

  /** TileIsEmpty: walkable floor without foreground. */
  isEmpty(x, y) {
    if (!this.inBounds(x, y)) return false;
    const i = this.idx(x, y);
    return this.fg[i] === 0 && !this.isImpassable(x, y);
  }
}
