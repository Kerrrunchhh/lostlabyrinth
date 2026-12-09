// Canvas renderer. Logical resolution is the original 640x480, scaled up with CSS.
// Map drawing follows DrawTile() in procs_graphics.pbi: tile id -> (id % 10, id / 10) in tiles.png.

import { images, monsterSprite } from "./assets.js";
import { MONSTERS } from "./data/monsters.js";
import { FIELD, FIELDS } from "./data/fields.js";
import { HALF, MATRIX_SIZE } from "./los.js";
import { itemIcon, needs } from "./items.js";
import { HOP_MS, BOLT_MS, SPELL_FX_MS } from "./game.js";
import { spellIcon, SPELLS } from "./spells.js";

export const WIDTH = 640;
export const HEIGHT = 480;
export const TILE = 32;

// Visible map: matrix columns/rows 2..12 (11x11 tiles), as in the original (x*32-64).
export const VIEW = { x: 16, y: 16, tiles: 11 };
VIEW.size = VIEW.tiles * TILE;

const SIDEBAR_X = VIEW.x + VIEW.size + 16;
const MINIMAP = { x: SIDEBAR_X + 24, y: 214, size: 176 };
const LOG = { x: 16, y: VIEW.y + VIEW.size + 10, lines: 5 };

// how long a damage splash stays on the map
const SPLASH_MS = 700;

// darkness overlay per visibility level 0..3
const SHADE = [1, 0.6, 0.3, 0];

export class Renderer {
  constructor(canvas) {
    this.canvas = canvas;
    canvas.width = WIDTH;
    canvas.height = HEIGHT;
    this.ctx = canvas.getContext("2d");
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
    ctx.fillRect(0, 0, WIDTH, HEIGHT);

    this.drawMap(game, anim);
    this.drawSidebar(game);
    this.drawMinimap(game);
    this.drawLog(game, hover);
  }

  drawMap(game, anim) {
    const { ctx } = this;
    const { level, player, visibility } = game;

    // camera follows the player: during a step, offset towards the previous tile
    const k = anim ? 1 - anim.t : 0;
    const offX = anim ? Math.round(anim.dx * TILE * k) : 0;
    const offY = anim ? Math.round(anim.dy * TILE * k) : 0;

    ctx.save();
    ctx.beginPath();
    ctx.rect(VIEW.x, VIEW.y, VIEW.size, VIEW.size);
    ctx.clip();

    for (let mx = 1; mx <= MATRIX_SIZE; mx++) {
      for (let my = 1; my <= MATRIX_SIZE; my++) {
        const vis = visibility.get(mx, my);
        if (!vis) continue;
        const wx = player.x - HALF + mx;
        const wy = player.y - HALF + my;
        const sx = VIEW.x + (mx - 2) * TILE + offX;
        const sy = VIEW.y + (my - 2) * TILE + offY;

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
    for (const it of game.items) {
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
      if (!game.isVisible(m.x, m.y)) continue;
      const info = MONSTERS[m.kind];
      const sprite = info && monsterSprite(info);
      const sx = VIEW.x + (m.x - player.x + HALF - 2) * TILE + offX;
      const sy = VIEW.y + (m.y - player.y + HALF - 2) * TILE + offY;
      if (sprite) ctx.drawImage(sprite, 0, 0, TILE, TILE, sx, sy + game.hopOffset(m.x, m.y, now), TILE, TILE);
      if (info && m.hp < info.life) {
        ctx.fillStyle = "#300";
        ctx.fillRect(sx + 2, sy + TILE - 4, TILE - 4, 3);
        ctx.fillStyle = "#e03030";
        ctx.fillRect(sx + 2, sy + TILE - 4, Math.max(1, Math.round(((TILE - 4) * m.hp) / info.life)), 3);
      }
      // asleep, blind, frightened
      const mark = m.status === 2 ? ["z", "#aaf"] : m.status === 3 ? ["×", "#bbb"] : m.fear > 0 ? ["!", "#fd4"] : null;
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
    game.spellFx = game.spellFx.filter((f) => now - f.start < SPELL_FX_MS);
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
      const [cx, cy] = critical ? [3, 7] : [4, 5];
      ctx.drawImage(images.projectiles, cx * TILE, cy * TILE, TILE, TILE, sx, sy, TILE, TILE);
      if (!critical) {
        ctx.fillStyle = "#fff";
        ctx.strokeStyle = "#000";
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

    // active enchantments: small pictures with the turns left, top left on the map
    const ench = player.character?.enchantments ?? [];
    ctx.font = "bold 10px sans-serif";
    ench.forEach((e, n) => {
      const icon = spellIcon(SPELLS[e.spell]?.icon ?? 0);
      const x = VIEW.x + 2 + n * 20, y = VIEW.y + 2;
      ctx.fillStyle = "rgba(0,0,0,0.6)";
      ctx.fillRect(x, y, 18, 18);
      ctx.drawImage(images.spells, icon.x, icon.y, TILE, TILE, x + 1, y + 1, 16, 16);
      if (e.duration >= 0) {
        ctx.fillStyle = "#fff";
        ctx.strokeStyle = "#000";
        ctx.lineWidth = 2;
        ctx.textAlign = "right";
        ctx.strokeText(String(e.duration), x + 18, y + 17);
        ctx.fillText(String(e.duration), x + 18, y + 17);
        ctx.textAlign = "left";
      }
    });
    // curses: their pictures (negative_effect.png, 10 per row) after the enchantments, grey turns left
    (player.character?.curses ?? []).forEach((k, n) => {
      const x = VIEW.x + 2 + (ench.length + n) * 20, y = VIEW.y + 2;
      ctx.fillStyle = "rgba(60,0,0,0.6)";
      ctx.fillRect(x, y, 18, 18);
      ctx.drawImage(images.curses, (k.icon % 10) * 34, Math.floor(k.icon / 10) * 34, 32, 32, x + 1, y + 1, 16, 16);
      ctx.fillStyle = "#bbb";
      ctx.strokeStyle = "#000";
      ctx.lineWidth = 2;
      ctx.textAlign = "right";
      ctx.strokeText(String(k.duration), x + 18, y + 17);
      ctx.fillText(String(k.duration), x + 18, y + 17);
      ctx.textAlign = "left";
    });

    ctx.strokeStyle = "#6b5a3a";
    ctx.lineWidth = 2;
    ctx.strokeRect(VIEW.x - 1, VIEW.y - 1, VIEW.size + 2, VIEW.size + 2);
  }

  /** PlayerSpriteMacro (normal case): column = face*2 + frame, row = appearance */
  drawCharacter(p, sx, sy, frame) {
    this.ctx.drawImage(
      images.characters,
      p.face * TILE * 2 + frame * TILE, p.appearance * TILE, TILE, TILE,
      sx, sy, TILE, TILE
    );
  }

  drawSidebar(game) {
    const { ctx } = this;
    ctx.fillStyle = "#e8d8a8";
    ctx.font = "bold 18px serif";
    ctx.fillText("Lost Labyrinth", SIDEBAR_X, 30);

    ctx.font = "13px monospace";
    const c = game.me.character;
    const rows = [
      ["Spiel", game.code],
      ["Ebene", `${game.depth}   Runde ${game.turn}`],
      ["Gold", game.player.gold],
    ];
    rows.forEach(([k, v], n) => {
      ctx.fillStyle = "#aaa";
      ctx.fillText(k, SIDEBAR_X, 52 + n * 17);
      ctx.fillStyle = "#fff";
      ctx.fillText(String(v), SIDEBAR_X + 60, 52 + n * 17);
    });
    this.drawBar("Leben", c.life, c.maxLife, "#d03030", 52 + 3 * 17);
    this.drawBar("Mana", c.mana, c.maxMana, "#3060e0", 52 + 4 * 17);
    // steps left in this turn (speed / max speed, the original's orange counter)
    const max = game.me.combat?.maxSpeed ?? c.maxSpeed;
    this.drawBar("Schritte", c.speed, max, "#ef832c", 52 + 5 * 17);

    // players, turn marker in front, idle players greyed out
    ctx.font = "12px monospace";
    const shown = game.players.length > 4 ? 3 : 4;   // the fourth line says how many more there are
    game.players.slice(0, shown).forEach((p, n) => {
      const y = 52 + 6 * 17 + 4 + n * 15;
      const turn = p.id === game.turnPlayer;
      ctx.fillStyle = turn ? "#ffff55" : p.active ? "#ddd" : "#666";
      const where = p.depth === game.depth ? "" : ` (E${p.depth})`;
      const status = !p.hasCharacter ? " (erstellt Charakter)" : p.dead ? " (tot)" : where;
      ctx.fillText(`${turn ? "▶" : " "} ${p.name}${p.id === game.me.id ? " *" : ""}${status}`, SIDEBAR_X - 4, y);
    });
    if (game.players.length > 4) {
      ctx.fillStyle = "#888";
      ctx.fillText(`+${game.players.length - 3} weitere`, SIDEBAR_X + 8, 52 + 6 * 17 + 4 + 3 * 15);
    }
  }

  drawBar(label, value, max, color, y) {
    const { ctx } = this;
    const x = SIDEBAR_X + 72, w = 138, h = 10;
    ctx.fillStyle = "#aaa";
    ctx.fillText(label, SIDEBAR_X, y);
    ctx.fillStyle = "#222";
    ctx.fillRect(x, y - 9, w, h);
    if (max > 0) {
      ctx.fillStyle = color;
      ctx.fillRect(x, y - 9, Math.round((w * Math.max(0, value)) / max), h);
    }
    ctx.fillStyle = "#fff";
    ctx.font = "11px monospace";
    ctx.fillText(max > 0 ? `${value}/${max}` : "-", x + 4, y);
    ctx.font = "13px monospace";
  }

  drawMinimap(game) {
    const { ctx } = this;
    const { level, player } = game;
    const n = level.size + 1;
    const cell = Math.max(1, Math.floor(MINIMAP.size / n));
    const ox = MINIMAP.x + Math.floor((MINIMAP.size - cell * n) / 2);
    const oy = MINIMAP.y + Math.floor((MINIMAP.size - cell * n) / 2);

    ctx.strokeStyle = "#6b5a3a";
    ctx.lineWidth = 2;
    ctx.strokeRect(MINIMAP.x - 2, MINIMAP.y - 2, MINIMAP.size + 4, MINIMAP.size + 4);

    for (let x = 0; x <= level.size; x++) {
      for (let y = 0; y <= level.size; y++) {
        const i = level.idx(x, y);
        if (!level.explored[i]) continue;
        let fg = level.fg[i];
        if (fg === FIELD.HIDDEN_TREASURE) fg = 0;
        if (fg === FIELD.SECRET_DOOR) fg = level.wallType;
        let color = "#5a5040";
        if (FIELDS[level.bg[i]]?.blockWalk || FIELDS[fg]?.blockWalk === 1) color = "#8a8478";
        if (fg === FIELD.DOOR2 || fg === FIELD.OPEN_DOOR) color = "#b07030";
        if (fg === FIELD.STAIRS_DOWN || fg === FIELD.STAIRS_UP) color = "#40c0ff";
        if (fg === FIELD.GOLD || FIELDS[fg]?.hasTreasure) color = "#ffd040";
        ctx.fillStyle = color;
        ctx.fillRect(ox + x * cell, oy + y * cell, cell, cell);
      }
    }
    ctx.fillStyle = "#30ff60";
    for (const p of game.othersHere()) ctx.fillRect(ox + p.x * cell, oy + p.y * cell, cell, cell);
    ctx.fillStyle = "#ff3030";
    ctx.fillRect(ox + player.x * cell, oy + player.y * cell, cell, cell);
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
      ctx.fillText(hover, SIDEBAR_X, MINIMAP.y + MINIMAP.size + 20);
    }
    if (!game.myTurn) {
      ctx.fillStyle = "#ffff55";
      ctx.fillText(`${game.playerName(game.turnPlayer)} ist am Zug ...`, SIDEBAR_X, MINIMAP.y + MINIMAP.size + 38);
    }
    // hunger, thirst, poison (the original's effect list)
    let x = SIDEBAR_X;
    for (const [text, color] of needs(game.me.character)) {
      ctx.fillStyle = color;
      ctx.fillText(text, x, MINIMAP.y + MINIMAP.size + 56);
      x += ctx.measureText(text).width + 10;
    }
  }
}
