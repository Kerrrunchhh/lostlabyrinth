// The web version as an app (no counterpart in the original, a desktop program): started from the home screen it
// runs without the browser's bars (manifest.webmanifest, display "fullscreen"). Browsers that offer installing
// (Chrome, Edge, Samsung Internet) get a button on the start page; Safari on iPhone/iPad installs only by hand
// (Share -> "Zum Home-Bildschirm"), so there the button explains that. Elsewhere a full screen button in the
// touch bar (Fullscreen API; Safari on the iPhone does not have it for pages).

import { ui } from "./ui.js";

let installPrompt = null;

/** Started as an installed app (from the home screen) */
export function isApp() {
  return matchMedia("(display-mode: fullscreen)").matches || matchMedia("(display-mode: standalone)").matches
    || navigator.standalone === true;
}

const isIOS = () => /iPad|iPhone|iPod/.test(navigator.userAgent)
  || (navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);   // iPadOS says it is a Mac

const button = () => document.getElementById("lobby-install");

function update() {
  const b = button();
  if (b) b.hidden = isApp() || !(installPrompt || isIOS());
}

// Chrome & co.: the browser would offer installing - keep the offer for our button
window.addEventListener("beforeinstallprompt", (e) => {
  e.preventDefault();
  installPrompt = e;
  update();
});
window.addEventListener("appinstalled", () => {
  installPrompt = null;
  update();
});

/** The start page's "Als App installieren" button */
export function initInstall(showHint) {
  update();
  const b = button();
  if (!b) return;
  b.onclick = async () => {
    if (installPrompt) {
      const offer = installPrompt;
      installPrompt = null;               // an offer can be shown only once
      try {
        await offer.prompt();
      } catch {
        // not from a tap of the user: the browser refuses; its menu still offers installing
      }
      update();
    } else if (isIOS()) {
      showHint(ui("In Safari unten (iPad: oben) auf „Teilen“ tippen, dann „Zum Home-Bildschirm“. Die App startet ohne Browserleisten. Sie hat eine eigene Spieleliste: Spiele, die du in Safari begonnen hast, erscheinen dort nicht."));
    }
  };
}

/** Full screen in the browser (not needed in the app, not possible on the iPhone) */
export function canFullscreen() {
  return !!document.fullscreenEnabled && !isApp();
}

export async function toggleFullscreen() {
  try {
    if (document.fullscreenElement) await document.exitFullscreen();
    else await document.documentElement.requestFullscreen({ navigationUI: "hide" });
  } catch {
    // refused by the browser (no user gesture, not allowed): nothing to do
  }
}
