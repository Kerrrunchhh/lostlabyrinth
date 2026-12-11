// Backpack overlay (key I): the items with their pictures, and buttons to use, equip and drop them.
// Equipping takes no turn; using and dropping usually end it (the server decides).

import { images } from "./assets.js";
import { ui } from "./ui.js";
import { ITEMS, itemName, itemIcon, useLabel, equippable, itemDetails, itemExplain, isMagic, needs } from "./items.js";

const el = () => document.getElementById("inventory");
let sheetUrl = null;
let bodyUrl = null;

// DrawInventoryCharacter: the adventurer (body.png at 80, -8) and the places of what he wears, from the
// #POS_*_X/Y constants (y + 8 here, so the body starts at the top). Two weapons and three rings fill their
// places in backpack order.
const SLOTS = [
  ["HELMET", 207, 2], ["MASK", 100, 39], ["NECKLACE", 225, 39], ["ARMOR", 150, 64], ["BOW", 297, 64],
  ["AMMUNITION", 297, 104], ["BELT", 150, 114], ["GLOVE", 72, 159], ["WEAPON", 72, 194], ["WEAPON", 240, 184],
  ["SHIELD", 280, 184], ["RING", 225, 231], ["RING", 260, 231], ["RING", 295, 231], ["BOOTS", 127, 284],
];
const SLOT_NAMES = { HELMET: "Helm", MASK: "Maske", NECKLACE: "Amulett", ARMOR: "Rüstung", BOW: "Bogen", AMMUNITION: "Munition",
  BELT: "Gürtel", GLOVE: "Handschuhe", WEAPON: "Waffe", SHIELD: "Schild", RING: "Ring", BOOTS: "Stiefel" };

/**
 * The staff of the last covenant (DrawInventory: nine slots, the pieces found by the party); with all nine it
 * can be put together, which wins the game
 */
function staffBar(game) {
  const found = new Set(game.staff?.found ?? []);
  const slots = Array.from({ length: 9 }, (_, n) => {
    const id = ITEMS.find?.((p) => p?.key === `STAFF_LAST_COVENANT_${n + 1}`)?.id ?? 403 + n;
    const icon = itemIcon(id);
    return `<div class="staff-slot" title="${ui("Teil {n}", { n: n + 1 })}">${found.has(n + 1)
      ? `<div class="icon" style="background:url(${sheetUrl}) -${icon.x}px -${icon.y}px"></div>` : ""}</div>`;
  }).join("");
  const done = found.size === 9;
  return `<div class="staff" title="${ui("Der Stab des letzten Bundes: {n} von 9 Teilen", { n: found.size })}">${slots}
    ${done && !game.staff?.won ? `<button id="staff-assemble" type="button">${ui("Stab zusammensetzen")}</button>` : ""}</div>`;
}

function doll(inv, known, scrolls, skills) {
  const worn = {};
  inv.forEach((item, slot) => {
    const type = ITEMS[item.id]?.type;
    if (item.equipped && type) (worn[type] ??= []).push(slot);
  });
  const used = {};
  const places = SLOTS.map(([type, x, y]) => {
    const n = used[type] = (used[type] ?? -1) + 1;
    const slot = worn[type]?.[n];
    const item = slot != null ? inv[slot] : null;
    const icon = item ? itemIcon(item.id) : null;
    const name = item ? [itemName(item.id, known, item, scrolls), ...itemExplain(item, known, scrolls, skills)].join("\n")
      : ui(SLOT_NAMES[type]);
    return `<div class="place${item ? " worn" : ""}" style="left:${x}px;top:${y + 8}px" title="${esc(name)}"
      ${item ? `data-slot="${slot}"` : ""}>${icon ? `<div class="icon" style="background:url(${sheetUrl}) -${icon.x}px -${icon.y}px"></div>` : ""}</div>`;
  }).join("");
  return `<div class="doll"><img src="${bodyUrl}" alt="" style="left:80px;top:0">${places}</div>`;
}

const esc = (s) => String(s).replace(/[&<>"]/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[ch]);

export function inventoryOpen() {
  return !el().hidden;
}

/** Show (open = true), hide (false) or redraw if open (undefined) */
export function showInventory(game, open) {
  const root = el();
  if (open === false || (open === undefined && root.hidden)) {
    root.hidden = true;
    return;
  }
  sheetUrl ??= images.items.toDataURL();
  bodyUrl ??= images.body.toDataURL();
  const me = game.me;
  const c = me.character;
  const cb = me.combat ?? {};
  const inv = c.inventory ?? [];
  const known = me.known ?? {};

  const rows = inv.map((item, slot) => {
    const p = ITEMS[item.id] ?? {};
    const icon = itemIcon(item.id);
    const buttons = [];
    const use = useLabel(item);
    const act = p.type === "LIGHT" ? "equip" : p.type === "SCROLL" ? "read" : "use";
    const tool = me.itemUse?.[slot];
    if (tool?.pick === "SCROLL") {
      // the calligraphy set: one button per scroll to copy (select_inventory)
      inv.forEach((other, n) => {
        if (ITEMS[other.id]?.type === "SCROLL") {
          buttons.push(`<button data-act="use" data-slot="${slot}" data-with="${n}">${use}: ${esc(itemName(other.id, known, other, c.scrolls ?? []))}</button>`);
        }
      });
    } else if (use && tool?.charges !== 0) {      // the cauldron and the libram: once per level (no "Benutzen?" after)
      buttons.push(`<button data-act="${act}" data-slot="${slot}">${use}</button>`);
    }
    // scroll lore: learn the spell of the scroll instead (no turn)
    if (me.scrollUse?.[slot]?.learn) buttons.push(`<button data-act="learn" data-slot="${slot}">${ui("Lernen")}</button>`);
    if (me.throwable?.includes(slot)) buttons.push(`<button data-act="throw" data-slot="${slot}">${ui("Werfen")}</button>`);
    if (equippable(item)) buttons.push(`<button data-act="equip" data-slot="${slot}">${ui(item.equipped ? "Ablegen" : "Anlegen")}</button>`);
    const repair = me.combat?.repair?.[slot];                // crafting: mend it for gold (one turn)
    if (repair != null) buttons.push(`<button data-act="repair" data-slot="${slot}">${ui("Reparieren ({gold} Gold)", { gold: repair })}</button>`);
    buttons.push(`<button data-act="drop" data-slot="${slot}" class="dim-btn">${ui("Hinlegen")}</button>`);
    return `<tr class="${item.equipped ? "equipped" : ""}">
      <td><div class="icon" style="background:url(${sheetUrl}) -${icon.x}px -${icon.y}px"></div></td>
      <td><b class="${isMagic(item) ? "magic" : ""}">${item.amount > 1 ? item.amount + " × " : ""}${esc(itemName(item.id, known, item, c.scrolls ?? []))}</b>${item.equipped ? ` <span class="tag">${ui("angelegt")}</span>` : ""}
        ${itemExplain(item, known, c.scrolls ?? [], c.skills ?? []).map((line) => `<div class="explain">${esc(line)}</div>`).join("")}
        <div class="dim">${esc(itemDetails(item))}</div></td>
      <td class="acts">${buttons.join("")}</td></tr>`;
  }).join("");

  const status = needs(c).map(([text, color]) => `<span style="color:${color}">${esc(text)}</span>`).join(" · ");
  const armour = cb.armour ? ui("Rüstung {min}-{max}", { min: cb.armour[0], max: cb.armour[1] }) : "";
  const weight = cb.weight != null ? `${(cb.weight / 1000).toLocaleString(document.documentElement.lang)} kg` : "";

  root.innerHTML = `
    <header>
      <h2>${ui("Rucksack")} <span class="dim">${inv.length}/${cb.backpack ?? 40}</span></h2>
      <div>${[armour, weight, cb.encumbrance ? `<span style="color:#ff5555">${ui("Behinderung {n}", { n: cb.encumbrance })}</span>` : ""].filter(Boolean).join(" · ")}</div>
    </header>
    ${status ? `<div>${status}</div>` : ""}
    <div class="inv-body">
      ${staffBar(game)}
      ${doll(inv, known, c.scrolls ?? [], c.skills ?? [])}
      <div class="list"><table>${rows || `<tr><td><i>${ui("leer")}</i></td></tr>`}</table></div>
    </div>
    <p class="dim">${ui("Anlegen kostet keinen Zug, Essen, Trinken, Lesen und Hinlegen schon. Doppelklick auf einen Platz der Figur legt ab. I oder Esc schließt.")}</p>`;
  root.hidden = false;

  // the adventurer: hovering shows the item in the list, a double click takes it off
  root.querySelectorAll(".doll .place[data-slot]").forEach((p) => {
    const row = root.querySelectorAll(".list tr")[Number(p.dataset.slot)];
    p.onmouseenter = () => { row?.classList.add("hover"); row?.scrollIntoView({ block: "nearest" }); };
    p.onmouseleave = () => row?.classList.remove("hover");
    p.ondblclick = async () => {
      await game.send("equip", { slot: Number(p.dataset.slot) });
      showInventory(game);
    };
  });

  root.querySelector("#staff-assemble")?.addEventListener("click", async () => {
    await game.sendAnytime("assemble");
    showInventory(game);
  });

  root.querySelectorAll("button[data-act]").forEach((b) => {
    b.onclick = async () => {
      const slot = Number(b.dataset.slot);
      if (b.dataset.act === "read") {
        // a scroll whose spell needs a target: close the backpack and aim on the map
        if (game.me.scrollUse?.[slot]?.target) showInventory(game, false);
        await game.readScroll(slot);
      } else if (b.dataset.act === "throw") {
        showInventory(game, false);                 // aim at a monster on the map
        await game.throwItem(slot);
      } else if (b.dataset.act === "use") {
        // a wand or tool that needs a target: close the backpack and aim on the map
        if (game.me.itemUse?.[slot]?.target) showInventory(game, false);
        await game.useItem(slot, null, null, b.dataset.with != null ? Number(b.dataset.with) : null);
      } else {
        await game.send(b.dataset.act, { slot });
      }
      showInventory(game);
    };
  });
}
