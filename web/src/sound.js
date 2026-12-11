// Sounds and music (load_sounds.pbi: LabyPlaySound, LabyPlayMusic). The sounds come from pb/sounds; the music
// is the game's tracker modules rendered to Ogg (tools/convert_music.sh -> web/music). Browsers only play after
// the first key or click, so nothing sounds before that.
//
// Key T cycles: everything on -> sounds only -> silence. The choice and the volumes (options.pbi: LabyPlaySound,
// music; set on the start page) are kept in localStorage.

import { SPELLS } from "./spells.js";
import { ui } from "./ui.js";

const MODES = ["all", "sounds", "off"];
let mode = localStorage.getItem("lostlaby:sound") || "all";
const stored = (key, fallback) => {
  const v = Number(localStorage.getItem(key));
  return localStorage.getItem(key) !== null && v >= 0 && v <= 100 ? v : fallback;
};
let soundVolume = stored("lostlaby:soundVolume", 100);   // percent
let musicVolume = stored("lostlaby:musicVolume", 100);
let unlocked = false;
let track = null;          // the wanted music
const music = new Audio();
music.loop = true;
music.volume = 0.45 * musicVolume / 100;

/** The sound settings for the settings page: mode (all, sounds, off) and the volumes in percent */
export const soundSettings = () => ({ mode, soundVolume, musicVolume });

export function setSoundSettings({ mode: m = mode, soundVolume: s = soundVolume, musicVolume: v = musicVolume }) {
  if (MODES.includes(m)) mode = m;
  soundVolume = Math.max(0, Math.min(100, Number(s)));
  musicVolume = Math.max(0, Math.min(100, Number(v)));
  localStorage.setItem("lostlaby:sound", mode);
  localStorage.setItem("lostlaby:soundVolume", String(soundVolume));
  localStorage.setItem("lostlaby:musicVolume", String(musicVolume));
  music.volume = 0.45 * musicVolume / 100;
  updateMusic();
}

const cache = new Map();

/** Play a sound from pb/sounds (several at once are fine) */
export function playSound(file, volume = 0.8) {
  if (!unlocked || mode === "off") return;
  let base = cache.get(file);
  if (!base) {
    base = new Audio(`../pb/sounds/${file}`);
    cache.set(file, base);
  }
  const a = base.cloneNode();
  a.volume = volume * soundVolume / 100;
  a.play().catch(() => {});
}

/** The music to play now (a file name in web/music without .ogg), null for none */
export function playMusic(name) {
  track = name;
  updateMusic();
}

function updateMusic() {
  if (!unlocked || mode !== "all" || !track) {
    music.pause();
    return;
  }
  const src = `music/${track}.ogg`;
  if (!music.src.endsWith(src)) {
    music.src = src;
    music.currentTime = 0;
  }
  music.play().catch(() => {});
}

/** The first key or click allows sound (browser autoplay rules) */
export function unlockSound() {
  if (unlocked) return;
  unlocked = true;
  updateMusic();
}

/** Key T: all -> sounds only -> off; returns a text for the message log */
export function cycleSound() {
  mode = MODES[(MODES.indexOf(mode) + 1) % MODES.length];
  localStorage.setItem("lostlaby:sound", mode);
  updateMusic();
  return ui({ all: "Ton: Musik und Geräusche", sounds: "Ton: nur Geräusche", off: "Ton: aus" }[mode]);
}

// ---- which sound goes with an event -------------------------------------------------------------

/** The sound of each spell school (the original plays one per spell; this keeps the character of the school) */
const SCHOOL_SOUND = {
  FIRE: "flame.wav", WATER: "splash.ogg", AIR: "wind.wav", EARTH: "earth.ogg", BLACK: "darkness.wav", WHITE: "holy.wav",
  STAR: "ding.wav", DRUID: "success.wav", BARD: "harp.wav", ILLUSION: "chaos.wav", WITCH: "blackcat.ogg", HIGH: "power06.wav",
  TIME: "timegate.ogg", SUMMON: "chaos.wav", BASIC: "light.ogg",
};

let spellByName = null;           // built on first use (no import order trouble)

const blow = () => `blow${1 + Math.floor(Math.random() * 13)}.wav`;   // LabyPlaySound(Random(12) + 1)

/** LabyPlaySound for a new event of the message log */
export function eventSound(msg, named) {
  const starts = (k) => msg.startsWith(k);
  if (starts("MESSAGE_hit") || starts("MESSAGE_DAMAGE_TAKEN")) return playSound(blow(), 0.6);
  if (starts("MESSAGE_0016") || starts("MESSAGE_0291")) return playSound("missed.wav", 0.6);
  if (starts("MESSAGE_0178")) return playSound("evasion.wav");
  if (starts("MESSAGE_0083")) return playSound("deathcry.ogg");
  if (msg === "MESSAGE_0006+#+MESSAGE_0008" || starts("MESSAGE_FOUNTAIN_GOLD")) return playSound("gold.wav");
  if (starts("MESSAGE_0006")) return playSound("pop.ogg", 0.6);
  if (starts("MESSAGE_0437") || starts("MESSAGE_0438")) return playSound("buy.wav");
  if (["MESSAGE_0039", "MESSAGE_0043", "MESSAGE_0040", "MESSAGE_0038"].some(starts)) return playSound("gulp.wav");
  if (starts("MESSAGE_0011")) return playSound("fillup.ogg");          // the well: water filled up
  if (starts("MESSAGE_ACTIVATE_TRAP")) return playSound("mechanic.ogg");
  if (starts("MESSAGE_0004")) return playSound("growl.ogg");
  if (starts("MESSAGE_084")) return playSound("oops.wav");
  if (starts("MESSAGE_0412") || msg.includes("repariert")) return playSound("metal.wav");
  if (named?.sound) return playSound(named.sound);                   // a sound without a message (portcullis drops)
  if (starts("MESSAGE_0829")) return playSound("chain.ogg");         // the portcullis lifted
  if (starts("MESSAGE_0827")) return playSound("ow.ogg");            // too weak
  if (starts("MESSAGE_0799")) return playSound("huh.wav");           // paws
  if (starts("MESSAGE_0449") || starts("MESSAGE_0451")) return playSound("cracking.wav");
  if (starts("MESSAGE_0217")) return playSound("success.wav");
  if (msg.includes("MESSAGE_ROD_Drown") || JSON.stringify(named ?? {}).includes("MESSAGE_ROD_Drown")) return playSound("splash.ogg");
  if (named?.shot) return playSound("bow.wav", 0.6);
  spellByName ??= new Map(Object.values(SPELLS).map((s) => [`@${s.hash}_name`, s]));
  const spell = typeof named?.s === "string" ? spellByName.get(named.s) : null;
  if (spell) return playSound(SCHOOL_SOUND[spell.school] ?? "ding.wav", 0.7);
}
