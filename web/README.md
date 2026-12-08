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
  berechnet die Sichtlinie und zeichnet. Die Automap liegt im `localStorage`.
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

### Datenbank-Änderungen (Migrationen)

Der Spiel-Benutzer `lostlaby` darf absichtlich keine Tabellen ändern. Neue Dateien in `server/migrations/`
einmalig als Admin ausführen (phpMyAdmin → Datenbank `lostlaby` → SQL), in Nummernreihenfolge:

| Datei | Inhalt |
|---|---|
| `002_character.sql` | Spalte `players.character_data` (Fertigkeiten + Werte als JSON) |
| `003_monsters.sql` | Tabelle `monsters`, `events.arg` länger (255) |

Neue Installationen brauchen nur `schema.sql`, das ist immer auf dem neuesten Stand.

- Steuerung: Pfeiltasten/WASD/Numpad, Mausklick = hinlaufen, Leertaste/Enter = Feld benutzen,
  in ein Monster laufen (oder es anklicken) = angreifen
- `?lang=english` – andere Sprache (alle Original-Sprachdateien werden direkt aus `pb/languages/` geladen)

## Tests

```bash
php web/server/tests/generator_test.php                                  # Generator, ohne Datenbank
php web/server/tests/character_test.php                                  # Fertigkeiten-Regeln + Startwerte, ohne Datenbank
php web/server/tests/combat_test.php                                     # Monster-Daten, Spawnen, Kampfformeln, ohne Datenbank
LOSTLABY_CONFIG=/pfad/test-config.php php web/server/tests/game_test.php # Spielablauf, braucht eine TEST-Datenbank
```
Browser: <http://127.0.0.1:8765/web/tests/test.html> (Sichtlinie, Sprachdateien, Fertigkeiten-Regeln).

## Aufbau

| Datei | Original | Inhalt |
|---|---|---|
| `server/api.php` | – | JSON-API: create, join, state, move, activate |
| `server/lib/game.php` | `movement.pbi`, `special_field.pbi` | Zugreihenfolge, Bewegung, Türen, Gold, Truhen, Treppen |
| `server/lib/labyrinth.php` | `levelgeneration/labyrinth.pbi` | Maze-Generator, Türen, Gangende-Features |
| `server/lib/level.php` | `structures.pbi` (World), `tiles.pbi` | Leveldaten, Packen als BLOB, gefilterte Client-Sicht |
| `server/lib/astar.php`, `src/astar.js` | `astar.pbi` | Wegfindung (Server: Generator, Browser: Klick-Laufen) |
| `server/lib/character.php` | `skills.pbi`, `advance.pbi`, `laby.pb` (SpawnPlayer) | Fertigkeiten prüfen, Startwerte + Startwaffe berechnen |
| `server/lib/monsters.php` | `load_monsters.pbi`, `monster_random.pbi`, `levels.pbi` | Monsterprofile, Zufallsmonster nach Ebene, Spawnen |
| `server/lib/combat.php` | `combat.pbi`, `attributes.pbi` | Nahkampf in beide Richtungen, Tod, Monsterkunde, Gold-Beute |
| `server/schema.sql` | – | Tabellen `games`, `players`, `levels`, `events`, `monsters` |
| `src/charcreate.js`, `src/skills.js` | `skills.pbi`, `playing_piece.pbi` | Charaktererstellung: Spielfigur, Vorlagen, Fertigkeiten |
| `src/sheet.js` | – | Charakterbogen (Taste C) |
| `src/game.js` | – | Spielzustand im Browser, Abfrage, Aktionen |
| `src/los.js` | `los.pbi`, `procs_graphics.pbi` | Sichtlinien-Tabelle, Lichtradius |
| `src/render.js` | `procs_graphics.pbi` | Zeichnen |
| `src/i18n.js` | `languages/*/language.txt` | Original-Sprachdateien |
| `src/data/fields.js`, `server/data/fields.json` | `constants.pbi`, `init_fields.pbi` | **generiert**: Tile-IDs und -Eigenschaften |
| `src/data/skills.js`, `server/data/skills.json` | `constants.pbi`, `init_skills.pbi`, `skills.pbi` | **generiert**: 171 Fertigkeiten, Ausschlüsse, 9 Klassenvorlagen |
| `src/data/monsters.js`, `server/data/monsters.json` | `monsters*/*/monsterdata.txt` | **generiert**: 275 Monster (Bilder werden direkt aus `pb/` geladen) |

Daten neu erzeugen, wenn sich die PureBasic-Quellen ändern:

```bash
python3 web/tools/extract_fields.py
python3 web/tools/extract_skills.py
python3 web/tools/extract_monsters.py
```

Meldungen speichert der Server als Sprachschlüssel (`MESSAGE_0006+#+MESSAGE_0008`, `#` = Wert),
übersetzt wird im Browser – so sieht jeder Spieler sie in seiner Sprache. Texte mit Platzhaltern
(`MESSAGE_hit` = "#a trifft #b: #d") bekommen ihre Werte als JSON (`{"a":"Alice","b":"@monsters/goblin/"}`,
`@` = selbst ein Sprachschlüssel).

## Fahrplan

1. ✅ Labyrinth-Generator, Rendering, Bewegung, Sicht, Automap, Treppen, Gold, Türen
2. ✅ Server (PHP + MySQL), Lobby mit Spiel-Code, rundenbasierter Mehrspieler
3. ✅ Charakter wie im Original: Spielfigur, 14 Fertigkeitspunkte, Ausschlüsse, Klassenvorlagen, Startwerte, Charakterbogen
   (Fertigkeiten wirken bisher nur auf Startwerte und Sicht; Startausrüstung kommt mit den Gegenständen)
4. ✅ Monster und Nahkampf wie im Original: ein Monster pro 12 Felder (nicht in Eingangsnähe), 10 % schlafend/wachsam,
   Monster bewegen sich nicht, greifen aber nach jedem Zug des Spielers an, wenn sie neben ihm stehen;
   neue Monster tauchen außer Sicht auf (1 + Ebene/7 % pro Zug). Treffer, Kritische, Rüstung, Ausweichen,
   Monsterkunde, Startwaffe, Jäger/Kopfgeldjäger/Paladin/Götter-Boni. Tod → neuer Charakter auf Ebene 1.
   Noch nicht: Fernkampf und Zauber der Monster, Gift/Krankheit/Lähmung, Diebstahl, große Monster (2×2),
   Flucht, Hinterhalte, Kampfstile, Schleichen; Gegenstands-Beute kommt mit den Gegenständen
5. Gegenstände & Inventar (`init_items.pbi`), Truheninhalte (bisher Gold als Platzhalter), Händler
6. Magie, Fernkampf, Fallen, Flüsse, Räume (`maps/rooms`)
7. Weitere Biome, Weltkarte, Städte, Extended-Inhalte
8. Konten/Highscores, Sound & Musik
