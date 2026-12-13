// Client-side game state. The PHP server owns the rules and decides whose turn it is;
// the browser mirrors its state, computes what the player can see and sends actions.

import { FIELD, FIELDS } from "./data/fields.js";
import { Level } from "./level.js";
import { FACE } from "./neighbour.js";
import { t } from "./i18n.js";
import { ui } from "./ui.js";
import { aStar } from "./astar.js";
import { computeVisibility, HALF } from "./los.js";
import { api } from "./net.js";
import { SKILL_ID } from "./skills.js";
import { MONSTERS } from "./data/monsters.js";
import { itemName } from "./items.js";
import { eventSound, playMusic, playSound } from "./sound.js";

/** Monsters::STATUS_FRIEND: charmed, walked past instead of attacked */
export const MONSTER_FRIEND = 4;

/** Does the monster cover the tile? A giant (greater demon 3x2, hydra 4x3, great dragon 4x4) covers several */
export function covers(m, x, y) {
  const [w, h] = MONSTERS[m.kind]?.size ?? [1, 1];
  return x >= m.x && x < m.x + w && y >= m.y && y < m.y + h;
}

/** Can I see any tile of the monster? */
export function monsterSeen(game, m) {
  const [w, h] = MONSTERS[m.kind]?.size ?? [1, 1];
  for (let dx = 0; dx < w; dx++) for (let dy = 0; dy < h; dy++) if (game.isVisible(m.x + dx, m.y + dy)) return true;
  return false;
}

export const COLOR = {
  WHITE: "#ffffff", YELLOW: "#ffff55", GREY: "#aaaaaa", BLUE: "#7fb2ff", RED: "#ff5555", GREEN: "#66ff66",
  PURPLE: "#d080ff", CYAN: "#55ffff", ORANGE: "#ffa040", PINK: "#ffa0a0",
};

/** Duration of one hop on the map */
export const HOP_MS = 260;
/** Flight of a bolt spell; spell pictures stay a bit longer */
export const BOLT_MS = 250;
export const SPELL_FX_MS = 900;
export const LIGHT_GROW_MS = 700;   // a light source lit: the light spreads out

/**
 * Animations on a tile (frames in a sheet, played in order): the heal rings, the dark vortex of drain life and
 * the tornado of whirlwind (animationen.png, 39x39 in a 40 grid, the original's heal()/sog()/WHIRLWIND), the swing
 * of a sweeping attack (swing.png, movement.pbi), eating and drinking (fx.png: the bread, the drops)
 */
const grid40 = (cells) => cells.map(([c, r]) => [c * 40, r * 40]);
const row31 = (y, n = 8) => Array.from({ length: n }, (_, i) => [i * 31, y]);
export const ANIMS = {
  heal: { sheet: "animations", size: 39, frames: grid40([[0, 0], [1, 0], [2, 0], [3, 0]]), loops: 5, ms: 50 },
  drain: { sheet: "animations", size: 39, frames: grid40([[2, 1], [3, 1], [0, 2], [1, 2]]), loops: 5, ms: 50 },
  whirlwind: { sheet: "animations", size: 39, frames: grid40([[0, 5], [1, 5], [2, 5], [3, 5]]), loops: 3, ms: 60 },
  swing: { sheet: "swing", size: 32, frames: Array.from({ length: 12 }, (_, i) => [i * 32, 0]), loops: 1, ms: 40 },
  eat: { sheet: "fx", size: 31, frames: row31(161), loops: 2, ms: 60 },
  drink: { sheet: "fx", size: 31, frames: [...row31(0), ...row31(31)], loops: 1, ms: 55 },
  // dead man's gold: the green skull over the bones (fx.png row 6*31+4, 8 frames twice, check_spells.pbi)
  skull: { sheet: "fx", size: 31, frames: row31(190), loops: 2, ms: 60 },
  // the glimmer of a teleporter (Sternchen, procs_graphics.pbi): 20 stars of stars.png (5 frames of 9 px, row 4
  // green) twinkle up and down at random spots of the tile, 30 steps
  stars: { sheet: "stars", size: 9, row: 3, particles: 20, steps: 30, ms: 30 },
  // the same stars in orange (row 5: stone to flesh) and cyan (row 6: swarm, create broomstick), check_spells.pbi
  stars5: { sheet: "stars", size: 9, row: 4, particles: 20, steps: 30, ms: 30 },
  stars6: { sheet: "stars", size: 9, row: 5, particles: 20, steps: 30, ms: 30 },
  // a monster turned into a toad: the green cloud of animationen.png row 4, there and back (TOAD, check_spells.pbi)
  toad: { sheet: "animations", size: 39, frames: grid40([[0, 4], [1, 4], [2, 4], [3, 4], [3, 4], [2, 4], [1, 4], [0, 4]]), loops: 1, ms: 70 },
};
export const animMs = (name) => {
  const a = ANIMS[name];
  if (!a) return 0;
  return a.particles ? a.steps * a.ms : a.frames.length * a.loops * a.ms;
};

/** The stars of Sternchen, step by step: [x, y, frame] of every star that shows */
export function starSteps(a) {
  const stars = Array.from({ length: a.particles }, (_, i) => ({ x: 0, y: 0, f: -i - 2, r: 1 }));
  const steps = [];
  for (let j = 0; j < a.steps; j++) {
    const shown = [];
    for (const s of stars) {
      s.f += s.r;
      if (s.f >= 4) s.r = -1;
      if (s.f === -1) Object.assign(s, { x: Math.floor(Math.random() * 33), y: Math.floor(Math.random() * 33), r: 1 });
      if (s.f >= 0) shown.push([s.x, s.y, s.f]);
    }
    steps.push(shown);
  }
  return steps;
}
/** A damage splash on the map (DisplayDamage) */
export const SPLASH_MS = 700;

/** Direction a figure faces (face 0 up, 1 right, 2 down, 3 left) */
const FACE_DIR = [[0, -1], [1, 0], [0, 1], [-1, 0]];

const b64ToBytes = (s) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));

export class Game {
  constructor(code, token) {
    this.code = code;
    this.token = token;
    this.version = 0;
    this.eventAfter = 0;
    this.messages = [];
    this.players = [];
    this.me = null;          // my player entry
    this.turnPlayer = 0;
    this.turn = 0;
    this.level = null;
    this.monsters = [];      // monsters on my level: {id, kind, x, y, hp, status (2 asleep, 3 blind), fear}
    this.items = [];         // items on the floor of my level: {x, y, id, amount, ...}
    this.shop = null;        // standing at a merchant: {face, wares: [{slot, price, label, id, ...}], sell: [price per backpack slot]}
    this.roomScreens = [];   // rooms I just explored (picture and text to show): {title, text, pic}
    this.splashes = [];      // damage shown on the map: {x, y, amount, start}
    this.hops = [];          // figures hopping on the map (missed attack, monster attacking): {x, y, start}
    this.hopFree = 0;        // hops play one after another: time the last queued one ends
    this.spellFx = [];       // spell pictures on the map: {kind: tile|bolt|area, x, y, fromX, fromY, icon, start}
    this.fxFree = 0;         // damage splashes wait until the bolt has arrived
    this.aim = null;         // aiming a spell (select_field): {spell, kind, x, y}
    this.automap = null;     // the automap shown instead of the game (DisplayAutomap): {mode, cx, cy}
    this.monstersShown = []; // monsters as drawn until a flying spell strikes (monstersUntil)
    this.monstersUntil = 0;
    this.path = [];          // queued click-to-move steps
    this.busy = false;       // an action is on its way to the server
    this.switchTimer = 0;    // the view goes over to my creature (or back) once the animations are over
    this.listeners = [];
  }

  get myTurn() {
    return this.me && this.turnPlayer === this.me.id;
  }

  /** Me where I am shown: on the old teleporter while its stars glimmer (hold), else where I am */
  get player() {
    if (this.hold && this.me && performance.now() < this.hold.until) return { ...this.me, x: this.hold.x, y: this.hold.y };
    return this.me;
  }

  /** Called every frame: the hold on the old teleporter is over, the view goes to where I am now */
  holdStep(now) {
    if (this.hold && now >= this.hold.until) {
      this.hold = null;
      this.updateVisibility();
    }
  }

  get depth() {
    return this.me?.depth ?? 0;
  }

  onChange(fn) {
    this.listeners.push(fn);
  }

  /** Fetch the state from the server; cheap when nothing changed. */
  async poll() {
    if (this.switchTimer || this.over) return;      // first the switch to my creature (or back); a game over is gone
    const s = await api("state", {
      since: this.version,
      levelId: this.level?.id ?? 0,
      levelVersion: this.level?.version ?? -1,
      eventAfter: this.eventAfter,
    }, this.token);
    if (s.unchanged) return;
    if (s.over) this.over = true;       // everyone dead, nothing saved: the game is deleted on the server

    const before = this.me ? { x: this.me.x, y: this.me.y, depth: this.me.depth, id: this.me.id, levelUps: this.me.character?.levelUps ?? 0 } : null;
    this.loading = !this.me; // first state: old events are history, no splashes
    this.version = s.version;
    this.turn = s.turn;
    this.turnPlayer = s.turnPlayer;
    this.players = s.players;
    this.run = s.run ?? "";             // my character (not my creature): the automap belongs to it
    // whom I steer: myself or, in its turn, my summoned creature. The switch waits until the spell, the blow or
    // the hops of this state have been shown around the one who acted (else the view jumps away from them)
    const next = s.players.find((p) => p.id === s.me);
    const switching = before && next && next.id !== before.id && s.players.some((p) => p.id === before.id);
    // (the server sends the full sheet only for the one who acts now: the rest stays as it was until the switch)
    this.me = switching ? { ...this.me, ...s.players.find((p) => p.id === before.id) } : next;

    const levelBefore = this.level;
    if (s.level) this.setLevel(s.level);
    else if (this.level && this.level.exploredKey !== this.mapKey()) this.loadExplored();   // a new character here
    const monstersBefore = this.monsters;
    this.monsters = s.monsters ?? [];
    this.items = s.items ?? [];
    this.shop = s.shop ?? null;
    this.trainer = s.trainer ?? null;
    this.choice = s.choice ?? null;     // the dialog of the tile I stand on (lamp, wounded hero, wizard, altar)
    this.staff = s.staff ?? { found: [], won: false };   // the staff of the last covenant: pieces found, won     // standing on a teacher: {which, cost, value, done, refused}
    for (const e of s.events) this.addEvent(e);
    // a spell is still flying: the monsters stay as they were (alive, unhurt) until it strikes; the level may
    // have changed with it (a spark sets the tile on fire), only not to another level
    const sameLevel = s.level == null || (levelBefore && s.level.id === levelBefore.id);
    if (this.fxFree > performance.now() && sameLevel) {
      this.monstersShown = monstersBefore;
      this.monstersUntil = this.fxFree;
    }

    this.updateVisibility();
    for (const fn of this.listeners) fn(before);
    if (switching) this.switchTo(next.id, before);
  }

  /** The end of the animations under way (spell pictures, bolts, hops, damage splashes) */
  animEnd() {
    let end = Math.max(this.fxFree, this.hopFree);
    for (const f of this.spellFx) end = Math.max(end, f.start + (f.dur ?? SPELL_FX_MS));
    for (const sp of this.splashes) end = Math.max(end, sp.start + SPLASH_MS);
    for (const h of this.hops) end = Math.max(end, h.start + HOP_MS);
    return end;
  }

  /** Steer the player (my creature or me again) once the animations are over; no input and no polls meanwhile */
  switchTo(id, before) {
    const go = () => {
      this.switchTimer = 0;
      this.me = this.players.find((p) => p.id === id) ?? this.me;
      this.updateVisibility();
      for (const fn of this.listeners) fn(before);
    };
    const wait = this.animEnd() - performance.now();
    if (wait <= 0) go();
    else this.switchTimer = setTimeout(go, wait + 50);
  }

  setLevel(data) {
    const level = new Level({ size: data.size, dungeonLevel: data.depth, floorType: data.floorType, wallType: data.wallType });
    level.id = data.id;
    level.version = data.version;
    level.type = data.type;
    level.outdoor = !!data.outdoor;     // desert and archipelago: daylight
    level.mods = data.mods ?? [];       // the level modifiers (LevelMods)
    level.bg.set(b64ToBytes(data.bg));
    level.fg.set(b64ToBytes(data.fg));
    this.level = level;
    this.loadExplored();
    playMusic(data.music ?? "ballada");                                // LabyPlayMusic(*NextLevel\Music)
    this.path = [];
  }

  /**
   * The automap is kept per browser, character and level: a new character after a death starts with an
   * empty map, also on a level the one before had explored (or a new world: new level ids).
   */
  mapKey() {
    return `lostlaby:map:${this.code}:${this.run}:${this.level?.id}`;
  }

  loadExplored() {
    const { level } = this;
    level.exploredKey = this.mapKey();
    // the maps of an earlier character of this game (and of the time before maps were per character) go
    const game = `lostlaby:map:${this.code}:`, mine = `${game}${this.run}:`;
    for (const k of Object.keys(localStorage)) if (k.startsWith(game) && !k.startsWith(mine)) localStorage.removeItem(k);
    level.explored.fill(0);
    const saved = localStorage.getItem(level.exploredKey);
    if (saved) level.explored.set(b64ToBytes(saved).subarray(0, level.explored.length));
  }

  saveExplored() {
    const { level } = this;
    if (!level) return;
    let s = "";
    for (const b of level.explored) s += String.fromCharCode(b);
    localStorage.setItem(level.exploredKey, btoa(s));
  }

  addEvent(e) {
    this.eventAfter = Math.max(this.eventAfter, e.id);
    // arg is either the value for "#" parts, or JSON {"a": ...} for #a placeholders in the text;
    // values starting with "@" are language keys themselves (monster names, damage types)
    const named = e.arg?.startsWith("{") ? JSON.parse(e.arg) : null;
    // a piece that is no language key is German text of the web version: in the chosen language (ui.js)
    let text = e.msg.split("+").map((k) => (k === "#" ? e.arg ?? "" : t(k) !== k ? t(k) : ui(k))).join("");
    if (this.version && !this.loading) eventSound(e.msg, named);      // LabyPlaySound for new events only
    if (named) {
      for (const [k, v] of Object.entries(named)) {
        if (typeof v !== "string") continue;
        text = text.replaceAll("#" + k, v.startsWith("@") ? t(v.slice(1)) : v);
      }
      const fresh = this.version && !this.loading; // only new events, not the backlog after loading
      // a figure hops: the attacker who missed, a monster attacking; queued so they come one by one
      let start = performance.now();
      const hop = named.hop;
      if (hop && fresh && hop[2] === this.me?.depth) {
        start = Math.max(start, this.hopFree);
        this.hopFree = start + HOP_MS;
        this.hops.push({ x: hop[0], y: hop[1], start });
      }
      // a room I explored (DisplayEventScreen) or saw in a vision (DescribeRoomContent); rooms with neither
      // picture nor text (chests, green chests, gold, ...) get no screen, only the log line (ExploreRoom only
      // shows rooms with a picture; here the text of the forge or the lake is shown even without one)
      const roomText = named.text?.startsWith("@") ? t(named.text.slice(1)).trim() : "";
      if (named.text?.startsWith("@") && (named.pic || roomText) && fresh && e.player === this.me?.id) {
        this.roomScreens.push({ title: text, text: roomText, pic: named.pic || "" });
      }
      // spell pictures: on a tile (sternchen), flying from the caster (animate_projectile), all around (attack_area)
      const now = performance.now();
      if (named.fx && fresh && named.fx[2] === this.me?.depth) {
        this.spellFx.push({ kind: "tile", x: named.fx[0], y: named.fx[1], icon: named.fx[3], start: now });
      }
      if (named.bolt && fresh && named.bolt[4] === this.me?.depth) {
        // the fire and frost of the bolt spells fly as their picture of projektile.png (col, row)
        const [fromX, fromY, x, y, , icon, col, row] = named.bolt;
        const pic = col != null ? { sheet: "projectiles", sx: col * 32, sy: row * 32, w: 32, h: 32 } : undefined;
        this.spellFx.push({ kind: "bolt", fromX, fromY, x, y, icon, pic, start: now });
        this.fxFree = now + BOLT_MS;
      }
      // a monster's arrow, stone, breath or spell (animate_projectile): a picture from projektile.png or items.png
      if (named.shot && fresh && named.shot[4] === this.me?.depth) {
        const [fromX, fromY, x, y, , sheet, sx, sy, w, h] = named.shot;
        const begin = Math.max(now, this.fxFree);
        this.spellFx.push({ kind: "bolt", fromX, fromY, x, y, pic: { sheet, sx, sy, w, h }, start: begin });
        this.fxFree = begin + BOLT_MS;
      }
      // the automap spells: star sight explores the whole level, then the map opens in the spell's mode
      if (named.map != null && fresh && e.player === this.me?.id) {
        if (named.map === 3 && this.level) {
          this.level.explored.forEach((v, i, a) => { if (!v) a[i] = 1; });   // seen; the walk path stays
          this.saveExplored();
        }
        this.openAutomap(named.map);
      }
      // a trap that went off shows itself on the player's tile for a moment (DrawTile + EndScreenDelay)
      if (named.field && fresh && named.field[2] === this.me?.depth) {
        this.spellFx.push({ kind: "field", x: named.field[0], y: named.field[1], tile: named.field[3], start: now });
      }
      if (named.area && fresh && named.area[2] === this.me?.depth) {
        // after the bolt, if it flies to the spot (fireball): radius 5 around the caster, 1 for an explosion
        const begin = named.bolt ? now + BOLT_MS : now;
        this.spellFx.push({ kind: "area", x: named.area[0], y: named.area[1], icon: named.area[3], r: named.area[4] ?? 5, start: begin });
        this.fxFree = begin + BOLT_MS;
      }
      // animations on a tile, one after the other (eat, then heal); the damage of drain life, whirlwind and the
      // sweep shows when they are over. Eating and drinking close my backpack, so I see it happen
      if (named.anim && fresh && named.anim[2] === this.me?.depth) {
        const [x, y, , ...names] = named.anim;
        let begin = Math.max(now, this.fxFree);
        for (const name of names.filter((n) => ANIMS[n])) {
          this.spellFx.push({ kind: "anim", x, y, name, start: begin, dur: animMs(name) });
          begin += animMs(name);
        }
        if (names.some((n) => ["drain", "whirlwind", "swing"].includes(n))) this.fxFree = begin;
        // through a teleporter: the next stars (on the new porter) wait for these; I still see the old porter
        if (named.hold) {
          this.fxFree = begin;
          if (e.player === this.me?.id) this.hold = { x, y, until: begin };
        }
        if (e.player === this.me?.id && names.some((n) => ["eat", "drink", "heal"].includes(n))) this.closeBackpack = true;
      }
      // damage splash on the map (DisplayDamage), together with the hop of the attacker
      const at = named.at;
      if (at && fresh && at[2] === this.me?.depth) {
        // several on one tile (hunger, then poison) one after the other, as DamagePlayer shows each in turn
        const after = Math.max(0, ...this.splashes.filter((sp) => sp.x === at[0] && sp.y === at[1]).map((sp) => sp.start + SPLASH_MS));
        this.splashes.push({ x: at[0], y: at[1], amount: at[3], type: at[4] ?? null,
          start: Math.max(hop ? start + HOP_MS / 2 : start, this.fxFree, after) });
      }
    }
    if (!e.msg) return;           // only a picture (the fireballs of an inferno)
    // own messages without a name: mine, my creature's, my owner's
    const mine = (id) => id === this.me?.id || id === this.me?.owner || this.players.find((p) => p.id === id)?.owner === (this.me?.owner ?? this.me?.id);
    const who = e.player && !mine(e.player) ? `${this.playerName(e.player)}: ` : "";
    this.message(who + text, COLOR[e.color] ?? COLOR.WHITE);
  }

  playerName(id) {
    const p = this.players.find((q) => q.id === id);
    if (!p) return "?";
    return p.creatureName ? `${t(p.creatureName)} (${p.name})` : p.name;
  }

  message(text, color = COLOR.WHITE) {
    this.messages.push({ text, color });
    if (this.messages.length > 50) this.messages.shift();
  }

  /** PlayerGetVision (base case): area = sqrt(light) + 0.8, 24 px per point + 4 px per perception */
  vision() {
    const c = this.me.character;
    if ((c.curses ?? []).some((k) => k.curse === "BLINDHEIT")) return 20;   // the curse of blindness
    // the song of hope adds to the area (bonus.area)
    // a shape sees as far as its kind (bat 8, bird 7, cat 6, wolf 5, dragon 4), whatever the light
    const area = c.shapeSight ?? Math.sqrt(c.light) + 0.8;
    // bonus.perception holds everything on top of the base, drunkenness included (PlayerGetPerception)
    let sight = Math.floor((area + (c.bonus?.area ?? 0)) * 24 + (c.perception + (c.bonus?.perception ?? 0)) * 4);
    // night vision and the daylight outdoors: just enough to see every tile of the view (attributes.pbi)
    if (c.skills.includes(SKILL_ID.NACHTSICHT) || this.level?.outdoor) sight = Math.floor(32 * Math.sqrt(2 * (HALF - 1.5) ** 2)) + 1;
    if (c.skills.includes(SKILL_ID.KURZSICHTIG)) sight = Math.floor(sight / 2); // short sighted halves vision
    if (this.level?.mods?.includes(1)) sight = Math.floor(sight / 2);          // the level modifier magical darkness
    return Math.max(20, sight);
  }

  updateVisibility() {
    const { level } = this;
    const me = this.player;            // on the old teleporter while its stars glimmer
    if (!level || !me || !me.hasCharacter) return;
    const trueLight = (me.character?.enchantments ?? []).some((e) => e.spell === "TRUE_LIGHT" || e.spell === "AURORA");
    const outdoor = level.outdoor && !me.character.skills.includes(SKILL_ID.KURZSICHTIG);   // AlwaysVisible outdoors
    const sight = this.vision();
    // a light source lit (torch, lamp, light spell) where I stand: the light grows, the field gets brighter
    const here = `${level.id}:${me.id}:${me.x},${me.y}`;
    if (this.lastSight && this.lastSight.here === here && sight > this.lastSight.sight && !outdoor) {
      this.lightGrow = { from: this.lightNow(performance.now()) ?? this.lastSight.sight, to: sight, start: performance.now(), trueLight };
      this.closeBackpack = true;            // lit from the backpack: close it, so the light is seen
    } else if (!this.lastSight || this.lastSight.here !== here) {
      this.lightGrow = null;
    }
    this.lastSight = { here, sight };
    this.visibility = computeVisibility(level, me.x, me.y, sight, outdoor, trueLight);
    // the tiles of the full light are explored at once; the view follows the growing light (lightStep)
    if (this.lightGrow) this.lightStep(performance.now());
    let changed = false;
    for (let mx = 1; mx <= 13; mx++)
      for (let my = 1; my <= 13; my++) {
        if (!this.visibility.get(mx, my)) continue;
        const wx = me.x - HALF + mx, wy = me.y - HALF + my;
        if (level.inBounds(wx, wy) && !level.explored[level.idx(wx, wy)]) {
          level.explored[level.idx(wx, wy)] = 1;
          changed = true;
        }
      }
    // UpdateWalkAutomap: the tile I stand on and the walls around it (2 = walked), also in the dark
    for (let dx = -1; dx <= 1; dx++)
      for (let dy = -1; dy <= 1; dy++) {
        const wx = me.x + dx, wy = me.y + dy;
        if (!level.inBounds(wx, wy) || ((dx || dy) && !level.isImpassable(wx, wy))) continue;
        const i = level.idx(wx, wy);
        if (level.explored[i] < 2) {
          level.explored[i] = 2;
          changed = true;
        }
      }
    if (changed) this.saveExplored();
  }

  /** The sight of the growing light at this moment, null if it does not grow */
  lightNow(now) {
    const g = this.lightGrow;
    if (!g) return null;
    const k = Math.min(1, (now - g.start) / LIGHT_GROW_MS);
    return g.from + (g.to - g.from) * (1 - (1 - k) ** 2);
  }

  /** Called every frame: the view while the light grows (a new LOS for its radius), the full one at the end */
  lightStep(now) {
    const sight = this.lightNow(now);
    if (sight == null || !this.level || !this.me) return;
    const done = now - this.lightGrow.start >= LIGHT_GROW_MS;
    const p = this.player;
    this.visibility = computeVisibility(this.level, p.x, p.y, done ? this.lightGrow.to : Math.round(sight), false, this.lightGrow.trueLight);
    if (done) this.lightGrow = null;
  }

  isVisible(wx, wy) {
    const p = this.player;
    return this.visibility?.get(HALF + wx - p.x, HALF + wy - p.y) > 0;
  }

  /** Other players on my level (for drawing). */
  othersHere() {
    // dead creatures are gone (a summoned creature that died or was set free)
    return this.players.filter((p) => p.id !== this.me.id && p.hasCharacter && p.depth === this.me.depth && !(p.owner && p.dead));
  }

  /** The people and the living creatures, for the sidebar */
  listedPlayers() {
    return this.players.filter((p) => !(p.owner && p.dead));
  }

  // ---- actions -------------------------------------------------------------------------

  async send(action, data = {}) {
    if (this.busy || this.switchTimer) return;
    if (!this.myTurn) {
      this.message(ui("{name} ist am Zug", { name: this.playerName(this.turnPlayer) }), COLOR.GREY);
      this.path = [];
      return;
    }
    this.busy = true;
    try {
      await api(action, data, this.token);
    } catch (err) {
      this.message(err.message, COLOR.RED);
      this.path = [];
    } finally {
      this.busy = false;
    }
    await this.poll();
  }

  /** An action that does not need the turn (level up) */
  async sendAnytime(action, data = {}) {
    if (this.busy) return;
    this.busy = true;
    try {
      await api(action, data, this.token);
    } catch (err) {
      this.message(err.message, COLOR.RED);
    } finally {
      this.busy = false;
    }
    await this.poll();
  }

  /** Pixel offset of a hopping figure on tile x,y right now (0 = on the ground) */
  hopOffset(x, y, now) {
    for (const h of this.hops) {
      const t = (now - h.start) / HOP_MS;
      if (h.x === x && h.y === y && t >= 0 && t < 1) return -Math.round(Math.sin(Math.PI * t) * 8);
    }
    return 0;
  }

  /** Item lying on a tile that I can see, or undefined */
  visibleItemAt(x, y) {
    return this.items.find((i) => i.x === x && i.y === y && this.isVisible(x, y));
  }

  move(dir) {
    if (this.me) this.me.face = FACE[dir]; // turn immediately, the server confirms
    return this.send("move", { dir });
  }

  activate() {
    return this.send("activate");
  }

  /** Cast a spell; x, y: its target */
  cast(spell, x, y, reagent = null) {
    this.path = [];
    const args = x == null ? { spell } : { spell, x, y };
    if (reagent != null) args.reagent = reagent;
    return this.send("cast", args);
  }

  /** Show the automap (key M) centred on me; mode 0 = what I have seen, else a spell's mode */
  openAutomap(mode = 0) {
    if (!this.level || !this.me) return;
    this.automap = { mode, cx: this.me.x, cy: this.me.y };
  }

  /** Scroll the automap, not farther than the level's edge */
  moveAutomap(dx, dy) {
    const a = this.automap;
    a.cx = Math.max(0, Math.min(this.level.size, a.cx + dx * 4));
    a.cy = Math.max(0, Math.min(this.level.size, a.cy + dy * 4));
  }

  /** Read a scroll from the backpack: its spell, aimed first if it needs a target */
  readScroll(slot, x = null, y = null) {
    const use = this.me.scrollUse?.[slot];
    if (use?.target && x == null) {
      this.startAiming(null, use.target, null, slot);
      return Promise.resolve();
    }
    this.path = [];
    return this.send("read", x == null ? { slot } : { slot, x, y });
  }

  /**
   * Use an item from the backpack (ActivateItem): a wand or tool that needs a target is aimed first;
   * $with is the second item (the scroll the calligraphy set copies)
   */
  useItem(slot, x = null, y = null, withSlot = null) {
    const use = this.me.itemUse?.[slot];
    if (use?.target && x == null) {
      this.startAiming(null, use.target);
      this.aim.use = slot;
      return Promise.resolve();
    }
    this.path = [];
    return this.send("use", { slot, ...(x == null ? {} : { x, y }), ...(withSlot == null ? {} : { with: withSlot }) });
  }

  /** Throw a weapon or stone from the backpack (throw): aimed at a monster in a straight line first */
  throwItem(slot, x = null, y = null) {
    if (x == null) {
      this.startAiming(null, "monster");
      this.aim.throw = slot;
      return Promise.resolve();
    }
    this.path = [];
    return this.send("throw", { slot, x, y });
  }

  /**
   * Aim a spell (select_field): the cursor starts on the nearest monster I can see in a straight
   * line, up to 5 tiles away (or next to me). Tools start on the tile I face.
   */
  startAiming(spell, kind, reagent = null, scroll = null) {
    const { me, level } = this;
    let best = null;
    for (const [dx, dy] of kind === "tool" ? [] : [[0, -1], [1, 0], [0, 1], [-1, 0]]) {
      for (let i = 1; i <= 5; i++) {
        const x = me.x + dx * i, y = me.y + dy * i;
        // spells on players aim at the nearest living character I can see
        // (stone to flesh: a petrified character, who counts as dead)
        const found = kind === "player"
          ? this.othersHere().some((p) => p.x === x && p.y === y && (spell === "STONE_TO_FLESH" ? p.petrified : !p.dead) && this.isVisible(x, y))
          : this.visibleMonsterAt(x, y)?.status !== MONSTER_FRIEND && this.visibleMonsterAt(x, y);
        if (found) { if (!best || i < best.i) best = { x, y, i }; break; }
        if (level.blocksSight(x, y)) break;
      }
    }
    this.aim = { spell, kind, reagent, scroll, x: best ? best.x : me.x + (FACE_DIR[me.face]?.[0] ?? 0), y: best ? best.y : me.y + (FACE_DIR[me.face]?.[1] ?? 1) };
  }

  /** Move the aiming cursor, at most 5 tiles from me */
  moveAim(dx, dy) {
    const a = this.aim;
    a.x = Math.max(this.me.x - 5, Math.min(this.me.x + 5, a.x + dx));
    a.y = Math.max(this.me.y - 5, Math.min(this.me.y + 5, a.y + dy));
  }

  /** Is the aimed tile in a straight line from me (any tile for a meteor)? The original shows a red cross otherwise */
  aimStraight() {
    const a = this.aim;
    if (a?.kind === "free") return a.x !== this.me.x || a.y !== this.me.y;     // meteor: any tile
    if (a?.kind === "tool") return Math.max(Math.abs(a.x - this.me.x), Math.abs(a.y - this.me.y)) <= 2;   // the server checks the reach
    return a && (a.x === this.me.x) !== (a.y === this.me.y);
  }

  /**
   * Shoot with the bow (FireRangedWeapon with select_field): aim first like a spell; the arcane shot
   * (key V) needs the skill. Without bow or ammunition only the message, as in the original.
   */
  startShooting(arcane = false) {
    const r = this.me?.ranged;
    if (arcane && !r?.arcane) return;
    if (!r?.ready && !(arcane && r?.bow)) {
      this.message(t("MESSAGE_0014"), COLOR.RED);
      return;
    }
    this.startAiming(null, arcane ? "arcane" : "shoot");
  }

  /** Shoot at (x, y), or in the facing direction without a target */
  shoot(x = null, y = null, arcane = false) {
    this.path = [];
    const args = x == null ? {} : { x, y };
    if (arcane) args.arcane = 1;
    return this.send("shoot", args);
  }

  /** A skill from the skill window (key K): at once, or aim first (target "monster" / "near") */
  useSkill(skill, target) {
    this.path = [];
    if (!target) return this.send("skill", { skill });
    this.startAiming(null, "monster");
    this.aim.skill = skill;
  }

  /** A skill at a tile; a bribe first asks for its price, then whether to pay it */
  async skillAt(skill, x, y) {
    if (skill !== "DIPLOMACY") return this.send("skill", { skill, x, y });
    if (!this.myTurn || this.busy) return this.send("skill", { skill, x, y });
    let r;
    try {
      r = await api("skill", { skill, x, y }, this.token);
    } catch (err) {
      this.message(err.message, COLOR.RED);
      return;
    }
    if (r.cost == null) return this.poll();
    const pay = r.gold >= r.cost && confirm(ui("{monster} für {cost} Gold bestechen? (Du hast {gold} Gold.)", { monster: t(r.monster), cost: r.cost, gold: r.gold }));
    if (r.gold < r.cost) this.message(ui("Zu wenig Gold: {cost} nötig", { cost: r.cost }), COLOR.RED);
    if (pay) return this.send("skill", { skill, x, y, confirm: 1 });
    return this.poll();
  }

  fireAim() {
    const a = this.aim;
    this.aim = null;
    if (a?.skill) this.skillAt(a.skill, a.x, a.y);
    else if (a?.kind === "shoot" || a?.kind === "arcane") this.shoot(a.x, a.y, a.kind === "arcane");
    else if (a?.scroll != null) this.readScroll(a.scroll, a.x, a.y);
    else if (a?.use != null) this.useItem(a.use, a.x, a.y);
    else if (a?.throw != null) this.throwItem(a.throw, a.x, a.y);
    else if (a) this.cast(a.spell, a.x, a.y, a.reagent);
  }

  /** End the turn, the remaining steps are lost (key X) */
  skip() {
    this.path = [];
    return this.send("skip");
  }

  /** The monsters to draw right now: the old ones while a spell is on its way */
  drawnMonsters(now) {
    return now < this.monstersUntil ? this.monstersShown : this.monsters;
  }

  /** Monster on a tile that I can see, or undefined */
  visibleMonsterAt(x, y) {
    return this.monsters.find((m) => covers(m, x, y) && this.isVisible(x, y));
  }

  /**
   * Click-to-move: plan a path over explored tiles. Visible monsters block the way;
   * clicking one walks up to it and attacks.
   */
  planPath(tx, ty) {
    const level = this.level;
    if (!level.inBounds(tx, ty) || !level.explored[level.idx(tx, ty)]) return;
    this.pathSeen = new Set(this.monsters.filter((m) => monsterSeen(this, m)).map((m) => m.id));
    const routable = (x, y) => {
      if (!level.explored[level.idx(x, y)]) return false;
      const mon = this.visibleMonsterAt(x, y);
      if (mon && mon.status !== MONSTER_FRIEND) return x === tx && y === ty;   // friends: walked past
      const fg = level.fg[level.idx(x, y)];
      if (fg === FIELD.DOOR2 || fg === FIELD.PORTCULIS2) return x === tx && y === ty;   // to be opened or lifted
      // found traps, fire and poison clouds: only walked onto on purpose
      if (FIELDS[fg]?.isTrap || fg === FIELD.FIRE2 || fg === FIELD.POISONEOUS) return x === tx && y === ty;
      // lava, and water for those who cannot swim: the same
      const bg = level.bg[level.idx(x, y)];
      if (bg === FIELD.LAVA || (FIELDS[bg]?.water && !this.me.character.skills.includes(SKILL_ID.SCHWIMMEN))) return x === tx && y === ty;
      return !level.isImpassable(x, y);
    };
    this.path = aStar(this.me.x, this.me.y, tx, ty, level, routable) ?? [];
  }

  /** Send the next queued path step. Returns false if there is none. */
  stepPath() {
    if (!this.path.length) return false;
    // stop walking when a new monster comes into sight (or steps into the way)
    const target = this.path.at(-1);
    const surprise = this.monsters.some((m) => monsterSeen(this, m) && !this.pathSeen?.has(m.id) && m.status !== MONSTER_FRIEND);
    const blocked = this.path.slice(0, -1).some((p) => this.visibleMonsterAt(p.x, p.y) && this.visibleMonsterAt(p.x, p.y).status !== MONSTER_FRIEND);
    if (surprise || blocked || (this.me.character?.dead)) { this.path = []; return false; }
    if (!target) return false;
    const next = this.path.shift();
    const dx = next.x - this.me.x, dy = next.y - this.me.y;
    if (Math.abs(dx) + Math.abs(dy) !== 1) { this.path = []; return false; } // got pushed off the path
    this.move(dy < 0 ? 1 : dx > 0 ? 2 : dy > 0 ? 3 : 4);
    return true;
  }

  tileName(x, y) {
    const m = this.visibleMonsterAt(x, y);
    if (m) {
      const hurt = MONSTERS[m.kind] && m.hp < MONSTERS[m.kind].life ? ui(" (verletzt)") : "";
      const state = ui(m.status === 2 ? " (schläft)" : m.status === 3 ? " (blind)" : m.status === 4 ? " (Freund)" : m.status === 5 ? " (Schwarm)"
        : m.fear > 0 ? " (verängstigt)" : "");
      return t(m.kind) + state + hurt;
    }
    const item = this.visibleItemAt(x, y);
    if (item) return (item.amount > 1 ? `${item.amount} × ` : "") + itemName(item.id, this.me.known ?? {}, item, this.me.character?.scrolls ?? []);
    const level = this.level;
    const id = level.getFg(x, y) || level.getBg(x, y);
    const hash = FIELDS[id]?.hash;
    return hash ? t(hash + "_name") : "";
  }
}
