// Canvas renderer. Logical resolution is the original 640x480, scaled up with CSS.
// Map drawing follows DrawTile() in procs_graphics.pbi: tile id -> (id % 10, id / 10) in tiles.png.

import { images, monsterSprite } from "./assets.js";
import { MONSTERS } from "./data/monsters.js";
import { FIELD, FIELDS } from "./data/fields.js";
import { HALF, MATRIX_SIZE } from "./los.js";
import { itemIcon, needs } from "./items.js";
import { ITEMDATA } from "./data/items.js";
import { t } from "./i18n.js";
import { ui } from "./ui.js";
import { SKILL_ID } from "./skills.js";
import { HOP_MS, BOLT_MS, SPELL_FX_MS, SPLASH_MS, ANIMS, starSteps, monsterSeen } from "./game.js";
import { spellIcon, SPELLS, quickbar, quickbarBlocked, QUICKBAR } from "./spells.js";

export const TILE = 32;
export const WIDTH = 640;               // the original's screen (landscape)
export const HEIGHT = 480;

// Visible map: matrix columns/rows 2..12 (11x11 tiles), as in the original (x*32-64). VIEW and BAR are changed in
// place by Renderer.setPortrait(), so whoever imported them sees the current layout.
export const VIEW = { x: 16, y: 16, tiles: 11 };
VIEW.size = VIEW.tiles * TILE;
// the quick bar under the messages (RenderQuickbar: 10 slots of 32 px, y 447)
export const BAR = { x: VIEW.x + (VIEW.size - QUICKBAR * TILE) / 2, y: 446 };

/**
 * The two layouts. Landscape is the original's: map left, sidebar right, messages and quick bar below the map.
 * Portrait (phones held upright, no counterpart in the original): the map as wide as the screen, below it the
 * quick bar, the values in two columns and the last messages; whose turn it is and what a long press looks at
 * are written on the map.
 */
const LAYOUTS = {
  landscape: { w: WIDTH, h: HEIGHT, view: { x: 16, y: 16 }, bar: { y: 446 } },
  portrait: { w: VIEW.size + 16, h: 480, view: { x: 8, y: 8 }, bar: { y: VIEW.size + 12 } },
};
let L = LAYOUTS.landscape;

const SIDEBAR_X = VIEW.x + VIEW.size + 16;
// below the players: hunger, thirst and the active spells and curses (where the small map used to be)
const PANEL = { y: 214, size: 176 };
const LOG = { x: 16, y: VIEW.y + VIEW.size + 8, lines: 4 };
// portrait: the two columns of values under the quick bar, then three lines of messages
const PORTRAIT = { left: 8, right: 190, y: VIEW.size + 58, line: 14, logY: VIEW.size + 99, logLine: 13, logLines: 3 };

/** Quick bar slot (1..10) under a canvas point, or 0 */
export function quickbarSlotAt(px, py) {
  if (py < BAR.y || py >= BAR.y + TILE || px < BAR.x || px >= BAR.x + QUICKBAR * TILE) return 0;
  return Math.floor((px - BAR.x) / TILE) + 1;
}

// how long a damage splash stays on the map

/**
 * The blot of a damage splash in projektile.png and the colour of its number, by the type of damage
 * (DisplayDamage in procs_graphics.pbi): physical grey, fire red, cold dark blue, true damage cyan (black
 * number: hunger, thirst), poison green (also disease), lightning yellow (black number), magic violet
 */
export function splashLook(type) {
  switch (type) {
    case "FIRE": return [0, 7, "#fff"];
    case "ICE": case "COLD": return [4, 7, "#fff"];
    case "TRUE": return [2, 7, "#000"];
    case "POISON": return [1, 7, "#fff"];
    case "LIGHTNING": return [4, 4, "#000"];
    case "MAGIC": case "ARCANE": case "BANISH": return [4, 6, "#fff"];
    default: return [4, 5, "#fff"];
  }
}

/**
 * The picture of a figure (PlayerSpriteMacro): a chicken, a shape or a summoned creature has its row in
 * monsteranim.png, everyone else the own figure in characters.png
 */
export function figure(p) {
  return p.shape != null ? { image: images.shapes, row: p.shape } : { image: images.characters, row: p.appearance };
}

/**
 * The items on the floor that are drawn: the unobservant do not see mushrooms (draw_item in procs_graphics.pbi,
 * "Pilze nicht mit Unaufmerksam")
 */
export function shownItems(game) {
  if (!game.me?.character?.skills?.includes(SKILL_ID.UNAUFMERKSAM)) return game.items;
  return game.items.filter((it) => ITEMDATA.items[it.id]?.type !== "MUSHROOM");
}

/** Sneaking, the active enchantments and the curses with their pictures and turns left (GenerateEffectList) */
function effectList(c) {
  return [
    // sneaking (GenerateEffectList: picture 40 of the negative effects)
    ...(c.sneaking ? [{ sheet: images.curses, x: 0, y: 4 * 34, size: 32, name: t("MESSAGE_0078"), turns: "", color: "#969696" }] : []),
    ...(c.enchantments ?? []).map((e) => ({
      sheet: images.spells, ...spellIcon(SPELLS[e.spell]?.icon ?? 0), size: TILE,
      name: t((SPELLS[e.spell]?.hash ?? "") + "_name"), turns: e.duration < 0 ? "∞" : String(e.duration), color: "#55ffff",
    })),
    ...(c.curses ?? []).map((k) => ({
      sheet: images.curses, x: (k.icon % 10) * 34, y: Math.floor(k.icon / 10) * 34, size: 32,
      name: t(k.hash + "_name"), turns: String(k.duration), color: "#aaaaaa",
    })),
    // drunk (GenerateEffectList: picture 3 of the negative effects, green)
    ...(c.drunk > 0 ? [{ sheet: images.curses, x: 3 * 34, y: 0, size: 32, name: t("MESSAGE_0699"), turns: String(c.drunk), color: "#01ff01" }] : []),
  ];
}

// darkness overlay per visibility level 0..3
const SHADE = [1, 0.6, 0.3, 0];

export class Renderer {
  constructor(canvas) {
    this.canvas = canvas;
    this.setPortrait(false);
  }

  get portrait() {
    return L === LAYOUTS.portrait;
  }

  /** Switch between the original's landscape screen and the upright phone layout (resizes the canvas) */
  setPortrait(on) {
    L = on ? LAYOUTS.portrait : LAYOUTS.landscape;
    VIEW.x = L.view.x;
    VIEW.y = L.view.y;
    BAR.x = VIEW.x + (VIEW.size - QUICKBAR * TILE) / 2;
    BAR.y = L.bar.y;
    if (this.canvas.width !== L.w || this.canvas.height !== L.h || !this.ctx) {
      this.canvas.width = L.w;              // (resizing clears the canvas and its settings)
      this.canvas.height = L.h;
      this.ctx = this.canvas.getContext("2d");
    }
    this.ctx.imageSmoothingEnabled = false;
  }

  /** Screen pixel -> world tile, or null if outside the map view. */
  screenToTile(game, sx, sy) {
    if (sx < VIEW.x || sy < VIEW.y || sx >= VIEW.x + VIEW.size || sy >= VIEW.y + VIEW.size) return null;
    const mx = Math.floor((sx - VIEW.x) / TILE) + 2;
    const my = Math.floor((sy - VIEW.y) / TILE) + 2;
    return { x: game.player.x - HALF + mx, y: game.player.y - HALF + my };
  }

  drawTile(id, dx, dy) {
    if (!id) return;
    this.ctx.drawImage(images.tiles, (id % 10) * TILE, Math.floor(id / 10) * TILE, TILE, TILE, dx, dy, TILE, TILE);
  }

  /**
   * @param anim {dx,dy,t} player step animation: t goes 0 -> 1
   */
  render(game, anim, hover) {
    const { ctx } = this;
    ctx.fillStyle = "#000";
    ctx.fillRect(0, 0, L.w, L.h);
    if (game.automap) {
      this.drawAutomap(game);
      return;
    }

    this.drawMap(game, anim);
    if (this.portrait) {
      this.drawPortraitPanel(game, hover);
    } else {
      this.drawSidebar(game);
      this.drawEffects(game);
      this.drawLog(game, hover);
    }
    this.drawQuickbar(game);
  }

  drawMap(game, anim) {
    const { ctx } = this;
    game.lightStep(performance.now());   // a light source just lit: the field gets brighter
    game.holdStep(performance.now());    // the stars on the old teleporter are over: show where I am now
    const { level, player, visibility } = game;

    // camera follows the player: during a step, offset towards the previous tile
    const k = anim ? 1 - anim.t : 0;
    const offX = anim ? Math.round(anim.dx * TILE * k) : 0;
    const offY = anim ? Math.round(anim.dy * TILE * k) : 0;

    ctx.save();
    ctx.beginPath();
    ctx.rect(VIEW.x, VIEW.y, VIEW.size, VIEW.size);
    ctx.clip();

    // sense earth (procs_graphics.pbi): every wall of the view is seen, in the dark and behind other walls;
    // a secret door looks like the wall it hides in
    const earth = game.me?.character?.skills?.includes(SKILL_ID.ERDE_SPUEREN);
    for (let mx = 1; mx <= MATRIX_SIZE; mx++) {
      for (let my = 1; my <= MATRIX_SIZE; my++) {
        const vis = visibility.get(mx, my);
        const wx = player.x - HALF + mx;
        const wy = player.y - HALF + my;
        const sx = VIEW.x + (mx - 2) * TILE + offX;
        const sy = VIEW.y + (my - 2) * TILE + offY;
        if (earth && level.inBounds(wx, wy)) {
          const i = level.idx(wx, wy);
          // (a secret door arrives as the wall it hides in, in the foreground)
          const wall = FIELDS[level.bg[i]]?.blockWalk ? level.bg[i] : level.fg[i] === level.wallType ? level.wallType : 0;
          if (wall) {
            this.drawTile(wall, sx, sy);
            continue;
          }
        }
        if (!vis) continue;

        if (level.inBounds(wx, wy)) {
          const i = level.idx(wx, wy);
          let fg = level.fg[i];
          // hide what is hidden and undetected (DrawTile)
          if (fg === FIELD.HIDDEN_TREASURE) fg = 0;
          if (fg === FIELD.SECRET_DOOR || fg === FIELD.ILLU_WALL_UNDETECTED) fg = level.wallType;
          this.drawTile(level.bg[i], sx, sy);
          this.drawTile(fg, sx, sy);
        } else {
          this.drawTile(level.wallType, sx, sy); // outside the level reads as solid rock
        }

        if (SHADE[vis]) {
          ctx.fillStyle = `rgba(0,0,0,${SHADE[vis]})`;
          ctx.fillRect(sx, sy, TILE, TILE);
        }
      }
    }

    // items on the floor (DrawTile: the item picture over the tile)
    for (const it of shownItems(game)) {
      if (!game.isVisible(it.x, it.y)) continue;
      const icon = itemIcon(it.id);
      const sx = VIEW.x + (it.x - player.x + HALF - 2) * TILE + offX;
      const sy = VIEW.y + (it.y - player.y + HALF - 2) * TILE + offY;
      ctx.drawImage(images.items, icon.x, icon.y, TILE, TILE, sx, sy, TILE, TILE);
    }

    const now = performance.now();
    game.hops = game.hops.filter((h) => now - h.start < HOP_MS);

    // monsters I can see, with a health bar once hurt and "z" while asleep
    for (const m of game.drawnMonsters(now)) {
      if (!monsterSeen(game, m)) continue;
      const info = MONSTERS[m.kind];
      const sprite = info && monsterSprite(info);
      const sx = VIEW.x + (m.x - player.x + HALF - 2) * TILE + offX;
      const sy = VIEW.y + (m.y - player.y + HALF - 2) * TILE + offY;
      // a giant (dragon, hydra, greater demon) covers its whole body from the top left tile
      const [w, h] = info?.size ?? [1, 1];
      if (sprite) ctx.drawImage(sprite, 0, 0, TILE * w, TILE * h, sx, sy + game.hopOffset(m.x, m.y, now), TILE * w, TILE * h);
      if (info && m.hp < info.life) {                 // the health bar under the whole body
        const bw = TILE * w - 4, by = sy + TILE * h - 4;
        ctx.fillStyle = "#300";
        ctx.fillRect(sx + 2, by, bw, 3);
        ctx.fillStyle = "#e03030";
        ctx.fillRect(sx + 2, by, Math.max(1, Math.round((bw * m.hp) / info.life)), 3);
      }
      // a swarm of insects around it (fx.png 0,448, SWARM in check_spells.pbi)
      if (m.status === 5 && images.fx) ctx.drawImage(images.fx, (Math.floor(now / 150) % 2) * 32, 448, 32, 32, sx, sy, 32, 32);
      // asleep, blind, charmed (a friend), frightened
      const mark = m.status === 2 ? ["z", "#aaf"] : m.status === 3 ? ["×", "#bbb"] : m.status === 4 ? ["♥", "#5f5"] : m.fear > 0 ? ["!", "#fd4"] : null;
      if (mark) {
        ctx.fillStyle = mark[1];
        ctx.font = "bold 11px monospace";
        ctx.fillText(mark[0], sx + TILE - 8, sy + 9);
      }
    }

    // other players on this level, if I can see their tile
    for (const p of game.othersHere()) {
      if (!game.isVisible(p.x, p.y)) continue;
      const sx = VIEW.x + (p.x - player.x + HALF - 2) * TILE + offX;
      const sy = VIEW.y + (p.y - player.y + HALF - 2) * TILE + offY;
      this.drawCharacter(p, sx, sy + game.hopOffset(p.x, p.y, now), 0);
    }

    // me, always in the centre of the view
    this.drawCharacter(player, VIEW.x + (HALF - 2) * TILE,
      VIEW.y + (HALF - 2) * TILE + (anim ? 0 : game.hopOffset(player.x, player.y, now)), anim && anim.t < 0.5 ? 1 : 0);

    // spell pictures: on a tile, a bolt flying in a straight line, the whole area around the caster
    game.spellFx = game.spellFx.filter((f) => now - f.start < (f.dur ?? SPELL_FX_MS));
    const at = (x, y) => [VIEW.x + (x - player.x + HALF - 2) * TILE + offX, VIEW.y + (y - player.y + HALF - 2) * TILE + offY];
    for (const f of game.spellFx) {
      if (now < f.start) continue;
      const icon = spellIcon(f.icon ?? 0);
      const k = (now - f.start) / SPELL_FX_MS;
      ctx.globalAlpha = Math.max(0, 1 - k * k);
      if (f.kind === "bolt") {
        const b = Math.min(1, (now - f.start) / BOLT_MS);
        const [ax, ay] = at(f.fromX, f.fromY);
        const [bx, by] = at(f.x, f.y);
        const px = ax + (bx - ax) * b, py = ay + (by - ay) * b;
        if (f.pic) {
          const { sheet, sx, sy, w, h } = f.pic;
          ctx.drawImage(images[sheet], sx, sy, w, h, px + (TILE - w) / 2, py + (TILE - h) / 2, w, h);
        } else {
          ctx.drawImage(images.spells, icon.x, icon.y, TILE, TILE, px, py, TILE, TILE);
        }
      } else if (f.kind === "anim") {
        // the frames in order, centred on the tile (the 39 px clips stick out 4 px like in the original)
        const a = ANIMS[f.name];
        if (a.particles) {
          // Sternchen: the stars of this step, each at its spot of the tile (-5 px: centred on it)
          f.steps ??= starSteps(a);
          const [sx, sy] = at(f.x, f.y);
          ctx.globalAlpha = 1;
          for (const [x, y, fr] of f.steps[Math.min(a.steps - 1, Math.floor((now - f.start) / a.ms))])
            ctx.drawImage(images[a.sheet], fr * a.size, a.row * a.size, a.size, a.size, sx + x - 5, sy + y - 5, a.size, a.size);
          ctx.globalAlpha = 1;
          continue;
        }
        const n = Math.min(a.frames.length * a.loops - 1, Math.floor((now - f.start) / a.ms));
        const [fx, fy] = a.frames[n % a.frames.length];
        const [sx, sy] = at(f.x, f.y);
        const d = Math.round((TILE - a.size) / 2);
        ctx.globalAlpha = 1;
        ctx.drawImage(images[a.sheet], fx, fy, a.size, a.size, sx + d, sy + d, a.size, a.size);
      } else if (f.kind === "field") {
        const [sx, sy] = at(f.x, f.y);
        ctx.globalAlpha = 1;
        this.drawTile(f.tile, sx, sy);
      } else if (f.kind === "area") {
        ctx.globalAlpha *= 0.6;
        for (let dx = -f.r; dx <= f.r; dx++)
          for (let dy = -f.r; dy <= f.r; dy++) {
            if (!game.isVisible(f.x + dx, f.y + dy)) continue;
            const [sx, sy] = at(f.x + dx, f.y + dy);
            ctx.drawImage(images.spells, icon.x, icon.y, TILE, TILE, sx, sy, TILE, TILE);
          }
      } else {
        // a glow on the tile, the picture rising out of it (sternchen)
        const [sx, sy] = at(f.x, f.y);
        const glow = ctx.createRadialGradient(sx + 16, sy + 16, 2, sx + 16, sy + 16, 22);
        glow.addColorStop(0, "rgba(255,255,220,0.9)");
        glow.addColorStop(1, "rgba(255,255,220,0)");
        ctx.fillStyle = glow;
        ctx.fillRect(sx - 8, sy - 8, TILE + 16, TILE + 16);
        ctx.drawImage(images.spells, icon.x, icon.y, TILE, TILE, sx, sy - Math.round(k * 16), TILE, TILE);
      }
      ctx.globalAlpha = 1;
    }

    // aiming a spell: flashing cursor, red cross if the tile is not in a straight line (select_field)
    if (game.aim) {
      const [sx, sy] = at(game.aim.x, game.aim.y);
      this.drawTile(game.aimStraight() ? FIELD.CURSOR1 + (Math.floor(now / 100) % 5) : FIELD.RED_X, sx, sy);
    }

    // damage splashes (DisplayDamage): grey blot with the amount, skull for a critical hit;
    // a splash may wait for the hop of its attacker
    game.splashes = game.splashes.filter((s) => now - s.start < SPLASH_MS);
    ctx.font = "bold 13px sans-serif";
    ctx.textAlign = "center";
    for (const s of game.splashes) {
      if (s.start > now) continue;
      const sx = VIEW.x + (s.x - player.x + HALF - 2) * TILE + offX;
      const sy = VIEW.y + (s.y - player.y + HALF - 2) * TILE + offY;
      const critical = s.amount < 0;
      const [cx, cy, ink] = critical ? [3, 7, "#fff"] : splashLook(s.type);
      ctx.drawImage(images.projectiles, cx * TILE, cy * TILE, TILE, TILE, sx, sy, TILE, TILE);
      if (!critical) {
        ctx.fillStyle = ink;
        ctx.strokeStyle = ink === "#000" ? "rgba(255,255,255,0.6)" : "#000";
        ctx.lineWidth = 3;
        ctx.strokeText(String(s.amount), sx + 16, sy + 21);
        ctx.fillText(String(s.amount), sx + 16, sy + 21);
      }
    }
    ctx.textAlign = "left";

    // click-to-move path preview
    if (game.path.length) {
      ctx.fillStyle = "rgba(255,255,120,0.5)";
      for (const p of game.path) {
        const sx = VIEW.x + (p.x - player.x + HALF - 2) * TILE + offX;
        const sy = VIEW.y + (p.y - player.y + HALF - 2) * TILE + offY;
        ctx.fillRect(sx + 13, sy + 13, 6, 6);
      }
    }
    ctx.restore();

    ctx.strokeStyle = "#6b5a3a";
    ctx.lineWidth = 2;
    ctx.strokeRect(VIEW.x - 1, VIEW.y - 1, VIEW.size + 2, VIEW.size + 2);
  }

  /**
   * DisplayAutomap: the level in 16 pixel tiles. Mode 0 what I have seen in my light (and walked on); the spells show all of it:
   * 3 star sight (with monsters and items), 4 sense earth (only the walls), 5 find nexus and 6 find sanctum
   * (the walls and that place). Players and level links (red frame) are marked.
   */
  drawAutomap(game) {
    const { ctx } = this;
    const { level } = game;
    const { mode, cx, cy } = game.automap;
    const S = 16, cols = Math.floor(L.w / S), rows = Math.floor((L.h - 32) / S);
    // a level that fits stays in the middle; a bigger one scrolls only up to its edges, so the arrow keys
    // visibly move the map (the figures stay on their tiles)
    const origin = (c, n) => {
      const span = level.size + 1;
      if (span <= n) return -Math.floor((n - span) / 2);
      return Math.max(0, Math.min(span - n, c - Math.floor(n / 2)));
    };
    const x0 = origin(cx, cols), y0 = origin(cy, rows);
    game.automap.cx = Math.max(Math.floor(cols / 2), Math.min(level.size + 1 - Math.ceil(cols / 2), cx));
    game.automap.cy = Math.max(Math.floor(rows / 2), Math.min(level.size + 1 - Math.ceil(rows / 2), cy));
    const small = (id, dx, dy) => {
      if (id) ctx.drawImage(images.tiles, (id % 10) * TILE, Math.floor(id / 10) * TILE, TILE, TILE, dx, dy, S, S);
    };
    const now = performance.now();
    for (let gx = 0; gx < cols; gx++) {
      for (let gy = 0; gy < rows; gy++) {
        const x = x0 + gx, y = y0 + gy, dx = gx * S, dy = gy * S;
        if (!level.inBounds(x, y)) {                    // outside the level: walls
          small(level.wallType, dx, dy);
          continue;
        }
        const i = level.idx(x, y);
        if (mode < 2 && !level.explored[i]) continue;          // only what I have seen or walked on
        let fg = level.fg[i];
        const bg = level.bg[i];
        if (fg === FIELD.HIDDEN_TREASURE) fg = 0;
        if (fg === FIELD.SECRET_DOOR || fg === FIELD.ILLU_WALL_UNDETECTED) fg = level.wallType;
        if (mode > 3 && !FIELDS[bg]?.blockWalk) {
          if (mode === 4 || (mode === 5 && fg !== FIELD.NEXUS) || (mode === 6 && fg !== FIELD.SANKTUM) || (mode === 7 && !FIELDS[fg]?.levelLink)) fg = 0;
        }
        small(bg, dx, dy);
        small(fg, dx, dy);
        if (FIELDS[fg]?.levelLink) small(FIELD.RED_FRAME, dx, dy);
      }
    }
    const inView = (x, y) => x >= x0 && y >= y0 && x < x0 + cols && y < y0 + rows;
    if (mode === 3) {                  // star sight shows the monsters and the items too
      for (const it of shownItems(game)) {
        if (!inView(it.x, it.y)) continue;
        const icon = itemIcon(it.id);
        ctx.drawImage(images.items, icon.x, icon.y, TILE, TILE, (it.x - x0) * S, (it.y - y0) * S, S, S);
      }
      for (const m of game.monsters ?? []) {
        const info = MONSTERS[m.kind];
        const sprite = info && monsterSprite(info);
        if (sprite && inView(m.x, m.y)) ctx.drawImage(sprite, 0, 0, TILE, TILE, (m.x - x0) * S, (m.y - y0) * S, S, S);
      }
    }
    for (const p of [...game.othersHere().filter((o) => !o.dead), game.player]) {
      if (!inView(p.x, p.y)) continue;
      const f = figure(p);            // creatures and shapes as in the game view
      ctx.drawImage(f.image, p.face * TILE * 2, f.row * TILE, TILE, TILE, (p.x - x0) * S, (p.y - y0) * S, S, S);
      if (p.id === game.me.id && Math.floor(now / 400) % 2) {
        ctx.strokeStyle = "#ffff55";
        ctx.lineWidth = 1;
        ctx.strokeRect((p.x - x0) * S + 0.5, (p.y - y0) * S + 0.5, S - 1, S - 1);
      }
    }
    const title = { 3: "SPELL_Starsight_name", 4: "SPELL_Sense_Earth_name", 5: "SPELL_Find_Nexus_name", 6: "SPELL_Find_Sanctum_name" }[mode];
    ctx.fillStyle = "#0a0805";
    ctx.fillRect(0, rows * S, L.w, L.h - rows * S);
    ctx.font = "13px sans-serif";
    ctx.fillStyle = "#e8d8a8";
    ctx.textAlign = "left";
    ctx.fillText(`${ui("Ebene {n}", { n: game.me.depth })}${title ? " · " + t(title) : ""}`, 8, rows * S + 20);
    ctx.fillStyle = "#888";
    ctx.textAlign = "right";
    ctx.fillText(ui(this.portrait ? "Pfeile verschieben · Tippen oder ● schließt"
      : "Pfeiltasten verschieben · Enter: zu mir · M, Esc oder Klick schließt"), L.w - 8, rows * S + 20);
    ctx.textAlign = "left";
  }

  /** PlayerSpriteMacro (normal case): column = face*2 + frame, row = appearance */
  /** A figure; in the water only its upper half, 8 px lower (PlayerSpriteMacro: ysize 16, yoff 8) */
  drawCharacter(p, sx, sy, frame) {
    const h = p.inWater ? TILE / 2 : TILE;
    const f = figure(p);
    if (p.petrified) this.ctx.filter = "grayscale(1)";    // turned to stone: a grey statue
    this.ctx.drawImage(
      f.image,
      p.face * TILE * 2 + frame * TILE, f.row * TILE, TILE, h,
      sx, sy + (p.inWater ? 8 : 0), TILE, h
    );
    this.ctx.filter = "none";
  }

  drawSidebar(game) {
    const { ctx } = this;
    ctx.fillStyle = "#e8d8a8";
    ctx.font = "bold 18px serif";
    ctx.fillText("Lost Labyrinth", SIDEBAR_X, 30);

    ctx.font = "13px monospace";
    const c = game.me.character;
    const rows = [
      [ui("Spiel"), game.code],
      [ui("Ebene"), `${game.depth}   ${ui("Runde {n}", { n: game.turn })}`],
      [ui("Gold"), game.player.gold],
    ];
    rows.forEach(([k, v], n) => {
      ctx.fillStyle = "#aaa";
      ctx.fillText(k, SIDEBAR_X, 52 + n * 17, 54);
      ctx.fillStyle = "#fff";
      ctx.fillText(String(v), SIDEBAR_X + 60, 52 + n * 17);
    });
    this.drawBar(ui("Leben"), c.life, c.maxLifeNow ?? c.maxLife, "#d03030", 52 + 3 * 17);
    this.drawBar(ui("Mana"), c.mana, c.maxManaNow ?? c.maxMana, "#3060e0", 52 + 4 * 17);
    // steps left in this turn (speed / max speed, the original's orange counter)
    const max = game.me.combat?.maxSpeed ?? c.maxSpeed;
    this.drawBar(ui("Schritte"), c.speed, max, "#ef832c", 52 + 5 * 17);

    // players, turn marker in front, idle players greyed out
    ctx.font = "12px monospace";
    const shown = game.listedPlayers().length > 4 ? 3 : 4;   // the fourth line says how many more there are
    game.listedPlayers().slice(0, shown).forEach((p, n) => {
      const y = 52 + 6 * 17 + 4 + n * 15;
      const turn = p.id === game.turnPlayer;
      ctx.fillStyle = turn ? "#ffff55" : p.active ? "#ddd" : "#666";
      const where = p.depth === game.depth ? "" : ` (E${p.depth})`;
      const status = !p.hasCharacter ? ui(" (erstellt Charakter)") : p.dead ? ui(" (tot)") : where;
      ctx.fillText(`${turn ? "▶" : " "} ${game.playerName(p.id)}${p.id === game.me.id ? " *" : ""}${status}`, SIDEBAR_X - 4, y);
    });
    if (game.listedPlayers().length > 4) {
      ctx.fillStyle = "#888";
      ctx.fillText(ui("+{n} weitere", { n: game.listedPlayers().length - 3 }), SIDEBAR_X + 8, 52 + 6 * 17 + 4 + 3 * 15);
    }
  }

  drawBar(label, value, max, color, y, left = SIDEBAR_X, labelW = 72, w = 138) {
    const { ctx } = this;
    const x = left + labelW, h = 10;
    ctx.fillStyle = "#aaa";
    ctx.fillText(label, left, y, labelW - 6);         // a long word of another language is squeezed in
    ctx.fillStyle = "#222";
    ctx.fillRect(x, y - 9, w, h);
    if (max > 0) {
      ctx.fillStyle = color;
      ctx.fillRect(x, y - 9, Math.round((w * Math.min(max, Math.max(0, value))) / max), h);
    }
    ctx.fillStyle = "#fff";
    const font = ctx.font;
    ctx.font = "11px monospace";
    ctx.fillText(max > 0 ? `${value}/${max}` : "-", x + 4, y);
    ctx.font = font;
  }

  /**
   * Hunger and thirst counters (damage from 160 hunger / 120 thirst on), poison, then the active enchantments
   * and curses with their pictures and turns left (the original's effect list)
   */
  drawEffects(game) {
    const { ctx } = this;
    const c = game.me.character;
    const [, , , starve] = ITEMDATA.starving;
    const [, , parch] = ITEMDATA.dehydration;
    this.drawBar(ui("Hunger"), c.hunger ?? 0, starve, "#c88000", PANEL.y);
    this.drawBar(ui("Durst"), c.thirst ?? 0, parch, "#3aa0d0", PANEL.y + 17);
    let y = PANEL.y + 34;
    let x = SIDEBAR_X;
    ctx.font = "12px monospace";
    for (const [text, color] of needs(c)) {          // hunger and thirst stage, poison
      ctx.fillStyle = color;
      if (x + ctx.measureText(text).width > SIDEBAR_X + 240) { x = SIDEBAR_X; y += 15; }
      ctx.fillText(text, x, y);
      x += ctx.measureText(text).width + 10;
    }
    if (x > SIDEBAR_X) y += 15;

    const list = effectList(c);
    const room = Math.floor((PANEL.y + PANEL.size - y) / 17);
    const shown = list.length > room ? room - 1 : list.length;
    list.slice(0, shown).forEach((e, n) => {
      const ly = y + n * 17;
      ctx.drawImage(e.sheet, e.x, e.y, e.size, e.size, SIDEBAR_X, ly, 16, 16);
      ctx.fillStyle = e.color;
      ctx.fillText(e.name, SIDEBAR_X + 22, ly + 12, 180);
      ctx.fillStyle = "#ddd";
      ctx.textAlign = "right";
      ctx.fillText(e.turns, SIDEBAR_X + 240, ly + 12);
      ctx.textAlign = "left";
    });
    if (list.length > shown) {
      ctx.fillStyle = "#888";
      ctx.fillText(`+${list.length - shown} weitere`, SIDEBAR_X + 22, y + shown * 17 + 12);
    }
    ctx.font = "13px monospace";
  }

  /**
   * Portrait: under the quick bar the values in two columns - left life, mana and steps, right hunger, thirst,
   * gold, hunger/poison stages and the effects as small pictures with their turns -, then the last three
   * messages. Whose turn it is and what a long press looks at go on a dark strip over the top and bottom of the map.
   */
  drawPortraitPanel(game, hover) {
    const { ctx } = this;
    const c = game.me.character;
    const P = PORTRAIT;
    ctx.font = "11px monospace";
    this.drawBar(ui("Leben"), c.life, c.maxLifeNow ?? c.maxLife, "#d03030", P.y, P.left, 56, 112);
    this.drawBar(ui("Mana"), c.mana, c.maxManaNow ?? c.maxMana, "#3060e0", P.y + P.line, P.left, 56, 112);
    this.drawBar(ui("Schritte"), c.speed, game.me.combat?.maxSpeed ?? c.maxSpeed, "#ef832c", P.y + 2 * P.line, P.left, 56, 112);
    const [, , , starve] = ITEMDATA.starving;
    const [, , parch] = ITEMDATA.dehydration;
    this.drawBar(ui("Hunger"), c.hunger ?? 0, starve, "#c88000", P.y, P.right, 50, 120);
    this.drawBar(ui("Durst"), c.thirst ?? 0, parch, "#3aa0d0", P.y + P.line, P.right, 50, 120);

    // third line on the right: gold, the stages (hungry, poisoned ...), then the effects as pictures
    let x = P.right;
    const y = P.y + 2 * P.line;
    ctx.fillStyle = "#ffff55";
    const gold = ui("{n} Gold", { n: game.player.gold });
    ctx.fillText(gold, x, y);
    x += ctx.measureText(gold).width + 6;
    for (const [text, color] of needs(c)) {
      if (x + ctx.measureText(text).width > L.w - 4) break;
      ctx.fillStyle = color;
      ctx.fillText(text, x, y);
      x += ctx.measureText(text).width + 6;
    }
    ctx.font = "9px monospace";
    for (const e of effectList(c)) {
      if (x + 16 > L.w - 4) break;
      ctx.drawImage(e.sheet, e.x, e.y, e.size, e.size, x, y - 11, 14, 14);
      if (e.turns) {
        ctx.fillStyle = "#fff";
        ctx.fillText(e.turns, x + 1, y + 1);
      }
      x += 16;
    }

    // the last messages
    ctx.font = "11px monospace";
    game.messages.slice(-P.logLines).forEach((m, n) => {
      ctx.fillStyle = m.color;
      ctx.fillText(m.text, P.left, P.logY + n * P.logLine, L.w - 2 * P.left);
    });

    // on the map: whose turn it is (top), what a long press or the mouse looks at (bottom)
    const strip = (text, sy, color) => {
      ctx.fillStyle = "rgba(0, 0, 0, 0.7)";
      ctx.fillRect(VIEW.x, sy, VIEW.size, 16);
      ctx.fillStyle = color;
      ctx.fillText(text, VIEW.x + 4, sy + 12, VIEW.size - 8);
    };
    ctx.font = "12px monospace";
    if (!game.myTurn) strip(ui("{name} ist am Zug ...", { name: game.playerName(game.turnPlayer) }), VIEW.y, "#ffff55");
    if (hover) strip(hover, VIEW.y + VIEW.size - 16, "#ddd");
  }

  /**
   * DrawQuickbarSlot: the spell icon (faint if it cannot be cast now), the slot frame from items.png and the
   * key number in the corner
   */
  drawQuickbar(game) {
    const { ctx } = this;
    quickbar(game).forEach((key, n) => {
      const x = BAR.x + n * TILE, y = BAR.y;
      if (key && SPELLS[key]) {
        const icon = spellIcon(SPELLS[key].icon ?? 0);
        ctx.globalAlpha = quickbarBlocked(game, key) ? 0.3 : 1;
        ctx.drawImage(images.spells, icon.x, icon.y, TILE, TILE, x, y, TILE, TILE);
        ctx.globalAlpha = 1;
      }
      const [fx, fy] = game.quickbarHover === n + 1 ? [224, 320] : [480, 64];
      ctx.drawImage(images.items, fx, fy, TILE, TILE, x, y, TILE, TILE);
      if (key && !quickbarBlocked(game, key)) {
        ctx.font = "bold 10px monospace";
        ctx.fillStyle = "rgba(0,0,100,0.8)";
        ctx.fillRect(x + 1, y + 1, 8, 11);
        ctx.fillStyle = "#fff";
        ctx.textAlign = "left";
        ctx.fillText(String((n + 1) % 10), x + 2, y + 10);
      }
    });
  }

  drawLog(game, hover) {
    const { ctx } = this;
    ctx.font = "12px monospace";
    const msgs = game.messages.slice(-LOG.lines);
    msgs.forEach((m, n) => {
      ctx.fillStyle = m.color;
      ctx.fillText(m.text, LOG.x, LOG.y + 12 + n * 15);
    });
    if (hover) {
      ctx.fillStyle = "#ccc";
      ctx.fillText(hover, SIDEBAR_X, PANEL.y + PANEL.size + 20);
    }
    if (!game.myTurn) {
      ctx.fillStyle = "#ffff55";
      ctx.fillText(ui("{name} ist am Zug ...", { name: game.playerName(game.turnPlayer) }), SIDEBAR_X, PANEL.y + PANEL.size + 38);
    }
  }
}
