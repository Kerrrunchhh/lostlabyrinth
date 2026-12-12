// The texts of the web version's own interface (start page, menus, dialogs, sidebar), in the language chosen
// on the start page. The original's texts (messages, items, monsters, spells, skills) come from
// pb/languages/<lang>/language.txt through t(); these here have no counterpart there.
//
// The German text is the key: ui("Neues Spiel"), with {name} for values: ui("Ebene {n}", { n: 3 }).
// English is the table below; the other languages have theirs in src/lang/<language>.json (loadUi), with the same
// keys. Missing there: the original's own word (ORIGINAL), else English. The server sends its error messages the
// same way (text + args, see net.js).

import { t, language } from "./i18n.js";

/** Interface words the original's language files already have (in all ten languages) */
const ORIGINAL = {
  "Punkte": "MESSAGE_0093", "Spielstand laden": "MESSAGE_0405", "Trainieren": "MESSAGE_0214", "Du bist tot!": "MESSAGE_0083",
  "Musik": "MESSAGE_0969", "Gold": "MESSAGE_0156", "Mana": "PLAYER_STAT_8", "Angriff": "PLAYER_STAT_1",
  "Geschick": "PLAYER_STAT_2", "Stärke": "PLAYER_STAT_3", "Geschwindigkeit": "PLAYER_STAT_5", "Wahrnehmung": "PLAYER_STAT_6",
  "Glück": "PLAYER_STAT_7", "Zaubermacht": "PLAYER_STAT_9", "Zirkel": "PLAYER_STAT_10", "Rucksack": "MESSAGE_0577",
  "Fertigkeiten": "MESSAGE_1122", "Name": "MESSAGE_0154", "Spiel": "MESSAGE_1138",
  "Rüstung": "MESSAGE_ITEMTYPE_ARMOUR", "Waffe": "MESSAGE_ITEMTYPE_WEAPON", "Gürtel": "MESSAGE_ITEMTYPE_BELT",
  "Helm": "MESSAGE_ITEMTYPE_HELM", "Stiefel": "MESSAGE_ITEMTYPE_BOOTS", "Handschuhe": "MESSAGE_ITEMTYPE_GLOVES",
  "Ring": "MESSAGE_ITEMTYPE_RING", "Amulett": "MESSAGE_ITEMTYPE_NECKLACE", "Schild": "MESSAGE_ITEMTYPE_SHIELD",
  "Munition": "MESSAGE_ITEMTYPE_AMMO",
};

export const ENGLISH = {
  // ---- start page, settings, waiting room (index.html, main.js)
  "Richtungen": "Directions", "Befehle": "Commands",
  "Dein Name": "Your name", "Neues Spiel": "New game", "Einzelspieler": "Single player", "Mehrspieler": "Multiplayer",
  "– Warteraum, Mitspieler per Link einladen": "– waiting room, invite others with a link",
  "oder einem Spiel beitreten": "or join a game", "Spiel-Code": "Game code", "Beitreten": "Join",
  "Spiel fortsetzen": "Continue a game", "Noch keine Spiele in diesem Browser.": "No games in this browser yet.",
  "Bestenliste": "High scores", "Einstellungen": "Settings", "Als App installieren": "Install as an app", "Sprache": "Language",
  "Ton": "Sound", "Musik und Geräusche": "Music and sounds", "nur Geräusche": "Sounds only", "aus": "off",
  "Musik": "Music", "Geräusche": "Sounds", "Laufgeschwindigkeit": "Walking speed", "schnell": "fast", "normal": "normal",
  "langsam": "slow", "Touch-Bedienung": "Touch controls", "automatisch (bei Touchscreen)": "automatic (on touch screens)",
  "immer an": "always on",
  "Die Sprache gilt für alles im Spiel; wo eine Übersetzung der Web-Version fehlt, steht Englisch. Alles wird in diesem Browser gespeichert.":
    "The language applies to everything in the game; where the web version has no translation, English is shown. Everything is kept in this browser.",
  "Fertig": "Done",
  "Warteraum": "Waiting room", "Schicke deinen Mitspielern diesen Link:": "Send this link to the other players:",
  "Kopieren": "Copy", "Kopiert!": "Copied!", "Mitspieler": "Players", "Spiel starten": "Start the game", "Verlassen": "Leave",
  "Zur Startseite": "To the start page", " – eröffnet das Spiel": " – opened the game",
  "Sind alle da? Dann starte das Spiel – danach erstellt jeder seinen Charakter.":
    "Is everybody here? Then start the game – after that everyone creates a character.",
  "Noch niemand da. Du kannst auch allein starten; wer später kommt, steigt mit dem Link noch ein.":
    "Nobody here yet. You can also start alone; who comes later still joins with the link.",
  "Warte, bis {host} das Spiel startet …": "Wait until {host} starts the game …",
  "Bitte den Spiel-Code eingeben (er steht im Einladungslink).": "Please enter the game code (it is in the invitation link).",
  "im Warteraum": "in the waiting room", "tot": "dead", "Leben {a}/{b}": "Life {a}/{b}", "ohne Charakter": "no character",
  "Ebene {n}": "Level {n}", "{n} Spieler": "{n} players", "{n} Spielstände": "{n} saved games",
  "Mitspieler einladen:": "Invite other players:",
  "Tippen: hinlaufen / angreifen · Auf die eigene Figur tippen oder ●: Feld benutzen · Lange drücken: Feld ansehen · Schnellleiste antippen: Zauber":
    "Tap: walk / attack · Tap yourself or ●: use the field · Long press: look at a field · Tap the quick bar: spell",
  "Bewegen: Pfeiltasten / WASD · Klick: hinlaufen · In ein Monster laufen: angreifen · Leertaste: Feld benutzen (aufheben, Truhe, Treppe, Händler) · I: Rucksack · Z: Zaubern · 1–0: Schnellleiste · F: Schießen · M: Karte · C: Charakterbogen · K: Fertigkeiten · L: Schleichen · T: Ton · X: Zug beenden · Esc: Speichern/Laden/Hauptmenü · Umschalt+Q: Schnellspeichern":
    "Move: arrow keys / WASD · Click: walk there · Walk into a monster: attack · Space: use the field (pick up, chest, stairs, merchant) · I: backpack · Z: cast · 1–0: quick bar · F: shoot · M: map · C: character sheet · K: skills · L: sneak · T: sound · X: end the turn · Esc: save/load/main menu · Shift+Q: quick save",
  "In Safari unten (iPad: oben) auf „Teilen“ tippen, dann „Zum Home-Bildschirm“. Die App startet ohne Browserleisten. Sie hat eine eigene Spieleliste: Spiele, die du in Safari begonnen hast, erscheinen dort nicht.":
    "In Safari tap “Share” at the bottom (iPad: at the top), then “Add to Home Screen”. The app starts without the browser bars. It has a list of games of its own: games begun in Safari do not show there.",

  // ---- character creation (index.html, charcreate.js)
  "Charakter:": "Character:", "Punkte": "Points", "Name": "Name", "Gold": "Gold", "Spiel": "Game", "Mana": "Mana", "Hauptmenü": "Main menu",
  "Zur Startseite – das Spiel bleibt und lässt sich dort fortsetzen": "To the start page – the game stays and can be continued there",
  "Abenteuer beginnen": "Begin the adventure", "Zurücksetzen": "Reset",
  "Nicht zusammen mit: {skill}": "Not together with: {skill}", "Nicht genug Punkte": "Not enough points",
  "Benötigt: {skills}": "Needs: {skills}", "Fertigkeiten": "Skills",
  "Du hast {n} Punkte. Schwächen geben Punkte zurück. Wähle eine Vorlage oder stelle selbst zusammen.":
    "You have {n} points. Weaknesses give points back. Choose a template or put your own together.",

  // ---- victory, death, dialogs (index.html, main.js)
  "Gewonnen!": "Victory!",
  "Der Stab des letzten Bundes ist wieder vollständig. Das Labyrinth ist bezwungen – ihr könnt weiter hinabsteigen, so tief ihr wollt.":
    "The staff of the last covenant is whole again. The labyrinth is conquered – you can go on down as deep as you like.",
  "Weiter": "Continue", "Trainieren": "Train", "Anheuern": "Hire", "Abbrechen": "Cancel",
  "Deine Kreatur ist nicht mehr. Du spielst mit deinem Charakter weiter.": "Your creature is no more. You go on with your character.",
  "Du bist tot!": "You are dead!",
  "Deine Mitspieler können weiterspielen. Du kannst mit einem neuen Charakter auf Ebene 1 neu anfangen.":
    "The other players can go on. You can start again on level 1 with a new character.",
  "Neuen Charakter erstellen": "Create a new character", "Spielstand laden": "Load a saved game",
  "Alle Abenteurer sind tot – das Spiel ist vorbei und wurde gelöscht.": "All adventurers are dead – the game is over and was deleted.",
  "{name} ist gestorben!": "{name} has died!",
  "Punkte: {total} (Ebenen {level}, Gold {gold}, Kampf {combat}, Abenteuer {adventure}, Stab {staff})":
    "Points: {total} (levels {level}, gold {gold}, combat {combat}, adventure {adventure}, staff {staff})",
  "Er begleitet dich für {cost} Gold (er ersetzt eine Kreatur, die du hast) · Du hast {gold} Gold":
    "He comes along for {cost} gold (he replaces a creature you have) · You have {gold} gold",
  "Du hast {gold} Gold": "You have {gold} gold", "Mindestwert: {min} Gold": "Minimum value: {min} gold",

  // ---- the game (game.js, render.js)
  "{name} ist am Zug": "{name}'s turn", "{name} ist am Zug ...": "{name}'s turn ...",
  "{monster} für {cost} Gold bestechen? (Du hast {gold} Gold.)": "Bribe {monster} for {cost} gold? (You have {gold} gold.)",
  "Zu wenig Gold: {cost} nötig": "Not enough gold: {cost} needed",
  " (verletzt)": " (hurt)", " (schläft)": " (asleep)", " (blind)": " (blind)", " (Freund)": " (friend)",
  " (verängstigt)": " (frightened)", " (Schwarm)": " (swarm)",
  "Pfeile verschieben · Tippen oder ● schließt": "Arrows scroll · Tap or ● closes",
  "Pfeiltasten verschieben · Enter: zu mir · M, Esc oder Klick schließt": "Arrow keys scroll · Enter: to me · M, Esc or click closes",
  "Ebene": "Level", "Runde {n}": "Turn {n}", "Leben": "Life", "Schritte": "Steps", "Hunger": "Hunger", "Durst": "Thirst",
  " (erstellt Charakter)": " (creating a character)", " (tot)": " (dead)", "+{n} weitere": "+{n} more",
  "Server antwortet nicht korrekt (HTTP {status})": "The server does not answer correctly (HTTP {status})",

  // ---- touch bars (touch.js)
  "Zaubern": "Cast", "Z: Zauberbuch": "Z: spell book", "Schießen": "Shoot", "F: Schießen / Ziel bestätigen": "F: shoot / confirm the target",
  "Arkan": "Arcane", "V: Arkaner Schuss": "V: arcane shot", "Karte": "Map", "M: Karte": "M: map", "Charakter": "Character",
  "C: Charakterbogen": "C: character sheet", "Fertigk.": "Skills", "K: Fertigkeiten": "K: skills", "Schleichen": "Sneak",
  "L: Schleichen an/aus": "L: sneaking on/off", "Zug Ende": "End turn", "X: Zug beenden": "X: end the turn", "Menü": "Menu",
  "Esc: Menü / schließen": "Esc: menu / close", "Vollbild": "Full screen", "Vollbild an/aus (ohne Browserleisten)": "Full screen on/off (no browser bars)",
  "I: Rucksack": "I: backpack", "Rucksack": "Backpack",
  "Leertaste: Feld benutzen / bestätigen": "Space: use the field / confirm", "Pfeil Up": "Arrow up", "Pfeil Down": "Arrow down",
  "Pfeil Left": "Arrow left", "Pfeil Right": "Arrow right",

  // ---- sound (sound.js)
  "Ton: Musik und Geräusche": "Sound: music and sounds", "Ton: nur Geräusche": "Sound: sounds only", "Ton: aus": "Sound: off",

  // ---- character sheet (sheet.js)
  "Dämonenkunde": "Demon lore", "Eine Fertigkeit anklicken, um sie erklärt zu bekommen.": "Click a skill to have it explained.",
  "Angriff": "Attack", "Stärke": "Strength", "Geschick": "Dexterity", "Wahrnehmung": "Perception", "Glück": "Luck",
  "Zaubermacht": "Spell power", "Geschwindigkeit": "Speed", "Zirkel": "Circle", "Magieresistenz": "Magic resistance",
  "Giftresistenz": "Poison resistance", "Feuerresistenz": "Fire resistance", "Kälteresistenz": "Cold resistance",
  "Blitzresistenz": "Lightning resistance", "Waffe": "Weapon", "keine": "none", "Angriffswert": "Attack rating",
  "Schaden": "Damage", "Kritisch": "Critical", "Ausweichen": "Dodge", "Fallen finden": "Find traps", "Kampftechnik": "Fighting style",
  " (an)": " (on)", "Fernkampf": "Ranged", "{attack}%, {min}-{max}, Krit {crit}%": "{attack}%, {min}-{max}, crit {crit}%",
  "keine Munition": "no ammunition", "C oder Esc schließt": "C or Esc closes", "max {n}": "max {n}",

  // ---- backpack (inventory.js, items.js)
  "Helm": "Helmet", "Maske": "Mask", "Amulett": "Amulet", "Rüstung": "Armour", "Bogen": "Bow", "Munition": "Ammunition",
  "Gürtel": "Belt", "Handschuhe": "Gloves", "Schild": "Shield", "Ring": "Ring", "Stiefel": "Boots",
  "Teil {n}": "Piece {n}", "Der Stab des letzten Bundes: {n} von 9 Teilen": "The staff of the last covenant: {n} of 9 pieces",
  "Stab zusammensetzen": "Assemble the staff", "Lernen": "Learn", "Werfen": "Throw", "Ablegen": "Take off", "Anlegen": "Put on",
  "Reparieren ({gold} Gold)": "Repair ({gold} gold)", "Hinlegen": "Drop", "angelegt": "worn", "Rüstung {min}-{max}": "Armour {min}-{max}",
  "Behinderung {n}": "Encumbrance {n}", "leer": "empty",
  "Anlegen kostet keinen Zug, Essen, Trinken, Lesen und Hinlegen schon. Doppelklick auf einen Platz der Figur legt ab. I oder Esc schließt.":
    "Putting on takes no turn, eating, drinking, reading and dropping do. A double click on a place of the figure takes it off. I or Esc closes.",
  "Löschen": "Put out", "Anzünden": "Light", "Trinken": "Drink", "Essen": "Eat", "Benutzen": "Use", "Lesen": "Read",
  "Aufschließen": "Unlock", "Hacken": "Dig", "Graben": "Dig", "Angeln": "Fish", "Hinabklettern": "Climb down", "Abschreiben": "Copy",
  "Angriff {a}, Schaden {d}, Krit {c}%": "Attack {a}, damage {d}, crit {c}%", ", zweihändig": ", two-handed",
  ", Behinderung {n}": ", encumbrance {n}",
  "Fernkampf: Angriff +{a}, Schaden {d}, Krit {c}% (Taste F)": "Ranged: attack +{a}, damage {d}, crit {c}% (key F)",
  "für die Schleuder": "for the sling", "für Bögen": "for bows", "{for}: Angriff +{a}, Schaden +{d}, Krit +{c}%": "{for}: attack +{a}, damage +{d}, crit +{c}%",
  "brennt noch {n} Runden": "burns {n} more turns", "Zauberstufe {n}": "Spell level {n}", "{n} Schlucke": "{n} sips",
  "sättigt {n}": "nourishes {n}", "herbeigezaubert, verschwindet in {n} Runden": "conjured, vanishes in {n} turns",
  "kaputt": "broken", "beschädigt": "damaged",
  // what worn items give (items.js WORN_BONUS; P = power level, Q = 10 x power level)
  "Zauberkraft +P": "Spell power +P", "Leben +4": "Life +4", "Schleichen +2 %": "Sneaking +2 %", "Stärke +P": "Strength +P",
  "Magieresistenz +20 %": "Magic resistance +20 %", "Atem des Winters": "Breath of winter",
  "Magieresistenz +20 %, Mana +10": "Magic resistance +20 %, mana +10", "Feuerresistenz +30 %": "Fire resistance +30 %",
  "Kälteresistenz +30 %": "Cold resistance +30 %", "Giftresistenz +50 %": "Poison resistance +50 %", "Stärke +2": "Strength +2",
  "Diebstahl +20 %": "Pick pockets +20 %", "Feuer-, Kälte-, Blitzresistenz +15 %": "Fire, cold, lightning resistance +15 %",
  "Schutz vor Geschossen": "Protection from missiles", "Glück +2": "Luck +2", "Mana +4": "Mana +4", "Wahrnehmung +P": "Perception +P",
  "Schaden +P": "Damage +P", "Schleichen +P %": "Sneaking +P %", "Fernkampf-Angriff +P": "Ranged attack +P",
  "Fernkampf-Schaden +P": "Ranged damage +P", "Magieresistenz +Q %": "Magic resistance +Q %", "Blitzresistenz +Q %": "Lightning resistance +Q %",
  "Glück +P": "Luck +P", "Schritte +P": "Steps +P", "Seele des Feuers, Kälteresistenz −25 %": "Soul of fire, cold resistance −25 %",
  "sieht Unsichtbares": "sees the invisible", "Giftresistenz +30 %": "Poison resistance +30 %", "Schleichen +10 %": "Sneaking +10 %",
  "Schritte +3": "Steps +3", "über Wasser gehen": "walks on water", "Feuerresistenz +Q %": "Fire resistance +Q %",
  "Kälteresistenz +Q %": "Cold resistance +Q %", "Fernkampf-Angriff +10": "Ranged attack +10", "Leben +7": "Life +7", "Mana +7": "Mana +7",
  "Glück +1, Wahrnehmung +1": "Luck +1, perception +1", "unsichtbar, Wahrnehmung −3": "invisible, perception −3",
  "fliegen (nur Hexen)": "flying (witches only)", "Zauberkraft +1": "Spell power +1",

  // ---- merchant (shop.js)
  "Ware oder eigenen Gegenstand anklicken.": "Click a ware or an item of your own.", "Händler": "Merchant",
  " – ausverkauft, er hat nichts mehr": " – sold out, he has nothing left", "Dein Rucksack": "Your backpack",
  "Kaufen": "Buy", "Verkaufen": "Sell",
  "Doppelklick kauft / verkauft · Esc verlässt den Händler (beendet den Zug)": "Double click buys / sells · Esc leaves the merchant (ends the turn)",

  // ---- level up (levelup.js)
  "{n}. Zirkel": "circle {n}", "Einen Zauber wählen, den du ab jetzt beherrschst · Pfeiltasten + Enter oder Klick":
    "Choose a spell you master from now on · arrow keys + Enter or click",
  "noch {n} Verbesserungen": "{n} improvements left", "Pfeiltasten + Enter oder Klick": "Arrow keys + Enter or click",

  // ---- spell book (spells.js)
  "noch nicht in der Web-Version": "not in the web version yet", "auf dieser Ebene schon zu oft": "cast too often on this level",
  "Erfolgschance": "Chance of success", "Zirkel {c} · Zauberkraft {p}": "Circle {c} · spell power {p}", "Chance": "Chance",
  "Du kennst keine Zauber.": "You know no spells.", "(webbar)": "(can be woven)",
  "↑↓ wählen, Enter zaubert, 1–0 legt den Zauber auf die Schnellleiste (noch einmal: entfernt), ": "↑↓ choose, Enter casts, 1–0 puts the spell on the quick bar (again: removes it), ",
  "+/− oder Ziffernblock 1–9: Zauberweben, ": "+/− or keypad 1–9: spell weaving, ",
  "Z oder Esc schließt. Gezielte Zauber: Ziel mit den Pfeiltasten oder per Klick wählen.": "Z or Esc closes. Aimed spells: choose the target with the arrow keys or a click.",
  "(Zauberkraft {n})": "(spell power {n})", "Opfer": "Sacrifice", " (Wert ≥ {min})": " (value ≥ {min})",
  "nichts Passendes im Rucksack": "nothing suitable in the backpack", "nicht mehr im Zauberbuch": "no longer in the spell book",

  // ---- skills window (skillbar.js)
  "keine Besonderheit": "nothing special", "halber Angriff, Schaden + Angriff/5": "half attack, damage + attack/5",
  "halber Angriff, Ausweichen + Angriff/2": "half attack, dodge + attack/2",
  "Hammer: halber Angriff, Rüstung wird durchschlagen": "Hammer: half attack, pierces armour",
  "Stangenwaffe: halber Angriff, doppelte Chance auf kritische Treffer": "Polearm: half attack, double chance of critical hits",
  "Langschwert: −25 % Schaden, halb so viele Fehlschläge": "Long sword: −25 % damage, half as many misses",
  "Stangenwaffe: −25 % Schaden, weicht Schlägen zu 50 % aus": "Polearm: −25 % damage, dodges 50 % of blows",
  "Kurzschwert: Angriff −20, nach einem Treffer ein zweiter Schlag": "Short sword: attack −20, a second blow after a hit",
  "Dolch: tötet Schlafende, doppelter Schaden gegen nicht Alarmierte": "Dagger: kills sleepers, double damage against the unwary",
  "Stangenwaffe: Angriff −20, trifft alle Monster ringsum": "Polearm: attack −20, hits all monsters around",
  "Axt: doppelte Trefferchance – für dich und die Monster": "Axe: double chance to hit – for you and the monsters",
  "heilt voll, einmal pro Ebene": "heals fully, once per level",
  "füllt das Mana, beendet alle Verzauberungen; einmal pro Ebene": "fills the mana, ends all enchantments; once per level",
  "Fledermausgestalt, viermal pro Ebene": "bat shape, four times per level",
  "auf einem Minenschacht hinab zur nächsten Ebene (ohne Seil)": "down a mine shaft to the next level (without a rope)",
  "bannender Schaden auf ein Monster in gerader Linie, kostet 1 Leben": "banishing damage on a monster in a straight line, costs 1 life",
  "besticht ein Monster neben dir (Mensch, Drache, Dämon, Engel, Untoter)": "bribes a monster next to you (human, dragon, demon, angel, undead)",
  "bestiehlt einen Menschen neben dir, der nicht alarmiert ist": "robs a human next to you who is not alert",
  "Pilz wird zu einem Trank, oder zwei Tränke mischen": "a mushroom becomes a potion, or mix two potions",
  "Edelstein wird zu einem Zauberstab": "a gem becomes a wand",
  "einen eigenen Zauber als Schriftrolle aufschreiben (Zirkel × 15 Gold + Mana)": "write a spell of your own on a scroll (circle × 15 gold + mana)",
  "eine Waffe mit einem Edelstein verzaubern": "enchant a weapon with a gem", "Munition mit einem Edelstein verzaubern": "enchant ammunition with a gem",
  "Trauben oder Kirschen zu Wein, Brot zu Bier, Honig zu Met, Äpfel und Birnen zu Cider":
    "grapes or cherries into wine, bread into beer, honey into mead, apples and pears into cider",
  "die Kreatur verschwindet": "the creature vanishes", "Schließen (Esc)": "Close (Esc)",
  "Immer: L Schleichen an/aus · F Schießen": "Always: L sneaking on/off · F shoot", " · V Arkaner Schuss": " · V arcane shot",
  "Du hast keine Fertigkeit, die man auslösen kann.": "You have no skill to trigger.", "Zurück": "Back",
  "Nichts Passendes im Rucksack.": "Nothing suitable in the backpack.", "Welcher Edelstein?": "Which gem?",
  "Was brauen oder mischen?": "What to brew or mix?", "zu einem Trank brauen": "brew into a potion",
  "mit einem anderen Trank mischen": "mix with another potion", "{item} mischen mit …": "Mix {item} with …",
  "wird {item}": "becomes {item}", "wird ein Zauberstab": "becomes a wand", "Welchen Zauber aufschreiben?": "Which spell to write down?",
  "Zirkel {c} · {gold} Gold · {mana} Mana": "Circle {c} · {gold} gold · {mana} mana",

  // ---- save games (saves.js)
  "Laden setzt das Spiel für alle Mitspieler zurück. ": "Loading resets the game for all players. ",
  "Umschalt+Q: Schnellspeichern auf Platz {n}.": "Shift+Q: quick save to slot {n}.", "Speichern / Laden": "Save / load",
  "Zur Startseite – das Spiel bleibt gespeichert und lässt sich dort fortsetzen": "To the start page – the game stays saved and can be continued there",
  "freier Platz": "free slot", "Ebene {depth} · Zug {turn} · {date}": "Level {depth} · turn {turn} · {date}", " · alte Version": " · old version",
  "Speichern": "Save", "Laden": "Load", "Platz {n} („{name}“) überschreiben?": "Overwrite slot {n} (“{name}”)?",
  "„{name}“ laden?": "Load “{name}”?", " Das Spiel wird für alle Mitspieler zurückgesetzt.": " The game is reset for all players.",
  " Der aktuelle Stand geht verloren, wenn er nicht gespeichert ist.": " The current state is lost unless it is saved.",
  "Schnellspeicher": "Quick save",

  // ---- high scores (highscores.js)
  "Lädt …": "Loading …", "Schließen": "Close", "Alle": "All",
  "Ebenen {level} · Gold {gold} · Kampf {combat} · Abenteuer {adventure} · Stab {staff}":
    "Levels {level} · gold {gold} · combat {combat} · adventure {adventure} · staff {staff}",
  "Sieg": "Victory", "{n} Gold": "{n} gold", "Stufe {n}": "Rank {n}", "Stufe": "Rank", "Ein Klick auf einen Eintrag zeigt Werte und Fertigkeiten.": "Click an entry to see its attributes and skills.", "Tiefe": "Depth", "Spieler": "Players",
  "Noch keine Einträge – wer stirbt oder den Stab zusammensetzt, kommt auf die Liste.":
    "No entries yet – who dies or puts the staff together gets onto the list.",
  "Punkte: 10 je erreichter Ebene, dazu Gold/50, Kampf- und Abenteuerpunkte (je höchstens so viel wie die Ebenenpunkte) und 100 je gefundenem Stabteil.":
    "Points: 10 per level reached, plus gold/50, combat and adventure points (each at most as many as the level points) and 100 per piece of the staff found.",

  // ---- the server's own texts in the message log (the rest of a message are keys of the original)
  "Tipp: Taste I öffnet den Rucksack. Zünde eine Fackel an!": "Tip: key I opens the backpack. Light a torch!",
  "Du entdeckst eine Falle: ": "You spot a trap: ", "Du entdeckst eine Geheimtür!": "You discover a secret door!",
  "Du durchschaust eine Illusion: ": "You see through an illusion: ", " erhebt sich aus den Knochen!": " rises from the bones!",
  " taucht aus dem Wasser auf!": " emerges from the water!", " ist gestorben!": " has died!", ": repariert (−": ": repaired (−",
  "Der Stab des letzten Bundes ist vollständig – das Labyrinth ist bezwungen!": "The staff of the last covenant is complete – the labyrinth is conquered!",
  "Ein Ausgang öffnet sich!": "An exit opens!", " (noch ohne Wirkung)": " (no effect yet)",

  // ---- the server's error messages (GameError)
  "Das ist ein Einzelspieler-Spiel": "This is a single player game", "Das ist keine Schriftrolle": "That is not a scroll",
  "Das kauft der Händler nicht": "The merchant does not buy that", "Das lässt sich nicht reparieren": "That cannot be repaired",
  "Das lässt sich nicht werfen": "That cannot be thrown", "Das Spiel hat noch nicht begonnen": "The game has not begun yet",
  "Das Spiel läuft schon": "The game is already running", "Dein Rucksack ist voll": "Your backpack is full",
  "Der Händler hat keinen Platz mehr": "The merchant has no room left",
  "Der namenlose Fluch verhindert jede Verbesserung": "The nameless curse prevents every improvement",
  "Diese Fertigkeit hast du nicht": "You do not have this skill", "Diese Figur spielt schon jemand": "Somebody already plays this figure",
  "Diese Kampftechnik geht nicht (Fertigkeit oder Waffe fehlt)": "This fighting style is not possible (skill or weapon missing)",
  "Diesen Zauber beherrschst du nicht": "You do not master this spell", "Diesen Zauber kannst du jetzt nicht wählen": "You cannot choose this spell now",
  "Diesen Zauber kannst du nicht aufschreiben": "You cannot write down this spell", "Diesen Zauber kannst du nicht lernen": "You cannot learn this spell",
  "Dieser Zauber ist in der Web-Version noch nicht verfügbar": "This spell is not available in the web version yet",
  "Diese Schriftrolle ist leer": "This scroll is empty", "Diese Wahl gibt es nicht": "There is no such choice",
  "Diese Ware gibt es nicht": "There is no such ware", "Du beherrschst kein Zauberweben": "You do not master spell weaving",
  "Du bist tot": "You are dead", "Du kannst nicht schleichen": "You cannot sneak", "Eine Kreatur heuert niemanden an": "A creature hires nobody",
  "Erst einen Charakter erstellen": "Create a character first", "Erst eine Verbesserung wählen": "Choose an improvement first",
  "Hier ist kein Gefährte": "There is no companion here", "Hier ist kein Händler": "There is no merchant here",
  "Hier ist kein Lehrer": "There is no teacher here", "Hier ist niemand": "There is nobody here", "Kein Charakter": "No character",
  "Keine Verbesserung offen": "No improvement waiting", "Kein Gegenstand": "No item", "Kein Gegenstand in diesem Fach": "No item in this slot",
  "Kein lebender Charakter": "No living character", "Kein Ziel": "No target", "Kein Ziel in gerader Linie": "No target in a straight line",
  "Leerer Speicherplatz": "Empty slot", "Name fehlt": "Name missing", "Nicht genug Gold": "Not enough gold",
  "Nicht genug Gold ({price} nötig)": "Not enough gold ({price} needed)", "Nicht genug Mana": "Not enough mana",
  "Niemand will mit dir reden!": "Nobody wants to talk to you!", "Noch fehlen Teile des Stabes": "Pieces of the staff are still missing",
  "Nur eine Kreatur kann sich entlassen": "Only a creature can set itself free",
  "Nur wer das Spiel eröffnet hat, kann es starten": "Only who opened the game can start it",
  "Ohne Magie nicht möglich": "Not possible without magic", "Schon am Maximum": "Already at the maximum", "Spiel ist voll": "The game is full",
  "Spiel nicht gefunden": "Game not found", "Spielstand einer älteren Version": "Saved game of an older version",
  "Unbekannte Fertigkeit": "Unknown skill", "Unbekannter Zauber": "Unknown spell", "Unbekannte Spielart": "Unknown kind of game",
  "Ungültig": "Invalid", "Ungültiger Speicherplatz": "Invalid slot", "Ungültiges Aussehen": "Invalid appearance", "Ungültiges Feld": "Invalid field",
  "Ungültige Verbesserung": "Invalid improvement",
  "Wer das Spiel eröffnet hat, kann den Warteraum nicht verlassen": "Who opened the game cannot leave the waiting room",
  "Ziel fehlt": "Target missing", "Zu wenig Gold": "Not enough gold",
  "Fertigkeit {id} gibt es nicht": "There is no skill {id}", "Zu wenig Fertigkeitspunkte": "Not enough skill points",
  "Fertigkeiten schließen sich aus: {a} / {b}": "Skills exclude each other: {a} / {b}",
  "Kannibale braucht Ausgestoßen": "Cannibal needs Outcast", "Vampirismus braucht Ausgestoßen und Gottlos": "Vampirism needs Outcast and Godless",
};

let table = null;         // the interface texts of the chosen language (not German or English)
let tableLang = null;

/** Load src/lang/<lang>.json for ui() (German and English need none) */
export async function loadUi(lang) {
  table = null;
  tableLang = lang;
  if (lang === "german" || lang === "english") return;
  try {
    const res = await fetch(new URL(`./lang/${lang}.json`, import.meta.url));
    if (res.ok && tableLang === lang) table = await res.json();
  } catch {
    // no table: English
  }
}

/** The interface text in the chosen language, {name} filled from args */
export function ui(text, args = null) {
  let s = text;
  const lang = language();
  if (lang !== "german") {
    const own = lang === tableLang ? table?.[text] : null;
    const key = ORIGINAL[text];
    const original = key && lang !== "english" ? t(key) : null;
    s = own ?? (original && original !== key ? original.replace(/:\s*$/, "") : (ENGLISH[text] ?? text));
  }
  return args ? s.replace(/\{(\w+)\}/g, (m, k) => (args[k] ?? m)) : s;
}

const normal = (s) => s.replace(/\s+/g, " ").trim();

/**
 * Translate the static page (index.html): every text and the title, placeholder and aria-label attributes that
 * the table knows. German needs nothing.
 */
export function translatePage(root = document.body) {
  document.documentElement.lang = { german: "de", english: "en", french: "fr", spanish: "es", norwegian: "no", polish: "pl",
    hungarian: "hu", russian: "ru", chinese: "zh", japanese: "ja" }[language()] ?? "en";
  if (language() === "german") return;
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
  for (let n = walker.nextNode(); n; n = walker.nextNode()) {
    const key = normal(n.nodeValue);
    if (!key || n.parentElement?.closest("script, style")) continue;
    const out = ui(key);
    if (out !== key) n.nodeValue = n.nodeValue.replace(/\S[\s\S]*\S|\S/, out);
  }
  for (const attr of ["title", "placeholder", "aria-label"]) {
    root.querySelectorAll(`[${attr}]`).forEach((el) => { el.setAttribute(attr, ui(normal(el.getAttribute(attr)))); });
  }
}
