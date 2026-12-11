// Merchant screen (DisplayMerchantScreen): his wares on the left, the own backpack on the right.
// Buying and selling take no turn; leaving the merchant ends it (as in the original).

import { images } from "./assets.js";
import { itemName, itemIcon, itemDetails, itemExplain, isMagic } from "./items.js";
import { t } from "./i18n.js";
import { ui } from "./ui.js";

const el = () => document.getElementById("shop");
let sheetUrl = null;
let selected = null;     // {side: "buy" | "sell", slot}
let onLeave = null;

const esc = (s) => String(s).replace(/[&<>"]/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[ch]);
const label = (parts) => parts.split("+").map((k) => t(k)).join("");

export function shopOpen() {
  return !el().hidden;
}

/** Open the shop; leave() is called when the player walks away from the merchant (ends the turn) */
export function openShop(game, leave) {
  selected = null;
  onLeave = leave;
  showShop(game);
}

export function closeShop() {
  if (!shopOpen()) return;
  el().hidden = true;
  const leave = onLeave;
  onLeave = null;
  leave?.();
}

/** Redraw (also after every state change while open) */
export function showShop(game) {
  const root = el();
  const shop = game.shop;
  if (!shop) {           // no longer standing at the merchant
    root.hidden = true;
    return;
  }
  sheetUrl ??= images.items.toDataURL();
  const me = game.me;
  const inv = me.character.inventory ?? [];
  const known = me.known ?? {};

  const cell = (item, side, slot, extra = "") => {
    const icon = itemIcon(item.id);
    const sel = selected && selected.side === side && selected.slot === slot ? " sel" : "";
    return `<div class="cell${sel}${extra}" data-side="${side}" data-slot="${slot}" title="">
      <div class="icon" style="background:url(${sheetUrl}) -${icon.x}px -${icon.y}px"></div>
      ${item.amount > 1 ? `<span class="amt">${item.amount}</span>` : ""}</div>`;
  };
  const wares = new Map(shop.wares.map((w) => [w.slot, w]));
  let left = "";
  for (let slot = 0; slot < 50; slot++) {
    const w = wares.get(slot);
    left += w ? cell(w, "buy", slot, w.price > me.gold ? " dear" : "") : `<div class="cell empty"></div>`;
  }
  let right = "";
  inv.forEach((item, slot) => { right += cell(item, "sell", slot, item.equipped ? " worn" : ""); });

  // what the item does (DisplayItemTooltip), one line
  const explain = (item) => {
    const lines = itemExplain(item, known, me.character.scrolls ?? [], me.character.skills ?? []);
    return lines.length ? `<span class="explain">${esc(lines.join(" · "))}</span><br>` : "";
  };

  // what is selected: name, details, price
  let info = `<span class="dim">${ui("Ware oder eigenen Gegenstand anklicken.")}</span>`;
  let buy = false, sell = false;
  if (selected?.side === "buy" && wares.get(selected.slot)) {
    const w = wares.get(selected.slot);
    buy = w.price <= me.gold;
    info = `<b class="${isMagic(w) ? "magic" : ""}">${esc(label(w.label))}</b> <span class="dim">${esc(itemDetails(w))}</span><br>
      ${explain(w)}
      <span style="color:${buy ? "#aaa" : "#ff5555"}">${esc(t("MESSAGE_0101"))} ${w.price}${esc(t("MESSAGE_0008"))}</span>`;
  } else if (selected?.side === "sell" && inv[selected.slot]) {
    const item = inv[selected.slot];
    sell = true;
    info = `<b class="${isMagic(item) ? "magic" : ""}">${esc(itemName(item.id, known, item, me.character.scrolls ?? []))}</b> <span class="dim">${esc(itemDetails(item))}</span><br>
      ${explain(item)}
      <span style="color:#aaa">${esc(t("MESSAGE_0587"))}${shop.sell[selected.slot] ?? 0} ${esc(t("MESSAGE_0008"))}</span>`;
  } else {
    selected = null;
  }

  root.innerHTML = `
    <header>
      <h2>${esc(t("MESSAGE_0066"))}</h2>
      <div style="color:#ffff55">${esc(t("MESSAGE_0883"))}${me.gold}</div>
    </header>
    <div class="shop-body">
      <div><h3>${ui("Händler")}${shop.wares.length ? "" : ` <span class="dim">${ui(" – ausverkauft, er hat nichts mehr").trim()}</span>`}</h3><div class="grid">${left}</div></div>
      <div><h3>${ui("Dein Rucksack")}</h3><div class="grid">${right}</div></div>
    </div>
    <div class="info">${info}</div>
    <footer>
      <button data-act="buy" ${buy ? "" : "disabled"}>${ui("Kaufen")}</button>
      <button data-act="sell" ${sell ? "" : "disabled"}>${ui("Verkaufen")}</button>
      <span class="dim">${ui("Doppelklick kauft / verkauft · Esc verlässt den Händler (beendet den Zug)")}</span>
      <button data-act="leave">${ui("Verlassen")}</button>
    </footer>`;
  root.hidden = false;

  const trade = async (side, slot) => {
    selected = null;
    await game.send(side, { slot });
    showShop(game);
  };
  root.querySelectorAll(".cell[data-side]").forEach((c) => {
    const side = c.dataset.side, slot = Number(c.dataset.slot);
    c.onclick = () => { selected = { side, slot }; showShop(game); };
    c.ondblclick = () => trade(side, slot);
  });
  root.querySelector('[data-act="buy"]').onclick = () => selected && trade("buy", selected.slot);
  root.querySelector('[data-act="sell"]').onclick = () => selected && trade("sell", selected.slot);
  root.querySelector('[data-act="leave"]').onclick = () => closeShop();
}
