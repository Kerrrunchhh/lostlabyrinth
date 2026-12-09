// Backpack overlay (key I): the items with their pictures, and buttons to use, equip and drop them.
// Equipping takes no turn; using and dropping usually end it (the server decides).

import { images } from "./assets.js";
import { ITEMS, itemName, itemIcon, useLabel, equippable, itemDetails, needs } from "./items.js";

const el = () => document.getElementById("inventory");
let sheetUrl = null;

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
    if (use) buttons.push(`<button data-act="${act}" data-slot="${slot}">${use}</button>`);
    // scroll lore: learn the spell of the scroll instead (no turn)
    if (me.scrollUse?.[slot]?.learn) buttons.push(`<button data-act="learn" data-slot="${slot}">Lernen</button>`);
    if (equippable(item)) buttons.push(`<button data-act="equip" data-slot="${slot}">${item.equipped ? "Ablegen" : "Anlegen"}</button>`);
    buttons.push(`<button data-act="drop" data-slot="${slot}" class="dim-btn">Hinlegen</button>`);
    return `<tr class="${item.equipped ? "equipped" : ""}">
      <td><div class="icon" style="background:url(${sheetUrl}) -${icon.x}px -${icon.y}px"></div></td>
      <td><b>${item.amount > 1 ? item.amount + " × " : ""}${esc(itemName(item.id, known, item, c.scrolls ?? []))}</b>${item.equipped ? ' <span class="tag">angelegt</span>' : ""}
        <div class="dim">${esc(itemDetails(item))}</div></td>
      <td class="acts">${buttons.join("")}</td></tr>`;
  }).join("");

  const status = needs(c).map(([text, color]) => `<span style="color:${color}">${esc(text)}</span>`).join(" · ");
  const armour = cb.armour ? `Rüstung ${cb.armour[0]}-${cb.armour[1]}` : "";
  const weight = cb.weight != null ? `${(cb.weight / 1000).toLocaleString("de-DE")} kg` : "";

  root.innerHTML = `
    <header>
      <h2>Rucksack <span class="dim">${inv.length}/${cb.backpack ?? 40}</span></h2>
      <div>${[armour, weight, cb.encumbrance ? `<span style="color:#ff5555">Behinderung ${cb.encumbrance}</span>` : ""].filter(Boolean).join(" · ")}</div>
    </header>
    ${status ? `<div>${status}</div>` : ""}
    <div class="list"><table>${rows || "<tr><td><i>leer</i></td></tr>"}</table></div>
    <p class="dim">Anlegen kostet keinen Zug, Essen, Trinken, Lesen und Hinlegen schon. I oder Esc schließt.</p>`;
  root.hidden = false;

  root.querySelectorAll("button[data-act]").forEach((b) => {
    b.onclick = async () => {
      const slot = Number(b.dataset.slot);
      if (b.dataset.act === "read") {
        // a scroll whose spell needs a target: close the backpack and aim on the map
        if (game.me.scrollUse?.[slot]?.target) showInventory(game, false);
        await game.readScroll(slot);
      } else {
        await game.send(b.dataset.act, { slot });
      }
      showInventory(game);
    };
  });
}
