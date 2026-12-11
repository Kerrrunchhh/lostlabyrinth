// Touch controls for phones and tablets: two bars beside the map (below it in portrait) with buttons for what the
// keyboard does. A button sends the same key as the keyboard (keydown + keyup on window), so every screen - map,
// aiming, automap, spells, skills, shop, dialogs - reacts exactly as to the key, and nothing is implemented twice.
// The original has no touch input; its keys are those of the help line (and of the "Bewegen: ..." text below the map).

import { canFullscreen, toggleFullscreen } from "./pwa.js";
import { ui } from "./ui.js";

const MODE_KEY = "lostlaby:touch";

/** auto (touch screen detected), on, off - stored in this browser; ?touch=1 / ?touch=0 overrides it (for tests) */
export function touchSetting() {
  const v = localStorage.getItem(MODE_KEY);
  return v === "on" || v === "off" ? v : "auto";
}

export function setTouchSetting(mode) {
  localStorage.setItem(MODE_KEY, mode);
  applyTouch();
}

export function touchEnabled() {
  const url = new URLSearchParams(location.search).get("touch");
  if (url === "1") return true;
  if (url === "0") return false;
  const mode = touchSetting();
  if (mode !== "auto") return mode === "on";
  return matchMedia("(pointer: coarse)").matches || matchMedia("(any-pointer: coarse)").matches;
}

/** The page switches its layout with the class "touch" on <html> (style.css) */
export function applyTouch() {
  document.documentElement.classList.toggle("touch", touchEnabled());
}

/** Send a key as if it had been typed: the keyboard handlers in main.js do the rest */
export function pressKey(code, { shift = false, up = true } = {}) {
  const init = { code, key: code, shiftKey: shift, bubbles: true, cancelable: true };
  window.dispatchEvent(new KeyboardEvent("keydown", init));
  if (up) window.dispatchEvent(new KeyboardEvent("keyup", init));
}

// the direction pad: one step per tap like one key press; held, it keeps walking (and scrolling lists)
const PAD = [
  ["", ""], ["ArrowUp", "▲"], ["", ""],
  ["ArrowLeft", "◀"], ["Space", "●"], ["ArrowRight", "▶"],
  ["", ""], ["ArrowDown", "▼"], ["", ""],
];
const REPEAT_MS = 260;

// the commands of the keyboard: [key, symbol, label, title]
const ACTIONS = [
  ["KeyI", "🎒", "Rucksack", "I: Rucksack"],
  ["KeyZ", "✨", "Zaubern", "Z: Zauberbuch"],
  ["KeyF", "🏹", "Schießen", "F: Schießen / Ziel bestätigen"],
  ["KeyV", "🔮", "Arkan", "V: Arkaner Schuss"],
  ["KeyM", "🗺️", "Karte", "M: Karte"],
  ["KeyC", "📜", "Charakter", "C: Charakterbogen"],
  ["KeyK", "⚔️", "Fertigk.", "K: Fertigkeiten"],
  ["KeyL", "👣", "Schleichen", "L: Schleichen an/aus"],
  ["KeyX", "⏭️", "Zug Ende", "X: Zug beenden"],
  ["Escape", "☰", "Menü", "Esc: Menü / schließen"],
  ["fullscreen", "⛶", "Vollbild", "Vollbild an/aus (ohne Browserleisten)"],   // not a key (pwa.js)
];

function button(code, symbol, label, title) {
  const b = document.createElement("button");
  b.type = "button";
  b.tabIndex = -1;                        // never take the focus from a text field (save game name)
  b.dataset.key = code;
  b.title = ui(title ?? label);
  b.innerHTML = `<span class="sym"></span>${label ? `<span class="lbl"></span>` : ""}`;
  b.querySelector(".sym").textContent = symbol;
  if (label) b.querySelector(".lbl").textContent = ui(label);
  return b;
}

/**
 * Build the two bars (#touch-pad, #touch-actions in index.html) for a running game. refresh(game) shows the arcane
 * shot only to who has it (game.me.ranged.arcane) and marks sneaking.
 */
export function initTouchBars(game) {
  const pad = document.getElementById("touch-pad");
  const actions = document.getElementById("touch-actions");
  pad.replaceChildren(...PAD.map(([code, sym]) => {
    if (!code) return Object.assign(document.createElement("span"), { className: "gap" });
    const b = button(code, sym, "", code === "Space" ? "Leertaste: Feld benutzen / bestätigen" : code.replace("Arrow", "Pfeil "));
    b.classList.add(code === "Space" ? "use" : "dir");
    return b;
  }));
  actions.replaceChildren(...ACTIONS.map((a) => button(...a)));
  const full = actions.querySelector('[data-key="fullscreen"]');
  full.hidden = !canFullscreen();
  full.addEventListener("click", () => toggleFullscreen());

  // a tap is one key press; holding a direction repeats it (the step happens on keyup, as with the keyboard)
  let repeat = 0;
  const stop = () => { clearInterval(repeat); repeat = 0; };
  for (const bar of [pad, actions]) {
    bar.addEventListener("pointerdown", (e) => {
      const b = e.target.closest("button[data-key]");
      if (!b) return;
      e.preventDefault();                 // no focus, no text selection, no emulated mouse events
      b.setPointerCapture?.(e.pointerId);
      b.classList.add("down");
      const code = b.dataset.key;
      if (code === "fullscreen") return;  // on click: only a finished tap allows full screen (user activation)
      pressKey(code);
      if (code.startsWith("Arrow")) {
        stop();
        repeat = setInterval(() => pressKey(code), REPEAT_MS);
      }
    });
    for (const ev of ["pointerup", "pointercancel", "lostpointercapture"]) {
      bar.addEventListener(ev, (e) => {
        e.target.closest?.("button")?.classList.remove("down");
        stop();
      });
    }
    bar.addEventListener("contextmenu", (e) => e.preventDefault());
  }

  const refresh = () => {
    const arcane = actions.querySelector('[data-key="KeyV"]');
    if (arcane) arcane.hidden = !game.me?.ranged?.arcane;
    actions.querySelector('[data-key="KeyL"]')?.classList.toggle("on", !!game.me?.character?.sneaking);
  };
  refresh();
  game.onChange(refresh);
  document.body.classList.add("playing");
}

/**
 * Long press on the map: what the mouse shows when it rests on a field (its name, a quick bar spell) - touch screens
 * have no hovering. show(x, y) is called with the touch point after the delay; the tap that follows the long press
 * is swallowed so it does not also walk there. Returns true from swallowClick() once for that tap.
 */
export function longPress(canvas, show, delay = 450) {
  let timer = 0, start = null, fired = false;
  canvas.addEventListener("pointerdown", (e) => {
    if (e.pointerType === "mouse") return;
    fired = false;
    start = { x: e.clientX, y: e.clientY };
    clearTimeout(timer);
    timer = setTimeout(() => { fired = true; show(e.clientX, e.clientY); }, delay);
  });
  canvas.addEventListener("pointermove", (e) => {
    if (start && Math.hypot(e.clientX - start.x, e.clientY - start.y) > 12) clearTimeout(timer);
  });
  for (const ev of ["pointerup", "pointercancel"]) canvas.addEventListener(ev, () => { clearTimeout(timer); start = null; });
  canvas.addEventListener("contextmenu", (e) => { if (fired || start) e.preventDefault(); });
  return {
    swallowClick() {
      if (!fired) return false;
      fired = false;
      return true;
    },
  };
}
