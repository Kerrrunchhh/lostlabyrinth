# Lost Labyrinth – Web-Version (Mehrspieler)

Neuimplementierung von Lost Labyrinth (PureBasic, `../pb`) als Webseite für mehrere Spieler.
Rundenbasiert: Spieler ziehen nacheinander, der Server prüft jeden Zug.

```
Browser (reines JS, Canvas 640×480) ──HTTP/JSON──> server/api.php (PHP 8) ──> MySQL
   Anzeige, Sicht, Automap, Eingabe                Spielregeln, Zugreihenfolge    Level, Spieler, Meldungen
```

- Der **Server** erzeugt die Level, entscheidet, wer am Zug ist, und wendet die Regeln an.
  Versteckte Schätze und Geheimtüren werden nie an den Browser geschickt.
- Der **Browser** fragt jede Sekunde nach Änderungen (`state`, nur bei neuer Version mit Daten),
  berechnet die Sichtlinie und zeichnet. Die Automap liegt im `localStorage`, je Charakter und Ebene.
- Spieler, die länger als 30 s nicht nachgefragt haben (Tab zu), werden in der Zugreihenfolge übersprungen.

## Einrichten

1. Datenbank und Benutzer anlegen (als MySQL-Admin):
   ```sql
   CREATE DATABASE lostlaby CHARACTER SET utf8mb4;
   CREATE USER 'lostlaby'@'localhost' IDENTIFIED BY 'ein-sicheres-passwort';
   GRANT SELECT, INSERT, UPDATE, DELETE ON lostlaby.* TO 'lostlaby'@'localhost';
   ```
2. Tabellen anlegen: `mysql -u root -p lostlaby < web/server/schema.sql`
3. `web/server/config.example.php` nach `web/server/config.php` kopieren und Zugangsdaten eintragen
   (`config.php` ist in `.gitignore`).
4. Starten – der Webserver muss im **Repo-Wurzelverzeichnis** laufen, weil Grafiken und Sprachdateien aus `pb/` kommen:
   ```bash
   cd lostlabyrinth
   php -S 127.0.0.1:8765
   ```
   Dann <http://127.0.0.1:8765/web/> öffnen, Spiel erstellen, Link aus der Fußzeile an Mitspieler schicken.

Auf einem Webhoster mit Apache schützt `server/.htaccess` alles außer `api.php`.

### Lokal mit Apache (lostlabyrinth.test)

Das Repo liegt unter `/var/www/lostlabyrinth`, Apache liefert es über den vHost
[`deploy/lostlabyrinth.conf`](deploy/lostlabyrinth.conf) als <http://lostlabyrinth.test/> aus (mod_php).
Freigegeben sind nur der Client (`web/`), `web/server/api.php` und Bilder/Texte/Klänge aus `pb/`;
`config.php`, Server-Code, Tests, Migrationen, `.git` und die PureBasic-Quellen sind gesperrt.
Einmalig eingerichtet mit `sudo bash web/deploy/move-to-var-www.sh` (verschiebt das Repo, gibt `config.php`
der Gruppe `www-data` zum Lesen, installiert den vHost, trägt den Namen in `/etc/hosts` ein, lädt Apache neu).

### Datenbank-Änderungen (Migrationen)

Der Spiel-Benutzer `lostlaby` darf absichtlich keine Tabellen ändern. Neue Dateien in `server/migrations/`
einmalig als Admin ausführen (phpMyAdmin → Datenbank `lostlaby` → SQL), in Nummernreihenfolge:

| Datei | Inhalt |
|---|---|
| `002_character.sql` | Spalte `players.character_data` (Fertigkeiten + Werte als JSON) |
| `003_monsters.sql` | Tabelle `monsters`, `events.arg` länger (255) |
| `004_items.sql` | Tabelle `floor_items`, Monster-Beute (`monsters.container`, `monsters.item`), `events.msg` länger (255) |
| `005_rooms.sql` | Spalte `levels.meta` (Räume, Auslöser, Händler mit Waren als JSON) |
| `006_monster_spells.sql` | Spalten `monsters.duration` (Blindheit) und `monsters.fear` (Furcht) |
| `007_extinct.sql` | Spalte `games.extinct` (durch Genozid ausgerottete Monster) |
| `008_monster_poison.sql` | Spalte `monsters.poison` (vergiftete Monster, Giftpfeil) |
| `009_saves.sql` | Tabelle `saves` (Spielstände: zehn Speicherplätze pro Spiel) |
| `010_monster_flags.sql` | Spalte `monsters.flags` (schon bestohlene Monster) |
| `011_creatures.sql` | Spalten `players.owner_id`, `players.creature` (beschworene Kreaturen, Gefährten) |
| `012_staff.sql` | Spalte `games.staff` (Stab des letzten Bundes: nächstes Teil, gefundene Teile, gewonnen) |
| `013_highscores.sql` | Tabelle `highscores` (Bestenliste über alle Spiele) |
| `014_waiting_room.sql` | Spalten `games.mode` (Einzel-/Mehrspieler) und `games.waiting` (Warteraum) |

Neue Installationen brauchen nur `schema.sql`, das ist immer auf dem neuesten Stand.

- Steuerung: Pfeiltasten/WASD/Numpad, Mausklick = hinlaufen, Leertaste/Enter = Feld benutzen
  (Gegenstand aufheben, Truhe öffnen, Treppe), in ein Monster laufen (oder es anklicken) = angreifen,
  I = Rucksack, C = Charakterbogen, X = Zug beenden. Ein Zug hat so viele Schritte wie die Geschwindigkeit
  (Start 7, weniger bei zu schwerem Rucksack); Angreifen, Aufheben, Essen usw. beenden ihn sofort
- `?lang=english` – andere Sprache (alle Original-Sprachdateien werden direkt aus `pb/languages/` geladen)

## Tests

```bash
php web/server/tests/generator_test.php                                  # Generator, ohne Datenbank
php web/server/tests/character_test.php                                  # Fertigkeiten-Regeln + Startwerte, ohne Datenbank
php web/server/tests/combat_test.php                                     # Monster-Daten, Spawnen, Kampfformeln, ohne Datenbank
php web/server/tests/traps_test.php                                      # Fallen: Verteilung, Entdecken, Ausweichen, Schaden, ohne Datenbank
php web/server/tests/items_test.php                                      # Gegenstände, Ausrüstung, Hunger/Durst/Gift, Schätze, ohne Datenbank
php web/server/tests/rooms_test.php                                      # Räume, Händler, Preise, ohne Datenbank
php web/server/tests/monster_ranged_test.php                             # Fernkampf und Zauber der Monster, ohne Datenbank
php web/server/tests/magic_test.php                                      # Zauber: Chance, Kosten, Licht, Schild, Heilung, Blitze, Flächen, Schutz, Feuerball, ..., ohne Datenbank
php web/server/tests/ranged_test.php                                     # Fernkampf der Spieler: Bogen, Schleuder, Munition, Zen-Bogen, Arkaner Schuss, ohne Datenbank
LOSTLABY_CONFIG=/pfad/test-config.php php web/server/tests/game_test.php # Spielablauf, braucht eine TEST-Datenbank
```
Browser: <http://127.0.0.1:8765/web/tests/test.html> (Sichtlinie, Sprachdateien, Fertigkeiten-Regeln, Wechsel zur Kreatur).

## Aufbau

| Datei | Original | Inhalt |
|---|---|---|
| `server/api.php` | – | JSON-API: create, join, state, move, activate, equip, use, drop, buy, sell, advance, cast, read, learn, freemagic, shoot |
| `server/lib/game.php` | `movement.pbi`, `special_field.pbi` | Zugreihenfolge, Bewegung, Türen, Gold, Truhen, Treppen, Aufheben/Hinlegen, Schlüssel, Monster-Beute |
| `server/lib/labyrinth.php` | `levelgeneration/labyrinth.pbi` | Maze-Generator, Türen, Gangende-Features |
| `server/lib/level.php` | `structures.pbi` (World), `tiles.pbi` | Leveldaten, Packen als BLOB, gefilterte Client-Sicht |
| `server/lib/astar.php`, `src/astar.js` | `astar.pbi` | Wegfindung (Server: Generator, Browser: Klick-Laufen) |
| `server/lib/character.php` | `skills.pbi`, `advance.pbi`, `laby.pb` (SpawnPlayer) | Fertigkeiten prüfen, Startwerte + Startausrüstung |
| `server/lib/items.php` | `inventory.pbi` (SpawnItem), `random_treasure.pbi`, `init_items.pbi` | Gegenstandsprofile, Zufallsschätze, Trank-/Pilzwirkungen pro Spiel |
| `server/lib/traps.php` | `traps.pbi`, `init_fields.pbi`, `attributes.pbi` | Fallen verteilen, entdecken, ausweichen, Fallenlehre (Wirkungen in `game.php`) |
| `server/lib/inventory.php` | `inventory.pbi`, `itemtest.pbi`, `check_spells.pbi`, `after_turn.pbi` | Rucksack, Anlegen, Benutzen, Rüstung/Gewicht, Hunger, Durst, Gift, Licht |
| `server/lib/monsters.php` | `load_monsters.pbi`, `monster_random.pbi`, `levels.pbi` | Monsterprofile, Zufallsmonster nach Ebene, Spawnen |
| `server/lib/combat.php` | `combat.pbi`, `attributes.pbi` | Nahkampf in beide Richtungen mit Waffen und Rüstung, Tod, Monsterkunde, Gold-Beute, Zauberschaden an Monstern (Resistenzen) |
| `server/lib/monster_ranged.php` | `ranged_combat.pbi` (MonsterDoRangedAttack), `combat.pbi` (DoAllMonsterAttacks) | Fernkampf, Atem, Blicke, Ansturm und Zauber der Monster |
| `server/lib/ranged.php` | `ranged_combat.pbi` (FireRangedWeapon, PlayerCheckRangedAttack), `attributes.pbi` (ranged_*) | Fernkampf der Spieler: Bogen/Armbrust/Schleuder mit Munition, Zen-Bogenschießen, Arkaner Schuss, verzauberte Pfeile |
| `server/lib/magic.php` | `magic.pbi`, `check_spells.pbi`, `attributes.pbi`, `after_turn.pbi` | Zaubern: Schulen, Zirkel, Erfolgschance mit Training, Patzer, Kosten, Zauberkraft, Grenzen pro Ebene, Dauer-Zauber, Zielen in gerader Linie |
| `server/schema.sql` | – | Tabellen `games`, `players`, `levels`, `events`, `monsters`, `floor_items` |
| `src/charcreate.js`, `src/skills.js` | `skills.pbi`, `playing_piece.pbi` | Charaktererstellung: Spielfigur, Vorlagen, Fertigkeiten |
| `src/sheet.js` | – | Charakterbogen (Taste C) |
| `src/spells.js` | `magic.pbi` (CastSpell), `other_procs.pbi` (select_field) | Zauberbuch (Taste Z/Y), Zielen auf der Karte |
| `src/inventory.js`, `src/items.js` | `inventory.pbi`, `attributes.pbi` | Rucksack (Taste I), Gegenstandsnamen und -bilder, Hunger/Durst-Anzeige |
| `src/game.js` | – | Spielzustand im Browser, Abfrage, Aktionen |
| `src/los.js` | `los.pbi`, `procs_graphics.pbi` | Sichtlinien-Tabelle, Lichtradius |
| `src/render.js` | `procs_graphics.pbi` | Zeichnen |
| `src/i18n.js` | `languages/*/language.txt` | Original-Sprachdateien |
| `src/data/fields.js`, `server/data/fields.json` | `constants.pbi`, `init_fields.pbi` | **generiert**: Tile-IDs und -Eigenschaften |
| `src/data/skills.js`, `server/data/skills.json` | `constants.pbi`, `init_skills.pbi`, `skills.pbi` | **generiert**: 171 Fertigkeiten, Ausschlüsse, 9 Klassenvorlagen |
| `src/data/monsters.js`, `server/data/monsters.json` | `monsters*/*/monsterdata.txt` | **generiert**: 275 Monster (Bilder werden direkt aus `pb/` geladen) |
| `src/data/items.js`, `server/data/items.json` | `constants.pbi`, `init_items.pbi`, `init_spells.pbi` | **generiert**: 349 Gegenstände, 247 Zauber, Trank-/Pilzwirkungen, Hunger-/Durststufen |

Daten neu erzeugen, wenn sich die PureBasic-Quellen ändern:

```bash
python3 web/tools/extract_fields.py
python3 web/tools/extract_skills.py
python3 web/tools/extract_monsters.py
python3 web/tools/extract_items.py
python3 web/tools/extract_rooms.py
```

Meldungen speichert der Server als Sprachschlüssel (`MESSAGE_0006+#+MESSAGE_0008`, `#` = Wert),
übersetzt wird im Browser – so sieht jeder Spieler sie in seiner Sprache. Texte mit Platzhaltern
(`MESSAGE_hit` = "#a trifft #b: #d") bekommen ihre Werte als JSON (`{"a":"Alice","b":"@monsters/goblin/"}`,
`@` = selbst ein Sprachschlüssel).

Die Bedienoberfläche der Web-Version (Startseite, Menüs, Dialoge, Seitenleiste, Fehlermeldungen des Servers) hat
keine Entsprechung in den Sprachdateien: ihre Texte stehen deutsch im Code, `ui("…")` in `src/ui.js` übersetzt sie
(der deutsche Text ist der Schlüssel, `{name}` ein Platzhalter). Englisch steht in `ui.js`, die anderen acht
Sprachen in `src/lang/<sprache>.json` mit denselben Schlüsseln (beim Start geladen); fehlt dort ein Text, das Wort
des Originals, wo es dasselbe gibt, sonst Englisch. Ein neuer Text braucht einen Eintrag in jeder Tabelle.
Die Seite `index.html` wird beim Start Textknoten für Textknoten übersetzt. Der Server wirft `GameError('Nicht genug
Gold ({price} nötig)', ['price' => 40])` und schickt Text und Werte getrennt mit. `server/tests/ui_text_test.php`
prüft, dass jeder Text eine englische Übersetzung hat und jede Sprachdatei alle Texte mit denselben Platzhaltern.

## Fahrplan

1. ✅ Labyrinth-Generator, Rendering, Bewegung, Sicht, Automap, Treppen, Gold, Türen
2. ✅ Server (PHP + MySQL), Lobby mit Spiel-Code, rundenbasierter Mehrspieler.
   Startseite (Hauptmenü): Name, neues Spiel als Einzelspieler oder Mehrspieler, einem Spiel per Code beitreten,
   die Spiele dieses Browsers fortsetzen, Bestenliste, Einstellungen (Ton, Musik- und Geräuschlautstärke,
   Laufgeschwindigkeit, Sprache) und die zehn Sprachen des Originals als Flaggen – die Sprache gilt für alles
   (Bedienoberfläche: Etappe 51). Ein Einzelspieler-Spiel kann niemand
   betreten. Ein Mehrspieler-Spiel beginnt im Warteraum (Migration 014): Einladungslink zum Kopieren, die Liste der
   Mitspieler, die über den Link beitreten; wer das Spiel eröffnet hat, startet es, danach erstellt jeder seinen
   Charakter. Gäste können den Warteraum wieder verlassen; nach dem Start kann man über den Link weiterhin einsteigen.
3. ✅ Charakter wie im Original: Spielfigur, 14 Fertigkeitspunkte, Ausschlüsse, Klassenvorlagen, Startwerte, Charakterbogen
   (Fertigkeiten wirken bisher auf Startwerte, Startausrüstung, Sicht und Kampf).
   Levelaufstieg beim ersten Betreten jeder neuen Ebene (nicht nach einer Falltür): eine von 10 Verbesserungen bis
   zum Maximum wählen; Dummheit, Weisheit und Udjat-Auge wirken; Bonus von Pfeilmacher, Söldner, Arkane Schriften,
   Natürliches Mana und Visionen. Noch nicht: Freie Magie beim Zirkel-Aufstieg
4. ✅ Monster und Nahkampf wie im Original: ein Monster pro 12 Felder (nicht in Eingangsnähe), 10 % schlafend/wachsam,
   Monster bewegen sich nicht, greifen aber nach jedem Zug des Spielers an, wenn sie neben ihm stehen;
   neue Monster tauchen außer Sicht auf (1 + Ebene/7 % pro Zug). Treffer, Kritische, Rüstung, Ausweichen,
   Monsterkunde, Startwaffe, Jäger/Kopfgeldjäger/Paladin/Götter-Boni. Tod → neuer Charakter auf Ebene 1. Lebt sonst
   niemand mehr (im Original endet dann das Spiel, `KillPlayer` all_dead), bekommt er eine neue Welt: neuer Seed,
   die Ebenen werden neu erzeugt, Monster, Gegenstände am Boden, Kreaturen und die Stabsuche beginnen von vorn. Sonst
   spielt er in der Welt der anderen weiter. Die Automap gilt nur für den eigenen Charakter (der neue sieht nicht,
   was der tote erkundet hatte).
   Fernkampf der Monster (in gerader Linie bis zu ihrer Reichweite, Wände halten ihn auf): Pfeile, Steine,
   Feuer-/Frost-/Giftatem, Blitze, Versteinern, Todesblick, Netze, Ansturm, und ihre Zauber (Feuerball, Frostball,
   Donnerkeil, Feuerlanze, Leben/Mana rauben, Diebstahl, Teleport zum Eingang, Bannen der Zauber, Heilung,
   Monster rufen); Zauberer zaubern auch im Nahkampf zur Hälfte. Das Geschoss fliegt sichtbar.
   Hinterhalte: nach 30 ruhigen Zügen steigt die Chance um 1 % pro Zug, dann taucht ein Hinterhalt-Monster
   neben dem Spieler auf (Gefahren spüren verhindert die Hälfte, das Lied der Einsamkeit hält den Zähler an);
   Monster mit „Verstärkung“ holen zu 60 % ein weiteres ihrer Art, wenn sie einen Schlag überleben.
   Noch nicht: Gegenzauber, Diebstahl im Nahkampf, Flucht, Hinterhalte an Grabsteinen (Schleichen, Krankheit,
   Riesen und Kampfstile kamen in späteren Etappen dazu)
5. ✅ Gegenstände & Inventar: 349 Gegenstände aus `init_items.pbi`, Rucksack (40 Plätze), Startausrüstung je
   Fertigkeit, Waffen und Rüstung wirken im Kampf (Behinderung, Gewicht, Parieren mit Schild), Fackeln/Lampen/Kerzen
   brennen ab (Start im Dunkeln wie im Original), Essen, Trinken, Kräuter, Horn, Schlüssel; Tränke und Pilze
   wirken pro Spiel zufällig und sind erst nach dem Probieren bekannt; Hunger, Durst und Gift pro Zug;
   Truhen- und Schatzinhalte aus den Original-Schatztabellen, Pilze in Sackgassen, Monster-Beute (Gold, Truhen, Gegenstände).
   (Schriftrollen, Bücher, Sonderboni, Abnutzung, Zauberstäbe und Werkzeuge: Etappen 23, 24 und 33)

6. ✅ Fallen wie im Original: ab Ebene 3 eine pro 30 freie Felder, unsichtbar bis entdeckt (Wahrnehmung, Fallenlehre,
   Gefahrenspüren), Ausweichen, Fallenkunde entschärft entdeckte Fallen. Speer-, Axt-, Pfeil- (mit Gift), Netz-, Alarm-
   (Hinterhalt), Manaentzug-, Falltür- und Runenfallen (Feuer, Eis, Giftwolken, Rückversetzung); Spinnennetze halten fest
   (Fackel brennt sie weg), Eisblöcke, Feuer und Giftwolken schaden; die Fluch-Rune verflucht
7. ✅ Räume und Händler wie im Original: ab Ebene 4 ein bis drei 8×8-Räume aus `pb/maps/rooms` (Fragezeichen, beim
   Hineinlaufen aufgedeckt, mit Bild und Text; Visionen zeigen sie vorher), mit ihren Monstern, Truhen, Fallen,
   Gegenständen und Händlern; Boss-Räume ziehen den Entdecker hinein, der Ausgang öffnet sich, wenn der Boss stirbt.
   Kleine Händler (je einer in Ebene 1–3, 4–6, 7–9, danach seltener), große Händler mit Waren je nach Aussehen;
   Kaufen/Verkaufen mit Originalpreisen (halber Wert beim Verkauf, Feilschen −25 %), Verlassen beendet den Zug.
   Noch nicht: Spieler, Altäre,
   Amboss und andere Sonderfelder in Räumen, Wassermonster, Knochenlauerer, der wandernde Händler (Fertigkeit Händler)
   Heilige Orte und Brunnen wie im Original (Leertaste): auf jeder Ebene ein Nexus (Pentagramm: Mana voll, beendet
   eigene Zauber, 3 Ladungen) und ein Sanktum (Leben voll, Akolyth auch Mana und Gift weg, Göttinnen +2 einmal pro
   Spieler, 3 Ladungen), ab Ebene 5 ein heiliger Altar (30 %, Segen des eigenen Gottes), ab Ebene 3 ein Brunnen
   (40 %, Wirkung je nach Wurf und Glück); Kräuter, Crysolite und Schriftrollen liegen herum.
   Noch nicht: Wirkung der Altar-Segen außer Heilung und Gold, Opfer der Gottlosen am Altar
8. ⏳ Magie wie im Original, Etappe 1: Zauberbuch (Taste Z bzw. Y), Zauber je nach Schule und Zirkel,
   Startchance 50 % (+5 % pro Zauber bis 100 %), Zauberei/Natürliche Magie/Rüstung wirken auf die Chance,
   Patzer (Schaden oder Chance −10 %) und besondere Erfolge (doppelte Wirkung), Manakosten (Alte Magie,
   Feuermagie gibt Mana zurück), Zauberkraft mit weicher Grenze (Blutmagie, Arkane Gabe), Grenzen pro Ebene,
   Dauer-Zauber mit Restdauer, Zielen in gerader Linie (Pfeiltasten oder Klick, Wände blockieren).
   Zauber bisher: Grundmagie (Mondlicht, Unsichtbares sehen, Heilung, Schutzschild, Arkaner Schlag, Fallen zeigen,
   Falle zerstören, Identifizieren, Vortex, Rune zerstören), Schadenszauber der Schulen (Funke, Feuerschlag,
   Drachenfeuer, Frostschlag, Blitzschlag, Wirbelwind) und Flächenzauber (Erdbeben, Flammenmeer, Sternenfeuer,
   Flutwelle, Prismatischer Strahl, Winde rufen), Lichtzauber (Magische Flamme, Sternenlicht, Polarlicht, Sonnenlicht),
   Linderung; Tränke mit Schild-, Licht- und Unsichtbares-sehen-Wirkung.
   Etappe 2: Schutzzauber (Feuer-/Eisschild, Giftschutz, Blitzschutz, Magieabwehr) und Stärkungen (Erdstärke,
   Glück, Macht, Hexenblick, Kraftschlag) wirken auf Resistenzen und Attribute (Charakterbogen zeigt den Bonus,
   Wahrnehmung auch auf die Sicht), Weißer Schutz (Schaden kostet Mana), Gift heilen, Wahre Heilung, Erfrischung,
   Feuerball (3×3), Flammenstoß, Inferno, Meteor (beliebiges Feld), Lebensentzug, Kosmischer Schlag, Austrocknung
   (Wasser wird Land); die passenden Tränke wirken genauso.
   Etappe 3: Bannzauber (Tiere, Untote, Geister, Pflanzen, Golems, Wassermonster; Bossmonster und Bann-Resistenz),
   Schlaf, Blindheit (halbe Trefferchance, kann nicht ausweichen, läuft ab), Furcht (greift nicht an, läuft ab) –
   auf der Karte als z, × und ! markiert; Totengold, Portal (Wand wird Boden), Feuer bannen, Magischer Apfel,
   Zukunftsblick (Raum beschreiben), Chaos (zufälliger Zauber des 1. Zirkels), Fallenalarm, Hilfreiche Winde
   (mehr Schritte), Tausend Klingen (Kritische Treffer), Brecher (Schläge durchdringen Rüstung).
   Etappe 4: Bardenlieder (gelingen immer, kosten nichts, klingen bis zum nächsten Lied): Reisen (+2 Schritte),
   Schlachten (+1 Angriff und Schaden), Hoffnung (weitere Sicht), Geistertanz (sieht Unsichtbares), Magie (Runenfallen
   lösen nicht aus), Schutz (−3 Schaden), Einsamkeit (keine Hinterhalte), Reichtum (1 Gold pro Zug), Leben (alle
   3 Züge 1 Leben, nicht für Vampire), Wiegenlied (Monster im Umkreis von 6 schlafen ein), Hymne des Todes (tötet
   Tiere und Menschen im Umkreis von 6); das Lied des Todes wirkt erst, wenn Untote aus Knochen auferstehen.
   Etappe 5: Hexenmeister-Zauber: herbeigezauberte Waffen (Schwert, Hammer, Speer, Axt, Dolch, Stab, Hellebarde,
   Rapier), Schild, Rüstung, Bogen und Köcher werden sofort angelegt und verschwinden nach ihrer Dauer (oder beim
   Hinlegen; Händler kaufen sie nicht), Präzision (Angriff), Konzentration (Geschick), Wahrer Schlag (trifft immer),
   Unverwundbarkeit (kein körperlicher Schaden), Geistesblitz. Zeitmagie: Eile (+20 % Ausweichen, ein zweiter Schlag),
   Chronoschild (holt den Schaden eines Zuges mit seiner Chance zurück), Teleport (beliebiges Feld bis 5 weit),
   Dimensionstausch (Platz mit einem Monster tauschen), Ausgleich (doppelt so viel Schaden, wie man selbst Leben
   verloren hat). Noch nicht: Verzauberungen der herbeigezauberten Waffen, Eile auf andere Spieler.
   Etappe 6: Elementarzauber: Steinhaut (Rüstung), Feueraura und Atem des Winters (schaden jedem Monster, das im
   Nahkampf zuschlägt; die Feueraura verbrennt Netze und schmilzt Eisblöcke, der Atem des Winters halbiert Feuerschaden),
   Seele des Feuers (Feuerzauber heilen 2), Fliegen (über Gruben und Netze), Windmeister (doppelte Grundgeschwindigkeit),
   Fallen entfernen (im großen Umkreis), Versteinern, Vakuum, Ewiger Winter (töten ein Monster, Eisblock bleibt),
   Wegblasen, Desintegration und Desintegrationsfeld (zerstören auch Wände, nicht die Außenmauer), Felsbrocken
   zerschlagen (Steine, Stahlkugeln oder ein Edelstein), Hurrikan (Windschaden im Quadrat).
   (Wasserwandeln, Wasser gefrieren, Regen, Lava zu Stein, Erde spüren und Schatz ausgraben sind inzwischen da.)
   (Federfall: Etappe 34, Stein zu Fleisch: Etappe 50.) Noch nicht: der Hurrikan wirbelt noch nichts durcheinander, Windmeister wirkt nur auf den Zaubernden.
   Etappe 7: Reagenzien: Zauber mit Opfer fragen im Zauberbuch nach dem Gegenstand (passender Typ, Mindestwert;
   herbeigezauberte Dinge zählen nicht, der Geldbeutel zahlt mit Gold); das Opfer verschwindet nur bei Erfolg.
   Armageddon (Feuer) und Pestilenz (Gift) über die ganze Ebene, Energie der Steine (volles Mana), Schwerter zu
   Pflugscharen (Waffe wird Essen, je wertvoller, desto besser), Seelenwanderung (Leben und Mana tauschen), Tod
   betrügen (schwarzer Edelstein wird Herzstein, der einmal vor dem Tod rettet), Wiedergeburt, Nexus (neuer Nexus mit
   zwei Ladungen), Genozid (eine Monsterart verschwindet von allen Ebenen und taucht nie wieder auf; nicht für
   Einzigartige, Bosse, Untote, Engel, Dämonen, Konstrukte).
   Etappe 8: Flüche (`init_curses.pbi`, 31 Stück) mit Bild und Restdauer neben den Verzauberungen und im Zauberbuch;
   Verfluchte leiden doppelt so lange, Günstlinge der Götter halb so lange. Quellen: Fluch-Rune, Brunnen, Fluchzauber
   der Monster, lähmende Schläge (Lähmung), zerbrochene Spiegel (Fortuna), schlechte Pilze (Schwäche, Lähmung).
   Wirkungen: Namenlos (keine Verbesserungen, sie warten), Tiamat (1 Schaden pro Zug), Hekate (Zauberkraft 1), Ares
   (Angriff 10 %), Lähmung (1 Schritt), Artemis (Geschick 1), Achilles (doppelter Schaden), Blindheit, Hephaistos
   (keine Rüstung), Seth (kein Nexus), Apophis (Gift bleibt), Dagda/Najaden (doppelter Hunger/Durst), Osiris (kein
   Sanktum), Leprechaun (kein Gold, kein Verkauf), Marduk (doppelt so viele Hinterhalte), Astarte (Truhen leer),
   Tanis (halbe Zauberdauer), Athene (Monster treffen zu 90 %), Morrigu (Fernkampf der Monster trifft besser), Huhn,
   Magneto (doppeltes Gewicht), Nosferatu (Händler fliehen), Fortuna (Glück −10), Vexx/Hex (kein Mana/Leben zurück),
   Schwäche (Stärke 1), Manabrand. Das Sanktum des Akolythen nimmt alle Flüche. Zauber: Fluch brechen, Andere
   heilen, Gift anderer heilen, Flüche anderer brechen (Ziel: ein Mitspieler in gerader Linie), Wiederbelebung (alle
   toten Mitspieler, mit halbem Höchstleben).
   (Hades, Poseidon, Gaia und die Krankheit kamen in den Etappen 13, 14, 24 und 32 dazu.)
   Etappe 9: Schwarze Magie: Verdorren (halbes Leben, bei 1 tot), Wort des Todes (bannt Menschen), Todeswolke (tötet
   im 3×3-Feld, was weniger als 3 × Zauberkraft Leben hat), Dunkles Mana (Knochen unter dem Zaubernden werden Mana),
   Vampirische Aura (ein Sieg in der Nähe heilt 1). Druidenmagie: Gift neutralisieren (Giftwolken um das Ziel
   verschwinden), Beruhigen (wachsame Monster ringsum werden ruhig), Regeneration (1 Leben pro Zug, nicht für
   Vampire). Hexerei: Schock (+10 Angriff, +1 Schaden je Punkt), Giftpfeil (vergiftete Monster verlieren jeden Zug
   1 + Gift/10 Leben, der Sieg zählt für den Zaubernden), Öffnen (verschlossene Türen außer verstärkten, blaue Truhen,
   Fallgitter), Wasser stehlen (Pflanzen verlieren Leben, man trinkt das Doppelte), Lebensbund (wer im Nahkampf trifft,
   erleidet denselben Schaden), Selbsthypnose (halber Hunger und Durst).
   Noch nicht: Monsterauge (Monsterkunde-Anzeige); die Beschwörungen kamen mit Etappe 27.
   Noch nicht: die übrigen Zauber der Schulen (Zeitstopp, Zeit zurückdrehen, Alternative Zeitlinie, Zeitriss,
   Ätherisch, Anker, Zeitraub, ...), Dschinn beschwören, Zauberweben,
   Meta-Magie, Beschwörungen, Verwandlungen
   Nachträge: Schriftrollen tragen einen Zauber (nach Häufigkeit gewürfelt, Stärke 5-14); beim Händler gekaufte
   Tränke, Pilze und Schriftrollen sind danach erkannt und werden zum vollen Wert verkauft (Schriftrolle:
   Zauberstufe × 2 + Stärke × 5), Identifizieren erkennt auch Schriftrollen. Rechts statt der kleinen Karte:
   Hunger- und Durstbalken, aktive Zauber und Flüche mit Restdauer. Fertigkeiten auf dem Charakterbogen werden
   per Klick erklärt. Kacheln: nur reines Schwarz ist durchsichtig (NPCs in der Taverne waren löchrig).
   Fallen: Speer, Axt und Pfeil fliegen aus der angrenzenden Wand auf den Spieler (test_for_wall,
   animate_projectile), Netz- und Alarmfalle erscheinen kurz auf dem Feld des Spielers.
   Etappe 10 – Schriftrollen und Freie Magie: Schriftrollen lesen (Rucksack „Lesen“; Zauber mit Ziel werden
   wie aus dem Zauberbuch gezielt) wirkt ihren Zauber ohne Mana, Schule oder Zirkel mit der eingebauten
   Zauberstufe der Rolle (5-14, in den Details angezeigt; das Original nahm praktisch immer die Zauberkraft des
   Lesers), immer ein einfacher Erfolg (kein Patzer, kein besonderer Erfolg, Verzauberungen aus Quelle -1);
   die Rolle ist verbraucht und ihre Sorte erkannt. Nicht für Analphabeten und „keine magischen Gegenstände“.
   Schriftrollenkunde: „Lernen“ (kein Zug) lehrt den Zauber einer Rolle bis zum eigenen Zirkel, ein Zauber je
   Zirkel. Freie Magie: bei der Erschaffung je Zirkel und bei jedem Zirkel-Aufstieg einen Zauber des Zirkels
   aus jeder Schule außer Bardenliedern wählen. So gelernte Zauber trainieren mit +1 statt +5 je Wirkung.
   Raumbilder füllen das Fenster; Schmiede und Teich zeigen ihr Bild aus dem Raumordner (im Original nie gezeigt,
   da map.txt es nicht nennt).
   Etappe 11 – Übersichtskarte und Erkundungszauber: Taste M zeigt, was man im eigenen Lichtradius gesehen hat (dazu die Felder,
   auf denen man stand, und die Wände daneben, auch im Dunkeln) in halber Kachelgröße
   (Pfeiltasten verschieben, Enter zentriert, M/Esc/Klick schließt; Spieler, Ebenenübergänge rot umrahmt).
   Sternensicht erkundet die ganze Ebene und zeigt Monster und Gegenstände, Erde spüren zeigt die Wände,
   Nexus/Sanktum finden zusätzlich deren Ort. Verschwinden (zufälliges freies Feld), Sternengeld (Gold ringsum),
   Regen (alle Feuer erlöschen, Rinnsale zum Trinken), Polarlicht (Monster im Umkreis erblinden), Exorzismus
   (Untote ringsum vergehen), Midas-Berührung (ein Gegenstand wird zu Gold), Wasser gefrieren, Lava zu Stein,
   Schatz ausgraben (aus der Ferne). Verzauberungen: Wahres Licht (Wände verdecken nichts), Fallen spüren
   (+50 % Fallensuche), Unsichtbarkeit (Monster verlieren dich zu 80 %, eigene Angriffe wie gegen blinde
   Monster; Angreifen oder Zaubern stört sie einen Zug lang), Wasserwandeln,
   Segen der Sterne (auch auf Stärke und Schritte).
   Rucksack: links der Abenteurer (body.png) mit den angelegten Gegenständen auf ihren Plätzen wie in
   DrawInventoryCharacter, Doppelklick legt ab. Monster, die ein Zauber tötet, verschwinden erst beim Einschlag.
   Schnellleiste (quickbar.pbi): zehn Felder unter den Meldungen; im Zauberbuch legt 1–0 den gewählten Zauber auf
   ein Feld (noch einmal: entfernt, jeder Zauber nur auf einem Feld), im Spiel zaubert die Ziffer oder ein Klick
   darauf; blass = gerade nicht zauberbar (Mana, Grenze pro Ebene). Die Belegung gehört zum Charakter.
   Noch nicht: Fertigkeiten und Gegenstände auf der Leiste, die zehn umschaltbaren Reihen (Umschalt+F1–F10).
   (Telekinese, Stein zu Fleisch: Etappe 50.) Noch nicht: die Kartenkunde-Modi der Karte,
   Ebenen wechseln auf der Karte.
9. ⏳ Fernkampf der Spieler (Etappe 12): Taste F zielt mit Bogen, Armbrust oder Schleuder (Cursor wie beim Zaubern,
   F/Enter/Klick schießt, gerade Linie bis 5 Felder), Taste V den Arkanen Schuss (1 Mana statt Munition, Zaubermacht
   auf Angriff und Schaden). Werte wie ranged_basic/ranged_weapon/ranged_ammunition/ranged_final: Angriff, Geschick,
   Bogenschießen, Scharfschütze, Präziser Schuss, Zielgenauigkeit, Rüstungsbehinderung, Fluch des Ares. Steine und
   Stahlkugeln nur mit der Schleuder, Pfeile nur mit Bögen; jeder Schuss kostet eine Munition (MESSAGE_0263, wenn sie
   ausgeht). Zen-Bogenschießen schießt ein zweites Mal, solange das Monster steht. Verzauberungen von Bogen und
   Munition: magisch (trifft Unverwundbare), Gift, Durchschlag, Feuer/Kälte/Blitz (halber Zusatzschaden), wahrer Schlag
   (Zielpfeile treffen immer), Explosion (3×3 Feuer), Eisstrahl; Dämonen-/Drachentöter. Monsterkunde, Kopfgeldjäger,
   Geisterjäger, Jäger und Paladin wie im Nahkampf; unsichtbare Monster verfehlt man zur Hälfte. Schießen macht
   Unsichtbare sichtbar. Fernkampfwerte im Charakterbogen, Bogen- und Munitionswerte im Rucksack.
   (Wurfwaffen und Schüsse ins Dunkle: Etappe 35.)
   Etappe 13 – Flüsse: ab Ebene 10 hat ein Viertel der Labyrinthe statt Räumen einen Fluss, ein Band von einem
   Drittel der Ebenenbreite quer über die ganze Ebene, auf der vom Ausgang abgewandten Seite (unter Ebene 100 in
   zwei von drei Fällen aus Lava). Ein Viertel der Monster sind dann Wassermonster; neun von zehn davon und jedes
   zehnte Flussfeld lauern unsichtbar unter Wasser und tauchen auf, wenn man hineinläuft. Landmonster entstehen nie
   im Wasser, Wassermonster nur dort; Hinterhalte kommen aus dem Wasser, wenn mehr Wasser als Land frei ist
   (Flieger überall). Wasser löscht den Durst (nicht bei Vampiren) und füllt Wasserschläuche; wer weder fliegt noch
   übers Wasser geht, steht halb im Wasser (nur die obere Hälfte der Figur ist zu sehen) und verliert ohne
   Schwimmen 1 Leben (Fluch des Poseidon: 2) und den Rest des Zuges. Lava verbrennt mit 3 (mit Hauch des Winters 5,
   sic), Fliegen schützt. Klick-Laufen meidet Lava und, ohne Schwimmen, Wasser.
   (Auf der Ebene eines Stabteils gibt es keinen Fluss, siehe Etappe 30.)
   Etappe 14 – Knochen: jedes Labyrinth hat Ebene + 1 Skelette und Knochenhaufen, ein Viertel davon sind
   Knochenlauerer (Skelette, Ghule, Untote Ritter, ...), die sich erheben, wenn man darauftritt – der Schritt und
   der Rest des Zuges sind verloren. Das Lied des Todes hält sie liegen, unter dem Fluch des Hades stehen alle
   Knochen auf (ohne Beute). Auf Fluss-Ebenen liegt jedes dritte Skelett im Wasser. In Räumen sind ein Viertel der
   Knochen Lauerer, Wasserfelder haben auf jedem zwölften ein Wassermonster (neun von zehn lauern); Truhen und Gold
   im Wasser lassen sich öffnen bzw. aufheben. Dunkles Mana und Gold des Toten wirken auf Skelette im Wasser.
   Etappe 15 – Verbündete Monster: Monster können Freunde werden (grünes ♥): Bezaubern (für immer, nicht wer immun ist
   oder widersteht), Ruf der Sirene (alle im Umkreis 12 + 8 × Kraft, ebenso viele Züge lang; nicht die Tauben),
   Mit Tieren sprechen (ein ruhiges Tier wird Freund und zeigt auf der Karte die Treppen, ein alarmiertes will nicht
   reden). Freunde greifen nicht an, schießen und zaubern nicht; läuft man in sie hinein, geht man vorbei
   (Abweichung: der Freund nimmt dafür das eigene Feld ein, Wassermonster nur im Wasser). Am Zugende greift jeder
   Freund ein benachbartes feindliches Monster an (Angriff − Abwehr, 10–90 %; Schaden 1..Stärke − 0..Rüstung, giftige
   Monster vergiften); getötete Monster lassen ihre Beute fallen. Alarmfallen und das Schlaflied lassen Freunde in Ruhe.
   (Beschwörungen: Etappe 27, Bestechen: Etappe 18.) Noch nicht: Wille der Peitsche (im Original ohne Wirkung).
   Etappe 16 – Gestaltwandel: Fledermaus- und Vogelgestalt (Schwarze Magie / Druiden, fliegen), Wolfs- (Druiden),
   Katzen- und Drachengestalt (Hexerei), auch als Tränke; immer nur eine Gestalt. Jede hat eigene Rüstung statt der
   getragenen (Fledermaus 0–4, Vogel 0–5, Katze/Wolf 1–6, Drache 3–12), feste Schritte (10, 14, 10, 10, 5; die
   Last zählt weiter), feste Sicht (8, 7, 6, 5, 4 statt des Lichts), Geschick und Stärke (+6/−8, +6/−8, +8/−4,
   +4/+2, −5/+20) und Höchstleben (ein Drittel, ein Drittel, die Hälfte, gleich, das Dreifache). Beim Verwandeln
   wird das Leben gedrittelt, halbiert oder vervierfacht, beim Zurückverwandeln umgekehrt. Die Figur wird als Tier
   aus `monsteranim.png` gezeichnet, das Huhn des Hühnerfluchs jetzt auch. Als Wolf, Fledermaus oder Katze werden
   Wölfe, Fledermäuse und Raubkatzen beim Hineinlaufen zu Freunden; die Katze trifft Ratten besser (+30, +3).
   Stärke und Geschick sind jetzt wie im Original weich begrenzt (`SoftLimit`: mindestens 1, über dem Maximum nur
   langsam mehr, als Drache 20 mehr). (Die Fledermausgestalt der Vampire kam mit Etappe 18.)
   Etappe 17 – Schleichen (Taste L; im Original S, das hier „nach unten“ ist): an und aus ohne Zug, nicht mit
   „Kann nicht schleichen“, kostet ein Drittel der Schritte, im Seitenpanel und im Charakterbogen angezeigt.
   Chance wie `PlayerGetSneakSkill`: mit Schleichen 25 % + 10 % je Geschick (höchstens 100 %), sonst 5 % je Geschick
   (höchstens 80 %); Fledermaus, Vogel und Katze 70 %, Drache und Huhn 0 %; + 5 % je Glück, Robe der Schatten +2,
   dunkler Gürtel +10, kleiner Ring + Stärke; − 5 % je Rüstungslast (nicht mit Rüstungsmeisterung). Gegen ein
   Monster (`PlayerDoSneak`): − 2 % je Monsterstufe, schlafend + 40 %, blind + 20 %; alarmierte bemerken einen
   immer. Läuft man schleichend in ein Monster, schleicht man vorbei und steht wie im Original auf seinem Feld;
   wird man bemerkt, wacht es auf bzw. wird alarmiert und der Zug ist vorbei. An Bossen kommt man nicht vorbei.
   Ruhige Monster übersehen einen Schleichenden auch beim Angreifen und Schießen („Das Monster bemerkt dich nicht!“).
   Etappe 18 – Fertigkeiten (Taste K, `ActivateSkill`): Heilkunde (volle Heilung) und Ley-Kontakt (volles Mana,
   beendet alle Verzauberungen) einmal pro Ebene und ohne Zug, Vampirismus (Fledermausgestalt, viermal pro Ebene),
   Mystische Attacke (bannender Schaden 3 + Ebene/3 + 0..2·Ebene/3 auf ein Monster in gerader Linie, kostet 1 Leben),
   Diplomatie (besticht ein Monster daneben – Mensch, Drache, Dämon, Engel, Untoter – für 3 × seine Stufe in Gold,
   2 × mit Feilschen; es wird für immer Freund), Diebstahl (einmal pro Mensch, der nicht alarmiert ist: Geschick × 8
   + Glück × 6 %, schlafend + 30, blind + 50, höchstens 90 %; Beute nach Stufe und Schatz-Merkmalen; erwischt wird
   er alarmiert). Der Nexus gibt jetzt beim Beenden einer Gestalt das Leben richtig zurück.
   (Klettern: Etappe 34.) Noch nicht: Giftkenntnis (im Original abgeschaltet). (Trunkener Meister: Etappe 49.)
   Etappe 19 – Kampftechniken (im Fenster K, ohne Zug) mit der Waffe, die sie brauchen (sonst gilt „normal“):
   offensiv (halber Angriff, Schaden + Angriff/5), defensiv (halber Angriff, Ausweichen gegen Schläge + Angriff/2),
   durchschlagender Hammer (halber Angriff, Rüstung zählt nicht), Aufspießen (Stangenwaffe: halber Angriff, doppelte
   Kritisch-Chance), Schwertwirbel (Langschwert: −25 % Schaden, halb so viele Fehlschläge), Stabverteidigung
   (Stangenwaffe: −25 % Schaden, weicht Schlägen zu 50 % aus), flinke Klinge (Kurzschwert: Angriff −20, nach einem
   Treffer ein zweiter Schlag), versteckter Dolch (tötet Schlafende, doppelter Schaden gegen nicht Alarmierte),
   Rundfeger (Stangenwaffe: Angriff −20, trifft alle ringsum), rücksichtsloser Angriff (Axt: doppelte Trefferchance,
   auch für die Monster im Nahkampf). Dazu die Fertigkeiten Rundschlag (trifft alle Monster ringsum, auch diagonal)
   und Flinke Attacke (ein zweiter Schlag); Eile gibt wie bisher einen weiteren.
   Etappe 20 – Zauberweben (im Zauberbuch: −/+ oder Ziffernblock 1–9, nur mit der Fertigkeit, ohne Zug): die Stufe
   1–9 vervielfacht bei den webbaren Zaubern Dauer, Schaden, Heilung und Reichweite wie in `check_spells.pbi`
   (Verzauberungen, Blitze, Flächenzauber, Heilen, Blenden, Furcht, Giftpfeil, Lebensentzug, Geistesblitz,
   Austrocknen, Regen, Exorzismus, Fallen zeigen/entfernen, Beruhigen, Ruf der Sirene, Wasser gefrieren, …; bei
   Steinhaut, Vampiraura, Chronoschild, Sternengeld, Lava zu Stein, Wegblasen und Hurrikan wird sie addiert) und
   kostet Stufe − 1 Mana mehr. Gegenstände zaubern immer mit Stufe 1. „Weben zurücksetzen“: aus, am Zugende oder
   nach Verwendung. Nebenbei behoben: Zauber mit Opfergabe kosteten kein Mana.
   Etappe 21 – Herstellen (im Fenster K, ein Zug): Alchemie braut aus einem Pilz einen zufälligen Trank oder mischt
   zwei Tränke verschiedener Wirkung (der Trank an Stelle (A + B) mod (n − 2) der Trankliste ohne die beiden;
   Heldentum und Göttlichkeit explodieren mit 2 Feuerschaden), Thaumaturgie macht aus einem Edelstein einen
   zufälligen Zauberstab, Arkane Schriften schreibt einen eigenen Zauber (Zirkel 1–15, keine Lieder) für
   Zirkel × 15 Gold und sein Mana auf eine Rolle (Zauberwurf; Stufe 1 + Zirkel/2 + 0..Zirkel/3, × Erfolg),
   Schmiedekunst und Pfeilmacher verzaubern eine noch nicht verzauberte Waffe bzw. Munition mit einem Edelstein
   (für Munition: Feueraura → explodierend, Licht → trifft immer, Frostaura → Eisstrahl). Verzauberungen stehen in
   der Beschreibung des Gegenstands.
   Etappe 22 – Verzauberte Nahkampfwaffen (`PlayerGetWeaponEnchants`, `PlayerDoMeleeAttack`, `DamageMonster`): magisch
   (trifft Unverwundbare; Zauberhandschuhe ohne Waffe auch), Drachen- und Dämonentöter (+70 Angriff, +7 Schaden),
   trifft immer, durchschlagend (Rüstung zählt nicht), Gift (+5..25), Feuer/Kälte/Blitz (die Hälfte des Schadens noch
   einmal als Elementschaden), explodierend (Feuer auf den 3×3 Feldern um das Monster, ein Drittel des
   Mindestschadens), Eisstrahl (bis 5 Felder in Schlagrichtung, nicht diagonal). Solange die Waffe in der Hand ist,
   wirken Feueraura, Frostaura, Vampiraura und „trifft immer“ wie die Zauber (in der Effektliste mit ∞), eine
   Lichtwaffe leuchtet wie eine Fackel (+12).
   Etappe 23 – Sonderboni getragener Gegenstände (`PlayerEquipItem`): Ringe, Amulette, Roben, Rüstungen, Helme,
   Handschuhe, Schilde, Gürtel, Stiefel geben Stärke, Zauberkraft, Leben, Mana, Wahrnehmung, Glück, Schritte,
   Schaden, Fernkampf-Angriff/-Schaden, Schleichen, Diebstahl und Resistenzen (viele nach ihrer Stärke), andere halten
   einen Zauber aufrecht, solange sie getragen werden (Tarnkappe: unsichtbar, durch Angriffe kurz unterbrochen;
   Stiefel: über Wasser gehen; Schild: Schutz vor Geschossen; blaues/gelbes Amulett: Glück/Schritte; Maske:
   Unsichtbares sehen; Gegenstände mit Dauerzauber, begrenzte zählen beim Tragen herunter). Der Besen lässt Hexen
   fliegen, das Buch der Zauberei gibt +1 Zauberkraft. Ohne Ringmeisterung nur ein Ring. Die Beschreibung im
   Rucksack nennt den Bonus; Leben- und Mana-Leiste zeigen das wirksame Maximum.
   Etappe 24 – Verschleiß (`DamagePlayerWeapons`, `DamagePlayerArmor`, `DamagePlayerItem`): nach jedem eigenen Treffer
   verliert jede Waffe in der Hand mit 25 % − Glück (mindestens 5 %) 1–3 Haltbarkeit, trifft ein Monster, verliert ein
   zufälliges Rüstungsteil ebenso viel; Waffen- bzw. Rüstungszerstörer (Bernsteingolem, Banshee) fünfmal so oft und
   2–6 bzw. 5–15, der Fluch der Gaia verdoppelt beides. Unter der Hälfte ist ein Gegenstand beschädigt (halbe Werte),
   bei 0 zerbricht er und wird abgelegt. Schmiedekunst repariert im Rucksack für ein Drittel des Wertverlusts in Gold
   (ein Zug), der Amboss in der Schmiede repariert alles (zerbricht danach zu 20 %).
   Etappe 25 – Patzer (`CheckFumble`): vor jedem Schlag 5 % − 0,25 % je Angriff − 0,1 % je Glück; nie für
   Waffengroßmeister, mit der Meisterschaft der Waffe in der Hand, waffenlos mit Waffenlosem Kampf, mit Schild und
   Rüstungsmeisterung zur Hälfte nicht. Dann statt des Schlags: Waffe beschädigt (10–20), Waffe fällt neben dich,
   du verletzt dich (1 + Waffenschaden), du kannst diesen Zug nicht ausweichen (Fluch der Athene, 1 Zug) oder die
   Monster schlagen noch einmal zu; der Zug ist vorbei.
   Etappe 26 – Lehrer (`lehrer`): steht man auf einem, zeigt die Leertaste sein Angebot – Glück, Angriff, Geschick,
   Stärke, Leben (+3), Schritte, Wahrnehmung, Mana (+3), Zauberkraft oder Zirkel (höchstens 15) um 1, für den
   aktuellen Wert × 30 Gold (Leben/Mana: Wert durch Zuwachs pro Stufe; Schritte × 5, Zirkel × 50), mit Feilschen ein
   Viertel billiger; Schneller Lerner bekommt 2 Punkte. Jeder Lehrer trainiert jeden Spieler nur einmal, nicht
   Ausgestoßene und Verfluchte des Nosferatu; Magie-Werte nicht ohne Magie. Abweichung: Abbrechen kostet keinen Zug.
   (Gefährten: Etappe 28.) Noch nicht: der hilfreiche Zauberer.
   Etappe 27 – Beschwörungen (`SummonCreature`): die Kreatur ist ein eigener Spieler in der Zugfolge direkt nach
   ihrem Beschwörer, den der Besitzer in ihrem Zug mit seinem Browser steuert (Ansicht, Werte, Zauberbuch der
   Kreatur). 16 Beschwörungen – Homunkulus, Vogel, Drache, Dschinn auf ein freies Feld; Skelett, Todesritter, Mumie
   auf Knochen (die verschwinden); Sternenfee, Tiger, Golem, Satyr, Feuer-/Wasserelementar, Dämon, Alte Fee auf
   einen Nexus; Engel auf ein Sanktum. Werte, Fertigkeiten, Zauber und Dauerwirkungen aus `init_creatures.pbi`
   (`tools/extract_creatures.py` → `server/data/creatures.json`): Erfolg × Zauberkraft gibt 20 % Leben, Mana und
   Schaden je Punkt und +1 auf Angriff, Geschick, Stärke, Schritte, Wahrnehmung, Glück, Zauberkraft je 2 Punkte;
   Beschwörer vererben übertragbare Fertigkeiten. Eine Kreatur pro Spieler (eine neue ersetzt sie), kein Hunger
   und Durst, eigenes Licht, Schaden mindestens ihr eigener; sie nimmt keine Treppen, folgt aber ihrem Beschwörer
   auf neue Ebenen, stirbt mit ihm und kann sich im Fenster K selbst entlassen. Spielstände sichern sie mit.
   Etappe 28 – Gefährten (`gefaehrte`): Lehrer-Felder mit Gefährten bieten auf der Leertaste einen Söldner an (20–400
   Gold, mit Feilschen ein Viertel billiger); er wird die Kreatur des Spielers, erscheint daneben, das Feld wird leer.
   Der Doppelgänger (Illusionsmagie, auf einem Nexus) sieht aus wie sein Beschwörer und hat dessen Leben, Geschick,
   Stärke, Schritte, Wahrnehmung und Glück. Zauber der Beschwörer-Schule: Kreatur verstärken 1–4 (immer nur einer;
   die eigene Kreatur bekommt die Stufe auf Angriff und Schaden, Stufe − 1 auf die Schritte), Kreatur heilen und
   Kreatur entgiften (nur auf Kreaturen), Runen entfernen (im Quadrat 2 × Erfolg × Kraft × Weben).
   Etappe 30 – Der Stab des letzten Bundes (das Spielziel): neun Teile; das nächste liegt auf Ebene 10–19, jedes
   weitere 10–19 Ebenen tiefer (`Game\NextStaffPiece`). Auf dieser Ebene steht statt eines zufälligen Raums der
   Stabteil-Raum (dort kein Fluss): Teil 1 und 4 liegen im Raum, die übrigen erscheinen, wenn ihr Boss stirbt
   (Goblinkönig, Großdämon, Spinnenkönigin, Feuerdämon, Herr der Untoten, Hydra, Großer Drache). Gefundene Teile
   gelten für die ganze Gruppe und stehen im Rucksack; mit allen neun lässt sich der Stab zusammensetzen – gewonnen
   (für alle, weiterspielen geht). Noch nicht: Highscore.
   Etappe 31 – Riesen: Großdämon (3×2), Hydra (4×3) und Großer Drache (4×4) belegen alle Felder ihres Körpers (das
   Feld oben links ist gespeichert, die übrigen verweisen darauf wie `mainmonster` im Original): wer an irgendein Feld
   läuft, greift an; Zauber treffen sie auf jedem Feld, Treffer auf den Körper aber jedes weitere Mal schwächer
   (geteilt durch 1 + bisherige Körpertreffer, `AlreadyDamaged`); sie schlagen pro Zug nur einmal zu
   (`BigMonsterList`), auch wenn mehrere Felder neben einem liegen. Gezeichnet über die ganze Größe, die Lebensleiste
   darunter; neue Monster, Hinterhalte und Spieler landen nicht auf ihnen.
   Etappe 32 – Krankheit (`krankheit`): ansteckende Monster übertragen sie mit ihren Treffern (20 % + Monsterstufe,
   Giftresistenz schützt; +1 Stärke für 1–31 Züge), ab Ebene 50 auch die Nagelgrube. Die Stärke der Krankheit geht
   von Geschick, Stärke, Angriff und Schritten ab; am Zugende 20 % Schaden (1..Stärke), 5 % Verschlimmerung, bis
   die Züge um sind. Heile Krankheit (weiße Magie) und das Sanktum für Akolythen heilen sie; angezeigt neben Hunger,
   Durst und Gift. Dazu sind veraltete „Noch nicht“-Vermerke dieser Liste aufgeräumt.
   Etappe 33 – Zauberstäbe und Werkzeuge (`ActivateItem`): ein Zauberstab wirkt seinen Zauber ohne Mana mit Stufe
   5 + Stärke × 3 (× 5 mit Thaumaturgie) und zerbricht danach zu 20/10/5 % (Stärke 1/2/3); nicht bei „Keine
   magischen Gegenstände“. Die Spitzhacke zerschlägt einen Felsbrocken (Steine, Stahlkugeln oder ein Smaragd) oder
   einen Eisblock daneben, die Schaufel gräbt einen entdeckten Schatz oder ein unmarkiertes Grab aus (auf oder neben
   dem eigenen Feld) – beide nutzen sich um 1–10 ab, außer mit Höhlenforscher bzw. Schatzjäger; nicht mit Pfoten.
   Wie im Original öffnet sich ein entdeckter Schatz nicht mehr durch Darauftreten, man braucht Schaufel oder
   „Schatz ausgraben“. Dietriche, Gefrorener Blitz und Fallenwerkzeug wirken Öffnen, Blitz und Falle zerstören
   (Stufe 1, Abnutzung). Die Angel fischt einmal pro Wasserfeld bis 2 Felder weit: (15 + Glück) %, mit Überleben
   doppelt, 95 % Fisch, sonst ein alter Stiefel. Der Kessel braut, das Buch der tausend Zauber schreibt einmal pro
   Ebene (Zähler in den Ebenendaten); das Kalligrafie-Set schreibt eine Schriftrolle aus dem Rucksack ab; Klee,
   Prisma, Schlafpulver und Kraftschild wirken ihren Zauber für eine Ladung. Das Seil führt durch einen Schacht
   hinab (das einfache bleibt dort). Zielen wie beim Zaubern.
   Etappe 34 – Minenschächte und Gräber: ab Ebene 3 bis zu zwei Schächte (unter Ebene 99 höchstens einer), jeder
   anstelle des Goldes nächst einem Zufallspunkt – ohne Gold in der Nähe keiner, daher seltener als einer pro Ebene.
   Hinab geht es mit dem Seil, der Fertigkeit Klettern (Fertigkeitenfenster K) oder dem Zauber Federfall; man kommt
   am Eingang der nächsten Ebene an. Zu 20 % liegt ein unmarkiertes Grab auf der Ebene (grüne Truhe mit magischem
   Schatz, Truhe oder Gold), das sich mit Schaufel oder „Schatz ausgraben“ öffnen lässt.
   Etappe 35 – Wurfwaffen und Schüsse ins Dunkle (`throw`, `Throwable`, `PlayerCheckRangedAttack`): Dolche, Äxte
   und Speere (keine herbeigezauberten) sowie Steine und Stahlkugeln lassen sich im Rucksack werfen – zielen auf ein
   Monster in gerader Linie. Wie ein Schuss, aber mit Wurfwaffen statt Bogenschießen (+2 Angriff und Schaden) und
   den Werten und Verzauberungen des geworfenen Gegenstands; ein Stein ist danach verbraucht, eine Waffe nutzt sich
   vielleicht ab und landet auf dem Feld des Monsters oder daneben (ohne Platz ist sie verloren). Niemand dort oder
   eine Wand dazwischen: nichts geschieht. Steht das Ziel nicht hell genug im Licht (Sichtstufe unter 2, auf dem
   Server aus Lichtradius und Wahrnehmung wie im Browser berechnet), geht jeder zweite Schuss oder Wurf als
   „Ungezielter Angriff in die Dunkelheit“ daneben – außer mit Zielgenauigkeit oder Seelensucher-Pfeilen.
   Etappe 37 – Geheimtüren (`sonderfeld`, `PlayerGetFindDoorSkill`): nach jedem Schritt werden die vier Nachbarfelder
   abgesucht; eine Geheimtür, deren Schwierigkeit (0–99) unter Wahrnehmung × 10 − Ebene liegt (Erde spüren +30 und
   bis 100 % statt 90 %, Unaufmerksame nie), wird zum offenen Türrahmen, eine Illusionswand sichtbar. Gott der
   Geheimnisse: (101 − Ebene) % Chance auf +1 maximales Leben, je 1 % ein magischer oder ungewöhnlicher Schatz
   (Ebene + 20) auf der Tür. Abenteuerpunkte. Erde spüren zeigt alle Mauern der Sicht, auch im Dunkeln und hinter
   Wänden. Charakterbogen: Chancen, Fallen und Geheimtüren zu finden.
   Etappe 38 – Monster-Eigenschaften (`KillMonster`, `SpawnExplosion`, `MonsterDoAttack`, `StealFromPlayer`,
   after_turn.pbi): Explodierende Monster (Feuerdämon, Magmaechse, Phönix …) verbrennen beim Tod die 3×3 Felder um
   sich mit ihrer Stärke als Feuerschaden – Spieler, Kreaturen und Monster darin, Kettenexplosionen inklusive; nicht
   nach Versteinern oder Ewigem Winter. Vermehrende Monster (Schleime, Mykoniden, Riesenameisen, Pestratten) teilen
   sich zu 5 % pro Zug auf ein freies Nachbarfeld, solange sie keine Angst haben; der Klon hat volles Leben und keine
   Beute. Lebt ein Anführer auf der Ebene (Rattenkönig, Cherub, Dämonenprinz), treffen Monster seines Typs oder
   Untertyps um 20 % öfter und 2 Punkte härter. Diebe stehlen im Nahkampf (auch beim Ansturm) bei jedem zweiten Treffer
   statt Schaden zu machen: Wahrnehmung × 3 % (Kopfgeldjäger +50, höchstens 90 %) verhindert es, sonst verschwindet
   ein nicht getragener Gegenstand (aus dem Wasserschlauch nur ein, zwei Schlucke). Abweichung: Anführer von Spinnen,
   Goblinoiden und Untoten rufen im Original Gefolge herbei – die Monsterdaten enthalten keine solchen Anführer, daher
   fehlt das.
10. ✅ Speichern und Laden (`save_games.pbi`): Esc öffnet zehn Speicherplätze pro Spiel mit Namen, Ebene, Zug und Datum;
   Umschalt+Q schnellspeichert auf Platz 10. Ein Spielstand ist ein Abbild des ganzen Spiels auf dem Server (alle
   Charaktere, Ebenen, Monster, Gegenstände, Zugfolge); Speichern braucht keinen Zug, Laden setzt das Spiel für alle
   Mitspieler zurück (wer später beigetreten ist, behält seinen Charakter). Der Todesbildschirm bietet ebenfalls
   „Spielstand laden“. Die Lobby listet alle Spiele, für die der Browser einen Schlüssel hat, zum Fortsetzen.
   Abweichung: kein Permadeath-Modus (das Spiel speichert ohnehin jeden Zug in der Datenbank).
11. ⏳ Weitere Biome, Weltkarte, Städte, Extended-Inhalte – Etappe 39, Sonderebenen (`GenerateLabyrinth`,
   `GetExitTileID`, `GenerateSpecialMonster`, `DisplaySpecialLevelText`, `TeleportPlayer`): ab Ebene 10 führt der
   Ausgang zu 20 % in eine Sonderebene (nicht, solange ein Stabteil fällig ist): Eishöhle, Diebesnest, Lavahöhle,
   Halle der Toten, Goblinbau, Halle der Illusionen, Wald, Spinnenhöhle oder Sumpf. Der Ausgang zeigt es an (eigener
   Teleporter, beim Diebesnest die Treppe); die Ebene darunter hat Boden, Wände und Musik ihres Typs (die
   Extended-Module aus `pb/music-extended`, ebenfalls mit `tools/convert_music.sh` umgewandelt), eigene Monster
   (Spinnen, Goblinoide, Untote …) und bei jeder Ankunft ihr Bild mit Text. Spinnenkönigin, Goblinkönig und Herr der
   Untoten warten mit einem Schatz im hinteren Viertel; Sumpf mit Pflanzen, Giftwolken und Tümpeln, Lavahöhle mit
   Lava und Feuer, Spinnennetze, Eisblöcke, Knochenhaufen und Gräber in der Halle der Toten; Räume nur im Labyrinth,
   keine Fallen in Sumpf, Wald, Spinnenhöhle, Eishöhle und Illusionshalle. Teleporter ab Ebene 4 in 60 % der Ebenen
   paarweise (in der Halle der Illusionen sehr viele): darauf treten schickt zum Partner, mit Teleportschild nur per
   Leertaste. Das gewöhnliche Labyrinth wechselt alle fünf Ebenen sein Aussehen (Wände, Boden; im Spiel fest).
   (Fallgatter, Nagelgruben, Durchgangssperren: Etappe 43; Nachschub nach Ebenentyp: Etappe 44.)
   Etappe 40 – Wüste und Archipel (`desert.pbi` GenerateDesert, `archpielgo.pbi` GenerateArchpielgo, `World\Outdoor`):
   Die Wüste ist offener Sand (vier Sorten) mit Palmen aus 2×2 Feldern, Kakteen, Skeletten (ein Viertel
   Knochenlauerer) und Wüstenmonstern (Geier, Riesenskorpion, Sandmann …); Ein- und Ausgang liegen in zwei Ecken,
   ist der Weg versperrt, entsteht die Wüste neu. Der Archipel ist ein Meer mit Inseln (60–80 % der 8×8-Zellen) voller
   Truhen, Steinhaufen, Gräber, Knochen, Büsche, Lagerfeuer, Gold, Hütten und Mimics; unter Wasser Truhen, Skelette und
   Gold; fünf Sechstel der Monster kommen aus dem Wasser (neun von zehn lauern unter der Oberfläche). Der Ausgang liegt
   mindestens eine halbe Ebene vom Eingang entfernt. Beide liegen unter freiem Himmel: Tageslicht (in der Statusleiste),
   die ganze Sicht ist hell, auch für Schüsse (außer für Kurzsichtige), und Vampire haben je 5 weniger Glück,
   Zauberkraft, Geschick, Schritte, Stärke, Angriff und Wahrnehmung. Musik: Anglo Zulu und Ancient Stories. Feuer und
   Lagerfeuer brennen jetzt beim Betreten und am Zugende mit 1 Schaden (nicht mit Hauch des Winters).
   Abweichung: ein Mimic steht als Monster auf der Insel (das Original schreibt seine Nummer als Kachel ins Feld).
   Etappe 41 – Dinge und Leute in den Räumen (`special_field.pbi` PlayerActivateTile und sonderfeld, `people.pbi`
   magic_lamp, wounded_hero, helpful_wizard, `pick_inventory.pbi` altar): Leertaste öffnet auf dem Feld einen Dialog
   (Ziffern wählen, Esc bricht ab). Die Wunderlampe auf dem Sockel: der Flaschengeist gewährt einen von acht Wünschen,
   gut mit (45 + Glück × 4) %, sonst schlägt er um – volles Leben und Mana (oder Fluch der Vexx), Gold (oder
   Golddrachen, Golems und Mimics), Erfahrung (oder Monster ringsum), die nächste Ebene (oder Falltüren), alle Feinde
   tot (oder alle untot), Unsterblichkeit für 40 Züge (oder Versteinerung), Freiheit für den Geist (die Lampe zum
   Behalten, oder Mauern und ein zorniger Dschinn), nichts; danach ist der Sockel leer. Der verwundete Held (ab
   Ebene 8 zu 5 % auf einer Ebene) wird mit einem Heiltrank, „Andere heilen“ (2 Mana) oder fünf Heilkräutern gerettet
   und schenkt einen Schatz. Der hilfreiche Zauberer (Zaubererraum) tötet alle Monster, zerstört alle Fallen, öffnet
   alle Türen und grünen Truhen oder heilt vollständig und verschwindet. Der Altar der Götter nimmt von Gläubigen eine
   Gabe im Wert von 7 Gold je Ebene (Begünstigte und Akolythen die Hälfte) für einen Stufenaufstieg. Obstbäume geben
   einmal mit (20 + Glück × 5) % einen Apfel; Labortische einen Trank und Bücherregale eine Schriftrolle, wenn man
   sie betritt (einmal; Fluch des Leprechaun: nichts); Grabsteine beim Betreten zu 30 % Untote, Gold oder einen
   Gegenstand; das Bierfass einen Schluck, der Schalter öffnet die Türen am Ausgang.
   Abweichungen: Den Altar der Götter bedient man mit der Leertaste statt beim Betreten; Betrunkenheit kam mit
   Etappe 49; die Ankertore des Zaubers fehlen.
   Etappe 42 – Ebenen-Modifikatoren (`levels.pbi` SetLevelMods/HasLevelMod, `event_screen.pbi` levelmodtext): ab
   Ebene 26 hat eine Ebene mit 1 + (Ebene − 25) × 40 / 75 % einen Modifikator, ab Ebene 100 bis zu drei. Magische
   Dunkelheit halbiert die Sicht; gefährliche Fallen: dreimal so viele, doppelter Schaden; Monster: doppelt so viele und
   10 % mehr Nachschub je Zug; kein Nexus, kein Sanktum; Hinterhalte doppelt so oft; giftiger Nebel, tödliche Hitze
   (Feuer) oder Kälte (Eis) auf jedem 1,7.- bis 5. freien Feld; alarmierte Monster (auch Lauerer, Hinterhalte und
   Nachschub); Illusionswände: jedes vierte freie Feld eine Geheimtür oder Illusionswand, keine Schächte, und jede
   Fallgrube führt zum Eingang zurück; Manaschwund (1 Mana je Zug); unzerstörbare Wände (Portal wirkt nicht);
   Teleportsperre (Teleport, Verschwinden, Dimensionstausch wirken nicht). Umgebungs-Modifikatoren schließen sich
   gegenseitig aus und kommen in Sonderebenen nicht vor. Bei jeder Ankunft zeigt eine Tafel die Modifikatoren der
   Ebene. Außerdem neu: Wasserrinnsale (Größe / 10 je Ebene, nicht bei Hitze, Kälte, in Lavahöhle und
   Illusionshalle), und ab Ebene 100 führen immer mehr Fallgruben zum Eingang statt tiefer.
   Korrektur: Nach dem Tod des einzigen Charakters spielte der neue in den alten, schon geplünderten Ebenen weiter
   (z. B. fehlte die mittlere grüne Truhe) und sah die Automap des Vorgängers – jetzt neue Welt und Karte je Charakter.
   Das Log beginnt mit dem Charakter (keine Meldungen des toten, auch nicht nach dem Neuladen) und nach dem Laden
   eines Spielstands neu (nichts aus der verworfenen Zeit). Beschworene Kreaturen:
   Die Ansicht wechselt erst zur Kreatur (und nach ihrem Zug zurück), wenn Zauberbild, Geschoss, Hüpfer und
   Schadensanzeige zu Ende gezeigt sind; so lange nimmt das Spiel keine Eingabe an.
   Beschworene Kreaturen laufen über Spielfiguren hinweg und Spieler über Kreaturen (im Original blockieren sich
   Figuren gar nicht); nur Spieler untereinander versperren sich den Weg.
   Stirbt eine Kreatur, kommt nicht der Todesbildschirm der Spieler (im Original beendet `KillPlayer` bei Kreaturen
   nur ihren Zug): eine graue Tafel über der Karte zeigt sie umgefallen mit „<Name> ist gestorben!“ und schließt
   sich nach 4 s (Klick schließt sofort); im Log steht der Name statt „Du bist tot!“. Beim Freigeben keine Tafel.
   Etappe 43 – Fallgatter, Nagelgruben, Durchgangssperren (`GenerateLabyrinth`, `PlaceDoor` im Sperr-Modus,
   `CheckMovement`, `special_field.pbi`, `traps.pbi`): ab Ebene 6 Größe / 10 offene Fallgatter (nicht im Sumpf); wer
   hindurchgeht, hinter dem fällt es herab. Ein geschlossenes hebt man mit Stärke × 4 % (Schlösser öffnen: immer;
   Pfoten: nie) – der Zug ist dann vorbei, man bleibt stehen; Fledermaus, Vogel und Ätherische kommen durch. Ab Ebene 8
   bis zu freie Felder / 20 Nagelgruben (von Anfang an sichtbar, nicht im Sumpf; Stiefel schützen). Im Labyrinth ab
   Ebene 4 Ebene / 4 Versuche zu 30 %: ein Seitengang (nicht der Hauptgang) wird durch Geheimtür, Felsbrocken oder
   verschlossene Tür gesperrt. Die Wegplanung per Klick geht nur gezielt an ein geschlossenes Fallgatter.
   Ebenentypen: Alle im Original erreichbaren sind damit da – die Höhlen sind dort abgeschaltet („they are broken“),
   das Gitter-Verlies (`GenerateGridDungeon`) wird nie aufgerufen, Weltkarte und Stadt gibt es nur mit einem
   Debug-Schalter.
   Etappe 44 – Nachschub nach Ebenentyp (`after_turn.pbi`, `GenerateSpecialMonster`): die Monster, die nach einem Zug
   auftauchen, sind die der Ebene – Spinnen in der Spinnenhöhle, Untote in der Halle der Toten, Wassermonster im
   Archipel usw. (bisher überall gewöhnliche). Dazu der Ruf der Anführer: lebt ein Spinnen-, Goblin- oder
   Untoten-Anführer auf der Ebene, kommt nach jedem Zug mit 50 % einer seiner Art dazu (das Original gibt dort
   versehentlich die Adresse der Ebene als Tiefe weiter; hier die Tiefe). Im Original hat allerdings keines dieser
   Monster das Merkmal „Anführer“ – auch nicht Spinnenkönigin, Goblinkönig und Herr der Untoten (Anführer sind nur
   Cherub, Dämonenprinz und Rattenkönig) –, der Ruf bleibt also dort wie hier ohne Wirkung; ein „Gefolge der Bosse“
   gibt es nicht.
   Gegenstände erklärt (`DisplayItemTooltip`, `DescribeItemSpell`, `GetEnchantmentDescription` in `inventory.pbi`):
   Rucksack und Händler zeigen unter dem Namen, was ein Gegenstand tut – die Verzauberungen von Waffen, Munition und
   Bögen mit den Texten des Originals („+7 gegen Dämonen“, „Feuerschaden“ …), bei erkannten Tränken, Pilzen,
   Schriftrollen und Zauberstäben den Zauber mit Beschreibung, Schule und Zirkel (sonst „Unbekannt“), beim Stab
   dazu sein Alter, bei Heilkräutern, Horn, Crysolit und Blut die Wirkung (mit Heilkunde, Zauberei, Vampirismus wie
   im Original) und den eigenen Beschreibungstext des Gegenstands mit Stärke („+3 Schleichen“), Ladungen oder
   Restdauer. Magische Gegenstände haben einen grünen Namen; angelegte zeigen die Erklärung als Hinweis an der Figur.
12. ⏳ Sound & Musik (Etappe 29): Musik pro Ebene wie im Original (zufällig nach Tiefe: Ballada, Greatness, Last Sun,
   Creature; im Menü Archons of Light) – die Tracker-Module aus `pb/music` sind mit `tools/convert_music.sh`
   (ffmpeg mit libopenmpt) nach `web/music/*.ogg` umgewandelt, denn Browser spielen keine Module. Geräusche aus
   `pb/sounds` zu den Meldungen: Treffer (zufälliger Schlag wie `Random(12)+1`), Fehlschlag, Ausweichen, Tod, Gold,
   Fund, Kauf, Trinken, Falle, Hinterhalt, Patzer, Reparatur, zerbrochene Ausrüstung, Training, Ertrinken, Schuss,
   Stufenaufstieg; Zauber klingen nach ihrer Schule (das Original hat je Zauber einen eigenen Klang). Taste T:
   Musik und Geräusche → nur Geräusche → aus (gespeichert). Ton erst nach der ersten Taste oder dem ersten Klick
   (Autoplay-Regeln der Browser).
13. ⏳ Konten/Highscores – Etappe 36, Punkte und Bestenliste (`ScoreEvent`, `PlayerGetHighScore`, `highscore.pbi`):
   10 Punkte je erstmals betretener Ebene (auch die erste), Kampfpunkte für getötete und umschlichene Monster
   (je 0,2; Kreaturen punkten für ihren Beschwörer), Abenteuerpunkte für entdeckte, ausgelöste, ausgewichene und
   entschärfte Fallen, gefundene und ausgegrabene Schätze, geöffnete und aufgeschlossene Türen und Truhen,
   geplünderte Truhen und erkundete Räume (1 Punkt). Punktestand = Ebenenpunkte + Gold/50 + Kampf- + Abenteuerpunkte
   (diese drei je höchstens so viel wie die Ebenenpunkte) + 100 je gefundenem Stabteil der Gruppe; im
   Charakterbogen, auf dem Todes- und dem Siegbildschirm. Stirbt ein Charakter oder wird der Stab zusammengesetzt,
   kommt er auf die Bestenliste (Tabelle `highscores`, Migration 013): ein Eintrag je Charakter und Spiel, ein
   besserer Stand ersetzt ihn. Die Liste (30 Plätze, alle oder nach Spielerzahl wie im Original) öffnet sich in
   der Lobby, auf dem Todes- und dem Siegbildschirm. Noch nicht: Punkte für bezauberte Monster und für das
   Graben mit dem Zauber, Todesursache und letzte Worte, Hochladen auf einen zentralen Server, Konten.
   Wer von einem Monster erschlagen wird, kommt jetzt ebenfalls auf die Liste (der Schlag markierte den Charakter
   schon als tot, der Eintrag fehlte bisher); ein wiederbelebter Charakter kann beim nächsten Tod erneut eingetragen
   werden. Ein ausverkaufter Händler bleibt wie im Original stehen, der Handelsbildschirm sagt jetzt „ausverkauft“.
14. ⏳ Handy und Tablet (Etappe 45, Bedienung per Touch; das Original kennt nur Maus und Tastatur): Auf Touchscreens
   (`pointer: coarse`, in den Einstellungen auch fest an oder aus, `?touch=1` zum Testen) stehen links ein
   Steuerkreuz mit ● (Leertaste) und rechts Knöpfe für Rucksack, Zaubern, Schießen, arkanen Schuss (nur wer ihn hat),
   Karte, Charakter, Fertigkeiten, Schleichen (leuchtet, wenn an), Zug beenden und Menü/Esc; im Hochformat stehen
   sie unter der Karte, auf dem Handy mit dem Tipp, das Gerät quer zu halten. Jeder Knopf schickt dieselbe Taste
   wie die Tastatur (`src/touch.js`), daher verhalten sich Karte, Zielen, Automap, Zauberbuch, Händler und Dialoge
   genau wie bei der Taste; ein gehaltener Pfeil läuft weiter. Langer Druck auf ein Feld zeigt seinen Namen (wie das
   Ruhen der Maus), Vorlagen und Fertigkeiten der Charaktererstellung erklären sich beim Antippen, Doppeltippen
   zoomt nicht.
   Etappe 46 – Fenster für kleine Bildschirme: Die Leisten kleben im Touch-Modus an den Bildschirmrändern (quer links
   und rechts, hochkant unten). Wo das Bild kleiner als 640×480 ist (Breite ≤ 700 oder Höhe ≤ 560 px), werden alle
   Fenster – Startseite, Einstellungen, Warteraum, Bestenliste, Charaktererstellung, Charakterbogen, Rucksack,
   Händler, Zauber, Fertigkeiten, Speichern, Stufenaufstieg, Raumbilder, Auswahl, Training, Sieg, Tod – zu Flächen,
   die den Platz zwischen bzw. über den Leisten füllen und scrollen; die Leisten bleiben bedienbar (Pfeile in Listen,
   Menü = Esc). Rucksack quer ohne die Figur (die Liste zeigt „angelegt“ und hat „Ablegen“), hochkant die Figur über
   der Liste; Händler mit kleineren Feldern, hochkant beide Raster übereinander; Startseite und
   Charaktererstellung hochkant einspaltig, die Erklärung der angetippten Fertigkeit über der Liste.
   Etappe 47 – als App: `manifest.webmanifest` (Vollbild, Icons aus dem Original-Icon `pb/laby.ico`, erzeugt mit
   `tools/make_icons.py`) – vom Startbildschirm gestartet läuft das Spiel ohne Browserleisten. Die Startseite hat
   „Als App installieren“, wo der Browser es anbietet (Chrome, Edge, Samsung Internet); auf iPhone und iPad erklärt
   der Knopf den Weg über „Teilen → Zum Home-Bildschirm“ (dort hat die App eine eigene Spieleliste). Im Browser
   schaltet „⛶ Vollbild“ in der Touch-Leiste die Browserleisten ab (nicht auf dem iPhone, Safari kann das für
   Seiten nicht). Kein Service Worker: der Client soll immer frisch vom Server kommen (Cache-Control: no-cache), und
   ohne Server geht das Spiel ohnehin nicht. nginx: `deploy/lostlabyrinth.nginx.conf` liefert `.webmanifest` mit
   dem richtigen Typ aus (bei schon eingerichteten Servern die Datei neu kopieren).
   Handy hochkant: eigenes Bildlayout (`Renderer.setPortrait`, 368×480 statt 640×480, schaltet beim Drehen um) –
   die Karte (11×11 Felder) so breit wie der Bildschirm, darunter Schnellleiste, links Leben/Mana/Schritte, rechts
   Hunger/Durst, Gold, Hunger- und Giftstufe und die Effekte als kleine Bilder mit Restdauer, dann die letzten drei
   Meldungen; wer am Zug ist und was ein langer Druck ansieht, stehen auf einem Streifen über der Karte. Die
   Touch-Leisten sind hochkant niedriger (vier Spalten), der Hinweis „Gerät quer halten“ ist entfallen.
   Etappe 48 – Animationen aus den Original-Grafiken: Funke, Feuerpfeil, Feuerball, Drachenfeuer, Frostpfeil,
   Giftpfeil, Arkaner Pfeil, Blenden und Blitz fliegen als ihr Bild aus `projektile.png` (die Geschosstypen aus
   `magic.pbi`; das Schlafpulver kam mit Etappe 50). Aus `animationen.png`: die Heilringe (Heilen, Schmerzen lindern, Wahre Heilung,
   Andere heilen, Kreatur heilen, Gift/Flüche anderer entfernen, heilende Monster), der dunkle Sog beim Lebensentzug (auch der der
   Monster, wie `sog()`; der Schaden erscheint danach) und der Wirbelsturm (die untere Reihe; das Original nahm die
   zweite). Rundschlag zeigt den Schwung aus `swing.png`, wenn mehr als ein Monster daneben steht (`movement.pbi`).
   Essen und Trinken haben ein eigenes Bild aus `fx.png` (Brot bzw. Tropfen; im Original nur `gulp.wav`), Heiltränke,
   Heilpilze, Heilkräuter, das Horn und Blut für Vampire danach die Heilringe; der Rucksack schließt sich dafür,
   damit man sieht, was passiert. Totengold zeigt den grünen Totenkopf aus `fx.png` über den Knochen
   (8 Bilder, zweimal, wie in `check_spells.pbi`).
   Wird eine Lichtquelle entzündet (Fackel, Laterne, Lichtzauber), wächst das Licht auf dem Spielfeld in 0,7 s vom
   alten zum neuen Radius; der Rucksack schließt sich dafür. Beim Laufen ändert sich das Licht wie bisher sofort.
   Charaktererstellung: Gibt es den Abenteurer schon (zweiter Klick auf „Abenteuer starten“, zweiter Tab), geht
   das Spiel einfach mit ihm weiter statt mit der Meldung „Charakter existiert schon“; der Knopf ist gesperrt,
   solange die Anfrage läuft.
   Teleporter (`TeleportPlayer` in `magic.pbi`, `Sternchen` in `procs_graphics.pbi`): grüne Sterne aus `stars.png`
   funkeln auf dem alten Teleporter – die Ansicht bleibt so lange dort –, dann auf dem Ziel. Das Original nimmt
   dabei Pixel- statt Bildschritte (`f + stern*5`) und zeigt so halbe Sterne; hier die ganzen.
   Brunnen (`FIELD_POND`, `PlayerCheckSpecialField` in `special_field.pbi`): Leertaste darauf löscht den Durst ganz
   (nicht bei Vampiren), füllt alle Wasserschläuche und beendet den Zug; mit Trink-Animation und `fillup.ogg`.
   Charaktererstellung: „Hauptmenü“ (oder Esc) führt zur Startseite; das Spiel bleibt und steht dort unter
   „Spiel fortsetzen“ (ohne Charakter), von wo es wieder zur Fertigkeitenauswahl geht.
   Spielende (`KillPlayer`, all_dead): Stirbt der letzte Charakter (im Einzelspieler der eine, im Mehrspieler
   wenn alle tot sind; Kreaturen zählen nicht) und hat das Spiel keine Spielstände, wird es gelöscht – mit Ebenen,
   Monstern, Gegenständen und Meldungen; die Bestenliste bleibt. Der Todesbildschirm zeigt dann nur noch Punkte,
   Bestenliste und Hauptmenü, das Spiel verschwindet aus „Spiel fortsetzen“. Gibt es Spielstände, bleibt das Spiel,
   damit man einen laden kann (oder neu anfangen: der neue Charakter bekommt eine neue Welt).
   Fallen im Flug (`PlayerTriggerTrap`, `#TILE_FLYOVER`): Fallgrube und Nagelgrube werden jetzt auch in Vogel- und
   Fledermausform überflogen (bisher nur mit dem Zauber Fliegen); alle anderen Fallen lösen weiter aus.
   Etappe 49 – Betrunkenheit und Trunkener Meister (`betrunken` in `itemtest.pbi`, `special_field.pbi`,
   `attributes.pbi`, `movement.pbi`, `after_turn.pbi`): Alkohol macht für a1/2 + 0..a1/2 Züge betrunken (Bier 7–14,
   Weinbrand 15–30), das Bierfass je nach Stärke (2 × 35 − Stärke × 5 %, 10–90 %) für 1–36 Züge; jeder Zug macht
   einen Zug nüchterner. Betrunken: Angriff −2 (Nahkampf, Fernkampf, Patzer), Wahrnehmung −2 (auch die Sicht),
   Ausweichen −20, Zauberchance −50, Schleichen −50, und 30 % der Schritte gehen in eine zufällige Richtung – auch in
   ein Monster – oder auf der Stelle verloren („Alkohol bringt … vom Kurs ab“). Der Trunkene Meister bekommt
   Angriff +5, Ausweichen +50, Zauberchance nur −20, behält seine Wahrnehmung, torkelt nur in 5 % der Schritte, und
   jedes Getränk heilt ihn um 1–6. Er braut (Fenster K, ein Zug): Trauben und Kirschen zu Wein, Brot zu Bier, Honig
   zu Met, Äpfel und Birnen zu Cider. Im Original bietet die Fertigkeit dafür nur Getränke an, die sich nicht brauen
   lassen – es geht also nie –, und Honig ergäbe Honig; hier, was gemeint war. „Betrunken“ steht mit den Zügen in
   der Effektliste. PlayerGetAttack ist wie im Original mindestens 1 (bisher konnte der Angriff im Tageslicht oder
   mit Flüchen darunter fallen).
   Etappe 50 – die fehlenden Einzelzauber (`check_spells.pbi`, `monster.pbi`, `attributes.pbi`):
   Schlafpulver (der Gegenstand der Schleicher: fliegt als Bild aus `projektile.png`, schläfert ohne Zauberwurf und
   ohne Widerstand ein, nicht die Schlaflosen und nicht die Endgegner), Albtraum (tötet nur ein schlafendes Monster,
   ein waches ist kein Ziel), Schwarm (Insekten umschwirren das Monster Erfolg × Macht × Zauberweben Züge, höchstens
   99; es verteidigt sich nur halb so gut, `#MONSTERSTATUS_SCHWARM`; die Insekten aus `fx.png` summen über ihm),
   Kröte (ein lebendes Monster mit höchstens Macht × 10 Leben wird zur Kröte; nicht Geister, Konstrukte, Untote und
   Pflanzen; die grüne Wolke aus `animationen.png`), Telekinese (Gold, eine Truhe – auch unter Wasser – oder ein
   Gegenstand am Boden in Sicht kommt zum Zaubernden, der an seinem Platz bleibt), Stein zu Fleisch (ein versteinerter
   Gefährte lebt wieder, mit dem Leben, das er beim Versteinern hatte; Statuen sind auf der Karte grau und lassen sich
   anvisieren) und Besen erschaffen (ein Hexenbesen im Rucksack). Die Sterne von Stein zu Fleisch (orange), Schwarm
   und Besen (türkis) sind die farbigen Reihen von `stars.png`. Die Sicht zog die Trunkenheit doppelt ab (der
   Server rechnet sie schon in die Wahrnehmung ein); behoben.
   Noch nicht: Monsterauge, Meta-Magie, die Zeitzauber, Gegenzauber, Tunnel, Wille der Peitsche.
   Etappe 51 – die Bedienoberfläche in der gewählten Sprache: Der Sprachumschalter (Flaggen der Startseite,
   Einstellungen) wechselte bisher nur die Texte der Original-Sprachdateien; Startseite, Warteraum, Einstellungen,
   Charaktererstellung, Seitenleiste, Rucksack, Händler, Zauberbuch, Fertigkeiten, Charakterbogen, Speichern/Laden,
   Bestenliste, Tod und Sieg, Touch-Leisten, Hilfezeile und die Fehlermeldungen des Servers blieben deutsch. Jetzt
   kommen sie über `src/ui.js` (siehe oben): Englisch vollständig, die anderen acht Sprachen mit den Wörtern des
   Originals, wo es sie gibt, sonst Englisch. Auch die wenigen deutschen Meldungen des Servers im Protokoll
   („Tipp: Taste I …“, „Du entdeckst eine Falle“, …) sind übersetzt; Zahlen (Gewicht in kg) im Format der Sprache.
   Die Fehlermeldungen tragen ihre Werte getrennt (`GameError` mit `{name}`-Platzhaltern, die Antwort hat `text`
   und `args`). Nachtrag: alle acht übrigen Sprachen haben eigene Tabellen (`src/lang/*.json`: Französisch,
   Spanisch, Norwegisch, Polnisch, Ungarisch, Russisch, Chinesisch, Japanisch; die Fertigkeitsnamen wie in den
   Sprachdateien des Originals), vorher zeigten sie fast alles englisch. Lange Wörter in der Seitenleiste werden auf
   die Breite gestaucht. Die Platzhalter P/Q der getragenen Gegenstände ersetzen nur noch das eigene Wort (vorher
   wurde auch das P in „Perception“ zur Zahl). Die Übersetzungen sind maschinell; ein Muttersprachler sollte gegenlesen.
   Fehlerbehebungen nach Spielberichten: Ein Vampir, der auf einem Rinnsal die Leertaste drückte, bekam einen
   Serverfehler (statt dass nichts geschieht wie in `special_field.pbi`). Unaufmerksame sehen keine Pilze mehr am
   Boden (`draw_item`, „Pilze nicht mit Unaufmerksam“); bisher waren sie zu sehen, ließen sich aber nicht aufheben.
   Ein Teleporter wich vor der eigenen Kreatur auf dem Zielfeld aus, obwohl Spieler und Kreaturen sich Felder teilen;
   jetzt landet man darauf. Steht ein Monster auf dem Ziel (Teleporter verbieten Monstern das Feld auch im Original
   nicht), landet man weiter daneben – das Original setzte den Spieler auf das Monster. Die Karte (Taste M) zeigte
   Kreaturen und Verwandelte als Abenteurer statt mit ihrem Bild aus `monsteranim.png` wie im Spielfeld.
   Bestenliste mit Einzelansicht (`show_detail` in `highscore.pbi`): Ein Klick auf einen Eintrag zeigt Figur, Name,
   Stufe, Tiefe, Gold, getötete Monster, Punkte, die Werte (Angriff bis Zirkel), die Stabteile und die Fertigkeiten in
   der Farbe ihrer Gruppe; Esc, Enter oder Leertaste führen zurück zur Liste. Rundenzahl und Todesgrund zeigt das
   Original auch; die Web-Version speichert sie (noch) nicht. Die Tasten der Bestenliste wirken jetzt auch in der
   Lobby (vorher nur im laufenden Spiel).
   Crysolith ließ sich nicht benutzen (der Rucksack bot keinen Knopf an, der Server kannte ihn nicht). Jetzt wie in
   `itemtest.pbi`: 1–6 Mana zurück, mit Zauberei 2–12, höchstens bis zum Maximum; er wird verbraucht und beendet den
   Zug; mit „Keine Verbrauchsgüter“ geht es nicht.
   Schaden durch Hunger, Durst, Gift und Krankheit erscheint jetzt wie ein Treffer als Fleck mit der Zahl über dem
   Charakter. Die Flecken haben die Farbe ihrer Schadensart wie in `DisplayDamage` (`procs_graphics.pbi`, Bilder aus
   `projektile.png`): Hunger und Durst türkis mit schwarzer Zahl (wahrer Schaden), Gift und Krankheit grün, Feuer rot,
   Kälte dunkelblau, Blitz gelb, Magie violett, Hiebe grau. Das gilt auch für Zauberschaden an Monstern, Fernangriffe
   der Monster und Fallen; mehrere Flecken auf einem Feld kommen nacheinander.
