; Lost Labyrinth
; Main file
; Version: 4.9.1
;   (c) 2004 - 2026  Markus Doebele
; Changelog:
;   17.01.2004 Markus Doebele  Skills auswaehlen begonnen (12 h!)
;   19.01.2004 Markus Doebele  Skills Menue erweitert (8 h)
;   21.01.2004 Markus Doebele  Sound hinzugefuegt (1 h)
;   23.01.2004 Markus Doebele  Hauptschirm erweitert, Highscores, Credits (10 h)
;   24.01.2004 Markus Doebele  Aufsteigen und Hilfescreen (8 h)
;   25.01.2004 Markus Doebele  Inventar angefangen (1 h)
;   27.01.2004 Markus Doebele  Inventar erweitert (4 h)
;   28.01.2004 Markus Doebele  Spellmenue angefangen, plus Animationen (4 h)
;   29.01.2004 Markus Doebele  Inventar erweitert, Laby generieren (8 h)
;   30.01.2004 Markus Doebele  Monster/Skelette/Fallen etc setzen, Kampf (4 h)
;   31.01.2004 Markus Doebele  Kampf erweitert (6 h)
;   01.02.2004 Markus Doebele  Highscore (4 h)
;   02.02.2004 Markus Doebele  Verhungern, Verdursten, Fallen (4 h)
;   03.02.2004 Markus Doebele  Skills, Nexus, Zauber (7 h)
;   04.02.2004 Markus Doebele  Zaubern erweitert, L.O.S. (3 h)
;   05.02.2004 Markus Doebele  Zaubern erweitert, Wirbelwind (3 h)
;   06.02.2004 Markus Doebele  11 Raeume (11 h)
;   07.02.2004 Markus Doebele  Wiedergaenger, Critical Hits, Fallen (4 h)
;   08.02.2004 Markus Doebele  12 Zauber, Optionen, Hinterhalte (5 h)
;   09.02.2004 Markus Doebele  Alle Monster, Lichtdauer, 2 Zauber (5 h)
;   10.02.2004 Markus Doebele  Waffen, Ruestungen (3 h)
;   11.02.2004 Markus Doebele  Druiden-, Schwarze-, Feuer- und Erdmagie (4 h)
;   12.02.2004 Markus Doebele  Wasser-, Sternen, Bardenmagie (4 h)
;   13.02.2004 Markus Doebele  Luftmagie (1 h)
;   14.02.2004 Markus Doebele  Fehler behoben (1 h)
;   15.02.2004 Markus Doebele  Monster Fernkampf (2 h)
;   16.02.2004 Markus Doebele  Fernkampf erweitert (3 h)
;   17.02.2004 Markus Doebele  Flueche (4 h)
;   18.02.2004 Markus Doebele  Runenfallen (2 h)
;   19.02.2004 Markus Doebele  Windows Version (4 h)
;   20.02.2004 Markus Doebele  Windows Version (1 h)
;   22.02.2004 Markus Doebele  Maennchen auswaehlen, Illusionsmagie (2 h)
;   23.02.2004 Markus Doebele  Characterinfo, Hohe Magie, Fluss, Brunnen, Teleport (4 h)
;   24.02.2004 Markus Doebele  Hexerei, Schleichen, Bogenschiessen, Warlock (3 h)
;   25.02.2004 Markus Doebele  9 neue Zauber, aktive Zauber neu (5 h)
;   26.02.2004 Markus Doebele  3 neue Zauber (1 h)
;   28.02.2004 Markus Doebele  8 neue Zauber (3 h)
;   29.02.2004 Markus Doebele  5 neue zauber, Schriftrollen (3 h)
;   01.03.2004 Markus Doebele  Traenke, Code cleanup (5 h)
;   02.03.2004 Markus Doebele  Bugfixing (2 h)
;   03.03.2004 Markus Doebele  Verborgene Schaetze, Altar, 5 mag. Gegenstaende (5 h)
;   06.03.2004 Markus Doebele  Bugfixing, Zauberstaebe, Medusahaupt (3 h)
;   07.03.2004 Markus Doebele  Monstereigenschaften (1 h)
;   08.03.2004 Markus Doebele  Laufen mit Maus (1 h)
;   09.03.2004 Markus Doebele  Bugfixing, Windows Version (4 h)
;   10.03.2004 Markus Doebele  Bugfixing, Ablegen (1 h)
;   11.03.2004 Markus Doebele  Maussteuerung, Feuerdaemon, Verstaerkung (5 h)
;   12.03.2004 Markus Doebele  Zweihaender (1 h)
;   14.03.2004 Markus Doebele  Behinderung durch Ruestung (1 h)
;   16.03.2004 Markus Doebele  Geheimtueren entdecken, Diebstahl, Skills, Pilze (6 h)
;   23.03.2004 Markus Doebele  Bugfixes (1 h)
;   24.03.2004 Markus Doebele  Buttonfunktionen anzeigen (2 h)
;   25.03.2004 Markus Doebele  Buttonfunktionen fertig (1 h)
;   04.04.2004 Markus Doebele  Bugfixing (1 h)
;   14.04.2004 Markus Doebele  Bugfixing, Optionen mit Maus (1 h)
;   15.04.2004 Markus Doebele  Multiplayer (3 h)
;   27.04.2004 Markus Doebele  Multiplayer (1 h)
;   28.04.2004 Markus Doebele  Multiplayer (1 h)
;   14.05.2004 Markus Doebele  Multiplayer (3 h)
;   15.05.2004 Markus Doebele  Multiplayer (1 h)
;   16.05.2004 Markus Doebele  Zauber auf Tasten, sprachenfile (3 h)
;   19.05.2004 Markus Doebele  sprachennfile, Multiplayer (4 h)
;   23.05.2004 Markus Doebele  Bugfixing (1 h)
;   24.05.2004 Markus Doebele  Online Highscore (1 h)
;   08.08.2005 Markus Doebele  Spanische Version, Neuer Compiler (5 h)
;   09.08.2005 Markus Doebele  Spanische Version (8 h)
;   10.08.2005 Markus Doebele  Bugfixes (2 h)
;   11.08.2005 Markus Doebele  Sonderlevel (10 h)
;   12.08.2005 Markus Doebele  6 neue mag Gegenstaende (4 h)
;   13.08.2005 Markus Doebele  Wassermonster, Hexe (8 h)
;   14.08.2005 Markus Doebele  Packer integriert, Bilder fuer Sonderlevel (8 h)
;   15.08.2005 Markus Doebele  Verwandlungszauber, RPM erstellt (8 h)
;   16.08.2005 Markus Doebele  Verwandlungszauber, RPM verbessert, Restliche Flueche (10 h)
;   17.08.2005 Markus Doebele  Beschwoerungszauber (8 h)
;   18.08.2005 Markus Doebele  Beschwoerungszauber, Bugfixes (6 h)
;   19.08.2005 Markus Doebele  Bugfixes (4 h)
;   21.08.2005 Markus Doebele  Bugfixes (2 h)
;   22.08.2005 Markus Doebele  Zentauerwald, Trainer, Drachenraum, Sonderlevel verbessert (6 h)
;   23.08.2005 Markus Doebele  7 neue Magische Gegenstaende (4 h)
;   24.08.2005 Markus Doebele  Bugfixes (2 h)
;   25.08.2005 Markus Doebele  Icons fuer Enchantments, 5 neue mag Gegenstaende, Waffen+Ruestungen Neu (6 h)
;   27.08.2005 Markus Doebele  Waffen+Ruestungen Neu (2 h)
;   28.08.2005 Markus Doebele  Ablegen, Lavaschatz, Stabteilraum, Steine (5 h)
;   29.08.2005 Markus Doebele  Spielende, Andere heilen/entgiften, Spitzhacke, Schaufel, Vergrabene Schatztruhe, Highscore erweitert (6 h)
;   30.08.2005 Markus Doebele  Highscore erweitert, Codecleanup (3 h)
;   31.08.2005 Markus Doebele  Bugfixing (2 h)
;   01.09.2005 Markus Doebele  Code Cleanup, Doppelgaenger, Magische Ruestung (3 h)
;   02.09.2005 Markus Doebele  11 neue Magische Gegenstaende (2 h)
;   03.09.2005 Markus Doebele  Laby Kernel Neu (3 h)
;   04.09.2005 Markus Doebele  Taverne (4 h)
;   05.09.2005 Markus Doebele  Uralte Hydra, Kampf verbessert (7 h)
;   08.09.2005 Markus Doebele  Level: Illusionen, Spinnen, Spielgeschwindigkeit, Laden+Speichern (4 h)
;   10.09.2005 Markus Doebele  4 neue Splashes, Suchen in Raeumen, Restliche Monstereigenschaften (5 h)
;   11.09.2005 Markus Doebele  Bugfixing, Andere entfluchen, Steine zerstoeren (2 h)
;   12.09.2005 Markus Doebele  38 neue Monster, Skillmenue erweitert (6 h)
;   13.09.2005 Markus Doebele  21 neue Skills (8 h)
;   16.09.2005 Markus Doebele  Bugfixes (1 h)
;   17.09.2005 Markus Doebele  Bugfixes, Orkan , Online Highscore (4 h)
;   18.09.2005 Markus Doebele  Online Highscore, Monster hinterlassen Schaetze (3 h)
;   19.09.2005 Markus Doebele  Bewachter Schatzraum, Zauberer, Teich, Pilze neu (3 h)
;   21.09.2005 Markus Doebele  Mimic, Regeneration (1 h)
;   25.09.2005 Markus Doebele  Unsichtbarkeit (Monster und Spieler), Monsterkunde verbessert (3 h)
;   27.09.2005 Markus Doebele  Levelmodifier, Waffenklassen, Wurfwaffen, Geister bannen (5 h)
;   30.09.2005 Markus Doebele  Load Button Titel, Readme Spells (1 h)
;   01.10.2005 Markus Doebele  Turn skippen (2 h)
;   02.10.2005 Markus Doebele  Mystic Attack, leeme, leeme_hechizos, Feuerkreis, Mentalschlag, Neue Effekte (4 h)
;   03.10.2005 Markus Doebele  Sounds fuer Monster, Vergessene Schmiede, Los fixed, Windows Version, Fullscreen/Fenster (5 h)
;   04.10.2005 Markus Doebele  Creatures und Teleporter/Eisbloecke, Sternenfee laeuft durch Waende, Drache schlaegt Tueren ein (2 h)
;   05.10.2005 Markus Doebele  Bugfixes (1 h)
;   06.10.2005 Markus Doebele  Kleinigkeiten (1 h)
;   07.10.2005 Markus Doebele  FAQ, Zauber Effekte - Windows , releaseMouse (3 h)
;   08.10.2005 Markus Doebele  Joystick, Inventory mit Tastatur/Joystick (3 h)
;   09.10.2005 Markus Doebele  Joystick (1 h)
;   10.10.2005 Markus Doebele  Joystick, Kochen, Haendler mit Tastatur/Joystick (4 h)
;   11.10.2005 Markus Doebele  Haendler/Lehrer/Gefaehrten/Wizard/Vergolden/Opfern mit Tastatur/Joystick, Body anzeigen (6 h)
;   13.10.2005 Markus Doebele  Gegenstaende mit Maus bewegen (6 h)
;   14.10.2005 Markus Doebele  Gegenstaende mit Maus bewegen (4 h)
;   15.10.2005 Markus Doebele  Spells: Flameburst, Fireball, Armageddon, Meteor, Levelmodifier: Extremely Cold/Hot, Room of Traps, Skill: Merchant, Items: Flaschengeist, Stack Items, 15 new Potions, 8 neue Zauberstaebe (9 h)
;   16.10.2005 Markus Doebele  Fackel/Lampeneffekt anzeigen, Stapeln bei Zeug mit Ladungen, Magic Apple verbessert, Spells: Blitzeschutz/Versteinernschutz, 11 Amulette, 3ter Haendler (4 h)
;   17.10.2005 Markus Doebele  Bugfixes, Spell: 1000 Klingen (2 h)
;   18.10.2005 Markus Doebele  Spells: Dance of Ghosts, Invulnerability, Find Nexus/Sanktum, Trank der Unverwundbarkeit, Punkte in Cinfo, Kreaturen Zeug aufnehmen, Schaden vermeiden neu (5 h)
;   19.10.2005 Markus Doebele  Zaubern/Inventory abbrechen kostet keinen Zug mehr, Steinschleuder, Munition in Bodybild anzeigen (4 h)
;   20.10.2005 Markus Doebele  Zufaelliger Fluch mit 50% bei Verflucht, 2H Waffenbehandlung neu, 8 neue Knochen, Movecounter, 6 neue Ringe, Ringmeister bekommt einen Ring, Windows Version (6 h)
;   21.10.2005 Markus Doebele  Animation Turn to stone, Haendler Pilze und Traenke nicht anzeigen, Haendler Beschreibungen von magischen Gegenstaenden anzeigen (3 h)
;   22.10.2005 Markus Doebele  Spieler in unterschiedlichen Levels (6 h)
;   23.10.2005 Markus Doebele  Spieler in unterschiedlichen Levels, Spiel endet nach Ebene 150! (4 h)
;   24.10.2005 Markus Doebele  Top Level angefangen, Schaufel behoben, Haendler berichtigt, Zauberstab Effekte, Schleichen neu, Diagonal verhindern, Karte zerstoeren, Invisibility Bug, Turn to stone, Highscore (3 h)
;   25.10.2005 Markus Doebele  Neues Design (4 h)
;   26.10.2005 Markus Doebele  Schnellinventory (6 h)
;   27.10.2005 Markus Doebele  Schnellinventory, F-Tasten, Farben C-Info Screen+Highscore, Karte scrollen (6 h)
;   28.10.2005 Markus Doebele  Spieler+Kreaturen in Karte anzeigen, Move Back Buttons, Schriftrollen finden, Unsichtbarkeit geaendert, Suchen auf Friedhof, 11 Gegenstaende, Haendler4 (5 h)
;   29.10.2005 Markus Doebele  Neue Gegenstaende (2 h)
;   30.10.2005 Markus Doebele  Stati fuer Monster, Verhexen geaendert, Schleichen geaendert, Spell: Vergiften (5 h)
;   31.10.2005 Markus Doebele  Monster Regeneration und Vergiftung geaendert, Stati fuer Waffen/Ruestungen, Waffen vergiften, Skills: Giftkenntis, Lahm, Spell: Resurrection (6 h)
;   01.11.2005 Markus Doebele  Scrolling in Titel, Giftschwert, Sounds fuer Kreaturen, Gold in Rucksack anzeigen, Gold ablegen, Gold stehlen, Alle Raeume 5x5 oder 8x8, Skills: Visionen, Erde spueren (7 h)
;   02.11.2005 Markus Doebele  Skill: Schatzjaeger, Scrollore, Zauber: Schlaf (3 h)
;   03.11.2005 Markus Doebele  Amulett des Durstloeschens, Amulett der Ernaehrung (1 h)
;   04.11.2005 Markus Doebele  jpg statt bmp, 7 neue Monster, Zauberbeschreibung des Zaubers auf dem die Maus ist, Aktive Zauber beenden, Neuer Sound fuer Blitze, Zauber: Pestilence (3 h)
;   05.11.2005 Markus Doebele  Heilkraeuter, Einstellungen speichern, Sunken Treasure, Wueste des Vergessens, Alle Raeume 8x8, Haendler Bug (5 h)
;   06.11.2005 Markus Doebele  Sonderlevel, Levelmodifier bei Spielstart, Inhalt von Truhen am Levelstart festlegen, Teleporter anstatt Treppen, Pilze durch Objekte ersetzt, 5 neue Wassermonster, Archipel der Alten (6 h)
;   07.11.2005 Markus Doebele  Maennchen in Wasser halb uebermalen, Spinnenkoenigin, Goblinkoenig, Herr der Untoten, 2 neue Spinnen (2 h)
;   08.11.2005 Markus Doebele  Koenige nur aktueller Level, Fledermaus+Vogelgestalt haben jetzt LP/3, Katze/2 und Drache*3, Katzengestalt+3 gegen Ratten+ befreundet Katzen, Wolfsgestalt Woelfe, Katzengestalt Katzen, Angeln, Spell: Telekinesis, Windows Version (7 h)
;   09.11.2005 Markus Doebele  Windows Version, Neuer Highscore Upload, Frozen Lightning, Traptoolkit, 6 Weapons, Homepage (6 h)
;   10.11.2005 Markus Doebele  release 1.8.1, Homepage (7 h)
;   11.11.2005 Markus Doebele  Creaturen + Objekte aufnehmen, Online Highscore (7 h)
;   12.11.2005 Markus Doebele  Neue Homepage online (3 h)
;   13.11.2005 Markus Doebele  Runes, Online Highscore verbessert, FAQ verbessert (4 h)
;   14.11.2005 Markus Doebele  release 1.8.3 (2 h)
;   15.11.2005 Markus Doebele  Pfeile vergiften, Raum: Thronsaal, Zauber: Vakuum, Giftschutz, Speziallevel: Sumpf der Einsamkeit (6 h)
;   16.11.2005 Markus Doebele  Bugfixes (2 h)
;   17.11.2005 Markus Doebele  Bugfixes (2 h)
;   18.11.2005 Markus Doebele  Animationen fuer Fallen, Wounded Hero (4 h)
;   20.11.2005 Markus Doebele  Trait Statistik (3 h)
;   21.11.2005 Markus Doebele  fasm problem behoben, Dart Animation, Kleinhaendler (4 h)
;   22.11.2005 Markus Doebele  Automapping (3 h)
;   23.11.2005 Markus Doebele  2 Zeilen pro Skill, Mailingliste (7 h)
;   24.11.2005 Markus Doebele  Teleporter+Bewegt, Wasser+Waterskin, Beschreibung fuer Schnellinventory, Fullscreen+Windows, Schnellinventory benutzen/entnutzen, Grafikfehler Skelette (5 h)
;   25.11.2005 Markus Doebele  Grafikfehler Skelette, Bogen+Unsichtbare, Monsterzauber: Teleport, Neues Design, Neues Bodybild (6 h)
;   26.11.2005 Markus Doebele  Creatures+versch.Level, Haendler unter Spieler in untersch. Levels (3 h)
;   27.11.2005 Markus Doebele  release 1.9.2, Schon gewaehlte Maennchen werden nicht mehr angezeigt, Blaue Truhe, 25 neue Monster, 13 neue Waffen, Haendler 5 (7 h)
;   28.11.2005 Markus Doebele  Stehlen+Monsterstati, Visionen verbessert, Zauber: Pflanze zerstoeren, 3 neue Monster, Modularisierungen, Plain Settingsfile (8 h)
;   29.11.2005 Markus Doebele  Silentmode (2 h)
;   30.11.2005 Markus Doebele  Bugfixes, Scrollore changed, Kurzsichtig geaendert, Blutmagie geaendert (8 h)
;   01.12.2005 Markus Doebele  Neuer Untergrund fuer Eislevel, Elfenblut geaendert, Module Tests, Codeoptimierungen, Module Support (9 h)
;   02.12.2005 Markus Doebele  Bugfixes, Feuerkreis->Disintegration, Bogen+Hydra, release 1.9.5, Show Highscores verbessert, Schmiedekunst, Preise Elder/Ancient (6 h)
;   03.12.2005 Markus Doebele  Bugfixes, Einhorn, Silberner/Goldener Schluessel (2 h)
;   04.12.2005 Markus Doebele  Erlernte Zauber speichern, Verschiedene Wassermonster (3 h)
;   05.12.2005 Markus Doebele  Mehrere Savegames, Freie Magie (4 h)
;   06.12.2005 Markus Doebele  Templates, Haendler erklaert Schriftrollen, Windows Version, release 2.0.1 (7 h)
;   07.12.2005 Markus Doebele  Neuer Laby Algorythmus (2 h)
;   08.12.2005 Markus Doebele  Neuer Laby Algorythmus (2 h)
;   09.12.2005 Markus Doebele  Bugfixes, Monsterzauber: Dispel (3 h)
;   10.12.2005 Markus Doebele  Bugfixes, Freie Magie geaendert (2 h)
;   11.12.2005 Markus Doebele  Highscore nach Punkten/Zeit sortieren, Labyrinth spiegeln, Lichtests (6 h)
;   12.12.2005 Markus Doebele  Diagonal spiegeln, release 2.0.3 (3 h)
;   13.12.2005 Markus Doebele  Weight, Zauber: Mit Tieren reden, Energie der Steine (4 h)
;   14.12.2005 Markus Doebele  Magischer Bogen, Levelmod : Alarmierte Monster, Crysolit, Zauber: Wegblasen, Bugfixes: Verlaengern, Syphon (4 h)
;   15.12.2005 Markus Doebele  Punkte in C-Info, F-Tasten+Guertel, Identifizierte Traenke/Schriftrollen, Chancen in C-Info, Bugfixes, Umherschauen geaendert (5 h)
;   16.12.2005 Markus Doebele  Bugfixes: Staerkeberechnung, Zauber: Blenden (3 h)
;   17.12.2005 Markus Doebele  Bugfixes: Haendler+Id.Schriftrollen (2 h)
;   18.12.2005 Markus Doebele  Qualitaeten fuer Gegenstaende, Bugfixes: Freemagic Crash, release 2.0.5 (3 h)
;   19.12.2005 Markus Doebele  Delay3, min/max schaden neu, Entdeckte Fallen +30% ausweichen, Naga Pfeile, Fehler: Kreaturen+Automap (3 h)
;   20.12.2005 Markus Doebele  Naga Pfeile, Alchemie neu, Monsterlore, 2 Seite C-Info (5 h)
;   21.12.2005 Markus Doebele  Bugfixes, Alle Ruestungen beschaedigen (3 h)
;   22.12.2005 Markus Doebele  Kritische geaendert, Gott der Geheimnisse geaendert, Flecke aus Monster ausgelagert, Lore durch Aktionen, Haendler+Qualitaeten (6 h)
;   23.12.2005 Markus Doebele  Haendler bug (2 h)
;   27.12.2005 Markus Doebele  Wassermonster+Bogen, Kreaturen+Hydra (5 h)
;              Rasmus Klette   Skill Menue ueberarbeitet (5 h)
;   28.12.2005 Markus Doebele  Bugfixes (4 h)
;   29.12.2005 Markus Doebele  Neue Monster, 5 neue Zauber, release 2.1.3 (6 h)
;   30.12.2005 Rasmus Klette   Berechnung des Menues mit Anzahl Skills, "Alle Skills" Button, Diamanten Tiles verbessert, 3 Neue Buttons, Skill Save Menue Save, (8 h)
;              Markus Doebele  3 neue Zauber, Homepage verbessert (5 h)
;   31.12.2005 Rasmus Klette   Sprachauswahl im Titel speichern (1 h)
;   01.01.2006 Markus Doebele  Neue Zauber: Vogel beschw, Gift neutralisieren (2 h)
;              Rasmus Klette   Schadenswerte zentriert, Bugfixes: Flimmern am Rundenende und beim Betreten von neuen Raeumen
;   02.01.2006 Markus Doebele  Bugfixes (3 h)
;              Rasmus Klette   Neue Zentrale Stringeingabe (2 h)
;   03.01.2006 Markus Doebele  Buttons fuer Hoch/Runter neu, 9 Neue Animationen, Monster huepfen (7 h)
;              Rasmus Klette   Neue Delay Methode (7 h)
;   04.01.2006 Markus Doebele  Waffenstatus in Mainscreen, Bugfixes,  2.2.0 (5 h)
;              Rasmus Klette   Neue Zentrale Stringeingabe (5 h)
;   05.01.2006 Markus Doebele  Bird everywhere, LM: Illusionary walls, Zauber: Todeswolke, Verdorren (4 h)
;   06.01.2006 Markus Doebele  Bugfixes,  2.2.1 (2 h)
;   07.01.2006 Markus Doebele  Beschw. Gegenst. aufloesen (2 h)
;   11.01.2006 Markus Doebele  Englische Schreibfehler, Index FAQ,  2.2.2, schleuder (4 h)
;   13.01.2006 Markus Doebele  Regulationen, Fernkampf+Zuruecklassen, Tiles wechseln (5 h)
;   14.01.2006 Markus Doebele  Nachrichtenschirm, Monster huepfen bei Kreatur, Neue Runenfalle, Highscore Verifikation, Spanische Schreibfehler (10 h)
;   15.01.2006 Markus Doebele  2.3.0 (2 h)
;   16.01.2006 Markus Doebele  Bugfixes, Icons fuer Schulen (5 h)
;   17.01.2006 Markus Doebele  Bugfixes,  2.3.1 (2 h)
;   19.01.2006 Markus Doebele  Doppelklick, Zauber: Insektenschwarm, Sekundaere Faehigkeiten (6 h)
;   20.01.2006 Markus Doebele  7 neue Gegenstaende, Bugfixes,  2.3.2 (4 h)
;   21.01.2006 Markus Doebele  Inventory ueberarbeitet, Bogen und Kritische (5 h)
;   22.01.2006 Markus Doebele  Bugfixes,  2.3.3 (3 h)
;   23.01.2006 Markus Doebele  Strukturen verbessert, Metamagie, Zauber: Tunnel (6 h)
;   24.01.2006 Markus Doebele  Bugfixes (1 h)
;   25.01.2006 Markus Doebele  Zauber: quickspells, Verlaengern2, Neuer Button f�r Automapping, Alkoholische Getr�nke (4 h)
;   26.01.2006 Markus Doebele  Rinnsaale, Klicking, Spieler Huepfen,  2.3.4 (6 h)
;   27.01.2006 Markus Doebele  Neuigkeiten als db (2 h)
;   28.01.2006 Markus Doebele  Bugfixes, Animationen Geschwindigkeit,  2.3.5 (2 h)
;   29.01.2006 Markus Doebele  Bugfixes (2 h)
;   30.01.2006 Markus Doebele  Farben fuer Nachrichten (3 h)
;   31.01.2006 Markus Doebele  Bugfixes,  2.4.0 (3 h)
;   01.02.2006 Markus Doebele  Bugfixes, FAQ Raeume, FAQ Sonderlevel, FAQ Monsterfaehigkeiten, 14 neue Charakteranimationen, 2te Auswahlseite (6 h)
;   02.02.2006 Markus Doebele  Bugfixes (2 h)
;   03.02.2006 Markus Doebele  Bugfixes,  2.4.1 (2 h)
;   04.02.2006 Markus Doebele  Blinking cursor, Zauberweben, Admin Seite fuer Neuigkeiten, Beschworene Kreatures aufstehen, Magieresistenz neu (8 h)
;   05.02.2006 Markus Doebele  Explodierende Monster, Durchschlagende Pfeile, Weaponcraft und Spezialpfeile, Kampfstile, Interaktion mit Objekten neu (10 h)
;   06.02.2006 Markus Doebele  2.4.2, Bugfixes (3 h)
;   07.02.2006 Markus Doebele  In_Rucksack, FAQ Unterschiede New/Classic Laby, 2 neue Raeume (4 h)
;   08.02.2006 Markus Doebele  Traenke mischen, Opfer Schirm verbessert (3 h)
;   09.02.2006 Markus Doebele  2.4.3, Monstersense, Scharfschuetze (2 h)
;   10.02.2006 Markus Doebele  Bugfixes, Lichtradius (4 h)
;   11.02.2006 Markus Doebele  Bugfixes (2 h)
;   12.02.2006 Markus Doebele  Bugfixes,  2.4.4 (2 h)
;   13.02.2006 Markus Doebele  Ghosthunter, Immune normal damage, Spawning, Special successes (4 h)
;   14.02.2006 Markus Doebele  2.5.0 + 2.5.1, Bugfixes (6 h)
;   15.02.2006 Markus Doebele  Tiles verbessert, Schmiede geaendert (2 h)
;   17.02.2006 Markus Doebele  Feuer+Wasserelementar, Licht+Kreaturen (5 h)
;   18.02.2006 Markus Doebele  Bugfixes,  2.5.2 (2 h)
;   19.02.2006 Markus Doebele  Tests mehrere Raeume pro Ebene (6 h)
;   20.02.2006 Markus Doebele  Bugfixes (2 h)
;   21.02.2006 Markus Doebele  Titelbild/Spieleranzahl mit Tastatur und Joystick (4 h)
;   22.02.2006 Markus Doebele  Skills mit Tastatur und Joystick (6 h)
;   24.02.2006 Markus Doebele  Bugfixes (3 h)
;   26.02.2006 Markus Doebele  Credits mit Tastatur, Namen eingeben mit Joystick, Bild fuer Gefaengnis, Orkdorf, New light radius and earthsense (8 h)
;   27.02.2006 Markus Doebele  2.5.3 (1 h)
;   28.02.2006 Markus Doebele  Hexenhaus (2 h)
;   04.03.2006 Markus Doebele  Bugfixes: Findentexte, Text Daemon, Zittern Teleport (windows), cursor (windows), Sternenfee und Aussenwaende, Matrix und windows (4 h)
;   08.03.2006 Markus Doebele  Joystick verbessert (5 h)
;   11.03.2006 Markus Doebele  Center Button fuer Karten, Honig (3 h)
;   13.03.2006 Markus Doebele  Explosionen neu (3 h)
;   16.03.2006 Markus Doebele  Unerreichbarer Ausgang, Neue Animationen (4 h)
;   17.03.2006 Markus Doebele  Neue Animationen (4 h)
;   19.03.2006 Markus Doebele  Grafikfehler behoben,  2.6.0 (2 h)
;   21.03.2006 Markus Doebele  Joystick/Tastatur und Select item Screen, Beschreibung Pilze beim Zerstoeren, Zeit/Datum fuer Savegames, Native Magie (4 h)
;   22.03.2006 Markus Doebele  Bugfixes (2 h)
;   24.03.2006 Markus Doebele  Blocked Exit fixed, Bugfixes (2 h)
;   26.03.2006 Markus Doebele  Pfeile und explodierende Monster (4 h)
;   31.03.2006 Markus Doebele  Bogen mit Knopf 5, Wasser/Feuerelementar �berqueren Wasser/Feuer, Zauber: Lied des Schlafes/Selbstmords (4 h)
;   01.04.2006 Markus Doebele  Bugfixes,  2.6.2 (2 h)
;   02.04.2006 Markus Doebele  Summoner (2 h)
;   03.04.2006 Markus Doebele  Icon fuer Summoner, Kreatur heilen, Umschauen erklaert auch Felder (7 h)
;   06.04.2006 Markus Doebele  Kreaturen verzaubern (2 h)
;              Rasmus Klette   Room Editor Gestarted (6 h)
;   07.04.2006 Rasmus Klette   key_sting verbessert, Editor erweitert (6 h)
;   08.04.2006 Markus Doebele  Kreaturen verzaubern,  2.6.2 (2 h)
;              Rasmus Klette   Room Editor: Cleanups, Grafisches Interface, Speichern mit Dateinamen (4 h)
;   09.04.2006 Markus Doebele  Freie Magie nur neue Zauber anzeigen, Magische Helme (3 h)
;              Rasmus Klette   Room Editor: Speicherart komprimiert (2 h)
;   10.04.2006 Markus Doebele  Hinterhalt aufstehen wie Skelett, 3 neue Levelmods (4 h)
;   12.04.2006 Markus Doebele  Flaschen fuer Lebens/Manapunkte (4 h)
;              Rasmus Klette   Room Editor: Monster und Objekte setzbar gemacht (2 h)
;   13.04.2006 Markus Doebele  Flaschen fuer Lebens/Manapunkte (2 h)
;   17.04.2006 Markus Doebele  Readmes anzeigen,  2.6.4 (3 h)
;   18.04.2006 Markus Doebele  Staemmig, Krankheiten, Schieben (4 h)
;   23.04.2006 Markus Doebele  Fallgitter (2 h)
;   26.04.2006 Markus Doebele  Nagelgruben (2 h)
;   28.04.2006 Markus Doebele  Immun gegen Wind, 6 neue Monster (2 h)
;   09.05.2006 Markus Doebele  Wahrlicht durch Waende (2 h)
;   25.05.2006 Markus Doebele  Kleine Grafikfehler (1 h)
;   30.05.2006 Markus Doebele  Skills erklaeren in C-Info Screen (1 h)
;   31.05.2006 Markus Doebele  Flueche erklaeren in Hauptscreen (2 h)
;   01.06.2006 Rasmus Klette   Ausloten fuer das neue Raumsystem (3 h)
;   02.06.2006 Markus Doebele  Zeitberechnung Online Highscore,  2.7.1, Zauber: Chaos, Transmigration, Konzentration, Praezision (8 h)
;              Rasmus Klette   Neues Raumsystem im Editor (6 h)
;   03.06.2006 Rasmus Klette   Neues Raumsystem im Spiel (6 h)
;   04.06.2006 Rasmus Klette   Neues Raumsystem ohne Bild und HG, Anfaenge der Raum Scriptlanguage (5 h)
;   05.06.2006 Rasmus Klette   Raumsystem voll implementiert, Laden aus slroom automatisch (5 h)
;   06.06.2006 Markus Doebele  Stundenglas, Broomstick (3 h)
;              Rasmus Klette   Wiedereinbau des neuen String und Nummer Eingabesystems in LL (3 h)
;   14.06.2006 Markus Doebele  Bugfix: Unaufmerksam (1 h)
;   17.06.2006 Markus Doebele  Aenderungen Rasmus einfuegen (1 h)
;   14.07.2006 Markus Doebele  Undurchdringliche Waende richtig darstellen, Neue Option Raumtest (1 h)
;   01.08.2006 Markus Doebele  Fehler beheben (1 h)
;   05.08.2006 Markus Doebele  Neue Homepage (2 h)
;   06.08.2006 Markus Doebele  Neue Homepage online stellen (2 h)
;   17.08.2006 Markus Doebele  Code von Rasmus einfuegen (2 h)
;   18.08.2006 Markus Doebele  Bugfixing,  2.7.3 (5 h)
;   11.09.2006 Markus Doebele  Bugfixing (1 h)
;   17.09.2006 Markus Doebele  Fingerfertigkeit, Secondary skills (2 h)
;   18.09.2006 Markus Doebele  Weak arm, weak fingers, disfigured (1 h)
;   19.09.2006 Markus Doebele  Arbeiten fuer Freigabe nach Ubuntu (1 h)
;   21.09.2006 Markus Doebele  Bugfixes (1 h)
;   22.09.2006 Markus Doebele  Neuer Downloadbereich mit Versionen (1 h)
;   23.09.2006 Markus Doebele  Kalligrafie Set (1 h)
;   24.09.2006 Markus Doebele  Bugfixes (1 h)
;   25.09.2006 Markus Doebele  Bugfixes, cross level teleporter (2 h)
;   26.09.2006 Markus Doebele  Lichtmatrix anderer Spieler (2 h)
;   25.12.2006 Peter Eismann   Update to PB4.02 (Windows)
;   13.01.2007 Roger Roesch    Bugs durch Portierung gefixt, Credits Screen erweitert (4 h)
;   13.01.2007 Roger Roesch    Bugs durch Portierung gefixt (ca 1 h)
;   26.01.2007 Markus Doebele  Bugtracker (2 h)
;   27.01.2007 Roger Roesch    Neue Fehlerprozedur (4 h)
;              Markus Doebele  Neues Forum phpBB3 (2 h)
;   28.01.2007 Markus Doebele  Grafikfehler (2 h)
;   29.01.2007 Peter Eismann   Help screen verbessert (2 h)
;   01.02.2007 Roger Roesch    Deutsche Umlaute (5 h)
;   02.02.2007 Roger Roesch    Deutsche Umlaute (5 h)
;   03.02.2007 Markus Doebele  Crosslevel Teleporter Bug (1 h)
;   04.02.2007 Roger Roesch    Skill Menue erweiterungen (1 h)
;   05.02.2007 Roger Roesch    kill Menue erweiterungen (3 h)
;   07.02.2007 Peter Eismann   Bitmapfonts are usable! ;-) (10 h)
;   08.02.2007 Roger Roesch    Skill Menue Erweiterungen (4 h)
;   08.02.2007 Peter Eismann   BMP -> PNG/JPEG (4 h)
;   09.02.2007 Roger Roesch    Titelscreen Erweiterungen (3 h)
;   09.02.2007 Peter Eismann   Titelscreen Erweiterungen (3 h)
;   10.02.2007 Peter Eismann   Hilfescreen erweitert (5 h)
;   13.02.2007 Peter Eismann   Hilfescreen erweitert (5 h)
;   17.02.2007 Markus Doebele  New skill: monkey grip (1 h)
;   18.02.2007 Markus Doebele  New skill: Awareness (1 h)
;   19.02.2007 Markus Doebele  Bugfixing (Peters bugs) (1 h)
;   20.02.2007 Markus Doebele   2.8.2 (1 h)
;   03.03.2007 Markus Doebele  Buttons+Projektile aus Items ausgelagert (1 h)
;   09.03.2007 Markus Doebele  Neue Bilder von Wizball (2 h)
;   10.03.2007 Markus Doebele  Alle Fonts in ein File, Kleine Fehler (3 h)
;   10.03.2007 Markus Doebele  Neue Spellschool Icons, Projektile (1 h)
;   07.04.2007 Markus Doebele  Neues interface, Kleinigkeiten (5 h)
;   08.04.2007 Markus Doebele   2.8.3 (1 h)
;   18.04.2007 Markus Doebele  Replaced some items with better versions from jorgen (1 h)
;   28.04.2007 Markus Doebele  Buttons for selecting figures and up/down in map screen have been invisible (1 h)
;   30.04.2007 Markus Doebele  Bugfixes, New borders,  2.8.4 (1 h)
;   01.05.2007 Markus Doebele  Maps center button (1 h)
;   05.05.2007 Markus Doebele  Monster wakeup (1 h)
;   08.05.2007 Markus Doebele  Magical hammers (1 h)
;   14.05.2007 Markus Doebele  Small code improvements (1 h)
;   28.05.2007 Markus Doebele  Skill delete button, Batform can move through portculis, translations (3 h)
;   06.07.2007 Markus Doebele  Pickup with mouse, Enter Textstring Bug, scroll spellist with mouse (5 h)
;   07.07.2007 Markus Doebele   2.9.0, Merchant and mouse (2 h)
;   08.07.2007 Markus Doebele  Spells and special letters (1 h)
;   23.12.2007 Markus Doebele  Small changes for new compiler 4.10 (1 h)
;   25.12.2007 Markus Doebele  Restored Pack Script (2 h)
;   27.12.2007 Markus Doebele  Modules working with linux, update readme's, bugfixing (1 h)
;   26.02.2008 Markus Doebele  Slow down scrolling on faster machines (1 h)
;   29.02.2008 Markus Doebele  Spell icons fixed (1 h)
;   19.03.2008 Markus Doebele  Akolyth and Sanctum (1 h)
;   31.03.2008 Markus Doebele  Small bugs: Lightning, Firedemon (1 h)
;   14.04.2008 Markus Doebele  Small bugs with some Arrays (1 h)
;   24.04.2008 Markus Doebele  Teleport+Automap, creatures delay, dark mana, encumbrance, autostacking, fighting styles, spellweaving (4 h)
;   11.05.2008 Markus Doebele  Save files in home directory if possible (1 h)
;   12.05.2008 Markus Doebele  Create a new directory .lostlaby in homedir (1 h)
;   14.05.2008 Markus Doebele  Escape key leaves item menue, spell menu, inventory, character data screen  (1 h)
;   22.05.2008 Markus Doebele  New structure for monsters  (6 h)
;   31.05.2008 Markus Doebele  New structure for items  (6 h)
;   01.06.2008 Markus Doebele  More testing  (1 h)
;   07.06.2008 Markus Doebele  Creatures+monster, watermonsters, load+save, witch and orc village, telekinesis, ambush and water  (3 h)
;   08.06.2008 Markus Doebele  Autostacking fixed  (1 h)
;   09.06.2008 Markus Doebele  Throneroom fixed, Swing animation  (1 h)
;   10.06.2008 Markus Doebele  Verstaerkung animiert, bugfixing  (3 h)
;   14.06.2008 Markus Doebele  Added numbers for new movement routine  (1 h)
;   15.06.2008 Markus Doebele  Clear automap with genlaby, new spell destroy rune  (1 h)
;   06.07.2008 Markus Doebele  Got the astar working, just needs to be integrated properly in laby  (3 h)
;   07.07.2008 Markus Doebele  bugfixing: templates path, leave stuff behind, smaller bugfixes  (4 h)
;   08.07.2008 Markus Doebele  astar  (6 h)
;   10.07.2008 Markus Doebele  Bugfixing (array boundaries)  (3 h)
;   11.07.2008 Markus Doebele  Bugfixing feuerlanze, astar (1 h)
;   13.07.2008 Markus Doebele  astar show movement (3 h)
;   14.07.2008 Markus Doebele  astar working (1 h)
;   15.07.2008 Markus Doebele  New movement routine (1 h)
;   15.07.2008 Roger Roesch    Possibility to reset templates (2 h)
;   19.07.2008 Markus Doebele  New movement routine working, natural mana (3 h)
;   03.08.2008 Markus Doebele  True Light and teleporters working with new light algo (4 h)
;   08.08.2008 Roger Roesch    Improved keyboard handling in title screen (2 h)
;   09.08.2008 Markus Doebele  Dark mana improved (1 h)
;   12.08.2008 Markus Doebele  bugfixing: position when jumping when monster attack from distance again,  pickaxe working again, 
;                              all mercenarys had the same traits, exploding monsters And arrows working again, trader explains items again (2 h)
;   13.08.2008 Markus Doebele  light went around laby boundaries, unarmed combat gave no bonus to attack (1 h)
;   16.08.2008 Roger Roesch    Windowed Screen and saving is working again under Windows
;              Markus Doebele  helpful wizard, routing distance increased by 1 field (2 h)
;   17.08.2008 Markus Doebele  Fireaura and invisble monsters (1 h)
;   18.08.2008 Markus Doebele  trapdoor crash (1 h)
;   23.08.2008 Markus Doebele  creatures life as bottle, monstereye and sight, show last messages (3 h)
;   30.08.2008 Bernd Edler     fixed some spelling errors, southbound "poison" spell
;                              load/save now consider the proper amount of spells
;                              one does no longer need the full mana cost left if "syphon" is on
;                              merchant "haendler4" should work now also (6 h)
;   02.09.2008 Markus Doebele  started to translate variables to english (4 h)
;   02.09.2008 Bernd Edler     fixed name conflict from translation,fixed chance calc. for "show traps", fixed broken spells "Poison","Blind" and "Swarm" (2 h)
;   03.09.2008 Bernd Edler     poison now inhibits monster regeneration (10 min)
;   04.09.2008 Bernd Edler     fixed broken automap for transforming tiles (rising skeletons,mimics etc.)
;                              stopped sleeping monsters from doing ranged attacks
;                              fixed spells : "hurricane","turn to stone","eternal winter", made spell "chaos" more usable
;                              added missing gott_check for some spells (6 h)
;   04.09.2008 Bernd Edler     fixed check wall-type (inadvertly passable walls)
;   06.09.2008 Markus Doebele  freeze water (1 h)
;   06.09.2008 Bernd Edler     List blocking skills in skill selection screen
;                              fixed missing tooltip for skill reset,start and back to menu button
;                              fixed wisdom and udjat message display  (9 h)
;                              removed duration spell display from screens where it does not belong e.g.: automap (2 h)
;   07.09.2008 Bernd Edler     removed double entrys from skill blocking table and re-arranged it
;                              fixed garbage potion mixing (off by one error)  (2 h)
;   07.09.2008 Markus Doebele  creature jump (1 h)
;   07.09.2008 Bernd Edler     Keyboard control upgades for various screens
;   08.09.2008 Bernd Edler     some spelling, char encoding error and , mouse icon and key control upgrades  (10 h)
;   11.09.2008 Bernd Edler     some typos, char encoding added keyboard control for spellscools and spell-weaving
;                              displaying numbers for hunger+thirst (4 h)
;   11.09.2008 Bernd Edler     skill-tweaks for treasure hunter and veteran  + cryslolit bonus for mages (2 h)
;   12.09.2008 Bernd Edler     spell chance change and code cleanup im spell animations
;   13.09.2008 Bernd Edler     big cleanup of spell data initialisation and "animate_projectile()" and all banish type spells (5 h)
;   13.09.2008 Markus Doebele  limited chrysolit help to single mages (1 h)
;   13.09.2008 Bernd Edler     fixed keyboard control for alchemy and weaponsmith, id'd scolls display spell circle and "+" for known spells (1 h)
;   14.09.2008 Bernd Edler     improved controls for help,messages and automap screen (4 h)
;   16.09.2008 Bernd Edler     improved controls for spell select, first step towards number based spells, automap dragging with mouse (6 h)
;   19.09.2008 Bernd Edler     completed number based spells, fixed secret door glitch and added keyboard control for automap (8 h)
;   20.09.2008 Bernd Edler     desintegrate now destroys all content, flying creature immune to nailpit, controls for "sonderlevel"
;                              added "Axe of Light",Weaponsmith cases for it and magical hammers, count display in inventory now right aligned (6 h)
;   21.09.2008 Markus Doebele  animations fixed (1 h)
;   22.09.2008 Bernd Edler     fixed spawning of monsters below players/creatures, added automap access for creatures, creatures pick up with space only (ca 4 h)
;   23.09.2008 Bernd Edler     fixed ligh radius calculation (2 h)
;   25.09.2008 Markus Doebele  banish_monsters, shapechange, attack_spell (3 h)
;   25.09.2008 Bernd Edler     fixed keyboard problems under ms-windows (1 h)
;   27.09.2008 Markus Doebele  attack_area (2 h)
;   27.09.2008 Bernd Edler     every visible tile is marked on the automap, show_automap handles the spell induced maps (2 h)
;   27.09.2008 Bernd Edler     wait for key  on player change, better display for time of meta spells,
;                              added missing checks for "BLAUETRUHE" in lots of places (1 h)
;   28.09.2008 Bernd Edler     made dodging mechanical traps more difficult with level - no longer 100% success with only 10 dex
;                              fixed the vanishing "Fallgrube1" bug (3 h)
;   28.09.2008 Markus Doebele  wirbelwind animation, sorcery + elemental magic fixed (2 h)
;   28.09.2008 Bernd Edler     every visible tile is marked on the automap for creatures too (ca 1 h)
;                              fixed problem with traps concerning fallgrube patch
;   29.09.2008 Bernd Edler     fixed astar routing beyond laby borders
;                              fixed flaschen display for creatures (ca 2 h)
;   02.10.2008 Markus Doebele  helpful wizard fixed, shapechanger fixed (1 h)
;   02.10.2008 Bernd Edler     added flying attrib to hornet+wasp, fixed creature outdoor sight
;                              added astar routing for creatures + made routing work with speeds > 9 (6 h)
;   04.10.2008 Bernd Edler     made number of active spells slots generic, improved controls for character status
;                              partial fix for graphic problems under ms-windows, fixed bard song deleting item effects
;                              empowered bard songs by making them work 100% and reducing their cost to 0
;                              stopped Disintegration from removing hydra parts (4 h)
;   05.10.2008 Markus Doebele  open and green chests, starfaerie and walk in walls (1 h)
;   05.10.2008 Bernd Edler     tool-tip info for character status screen (5 h)
;                              fire+poison fields no longer vanish walking over, tidal wave quenches fire (1 h)
;   06.10.2008 Bernd Edler     area_attack now does damage to iceblocks(correctly) and to the hydra also (1 h)
;   07.10.2008 Bernd Edler     fixed most graphic problems under ms-windows (4 h)
;   10.10.2008 Markus Doebele  Max Mana fixed (10 m)
;   11.10.2008 Markus Doebele  Save akt_player and magic_apple (1 h)
;   11.10.2008 Bernd Edler     improved trap handling for creatures, accumulating poison for players and creatures
;                              fixed akt_spieler on load, new spells:destroy golem,dig treasure,cure creature poison (12 h)
;   01.11.2008 Bernd Edler     improved controls for inventory screen (item split,keyboard movement,quick slots etc.)
;                              fixed help screen/oldmessage garbling, savename file location, new spells entered into readme
;                              sorcery skill now working with summoner and warlock                                (26 h)
;   02.11.2008 Markus Doebele  Online Highscore (1 h)
;   02.11.2008 Bernd Edler     fixed skip-turn skip creature bug. ,syphon no longer effects spell-weaving
;                              moved "sense traps" to illusion and "summon dragon" to summoner
;   02.11.2008 Bernd Edler     added delay for lighting torch animation, "destroy trap" now works only for spotted traps
;                              improved controls for highscore screen                                            (3 h)
;   04.11.2008 Bernd Edler     fixed equip bug from inv-update,added missing skills to highscore-upload
;                              build function to export skills data to a csv file                                (3 h)
;   06.11.2008 Bernd Edler     fixed creature damage display,mercenary max LP setting and missing "enchant creature" damage functionality
;                              every 2nd iceblock leaves a wet tile and boulders leave gems/steel/sling stones 1:2:7
;                              fixed "whirling blades" fightin style (gave a much too huge attack bonus)
;                              fixed invisible wall problem for walls different from inhalt(level)
;                              added key control (F-key) to fighting styles                                     (4 h)
;   06.11.2008 Roger Roesch    overworked the doubleClick Procedure (ca 30 min)
;   07.11.2008 Bernd Edler     fixed a typo in traenke.pbi preventing "trap sense" potion from working
;   08.11.2008 Markus Doebele  Invisible items while dragging fixed, can't see maps with sight < 2 (2 h)
;   09.11.2008 Bernd Edler     pushing boulders now preserves the content of the boulder
;                              content of hidden treasure pre-determided on generation (to stop load/save cheating)
;                              mark the rooms fields as unknown on the automap on entering
;                              fixed Invisible items while dragging from body
;                              fixed trap animation for creatures                                                 (5 h)
;   16.11.2008 Bernd Edler     made gold amount a player stat(long) thus allowing more than 32,000 gold
;                              every piece of gold now has a weight of 3g so large amounts will be heavy      (1 h)
;   17.11.2008 Markus Doebele  Udjat eye usage was slightly wrong (1 h)
;   17.11.2008 Bernd Edler     fixed typo in traenke.pbi concerning "view invisible"
;   18.11.2008 Bernd Edler     made the pieces of the staff appear every 10 levels so
;                              1st piece is on level 10-19 2nd on 20-29 etc. last (9th) on 90-99
;                              added missing color mode for skill group 9 in character info screen
;                              made skill triggered curse and trader pre-determined with labyrinth creation (2 h)
;   21.11.2008 Markus Doebele  mks is now also long instead of word (1 h)
;   21.11.2008 Bernd Edler     fixed some un-equip bugs
;                              fixed wrong cost calculation for mana and lifepoint trainers
;   22.11.2008 Markus Doebele  message when we skip a turn (1 h)
;   27.11.2008 Bernd Edler     fixed damage functions concerning dead players and players on other levels in
;                              bogen.pbi,kampf.pbi,sonstige.pbi,zaubertest.pbi
;   16.12.2008 Bernd Edler     fixed reason of death entry for ice_breath monsters (from fireball to frostball)
;                              moved object quality value to attri5 in inventory and to "anzahl" in 
;                              laby items structure to resolve conflict with "status" for items
;                              which can break and still have a quality rating eg.: crowns and robes
;                              fixed typo preventing damage to shields (aktaktarmor)
;                              made merchant items a linked list thus allowing more than 1 merchant per level
;                              improved the handling and the item information display in the trading screen
;                              made it possible to sell equipped items and those on quick-access slots (28 h)
;   03.01.2009 Bernd Edler     made gold display function use long instead of word thus fixing erronous display (1h)
;   11.01.2009 Bernd Edler     removed unused #OBJECT_UMHANG3 from finden2 and added #OBJECT_UMHANG_BLAU and
;                              #OBJECT_UMHANG_GRAU instead - fixing issue 77. (1h)
;   11.01.2009 Bernd Edler     fixed bug allowing to re-light burnt torches / lamps - fixing issue 79 (1h)
;   12.01.2009 Bernd Edler     made "curse of tiamat" working + added it as #17 for cause of death - fixing issue 80
;                              also made "poison weakness" do actually double damage
;                              added waiting for release for level up/down in automap  (1h)
;   17.01.2009 Bernd Edler     removed the status change from "leeren" - that was just wrong
;                              removing one item from a stack should not repair the rest or make them un-identified
;                              creatures now take damage from lava
;                              made spells schools numeric and split up common spell structure and individual spell abilities
;                              scrolls stay known - once learned by optaining an identified scroll
;                              denied learning bard songs through free magic 
;                              filled blank spell No. 69 which caused "empty" spell error on scrolls+free magic
;                              by moving No. 182 there (ca 10h)
;   18.01.2009 Bernd Edler     fixed effect of amulet of luck to 2
;                              "extend" no longer works on meta-magic
;                              mixing potions will never generate "Potion of the Gods" - exactly one potion can become
;                              "Potion of Heroes" and 3 potions will explode on mixing
;                              also stopped load/save cheats with the potion generation from mushrooms (2h)
;   20.01.2009 Markus Doebele  Wrong message when frozen lightning breaks fixed (1 h)
;   20.01.2009 Bernd Edler     stopped ambush spawning on #FIELD_WATER_SKELETON
;                              fixed blue chests and "nimble fingers" feat
;                              stopped friendly (charmed) monsters from doing ranged attacks
;                              improved description for "Ring of the Faery Queen"
;                              allow only one meta-magic spell to be active
;                              fixed access outside laby borders for flameburst
;                              fixed offset issue with new alchemy code (4 h)
;   23.01.2009 Bernd Edler     fixed quick spell loading
;                              quick spell triggered meta-magic no longer ends turn
;                              disintegration no longer destroys entry,exit,lava and fragezeichen fields
;                              made potion effects number based
;                              potions now quench only 10 thirst
;                              potion types stay known once learned
;                              fixed,some bard songs not stopping other songs
;                              denied conjured magic armor as sacrifice
;                              transmigration now requires a sacrifice
;                              raised cost of "remove others curse" to 15
;                              added description for penetration spell not affecting area spells (7 h)
;   24.01.2009 Markus Doebele  Ambush graphics fixed, freeze water text fixed  (1 h)
;   25.01.2009 Markus Doebele  transmigration + healing counter, hydra and no attack  (1 h)
;   25.01.2009 Bernd Edler     made mushroom effects number based
;                              mushroom types stay known once learned 
;                              added missing potion learning (4 h)
;                              stopped misbehaviour of flamebust with tunnel (1 h)
;                              fixed highscore calculation for survivors (1 h)
;   29.01.2009 Markus Doebele  procedure backpackspace to replace all the search for space in inventory code, steal + full backpack,
;                              new counters for ease pain and  heal others (2 h)
;   30.01.2009 Bernd Edler     added missing shared variables spell_x,y to creature_bewegen to fix trap animation
;                              made scrolls use+display their power value
;                              changed staff quality(elder etc) from status to quality (attri5)
;                              thus, the status is preserved, when selling them and merchants have higher quality in stock
;                              added missing new-level reset for new counters ease_pain & heal_others (8h)
;   31.01.2009 Bernd Edler     created an automated function to generate the readme_spells.txt from in-game data (3h)
;   31.01.2009 Markus Doebele  New counter for full healing, message when disarming trap (1h)
;   31.01.2009 Bernd Edler     fixed x,y coordinate typo in "remove traps" spell
;                              fixed invisible wall problem in swamps by removing depricated check in vor_bewegung
;                              removed message+delay for monsters killed off-screen (armageddon)  (7h)
;   31.01.2009 Markus Doebele  Exit Button for option menu (1h)
;   31.01.2009 Bernd Edler     fixed overflow error, which caused an endless loop generating levels with size>127x127 (4h)
;   01.02.2009 Bernd Edler     made flying/waterwalk work with special waterfields(chests/gold/skeleton)
;                              stopped forced auto-pickup for water gold-stack (2h)
;   01.02.2009 Bernd Edler     fixed issue 90 - dual aura bug
;                              fixed issue 69 - roundattack animation (2h)
;   02.02.2009 Bernd Edler     fixed issue 122 - broken wands given initially for thaumathurgists
;                              improved some text descriptions for skills and items 
;                              refined the initial crysolit bonus (4h)
;   03.02.2009 Bernd Edler     fixed x,y coordinate typo in "banish fire" spell
;                              more text tweaks (1h)
;   04.02.2009 Bernd Edler     removed udjat and heartstone from merchant stock
;                              increased udjat cost to 3000
;                              changed the labyrinth array from (x,y)[level] to (level,x,y)  (2h)
;   05.02.2009 Bernd Edler     fixed off-by one error in load/save of potion-mix table
;                              stopped generation of "Potion of Heroes" through alchemy
;                              fixed attri use error for scrolls
;                              removed "status" attrib from labyrinth array
;                              fixed wrong usage of laby\status where monster\status should have been used
;                              renamed remaining laby attributes to stat1 + stat2
;                              upped damage dealt by hydra
;                              fixed map displaying creatures(fire+water elementar) (8h)
;   07.02.2009 Markus Doebele  stealing colors, completed conversion to new damage for spells (1h)
;                              updated readmes (1h)
;   07.02.2009 Bernd Edler     changed amulet of dwarves' effect from "Sense Traps" to "Trap Sense"
;                              armageddon does not cost counter or item if it fails
;                              stopped load/save exploits with traps (2h)
;                              implemented some buffers to reduce load/save abuses (5h)
;   08.02.2009 Bernd Edler     more buffers against load/save abuses
;                              made secret door detection difficulty fixed
;                              gold per stack fixed to max.:45 avg.:15-22.5  (2h)
;   09.02.2009 Bernd Edler     Map no longer breaks and is droppable, but unusable for players without the skill
;                              player dropped moneybags no longer stay although picked up
;   10.02.2009 Bernd Edler     fixed animation of little knight
;                              edited the FAQ ,to get rid of overlong lines. (Those are cut by laby's viewer)
;                              added sound for breaking wands (3 h)
;   13.02.2009 Bernd Edler     added entry in settings.txt for the global key_repeat_delay, new default: 90
;                              added inital 200ms delay before the key repetition starts
;                              prevented spell "chaos" from triggering bard songs
;                              stopped skeletons rising under existing monsters
;                              correctly swap monsters in dimensional swap spell (3h)
;                              displayed, which potions broke(trapdoor), added sound to spear,axe,dart trap (1h)
;   14.02.2009 Bernd Edler     fixed issue 115 (routing for creatures) 
;                              changed text color in highscore uplaod confirmation screen(new background image)(2h)
;   15.02.2009 Bernd Edler     fixed issue 132: Life Bond spell
;                              fixed issue 133: chaos+quickening
;                              ice protection now protects against ice-breath
;                              some more random buffers/buffer usages
;                              repaired luck actually INcreasin chance to get apples etc. (4h)
;   15.02.2009 Bernd Edler     fixed division by zero error for myRand(0) (1h)
;                              fixed gold buff initialization / wrong method for "midas touch"
;                              keyboard access to player made character templates
;   17.02.2009 Markus Doebele  armageddon uses item even if not succesful, no message if monster does not see us (1h)
;   19.02.2009 Bernd Edler     removed redundant an thus error prone attri2-4 from inventory struct 
;                              fixed keyboard triggered program exit not resetting screen resolution (2 h)
;   21.02.2009 Bernd Edler     reduced inventory struct to name,number,status,quality (5 h)
;   22.02.2009 Bernd Edler     some fixes concerning inv struct reduction (3 h)
;                              reduced size of save game files by skipping superflous data (1 h)
;                              fixed gangende to non hidden chests having fixed content
;                              made trap graphics with opaque black to improve drawing on light floor tiles
;                              created samll icons for circles+favourite spells (3 h)
;   23.02.2009 Bernd Edler     spell "earthen strength" now does something
;                              spell "strength" - corrected description
;                              spell "shocking grasp" - effect now visible in character screen  (2 h)
;   25.02.2009 Bernd Edler     fixed issue 139 - routing & water 
;                              some cosmetics for archipel (2 h)
;   26.02.2009 Bernd Edler     fixed issue 141 - infinite spell duration
;                              prepared spell weaving for "weavable flag"
;                              final tweaks for creature routing
;                              added remark in FAQ about unarmed combat
;                              unified item description for inventory+pick_inventory (5 h)
;   27.02.2009 Bernd Edler     creature item pick up on water/grass
;                              level init on load improved (archipel)
;                              Homunculus no longer needs nexus,elemental summons no longer destroy nexus
;                              switched places of "prot:poison" and "summon satyr" spell
;                              unified item description for player inventory in merchant screen (4 h)
;   28.02.2009 Bernd Edler     unified item description for merchant items in merchant screen
;                              skills renamed: weaponsmith->crafting, corpulent->sturdy
;                              broken items can no longer be equipped (3 h)
;                              fixed issue 143: creature+chars invisible in water (2 h)
;                              renamed "Strength" spell to the more fitting "Power Strike"
;                              slowed speed of mouse triggered char rotation in maennchen.pbi
;                              sanctum+nexus now have charges per player exclusively (5 h)
;   28.02.2009 Markus Doebele  release_script improved (checks all settings and compiles windows version using wine) (4h)
;   01.03.2009 Bernd Edler     sanctum+nexus now have only 3 charges regardless of player number (1 h)
;                              starsight now shows monsters again
;                              corrected error in goddess of wisdom code
;                              moved mouseover text for quick inv. up by two rows
;                              added background box for mouseover texts
;                              "enchant creature" spells no longer stay infinitely
;                              angel needs sanctum now
;   01.03.2009 Markus Doebele  release script finished (1h)
;   16.03.2009  Bernd Edler    total change of all monster related code from an array to a list
;                              many procedures changed or removed e.g. istmonster,has_trait -> removed
;                              preliminary version - barely tested, many bugs expected. (35 h)
;   17.03.2009  Bernd Edler    fixed round-attack not being able to attack single monsters (1 h)
;   19.03.2009  Bernd Edler    gave "sword of the Last Knight" the "magic" flag
;                              moved all pointers into a struct - thus now elice and PB should be able to handle
;                              that (2 h)
;   20.03.2009  Bernd Edler    made "monster sense" skill work again
;                              "monster lore" now can detect mimics 
;                              made monsters living (spawning/regeneration) for all level with a
;                              living player on it.
;                              fixed ranged attacks from monsters (3 h)
;   22.03.2009  Bernd Edler    first_monster pointers now get correctly initialized for unreached
;                              levels in load-game procedure
;                              moved actual removal of dead monsters to an extra procedure as we can
;                              avoid stale pointer problems if this happens after damage dealing
;                              made area_attack working 
;                              made crown of the sidhe use its variable power rating
;                              fixed typo preventing spell "extend" from working (13 h)
;   24.03.2009  Bernd Edler    fixed pestilence + songs of sleep/suicide
;                              made nail pits damage boots
;                              fixed banish_monster procedure
;                              made bard songs get 100% success even encumbered
;                              made "geistertanz" work with bow,melee and monsterlore (8 h)
;   28.03.2009 Markus Doebele  save more player information in highscore table (1 h)
;   30.11.2009 Markus Doebele  Changed teleporter.pbi to be a function, furcht fixed (2 h)
;   24.03.2010 Markus Doebele  Released Version 3.5.3 (1 h)
;   09.07.2010 Bernd Edler     stopped secret door special level setting undetectable doors (impossibly high diff ratings removed)
;                              corrected error with ammunition stacking (issue 166)
;                              (elven arrows and steel balls have stack size 20 not 10)
;                              fixed list pointer restoration (issues 160,164,165)
;                              stopped cauldron producing unlimited potions 
;                              corrected message from breaking traptool (nr.254 spanish still missing)
;                              added the missing loading/saving of roomtrader data
;                              set version to 3.5.4 as savegame format has changed (5h)
;   10.07.2010 Bernd Edler     summoned creatures can see monsters again
;                              made monsters attacking creature jump animation working
;                              made monster attack creature even if creature did not attack them (melee only for now)
;                              stopped friendly/sleeping/blind monsters from attacking creatures  (8h)
;   23.07.2010 Markus Doebele  Fear always displayed "destroyed" instead of translation (1 h)
;   04.08.2010 Markus Doebele  Highscore upload php script fixed, Release 3.5.4 (1 h)
;   06.08.2010 Markus Doebele  Flickering for teleporting creatures fixed (1 h)
;   06.08.2010 Bernd Edler     fixed crash in archery triggered by autodelay()
;                              added keys "A" and "F" for select_field() for convinience of archery and mystic users
;                              disallowed dropping items on closed doors
;                              named constants for monster types
;                              changed some monster types
;                              no longer ranged criticals on mosters immune to criticals possible
;                              fixed a bunch of StartDrawing/StopDrawing problems
;                              fixed mix up of status for both amount and poison status of arrows
;                              fixed non-stackable food items
;                              fixed animation for thrown stones (10 h)
;   07.08.2010 Bernd Edler     new spells:Song of Wealth,Remove Runes,Sword to Ploughshare (6 h)
;   08.08.2010 Markus Doebele  Options new (7 h)
;   08.08.2010 Bernd Edler     weight fractions shown in inventory (issue 161)
;                              stop automovement when detecting secret door (issue 145)
;                              prettyfied select item screen (4 h)
;   09.08.2010 Markus Doebele  Choose mousepointers for players (4 h)
;   10.08.2010 Bernd Edler     fixed a bug causing poison arrows to poison monsters already dead from arrow
;                              added generic mouspointer code for automap
;                              moved skill display in skill selestion to the left to reduce collisions with text and buttons
;                              moved summon skeleton to level 1
;   12.08.2010 Markus Doebele  Keep skill selection (2 h)
;   15.08.2010 Markus Doebele  Clear highscores button and smaller issues in highscore screen (3 h)
;   15.08.2010 Bernd Edler     named character templates (24 h)
;   16.08.2010 Bernd Edler     fixed multi [new entry] problem in char templates
;                              added hotkeys 'L'+'S' for character templates
;                              added generalised procedure to draw laby frame elements  (4 h)
;   17.08.2010 Markus Doebele  Debian package no longer requires dev files
;                              messages what we have to do with blue/green chests (2 h)
;   17.08.2010 Bernd Edler     made watermonsters hide and rise like skeletons again
;                              prevented spawning of monsters on waterchests and gold
;                              fixed graphical artifacts in bat animation and plant drawing
;                              improved spell info in spell selection screen (power,duration etc.) (4 h)
;   18.08.2010 Markus Doebele  Linux executable no more ends in .exe
;                              Readmes for Sourcecode rewritten for elice usage (1 h)
;   18.08.2010 Bernd Edler     made lamia look different from banshee by using unsused picture 178
;                              fixed gfx of blood shadow,blowfish,jellyfish
;                              some cleanup in skill display
;                              charname imputscreen,saving etc.(not used yet) (8 h)
;   19.08.2010 Bernd Edler     make use of the charname
;                              removed skill blocking for "no attack" and monster type skills (hunter,paladin etc.)
;                              as those should be available to archery or mystic users too
;                              added skill blocks for "weak arms" (dual wielding,sword fighting etc.)
;                              plate mail as startequip for "fight in armor"
;                              made relevant startequipment being equipped already at start
;                              fixed some icons spell effects: helpful winds/song of travel (4 h)
;                              removed items loitering on questionmark tiles
;                              fixed wait for relase in highscores screen
;                              death message and functionality for winning game screen (3 h)
;   19.08.2010 Markus Doebele  Last words when we die (2 h)
;   20.08.2010 Markus Doebele  Throwing weapons working again (1 h)
;   21.08.2010 Bernd Edler     fixed haggle formula
;                              changed some item prices
;                              renamed local constants so stop conflicts with PB which unlike elice can't handle those
;   21.08.2010 Markus Doebele  Released new windows version because it was still old
;                              Move fields to structure, Part 1 (4 h)
;   22.08.2010 Markus Doebele  Move fields to structure, Part 2 (2 h)
;   22.08.2010 Bernd Edler     enable increased cost for spellweaving only for spells that profit from that (issue 140)
;                              also show in spell screen,which spells are weavable (4 h)
;   23.08.2010 Markus Doebele  Display fieldnames/monsternames on the fly when looking around.
;                              Translate FAQ to german (5 h)
;   23.08.2010 Bernd Edler     added blockspawn info, made use of it (1 h)
;   24.08.2010 Markus Doebele  Translation of FAQ finished, Added unique flag to some items, aufsteigen changed
;                              Display info for summoning spells, infoscreen for creatures, renamed all files to english (8 h)
;   24.08.2010 Bernd Edler     fixed bug in helpful wizard monster removal
;                              free magic now only offer spells of same circle as actual, not those below
;                              also prettyfied the screen
;   25.08.2010 Bernd Edler     allowed picking up stackables even if inventory is full
;                              fixed bug in picking up ammunition (stacking)
;                              fixed bug in splitting ammunition stacks
;                              fixed bug in stacking ammunition
;                              fixed bug in potion generation
;                              fixed bug in 3 column skill display
;                              fixed message bug in new item pick up
;                              added wait release for mouse buttons in spellweaving (5 h)
;   26.08.2010 Markus Doebele  Added field water to fields, animate special success, added new sounds for botch and special success
;                              changed check_spells that special_succes animation always happens before speallanimation, 
;                              drain life+dehydration+mental bolt changed, special success affects attack spells too,
;                              mystic attack now always succeeds and does level to level*5 damage, luck affects chance to cast special,
;                              spell botches implemented (7 h)
;   27.08.2010 Markus Doebele  check_spells transformed to a select. special_success only checked once in the beginning (2 h)
;   27.08.2010 Bernd Edler     restricted scroll lore to allow only a finite number of spells to be learned
;                              put spell failure/success/special success and botches into single procedure
;                              thus keeping fuctionality in one place and preventing double messages
;                              also switched to myRand functions to prevent load/save circumvention of botches (3 h)
;   28.08.2010 Bernd Edler     made oil fill up only 1 lamp (issue 194) (1 h)
;   30.08.2010 Bernd Edler     removed wrong start/stop drawing in sog()
;                              made "monster sense" detect invisible monsters
;                              stopped lore listing invisible monsters on mouse overs 
;                              made icon and split up scroll lore and free magic spells in spell selection screen (3 h)
;   31.08.2010                 -------------------- 4.1.0 Released -----------------------------
;   01.09.2010 Bernd Edler     fixed "show traps" spell which mixed up x and y coordinate
;                              also stopped  that spell from making found traps dodgable without any skill (1 h)
;   04.09.2010 Bernd Edler     fixed segmentation fault caused by faulty logic for monster list in load game 
;                              fixed: disintegration destroys monsters again (did not set monster pointer) (3 h)
;   05.09.2010 Bernd Edler     fixed :spells, special success and botching not using sound wrapper function 
;                              added closeFile call to load/save templates and a safety check for empty file
;                              made monster poison/fire/ice breath use correct monster number again (2 h)
;   06.09.2010 Markus Doebele  transformed cause of death to number (4 h)
;   07.09.2010 Markus Doebele  mingw version (7 h)
;   08.09.2010 Bernd Edler     new/changed sound effects 
;                              made items bought from merchant autostack
;                              prepared trader generation for predefined small traders
;                              made green helmet give only 7 lifepoints like it's description says (12 h)
;   09.09.2010 Markus Doebele  mingw version (7 h)
;   10.09.2010 Bernd Edler     new/changed sound effects (7 h)
;   11.09.2010 Bernd Edler     fixed identified potion marking in advancements
;                              fixed random range for hit sounds
;                              new/changed sound effects (7 h)
;   12.09.2010 Bernd Edler     fixed death cause number for dart trap
;                              new/changed sound effects (4 h)
;   13.09.2010 Bernd Edler     improved look/logic of swimming
;                              new/changed sound effects (5 h)
;   14.09.2010 Bernd Edler     fixed duration calculation for helpful winds spell
;                              new/changed sound effects (3 h)
;   15.09.2010 Markus Doebele  ranged attacks on creatures, legal pictures for end screen, swamp and tavern,
;                              adjusted end screen (5 h)
;   15.09.2010 Bernd Edler     changed los for tombstone
;                              new/changed sound effects (7 h)
;   16.09.2010 Markus Doebele  Legal pictures for Hall of the Undead, Fire Demon, Prison and look around
;                              New sounds for ding, open door and open chest
;                              open laby page on exit (4 h)
;   16.09.2010 Bernd Edler     new/changed sound effects (ding,success,harp) (5 h)
;   16.09.2010                 -------------------- 4.2.0 Released -----------------------------
;   17.09.2010 Markus Doebele  laby icon for windows working in wine, New monsterspell: Firelance, reason of death as constants,
;                              Reason of Death reworked on homepage (10 h)
;   18.09.2010 Markus Doebele  Show number of charges for nexus and altar when looking at them,
;                              explain shapechanging spells, botch damage changed (4 h)
;   18.09.2010 Bernd Edler     added effect of curses/short magic skill/meta magic to shown spell duration
;                              fixed PB problems with NULL pointer generation on load (3 h)
;   19.09.2010 Markus Doebele  Explain spellcasting in FAQ. chances for special success and botch slighty changed
;                              Explain specialities of summoned creatures in info screen and spell menu (2 h)
;   20.09.2010 Bernd Edler     monster lore shows monster's actual HP now
;                              fixed gfx for lamina
;                              fixed bug with learning potion names from merchants
;                              fixed bug with free magic keyboard control
;                              new sound effects (chaos,darkness) (8 h)
;   20.09.2010 Markus Doebele  Explain Monsterstatuses in monsterlore screen, new pictures for throne room, forest and ork village (1 h)
;   20.09.2010 Bernd Edler     made monster lore full screen so all texts will fit
;                              fixed treasure hunter bug v2: items invisible on treasure (4 h)
;   21.09.2010 Markus Doebele  Extralines in monsterlore as the icons overlapped each other, don't explain mushroom when we chose unobservant,
;                              new picture for helpful wizard (2 h)
;   21.09.2010 Bernd Edler     made 2 different tiles of Tombstone (1 for room other as wall for hall of dead special level)
;                              set and used block_walk flag for tiles (2 h)
;   21.09.2010                 -------------------- 4.2.1 Released -----------------------------
;   22.09.2010 Bernd Edler     fixed issue 234 (broken shapeshift) (5 h)
;   23.09.2010 Markus Doebele  Transformed Rooms in a linked list (5 h)
;   24.09.2010 Markus Doebele  Transformed Rooms in a linked list, more rooms per level, improved rooms: first closed and opened later (7 h)
;   24.09.2010 Bernd Edler     fixed: non-animated traps if no wall around
;                              fixed: items under player invisible while aufstehen() animation
;   25.09.2010 Markus Doebele  cancel spells and ranged combat, monsters as constants
;                              set class of golden pike to poleaxe, use server date for online highscore_upload
;                              save level for hourglass, train only once per player per trainer (8 h)
;   25.09.2010 Bernd Edler     allow setting chests,nexus and the like on any floor tile
;                              fixed some animation glitches (10 h)
;   26.09.2010 Markus Doebele  use sound wrapper function when room is opened, traps animation fixed, block spawn for closed portculis
;                              new skills: undead, cannibal, new items: human meat, blood (5 h)
;   26.09.2010 Bernd Edler     made removing chests,nexus and the like restore proper floor tile on removal (3 h)
;                              new ,now versioned templates file format (1 h)
;                              reversed order in templates for new skills to work (1 h)
;   27.09.2010 Markus Doebele  put all joystick commands in a procedure, picture for staff of the last covenant
;                              display staff pieces in body screen, sped up skill selection screen (6 h)
;   28.09.2010 Markus Doebele  improve the staff (5 h)
;   28.09.2010 Bernd Edler     replaced some monster numbers with named constants
;                              made room for it and showed messages in inventory screen
;                              changed formula for Appletree,Library and Laboratory to 20 + luck*5  (5 h)
;   29.09.2010 Markus Doebele  wiki: new button, updated some entries, tried to install new version, new design (3 h)
;   30.09.2010 Markus Doebele  Inserted Comments in Settings file to make clear that its only the default
;                              prevent skipping turn to avoid ambush, solved laggy mouse in vista (hopefully) (3 h)
;   01.10.2010 Bernd Edler     added missing pointer restoration in monsterschaden()
;                              some more replacing numbers with named constants
;                              life/mana shown permanently with flasks too. (issue 197)
;                              draw item under character when attacking
;                              open rooms if monster is killed with spells too 
;                              describe spells in items (scrolls/wands) (issue 202) (7 h)
;   02.10.2010 Markus Doebele  Inverse hunger/dehydration, new ending picture when with staff (2 h)
;   02.10.2010 Bernd Edler     fixed off by one error in myrand() functions
;                              new image for blood (2 h)
;   03.10.2010 Markus Doebele  Black fields in map (Issue 248), change reading settings file to ignore comments, leftover examinejoystick removed,
;                              test with new purebasic compiler 4.51 (3 h)
;   03.10.2010 Bernd Edler     new lightning sound 
;                              put sounds artists into in-game credits
;                              correct floor background for tiles in map view (3 h)
;   04.10.2010 Bernd Edler     moved food value of blood into item data and made describe display it
;                              removed prototype message from the real settings.txt as it should only be in prototype version
;                              made hidden function to create spell-readme.txt anew automatically from help screen
;                              changed text color in okaybox to white 
;                              repaired exorcism and made it kill 100% of undead (4 h)
;   04.10.2010 Markus Doebele  Gametesting, Walls of Firedmon cannot be extinct (1 h)
;   04.10.2010                 -------------------- 4.3.0 Released -----------------------------
;   06.10.2010 Markus Doebele  Skill Menu + Windows XP, unique skills (2 h)
;   06.10.2010                 -------------------- 4.3.1 Released -----------------------------
;   07.10.2010 Markus Doebele  unique items, prevent picking up of already existing items (just to make sure :) ), 
;                              remove items from list when used/destroyed (4 h)
;   07.10.2010 Bernd Edler     fixed start/stop draw in free magic selection screen
;                              increased array dimension of staff piece in player struct and 
;                              only_once in room struct as PB seems not to adhere to it's own definitions
;                              changed specialised room data(staff/merchant) to generalised stat1/stat2
;                              so its not a hack storing data depending on room type in it
;                              also make sure this data is kept with save/load of game
;                              (which was not the case for staff number data before, -
;                              causing problems with staff piece numbers)
;                              made staff piece room actually use staff piece number instead of room number
;                              made hydra tiles show floor below and use roomstat for head count
;                              stopped spawn/items on tree top tiles as they have blockwalk too
;                              made hut tile have transparent background
;                              new tile gfx for pile of items 
;                              stopped Cartograph map showing monsters (10 h)
;   09.10.2010                 -------------------- 4.3.2 Released -----------------------------
;   09.10.2010 Bernd Edler     made items dropped by monsters pre-determined
;                              disable pushing boulders as that only closes paths so nobody does that anyway 
;                              made boulder content buffer
;                              made small traders pre-determined (8 h)
;   09.10.2010 Markus Doebele  Save download info for a statistic (1 h)
;   10.10.2010 Markus Doebele  Graphical download statistic (4 h)
;   10.10.2010 Bernd Edler     allow to make a list of favoured spells (6 h)
;   12.10.2010 Markus Doebele  Research how to improve idle mode, prevent staff pieces from getting robbed, constants for item types
;                              Summon spells cost mana only when cast on right field (3 h)
;   13.10.2010 Markus Doebele  4 new fsi's (f.e. picture for dragon room), ancient vampire black backgound (2 h)
;   13.10.2010                 -------------------- 4.3.3 Released -----------------------------
;   13.10.2010 Bernd Edler     made map (item) non-unique as the skill isn't either
;                              made Libram skill unique because Libram item has unique flag (1 h)
;   14.10.2010 Markus Doebele  Improve idle mode for mainloop (don't use pocessor if nothing happens) (4 h)
;   15.10.2010 Markus Doebele  Improve idle mode for playing_piece, nr_pf_players, monsterlore, options screen (4 h)
;   17.10.2010 Markus Doebele  Improve idle mode for skills, inventory screen (2 h)
;   20.10.2010 Bernd Edler     fixed issue 251 by adding missing clearlist(room_list()) 
;                               so we don't append more and more rooms to it each time a new game is started (4 h)
;   24.10.2010 Bernd Edler     fixed issue 252 by adding missing floortiles to is_floor() procedure 
;                              fixed start/stop drawing issue in helpful wizard procedure
;                              made survivalists get double water portion from puddles
;                              made merchants in levels 1-9 have no waterskins
;                              fixed issue 255 by making use of named constants for creatures (6 h)
;   24.10.2010 Markus Doebele  Main loop + light fixed, select_field fixed, insert name for savegames fixed (3 h)
;   25.10.2010 Bernd Edler     fixed variable name typo in select_field
;                              made survivalists get double water from drinking potions
;                              fixed damage calulation for ice and exploding arrows (2 h)
;   26.10.2010 Bernd Edler     fixed idle mode problems in playing piece selection
;                              stopped "breaking" spell working with non-magical attacks
;                              removed SDL_gfx dependency from elice and made circle drawing work (6 h)
;   27.10.2010 Markus Doebele  skills with new idle loop fixed, generalised routine for keyboard (6 h)
;   28.10.2010 Markus Doebele  added timer to prevent button repeat for mouse, skill menu over limits (4 h)
;   29.10.2010 Bernd Edler     fixed out of range access in select skill procedure
;                              improved visibility of keyboard selected safe-game slot
;                              added constant for delay between mouse/keyboard reading (1/25 s)
;                              made new keyboard routine key release work with PB too
;                              enables key repeat functionality to cursor keys
;                              fixed bug in title screen keyboard usage (7 h)
;   29.10.2010                 -------------------- 4.3.4 Released -----------------------------
;   30.10.2010 Markus Doebele  keyboard handling generalised, title screen + options reworked (new key routine),
;                              new idle mode for help screen (3 h)
;   31.10.2010 Markus Doebele  new keyboard handling bugfixed (save keys when calling subroutines), help screen finished (3 h)
;   01.11.2010 Markus Doebele  cinfo, credits, death, experience, highscore screens adapted to new keyboard routine + idle mode (5 h)
;                              main screen + buttons new keyboard routinen (2 h)
;   01.11.2010 Bernd Edler     changed all those "x per level" variables from player variables to level variables
;                              thus its really "per level" now with global effect like portal,nexus etc. per level
;                              and "local" spells like heal,magic apple etc. counted seperately for each player (4 h)
;                              nerfed charge attack to only allow killing multiple monsters if they are in same row (1 h)
;                              added visible indicator to show if player is in charge mode (2 h)
;                              made charge mode work with mouse controls
;                              prevent charge mode player from casting spells or using items
;                              made charge mode player end turn if trying to move in other direction than charge (2 h)
;   02.11.2010 Markus Doebele  bugfixing new keyboard routine, reworked buttons, inventory new keyboard routine (4 h)
;   03.11.2010 Markus Doebele  bugfixing inventory (1 h)
;   05.11.2010 Markus Doebele  bugfixing keyboard routine (1 h)
;   06.11.2010 Markus Doebele  completed inventory (f-keys were missing+bugfixing), monsterlore new idle mode, 
;                              select field+new keyboard routine (3 h)
;   07.11.2010 Markus Doebele  New keyboard + idle mode for free magic, people, pick_inventory, bugfixing saved keys (5 h)
;   08.11.2010 Markus Doebele  New keyboard + idle mode for player names, players, playing_piece, map (3 h)
;   09.11.2010 Markus Doebele  New keyboard + idle mode for skills, templates (3 h)
;   10.11.2010 Bernd Edler     made wait for release default on init keys
;                              made only certain keys auto repeat per default
;                              very preliminary version of new creature routines (6 h)
;                              repaired controls for templates screens (3 h)
;   10.11.2010 Markus Doebele  New keyboard + idle mode for skills, templates, special_level, the_end, trader (part 1) (4 h)
;   11.11.2010 Markus Doebele  New keyboard + idle mode for trader (part 2), spellcasting, spellweaving, curses, old_messages (5 h)
;   13.11.2010 Markus Doebele  Spellschool icons working again, spellweaving fixed, enter names fixed (2 h)
;   13.11.2010 Bernd Edler     number keys for inventory actions,cursor blinking for input name,proper idling for main loop (3 h)
;                              fixed item description and doubleClick in trader screen (1 h)
;   14.11.2010 Markus Doebele  keyboard settings in new file, replace all save keyboard code with init keyboard routines (2 h)
;   14.11.2010 Bernd Edler     special treatment for creatures (traps,runes,special fields)
;                              some creature special abilities (6 h)
;   15.11.2010 Bernd Edler     made creatures use their min/max damage
;                              stopped creatures activating rooms
;                              made spells enchant creature 1-4 work again (3 h)
;   15.11.2010 Markus Doebele  new picture for desert level, keyboard finished (hopefully), bugfixing keyboard (2 h)
;   16.11.2010 Markus Doebele  bugfixing keyboard, redraw inventory after using things, message when using items in charge,
;                              display last messages in options screen (2 h)
;   16.11.2010 Bernd Edler     stopped using items while in charge with mouse too
;                              show enchant creature spells of owner for creature too
;                              enabled special abilities of star fairy and dragon creature
;                              show creatures correctly on automap
;                              moved keyboard routines from other_procs.pbi to keyboard.pbi
;                              enabled autorepeat for spell selection screen
;                              set proper spell position when changing spell school (4 h)
;   17.11.2010 Markus Doebele  code cleanup. New files: attributes.pbi, map.pbi, tiles.pbi
;                              game speed screen removed and delays reworked, nr_of_players global (5 h)
;   17.11.2010 Bernd Edler     made creature use full attack value even if unarmed
;                              made creature kills count for player
;                              special combat sounds for creatures
;                              made spells for healing creatures work again
;                              removed unused creature procedures (6 h)
;   18.11.2010 Markus Doebele  options bugfixed, animation speed, swarmed fixed, players can enter rooms again (2 h)
;   19.11.2010 Markus Doebele  bugfixing slowdown in win7, bugfixing creature cast screen, functionality for new skills (3 h)
;   20.11.2010 Markus Doebele  give new flaws to creatures, made creatures die again, keyboard bugfixing (3 h)
;   20.11.2010 Bernd Edler     made flaws effective for the remaining items
;                              added the new version of holy,wav and laaa.wav (all clean license now)
;                              made hirelings from tavern use get_creature procedure
;                              made protection against missiles stop dart/spear/axe traps
;                              made amulet of luck use it's power rating (3 h)
;   21.11.2010 Bernd Edler     made unified projectile animation
;                              made manual key release funcionality for main loop walking with global variable
;                              thus player will stop walking when discovering trap/hidden door/hidden treasure
;                              requiring to release cursor key and pressing it again to march on
;                              allow nexus spell on any floor tile
;                              fixed bug in melee attacks on hydra
;                              added sound and damage display for melee on hydra (7 h)
;   21.11.2010 Markus Doebele  keyboard bugfixing (1 h)
;   22.11.2010 Markus Doebele  made sword to ploughshares work on bows, display damage formula for attack spells,
;                              description for teleport fixed, energy of stones and transmigration cost item only when successful,
;                              chaos scroll fixed, thirst counter fixed (4 h)
;   22.11.2010 Bernd Edler     unsummon button for creatures
;                              hide creature skills in skill selection screen 
;                              changed hydra room from 8x9 to standard of 8x8 (4 h)
;   23.11.2010 Bernd Edler     added damage display to hydrazauber procedure
;                              added stats(str,dex..) to creatures
;                              kill creature together with its owner 
;                              initialise all creature variables
;                              removed secret door from swamp level
;                              fixed bug in thrown stones animation
;                              fixed level modifier "extreme hot/cold"
;                              fixed levelmod fierce_traps and magical darkness
;                              no_sneaking creature group flaw (9 h)
;   23.11.2010 Markus Doebele  bugfixing damage spells, set+display all mercenarys attributes (2 h)
;   24.11.2010 Bernd Edler     made creature use their min/max damage only if its stronger than weapon damage (if any) (1 h)
;   24.11.2010                 -------------------- 4.4.0 Released -----------------------------
;   24.11.2010 Bernd Edler     made skill selection screen wait for release of space bar as it's used in next screen
;                              fixed player numbers in player name and playing piece screens
;                              made aufstehen() use measured timing
;                              allow aufstehen() to animate from any tileset
;                              made summon spells use correct animation (3 h)
;   24.11.2010 Markus Doebele  close to all boxes replaced with sprites (2 h)
;   26.11.2010 Markus Doebele  restored code to create spell readme's (1 h)
;   26.11.2010 Bernd Edler     made all backup and ambush monster rise simultaneously
;                              made all monsters regenerate simultaneously (2h)
;   27.11.2010 Markus Doebele  experience+casting screen fixed (1 h)
;   27.11.2010 Bernd Edler     gave summoned dragon the ability to cast dragon fire spell
;                              fixed broken spells: refresh, neutralize poison
;                              enabled wounded hero
;                              removed some warnings from elice -Wall (5 h)
;   28.11.2010 Markus Doebele  fixed rest of elice -Wall warnings (2 h)
;   28.11.2010 Bernd Edler     fixed some start/stop drawing issues (2 h)
;   29.11.2010 Bernd Edler     fixed more start/stop drawing issues 
;                              fixed monsterlore keyboard controls
;                              added number keys to select field accept keys
;                              fixed out of range access from cancel spell casting (8 h)
;   29.11.2010 Markus Doebele  made weak fingers block other bow skills, save keyboard for select_field, earthen strength had no icon,
;                              made wounded hero display correct tile (2 h)
;   30.11.2010                 -------------------- 4.4.1 Released -----------------------------
;   01.12.2010 Markus Doebele  removed constants for keys (only used in keyboard.pbi) (1 h)
;   03.12.2010 Markus Doebele  different highscores for 1,2,3,4 players game, upload real version number to highscore (4 h)
;   03.12.2010 Bernd Edler     fixed issues in ambush/reinforcement animation
;                              put some active water monsters on the water in river levels
;                              allowed for ambushes over water (4 h)
;   04.12.2010 Markus Doebele  prepared homepage for highscores fitting player numbers (2 h)
;   19.12.2010 Bernd Edler     stopped invulnerability working on elemental,magical and poison damage
;                              gave players new stats: resistance: poison,fire,cold,lightning
;                              made protection spells give only power*5 % resistance instead of 100% (4 h)
;                              made magic and poison weakness flaws give -100 as resistance (1 h)
;   09.01.2011 Bernd Edler     fixed variable conflict with goddess of wisdom/healing and sanctuary background
;                              changed boots of fire/ice walking and witch queen amulet to give 20/40/60 resistance (3 h)
;   17.01.2011 Bernd Edler     allowed creatures to inherit many skills from caster if player took summoner skill
;                              made god of war/death/wealth/secrets work through those creatures too (3 h)
;   30.01.2011 Markus Doebele  Display spellschool for scrolls, unified draw_item function (3 h)
;   30.01.2011 Bernd Edler     made mesage log to be same for all players
;                              added missing keyboard_init's after crafting and alchemy
;                              allow options access with esc-key too
;                              replaced neighbour_offset procedure with a global array
;                              allowed neutralize poison spell to clear power*1 tiles (10 h)
;   31.01.2011 Markus Doebele  finished unified draw_item function (2 h)
;   01.02.2011 Bernd Edler     added missing high magic icon for unified item draw
;                              made altar to the gods have only one charge and not push player away
;                              stopped altar losing charges if offering is rejected
;                              allowed quick slot items to be used for offering 
;                              allowed equipped items to be used for offering
;                              made single mage crysolyt bonus work again (4 h)
;   01.02.2011 Markus Doebele  use unified item display for quickslots as well (1 h)
;   01.02.2011 Bernd Edler     removed warning from show_schnellinventory()
;                              made scrolls in merchant stock show spell-school icons too
;                              made options display windowed/fullscreen mode 
;                              (windows requires restart so effect not visible otherwise)
;                              fixed visible player numer in skill selection screen (4 h)
;   03.02.2011 Markus Doebele  lock skills fixed (1 h)
;   03.02.2011                 -------------------- 4.5.0 Released -----------------------------
;   06.02.2011 Markus Doebele  Display in online highscore which selections have been made (1 h)
;   02.03.2011 Bernd Edler     prevent generating player names like: player 1*somename
;   06.03.2011 Bernd Edler     fixed windowed mode for windows
;                              made summons cost 1/2 mana for summoner
;                              made step number for mouse movement have complete frame
;                              optional on-char step counter (5 h)
;   07.03.2011 Bernd Edler     fixed initial gold not being reset
;                              upped heirloom gold amount to 5000 (2 h)
;   10.03.2011 Bernd Edler     changed color scheme for save-game screen to prevent confusing it with load-game
;                              also put some distance between load and safe menue entries
;                              made options screen use full screen
;                              made the missing control options for the extra step counter (4 h)
;   16.03.2011 Johan Jansen    added norwegian translation
;                              added custom monster loading
;                              implemented monster spellbooks
;                              some code cleanup and optimizations
;   17.03.2011 Johan Jansen    fixed warnings and optimized through using ListSize instead of ListCount
;                              various improvements and cleanup to the combat routine code
;   20.03.2011 Johan Jansen    implemented quicksort and binary search algorithms. Added new spells and monsters
;                              various bugfixes
;   21.03.2011 Johan Jansen    rebalanced a number of skills. 
;                              centralized, restructured, optimized and cleaned up various sections of the code
;                              bugfixes, bugfixes and bugfixes!
;   22.03.2011 Johan Jansen    added 3 new skills for Way of the Archer (Blind Shot, Precise Shot and Arcane Shot)
;                              trap Lore now also gives +2 To Trap Lore (before it only disarmed traps)
;                              fixed a some bugs, one of the most serious being Max() procedure not actually working!
;   23.03.2011 Johan Jansen    it is now possible to have a negative luck score (i.e bad luck)
;                              added new Curse of Fortuna: reduces luck by 10
;                              fixed bug where unique monster sounds did not play
;                              implemented new darkness rendering code. Perception now slightly increases vision
;                              added experimental sound frequency effect to create variations in sounds
;                              monsters now only spawn in dark areas the player cannot see
;                              luck now decreases the chance of armor and weapons breaking
;                              changed #SKILL_CHARM trait to a #SKILL_CHARMIMMUNE (makes more sense)
;                              fixed issues when not in windowed mode
;   23.03.2011 Markus Doebele  Started with making game compile with elice again
;                              quicksort replaced by bubblesort again :( , enums fixed with dummy fields, listsize->ListSize (1 h)
;   24.03.2011 Johan Jansen    fixed some errors in attack calculation
;                              monster spawn rate reduced from 33% to only 10% (labyrinth was filling up too fast!)
;                              made monsters spawn more often in the lower levels in the labyrinth (+1% every 5 levels)
;                              made quicksort more elice compatible
;   25.03.2011 Johan Jansen    fixed some elice compatability issues. I'm depending on macros working!
;                              improved the stealing code
;                              perception now reduces chance of getting robbed (3% per perception)
;                              fixed a bug where monsters did not get bonuses from leader (i.e goblin king bonus)
;                              fixed the monster trait Unique not actually working
;                              elven blood now gives +20% magic resist
;                              added two new minor flaws: Illiterate and Unlucky
;                              improved the locked skill routines and added norweginan translation for all skills
;   26.03.2011 Markus Doebele  Fixed translations, highscore upload, made laby work on linux with purebasic again (2 h)
;   27.03.2011 Johan Jansen    fixed sneaking not being correctly calculated
;                              fixed A* not working
;                              fixed monsters melee attacking and casting spells at the same time
;                              reimplemented the optimized quicksort algorithm
;                              added 8 new goblin monsters
;                              fixed a bug in the random monster generation
;                              added two new water monsters and three new land monsters
;   27.03.2011 Markus Doebele  purebasic + linux bughunting, credits modified (2 h)
;   28.03.2011 Johan Jansen    Implemented feature request #0000172: add screenshots to savegames (3 h)
;                              Prepared default monster data for exporting (1 h)
;   29.03.2011 Johan Jansen    Fixed various Linux issues (1 h)
;   29.03.2011 Markus Doebele  Fixed custom monsters not loading on Linux
;   31.03.2011 Johan Jansen    Fixed fullscreen not working on Linux (1 h)
;                              Fixed bug with multiple desktops on fullscreen
;   31.03.2011 Markus Doebele  Linux + Fullscreen/Windowed Mode (1 h)
;   01.04.2011 Bernd Edler     made all .wav sounds work again by stripping tags from them
;                              also loading those directly now 
;                              pak was messing up sounds (no compression from .pak anyway)
;                              ogg still only producing noise. (3 h)
;   01.04.2011 Markus Doebele  Made title screen change languages again
;                              routine to draw text on sprites (first used to make playing piece screen faster) (3 h)
;   01.04.2011 Bernd Edler     repaired broken skill drops (hunter,paladin etc.)
;                              removed step counter from automap screen
;                              made sound use multi-channel
;                              converted wav files in custom monster folder to 16 bit and removed tags (damn PB wav)
;                              changed all line drawing to lineXY or box as
;                              line does not work under linux most of the time
;                              fixed bug in credits display (4 h)
;   01.04.2011 Markus Doebele  Transformed text in skills menu to sprites (2 h)
;   02.04.2011 Johan Jansen    Cleaned up sound loading procedure and implemented monster subtypes (1 h)
;                              All monsters now use the new monster system (3 h)
;                              Monster resistances are now in percentages
;                              The WATER trait is now a subtype
;   02.04.2011 Markus Doebele  Playing piece screen text as sprite, title of skills screen as sprite (1 h)
;   03.04.2011 Johan Jansen    Fixed skills not drawing on windows. (1 h)
;                              Did some optimizations and moved preloading to program startup
;                              Implemented a loading screen
;                              Fixed magic melee attacks blocked by magic resistance
;   04.04.2011 Bernd Edler     SDL input for linux full screen (8 h)
;   04.04.2011 Markus Doebele  transform text in inventory to sprites (4 h)
;   05.04.2011 Johan Jansen    More advanced random monster tables and some monster fixes (2 h)
;   05.04.2011 Bernd Edler     tri-state mouse release code (2 h)
;   07.04.2011 Bernd Edler     changed all resource pointers (sprites etc) to quads (causes errors else)
;                              replaced direct PB mouse call from walk animation with ReadInput()
;                              made invulnerability work on physical damage only
;                              added dalay to tile screen and walk animation (6 h)
;   07.04.2011 Markus Doebele  Included Richard again in title screen. He's back from the dead :D
;   07.04.2011 Johan Jansen    Fixed various random monster issues (1 h)
;                              Implemented new LEADER monster trait
;                              Fixed savegames not properly storing leader and unique monsters
;   08.04.2011 Johan Jansen    Added norwegian translation for tiles (1 h)
;                              Began implementing the Djinni room concept (3 h)
;                              Some optimizations and bugfixes
;                              New monster rebalancing and added new water monster: Sirene
;   09.04.2011 Bernd Edler     sprite bases text drawing method MyFrontcolor,MyDrawText
;                              as text drawing is too slow in PB
;                              used already in:old messages, cinfo, get player name (3 h)
;   09.04.2011 Markus Doebele  Updated phpBB to 3.0.8, 
;                              converted blocked skills+mainscreen+spellcastingscreen+optionscreen to MyDrawText (5 h)
;   09.04.2011 Bernd Edler     corrected random hit sounds to use 1-12 instead 0-11 
;                              fixed broken monster attack animation
;                              load/save template screen converted to MyDrawText (2 h)
;   10.04.2011 Johan Jansen    Fixed save games not working
;                              Began implementing more safer monster pointers instead of assuming monster_list() is always correct (1 h)
;                              Fixed numerous bugs and did some cleanup/optimization
;                              Fixed five different crash bugs (1 h)
;   10.04.2011 Markus Doebele  Bughunting, convert experience+freemagic+highscore screen to mytextdraw (4 h)
;   11.04.2011 Johan Jansen    Implemented the Djinni Lamp room (3 h)
;   11.04.2011 Johan Jansen    Did some bugfixes and improvements to the Djinni Lamp room (2 h)
;   11.04.2011 Markus Doebele  convert people+help+death screen + buttons to mytextdraw, made font work in linux (3 h)
;   11.04.2011 Bernd Edler     hopefully final bugfix for monster jump animation
;                              some text sprite central alignment
;                              allowed mimic,magic lamp and statues to stand on any floor
;                              fixed resistance init for monsters
;                              made monster's and player's resistances round damage normally .5 = 1 .4 = 0 (4 h)
;   11.04.2011 Markus Doebele  all remaining drawtext replaced with mydrawtext. monsterlore still missing (1 h)
;   12.04.2011 Johan Jansen    Fixed Lorebook not working properly with Illiterate characters.
;                              Some save game improvements and fixed animation speeds (1 h)
;                              Added five or so new monsters along with updating the random monster lists (1 h)
;   12.04.2011 Markus Doebele  download statistic for week and month, trader adapted to mydrawtext, textwidth issues (3 h)
;   12.04.2011 Bernd Edler     free magic screen fixed and prettyfied
;                              some textwidth fixes 
;                              fixed damage display (3 h)
;   12.04.2011 Markus Doebele  fixed some instant death spells (1 h)
;   13.04.2011 Johan Jansen    Various code and drawing optimizations (3 h)
;                              Proper clearing of text cache
;                              Fruit now gives some hydration. All foodstuffs can be either used to give nutrition (attribute 1)
;                              or hydration (attribute 2).
;                              Fixed reason of death not working properly when killed in combat.
;                              Fixed Area effect spells not working
;                              Fixed sleeping monsters not awaking if you attack and miss them
;   14.04.2011 Markus Doebele  bughunting, fixed color of natural mana, map breaks again (2 h)
;   15.04.2011 Johan Jansen    Bugfix to highscore upload trying to initialize network twice (caused crash)
;                              Some optimalizations and restructuring to make implementing the new labyrinth structure easier (1 h)
;                              Fixed two cosmetic inventory bugs
;                              Fixed draw_small_monsters() causing the game to crash (1 h)
;                              Fixed a sprite related crash bug
;                              Fixed sneak always working along with an initialization bug
;   15.04.2011 Markus Doebele  converted debug output to use test parameter, black roomtext (1 h)
;   15.04.2011 Bernd Edler     fixed spell_active(), making true light work again 
;                              corrected wrong init logic for potions and mushrooms
;                              fixed description for armor (2 h)
;   16.04.2011 Johan Jansen    Fixed prison room bug
;                              Fixed damage blob bug for true damage
;                              Some minor issues resolved
;   16.04.2011 Bernd Edler     added missing end_screen in walk animation
;                              corrected #NR_OF_OPTIONS
;                              converted keyboard_string() to use standard keyboard methods
;                              does work with SDL now too (3 h)
;   16.04.2011 Markus Doebele  changed title to free pictures, added shadow to text in title screen, sqlinjection countermeasures
;                              less magical treasure in island level (3 h)
;   17.04.2011 Markus Doebele  replaced grey boxes with colored text in spells, freemagic, options, people, itemmenue
;                              illiterate characters get a message for scrolls from trader
;                              changed resistance formula to be resistance*3+50% (3 h)
;   17.04.2011 Bernd Edler     implemented illusionary walls
;                              with these the illusionary walls level mod is doable even for unobservant players
;                              fixed exploding monsters
;                              fixed shield spell effect
;                              fixed protection spells power rating (7 h)
;   18.04.2011 Johan Jansen    Fixed a typo
;                              Fixed some memory leaks
;                              Fixed some levelup bugs
;                              Added new food item: Tofu
;   18.04.2011 Markus Doebele  put all ich_trage into attributes.pbi (+new one for itemtype), nailpits refresh fixed
;                              magician+outcast, search+include ogg's for special levels (Extended version)
;                              removed box'es from experience+highscore screen, loading screen for sounds improved (4 h)
;   19.04.2011 Johan Jansen    Optimized music loading procedures (1 h)
;   19.04.2011 Bernd Edler     made poison amount from poison tiles stored in stat1
;                              made amount in poison rune trap > poison in swamp > poison foq level modifier
;                              level / 5, level / 7, level / 10 thus all increasing for deeper levels
;                              only monsters generated at level start, rising bones/water and from rooms drop items now
;                              to stop loitering in low levels to harvest (2 h)
;   20.04.2011 Markus Doebele  Changed loading sceen to legal picture, new picture for lavacavern (1 h)
;   21.04.2011 Johan Jansen    Some refactoring and message handling (1 h)
;                              Added extended version logo (may need improvement)
;                              Fixed monster lore graphics bug
;                              Implemented mouse scrolling for spell list, free magic, skill list and option menu (not implemented for SDL)
;   21.04.2011 Markus Doebele  new pictures for prison+illusions+hydra+spider (3 h)
;   22.04.2011 Markus Doebele  new pictures for goblinlair, end screen fixed, critical hits fixed, 
;                              stopped sounds and modules for new levels, ranged hit chance in cinfo screen (5 h)
;   22.04.2011 Johan Jansen    fixed a crash bug
;                              added custom monster loading in Extended mode (1 h)
;                              fixed monster lore screen
;   22.04.2011 Bernd Edler     fixed ice arrows
;                              fixed zen bow
;                              fixed ranged criticals
;                              cursor for save game name (3 h)
;   23.04.2011 Markus Doebele  Bow ratings in cinfo screen completed, note if no bow carried (3 h)
;                              New pictures for thieves den, traps, help (ca 1 h)
;   23.04.2011 Bernd Edler     fixed show_invisible
;                              made find_trap,doors,treasure 3 different procedures correcting calculation
;                              more archery fixes (4 h)
;   24.04.2011 Johan Jansen    fixed spelunker bug for monsters standing on exit
;                              made PlayerGetVision() return pixel vision instead of tile distance
;                              fixed some translations
;   24.04.2011 Markus Doebele  minimum sight fixed, item dropping working again (1 h)
;                              release scripts improved (normal+extended version) + pbcompiler in linux (1 h)
;   24.04.2011 Johan Jansen    Fixed spelunking bug
;                              Finished all the norwegian translation (3 h)
;   24.04.2011                 -------------------- 4.6.0 Released -----------------------------
;   25.04.2011 Markus Doebele  mousewheel scrolling for help (1 h)
;   26.04.2011 Johan Jansen    began porting to new datastructure for the labyrinth (2 h)
;   26.04.2011 Bernd Edler     updated 64bit release scripts
;                              prevented creature being on a different level than the player (3 h)
;   27.04.2011 Johan Jansen    massive changes to the code! (7 h)
;   27.04.2011 Markus Doebele  extended icon for linux version (1 h)
;   28.04.2011 Johan Jansen    Fixed a number of crash bugs (2 h)
;                              Fixed merchants (1 h)
;                              Implemented random seeds and ported remaining stuff to new labyrinth structure
;                              Fixed monster ranged attacks and optimized attack algorithm using new monster system
;                              Fixed duplicate exit bug (1 h)
;   28.04.2011 Markus Doebele  Used "Preferences Lib" to parse settings file (2 h)
;   29.04.2011 Markus Doebele  Fixed options (1 h)
;   29.04.2011 Johan Jansen    Rewrote and fixed the drawing routines
;                              Fixing loading and saving (WIP) 1h
;   29.04.2011 Bernd Edler     fixed auto map
;                              fixed treasure placement
;                              fixed shovel
;   30.04.2011 Johan Jansen    Fixed more on loading and saving (2 h)
;                              Heavy optimizations to Labyrinth generation. Worst case now takes only 2 seconds (less than 400 ms average)
;   30.04.2011 Markus Doebele  Fixed crash bug in laby gen (2 h)
;   01.05.2011 Markus Doebele  New version notifier (3 h)
;   01.05.2011 Markus Doebele  New version notifier, title screen and keyboard layout (3 h)
;   01.05.2011 Bernd Edler     fixed special_field loop
;                              fixed broken floor under mushrooms
;                              fixed level pointer in room code
;                              stopped sleeping and friendly monsters attacking us with ranged attacks
;                              made mushrooms use proper floor tile
;                              archery crash fixed
;                              fixed calculation of ranged combat stats
;                              removed ammunition eating from inside stat calculation
;                               (stopping cinfo from eating ammu) (5 h)
;   02.05.2011 Johan Jansen    Implemented Join Server screen.
;                              New Labyrinth generation algorithm (4 h)
;                              More networking code done (2 h)
;                              Implemented functional networking (but with syncing problems) (5 h)
;   04.05.2011 Markus Doebele  Display version and date in new version notifier (1 h)
;   04.05.2011 Johan Jansen    Mutexes for multithreaded networking
;                              Trying to implement a more robust network synchronization system (3 h)
;   05.05.2011 Johan Jansen    fixed monsters shooting through walls
;                              fixed always winning after level 2
;                              some improvements on the Foxie Maze Algorithm
;   05.05.2011 Markus Doebele  Explain what we learned from lore books, remove throwing weapon only when space to place it
;                              use ranged procedures for throwing as well (3 h)
;   06.05.2011 Markus Doebele  Made dragon room appear only above level 8, made message from portculis say "try again"
;                              chat for laby page, hungarian translation (messages, spells) (5 h)
;   06.05.2011 Johan Jansen    various optimizations to improve network performance
;   07.05.2011 Markus Doebele  hungarian translation (skills, items, monsters, fields) (8 h)
;   07.05.2011 Johan Jansen    Improved the credits screen (1 h)
;                              Improved skill locking
;                              Rebalanced Dodge and Blind Shot. Added skeleton structure for Vegetarian skill. (1 h)
;                              Fixed Spanish and German monster names being swapped
;                              Fixed missing norwegian translation
;   08.05.2011 Bernd Edler     pixel perfect light radius tile visibility, 
;                              new LOS calculation still not done yet (3 h)
;   08.05.2011 Markus Doebele  New skill: No Magic, Animation for rain, fixed arcane power, forgotten password (homepage) (4 h)
;   08.05.2011 Johan Jansen    Some improvements on FMA labyrinth generation
;                              Implemented Vegetarian flaw (1 h)
;                              Some improvements for foodstuff inventory description
;                              Implemented Extended Version only skills
;                              Various minor fixes
;                              Fixed potion and mushroom randomization
;                              Stealing waterskin only steals 1-2 sips
;   09.05.2011 Johan Jansen    Added 7 new monsters for extended version (grand total of 14)
;                              New Flaw for Extended version: Gluttony (doubles hunger rate) (1 h)
;   10.05.2011 Johan Jansen    Toughness now reduces damage by 33% instead of 25%. Toughness also allows damage to be reduced
;                              to zero (monsters normally always deal minimum 1 damage 50% of the time)
;   10.05.2011 Markus Doebele  Added proper paypal handling to homepage (4 h)
;   11.05.2011 Johan Jansen    No Magic now removes your mana pool and you cannot level Spell Circle or Spell Power
;                              Veteran now starts with Morningstar instead of Longsword
;                              Bugfix: Gravestones now spawn undead instead of water monsters
;   12.05.2011 Johan Jansen    Improved the Template Save/Load screen
;                              Cartography no longer needs an item to work
;                              First Aid skill now also increases the effectivity of Healing Herbs
;                              Improved the Unarmed Combat skill
;                              Added new secondary skill: Fast Learner (Extended Mode only) 
;   12.05.2011 Markus Doebele  Fixed scrolling background for Win XP, replaced all messagerequesters with printn,
;                              upload cause of death as string for new monster system, max valus+cinfo
;                              fixed max values for atttributes in cinfo screen (3 h)
;   13.05.2011 Bernd Edler     line of sight algorithm 
;                              made treasure hunter work with new LOS (20 h)
;   13.05.2011 Johan Jansen    Bughunting! (3 h)
;   14.05.2011 Bernd Edler     made melee criticals play hit sound
;                              corrected encumbrance calculation for melee
;                              made ranged attack consider monster defense and encumbrance and duelist and battlelust (2 h)
;   14.05.2011 Johan Jansen    Fixed automap bugs
;                              Fixed spawning inside walls when going up stairs (2 h)
;                              Added new Witchcraft spell: Toad (1 h)
;   14.05.2011 Bernd Edler     added illu-walls to iswall()
;                              refined astar routing logic ( will route through door if you have lockpicking etc. )
;                              new area based light radius calculation (1 h)
;   14.05.2011 Johan Jansen    implemented template decriptions (2 h)
;   14.05.2011 Markus Doebele  Make use of express checkout paypal api, translations (3 h)
;   15.05.2011 Bernd Edler     fixed off by one in getfreetile() causing things not placed though still room
;                              fixed messages for poison/trap lore and made fast learner work on those
;                              fixed light radius for torches/lamps going out 
;                              made sorcery halve chance to botch a spell
;                              changed botch damage formula (4 h)
;   15.05.2011 Markus Doebele  Filled all gaps with english (2 h)
;   16.05.2011 Johan Jansen    Fixed loading games
;                              Implemented new summoning spell
;                              Summoned monsters now scale with Spell Power (2 h)
;   16.05.2011 Bernd Edler     made damage_type_magic and changed some player/monster spells to that
;                              added missing dispel flag to spells
;                              made new color for different damage types
;                              fixed monster double attacks
;                              fixed items appearing on walls (5 h)
;   17.05.2011 Johan Jansen    fixed Merchant skill not working
;                              fixed graphics glitch when scoring critical hits
;                              new druid spell: Summon Elder Fey (summons forest creature that can cast spells)
;                              fixed template save/load error
;                              you can now delete templates in the new load and save template screen
;   17.05.2011 Bernd Edler     lore screen layout brushup
;                              fixed lore screen text collision
;                              fixed lore screen identify unknown potions/mushrooms
;                              fixed credits screen residues
;                              fixed playing piece selection cursor (2 h)
;   18.05.2011 Johan Jansen    fixed a specific Magic Lamp wish from breaking the game
;                              new spell: Conjure Djinni (summons a servant that can cast Basic Magic)
;                              new item: Magic Lamp (summons a djinni)
;                              The "I wish for you to be free" wish from the magic lamp room now gives the player the new Magic Lamp item (2 h)
;                              Teleport now no longer costs item. Can be cast up to 3 times per level.
;   18.05.2011 Bernd Edler     made battle lust and duelist work for melee only
;                              made monster spawn and blind shot work with new visibility method (1 h)
;   19.05.2011 Bernd Edler     stopped trap removal and similar stuff from removing monsters
;                              made resistance display colored
;                              changed text color for true and lighting damage display (2 h)
;   20.05.2011 Johan Jansen    Fixed room trainers not working
;   20.05.2011 Bernd Edler     fixed player change
;                              fixed small trader+staff piece generation (1 h)
;   21.05.2011 Markus Doebele  New picture for trainers, updated credits (1 h)
;   21.05.2011 Bernd Edler     made levels be properly pre-generated
;   22.05.2011 Johan Jansen    added new artwork for magic lamp room (1 h)
;   22.05.2011 Markus Doebele  Include new hungarian translations (1 h)
;   22.05.2011 Bernd Edler     fixed clipping in rising animation
;                              tweaked animation speed values
;                              made djinn keyboard control work 
;                              corrected coordinate calculation in area attack (3 h)
;   24.05.2011 Johan Jansen    added a couple of new spell effects both sound and graphical (1 h)
;   24.05.2011 Markus Doebele  Save position in experence screen in player structure (1 h)
;   24.05.2011 Bernd Edler     fixed throne room/djinn room exit opening (2 h)
;   25.05.2011 Markus Doebele  Highscore upload fixed (1 h)
;   25.05.2011 Johan Jansen    Fixed some translations
;                              Added some new random treasure code (2 h)
;                              New item: Heavy Crossbow
;                              Added new procedures for drawing grayscale sprites
;                              New visual effect for petrify effects
;                              New visual effect for death gaze (1 h)
;                              Fixed a crash bug
;   25.05.2011 Bernd Edler     made djinn walls remove items/monsters
;                              allowed to end turn in charge mode by clicking on char
;                              some los update fixes (1 h)
;   26.05.2011 Markus Doebele  Fixed silver/gold key (1 h)
;   26.05.2011 Johan Jansen    Fixed some translation errors that caused other languages to show instead of english
;                              Prismatic Spray now deals random damage type (Fire, Ice, Lightning, Cold, Poison or Magic) to each monster
;                              Disintegration spell can now destroy doors
;                              Fixed crash bug for ambushing water monsters
;                              Freeze Water is now level 6 and costs only 1 mana (was level 10)
;                              Dehydration spell can now evaporate water tiles (now level 10 spell - was 6 before). Costs 4 mana instead of 2
;                              Fixed Dehydration, Wither and Pestilence spells not working
;                              New spell effect for Word of Death
;                              New sound effect for ice spells (2 h)
;                              New Star Magic spell: Cosmic Blast (1 h)
;                              New extended version logo
;   27.05.2011 Markus Doebele  Illusion, invisibility effects fixed, load template button size, hungarian translation completed, maps only once per level (1 h)
;   27.05.2011 Johan Jansen    Fixed armor logic error (armor reduced too much damage)
;                              New spell: Stone Skin (earth magic)
;                              Better code for grayscale sprites
;                              Some last minute fixes before the big release! (3 h)
;   27.05.2011 Bernd Edler     fixed hydrazauber ,hydra_cut/grow_head procedures
;                              fixed broken keyboard after crystal ball usage
;                              fixed damage display for lightning damage
;                              stopped using translucent sprite in linux full screen (doesn't work) (2 h)
;   27.04.2011                 -------------------- 4.6.1 Released -----------------------------
;   28.05.2011 Johan Jansen    Added new school of magic: Time Magic (4 h)
;                              Improved effects and logic for Reverse Time
;                              New Spells for Time Magic: Time Stop, Slow Time, Haste
;                              Improved graphic for Teleport Anchor
;   28.05.2011 Markus Doebele  Show other player stats in multiplayer game, buttons to switch between cinfo and inventory (2 h)
;   30.05.2011 Bernd Edler     fixed load game
;                              store last inv pos in player struct
;                              made cartography show only fixed level features
;                              allowed cartography to be used several times (2 h)
;   31.05.2011 Bernd Edler     fixed problem with half visible tiles and special senses
;                              added los updates after opening doors with a key (2 h)
;                              map mode switching (2 h)
;   31.05.2011 Johan Jansen    Time Magic no longer appears in scrolls or free magic while playing non-extended mode
;                              Fixed some hungarian and norwegian translations appearing in english mode (2 h)
;                              Added new Air Magic spell: Disintegration Field (Disintegrate in a 3x3 area)
;                              Fixed Vacum spell not working!
;                              Reworked Hurricane spell (Air Magic)
;                              New sound effects for light spells
;   01.06.2011 Markus Doebele  New picture for forge, online highscore + no entries, new ballsize for firebolt, new option for versioncheck (1 h)
;   01.06.2011 Johan Jansen    Fixed alpha blending sprites on Linux systems
;                              Music volume tuned down with 75%
;                              Added new Illusion Magic spell: Counterspell (3 h)
;                              Fixed crash bug for Unearth Treasure
;                              Added 3 new extended-mode only monsters
;   02.06.2011 Markus Doebele  Access options from title (1 h)
;   02.06.2011 Johan Jansen    4 additional extended-mode only monsters! (1 h)
;                              Fixed a crash bug
;                              Changed Udjat Eye skill into the Experienced skill
;                              Fixed two teleporters spawning on the same place
;                              Implemented new random treasure system (4 h)
;   03.06.2011 Markus Doebele  Sounds of special levels (1 h)
;   04.06.2011 Bernd Edler     made special levels use monsters from their special list
;                              new item: magic rope. normal rope only usable once
;                              resolved inescapable teleporter loops 
;                              fixed perception skill not rising maximum
;                              made armor encumbrance relative (5 h)
;   05.06.2011 Johan Jansen    Added two new powerful magical items: Robe of the Archmagi, Nightslayer (axe). 
;                              Added new light source: Candle
;                              New heavy armored boots: Plated Greaves (2 h)
;   05.06.2011 Markus Doebele  Selected items in Win XP, Deselect unusable options in options when called from title (1 h)
;   06.06.2011 Bernd Edler     stopped magic armor counting as magic weapon
;                              made constitution,mana skill rise maximum HP/Mana to 200 
;   06.06.2011 Markus Doebele  Don't display unusable options, big monsters part 1, new monstertrait: NOSPAWN (4 h)
;   07.06.2011 Bernd Edler     replaced lots of gettile()\X with getTileX() (2 h)
;   08.06.2011 Markus Doebele  new monstertrait: IMPASSABLE, big monsters part 2 (1 h)
;   09.06.2011 Bernd Edler     fixed missing stat update for ranged in cinfo
;                              fixed archery "blind shot" code
;                              made multi-part monsters work in load/save game
;                              fixed off-by one if automap-cartograph mode
;                              fixed monster drops not getting saved (5 h)
;   09.06.2011 Markus Doebele  Fixed crash bug in laby generation, upload os and x86/x64 (3 h)
;   09.06.2011 Johan Jansen    Fixed some translations and minor issues (1 h)
;   10.06.2011 Markus Doebele  Bughunting/Fixing (3 h)
;   10.06.2011 Johan Jansen    New CRC32 checksum calculation code (3 h)
;                              Some monster and spell rebalancing
;                              Fixed a crash bug with the Open spell (1 h)
;                              Misc bugfixing
;   10.06.2011 Bernd Edler     fixed star floor not recognised in is_floor()
;                              made add poison do accurate average damage rounding (1 h)
;   11.06.2011 Bernd Edler     fixed some levelmods not working 
;                              fixed mistyped monster name for swamp list
;                              added los update for smashing ice blocks
;                              fixed spike pits piercing
;                              some input fixes (4 h)
;   11.06.2011 Markus Doebele  Update Notifier fixed, bughunting, new attribute is_floor for tiles (3 h)
;   11.06.2011 Johan Jansen    Fixed some huge memory leaks
;                              Implemented percentage progress display for loading and saving games
;                              Fixed long delay in Armageddon spell
;   13.06.2011 Markus Doebele  Fixed "no room for nexus" bug (1 h)
;   13.06.2011                 -------------------- 4.6.2 Released -----------------------------
;   13.06.2011 Johan Jansen    Fixed so that magical weapons can properly harm Ghosts
;                              Fixed so that Sturdy doesnt count towards Life Limit (1 h)
;   13.06.2011 Bernd Edler     fixed some time school icon for merchant
;   15.06.2011 Johan Jansen    Began implementing item durability. 
;                              Sorted items in init_items.pbi according to itemtype
;                              Some restructuring and code cleanup
;                              Added new merchant
;                              New inventory system to standarize item structure (4 h)
;                              Tools break chance now depend on number of times used 
;   16.06.2011 Johan Jansen    Added new merchant
;                              Fixed monster poison and disease not working
;                              Fixed curse of Gaia not working
;                              Implemented the Durability system (probably needs tweaking)
;                              New trader room (1 in 5 chance)
;                              Merged Casting in Armor with Fighting in Armor
;                              Fixed some merchants not working properly
;                              Added new Lore type: Demonlore
;                              Added new weapon item: Maul (4 h)
;   17.06.2011 Johan Jansen    Improved the Big Monster concept (4 h)
;                              Added new Reason of Death: Disease
;                              Implemented item duration (for summoned items)
;                              Began implementing weapon enchantments (5 h)
;                              New item: Sunstar (fire + light morningstar)
;                              3 new magic armors and 3 new magic kite shields
;                              New Items: Adventurer's Hat, Helm of Mana, Gloves of Pickpocketing (2 h)
;   18.06.2011 Johan Jansen    New Black Magic spell: Vampiric Aura
;                              New Fire Magic spell: Inferno
;                              New Druid Magic spell: Reincarnation
;                              7 new Extended Mode monsters (3 h)
;   19.06.2011 Johan Jansen    Cleaned up and improved spell procedures (3 h)
;                              No longer lose scrolls and mana if spell is aborted or cannot be cast due to level limit
;                              No longer lose sacrificed items if spell is aborted or item not valuable enough
;                              Various optimizations
;                              Using the Nexus now removes summoned items
;                              Items like Head of the Medusa, Trap Toolkit, Lockpicks, etc. should no longer trigger metamagic
;                              New graphic for Red Dragon and Calligraphie Kit (1 h)
;                              New craft/enchanting system for weapons
;                              Fixed crash bug for poisoned monsters
;                              Telekinesis and Open moved from Druid to Illusion
;                              Bird Shape is now Druid Magic (was Illusion)
;                              Summon Bird moved from Druid to Air Magic (4 h)
;                              New Star Magic spell: Blessing of the Stars
;                              New Druid spell: Calm
;                              Fixed keyboard and mouse scrolling not working in Enchant Weapon screen
;   19.06.2011 Bernd Edler     fixed monster name for spawn
;                              made potion permutation switch minlevel too
;                              fixed poison attacks from monsters (2 h)
;   19.06.2011 Johan Jansen    Fixed a shapechange bug
;                              New Illusion spell: Nightmare
;                              New Fire magic spell: Soul of Fire (2 h)
;   20.06.2011 Johan Jansen    Fixed numerous bugs and issues
;   20.06.2011 Markus Doebele  Removed some graphical glitches from new items, Greater Demon started (2 h)
;   20.06.2011 Johan Jansen    Fixed some translation problems (1 h)
;                              New item: Talisman of the Sun
;                              New item: Book of Sorcery
;   21.06.2011 Johan Jansen    Monster Lore now displays subtype of monsters
;                              Fixed some Monster Lore bugs with monster types
;                              Fixed graphics glitch
;                              Some code cleanup
;                              Fixed crash bug in archery (2 h)
;                              New CRC32 checksum security system
;   22.06.2011 Johan Jansen    Fletchery can now be used to enchant ammunition with Gems
;                              Rebalanced some spells
;                              Fighting in Armor is now a 'Way of the Adventurer' skill
;                              Goddess of Wisdom and Health now give double MaxLife and MaxMana (+2 instead of +1)
;                              Poisoned monsters work more like players now
;                              Monsters can now be poisoned at the same time as other statuses (Alert and Poisoned for example)
;                              New Item: Doombringer (2h axe)
;                              Added new ingame descriptions of what each Fighting Style does
;                              Fighting Styles has been reworked and significantly improved
;   22.06.2011 Markus Doebele  Place staff pieces in different rooms (1 h)
;   23.06.2011 Markus Doebele  Finished staff pieces rooms (2 h)
;   23.06.2011 Johan Jansen    Fixed Chaos not working
;                              Repair skill now costs some gold to use (cost per point = 50% of item value divided by max durability)
;   24.06.2011 Bernd Edler     fixed meta magic not working
;                              fixed item spell not being reset 
;                              fixed LOS calc for monster ranged attacks
;                              allowed monsters to have more than 1 ranged attack method
;                              gave hydra some ranged attacks
;                              partial fix of variable power items (6 h)
;   24.06.2011 Johan Jansen    New boss room: The Greater Dragon (Staff piece!)
;                              Merged IMPASSABLE and NOSPAWN into BOSSMONSTER
;                              Monsters with BOSSMONSTER are now immune to certain spells and effects
;                              Did some optimizations to reduce memory usage by 20% and increase monster loading speed
;   25.06.2011 Bernd Edler     fixed lore books
;                              fixed room generation
;                              fixed floor after dig treasure
;                              fixed description of items with variable stats 
;                              made spell item sacrifice value adjustable (3 h)
;   26.06.2011 Johan Jansen    Began implementing Item Pointer system. WORK IN PROGRESS!! (4 h)
;                              Fixed various inventory bugs
;                              Other item pointer fixes and improvements (4 h)
;   26.06.2011 Bernd Edler     fixed summoning creature filling mana and HP
;                              high magic spell level adjustments
;                              proper min/max damage for archery (2 h)
;   27.06.2011 Bernd Edler     enable explicit for skills.pbi (1 h)
;   27.06.2011 Johan Jansen    Improved get_chance buffer added new buffer for breaking items and resisting spells, poison and death gaze (1 h)
;                              Added unique random number buffers for Monster Spawning and Treasure Generation
;                              Sneaking now uses random buffers to generate success chance
;                              Various bugfixes
;   28.06.2011 Johan Jansen    Fixed magic resistance not working against many spells (1 h)
;                              Fixed identify logic
;                              Implemented proper main loop logic using FSM structure (1 h)
;   28.06.2011 Bernd Edler     more enable explicit (4 h)
;   30.06.2011 Bernd Edler     more enable explicit (2 h)
;   01.07.2011 Markus Doebele  New attribute for fields -> interaction, fixed init random buffers bug (1 h)
;   01.07.2011 Johan Jansen    Added new spell icons and drawing routines (4 h)
;   01.07.2011 Bernd Edler     more enable explicit with a bunch of bugfixes (2 h)
;   02.07.2011 Johan Jansen    Implemented new quickslot system (3 h)
;   02.07.2011 Markus Doebele  Fixed options menu not working, armor max_protection fixed (1 h)
;   03.07.2011 Johan Jansen    Various crash fixes
;                              Active spells is now a linked list in the player structure (2 h)
;                              You can now drag spells into quickslots
;                              Fixed quickslots activating while dragging stuff over them
;                              Fixed crash bug
;                              Fixed enchantment icons
;                              Some spell fixes and rebalancing
;   04.07.2011 Johan Jansen    New skill menu for quickbar
;                              Fixed player death bug
;   04.07.2011 Markus Doebele  Roomeditor started (2 h)
;   05.07.2011 Bernd Edler     more enable explicit with a bunch of bugfixes (2 h)
;   05.07.2011 Johan Jansen    New sound for Mystic Attack
;                              Fixed keyboard in the new skill screen
;   05.07.2011 Bernd Edler     finished! enable explicit (3 h)
;   05.07.2011 Markus Doebele  Roomeditor extended (2 h)
;   06.07.2011 Johan Jansen    You are now guaranteed to encounter a trader with the Merchant skill at least once per 6 levels
;                              Fixed trader crash bug (1 h)
;                              Fixed some inventory bugs
;   06.07.2011 Bernd Edler     fixed bugs in select_inventory and draw_item_inventory (3 h)
;   07.07.2011 Markus Doebele  Fixed skill menu displaying one line too much (1 h)
;   07.07.2011 Johan Jansen    Improved some spell icons
;                              Added numbers to quickbar slots
;                              Fixed monsters attacking after player died
;                              Fixed a few bugs with the monster Steal spell (no longer steals waterskins or staff pieces for example)
;                              Fixed Basic Magic appearing as Combat Training in Free Magic screen
;                              Leyline Contacts now doubles effectivity of Crysolites
;                              Fixed incorrect message when using crysolites (2 h)
;   08.07.2011 Johan Jansen    Spell Weaving can now be dragged to the quickbar
;                              Spell description now show max castings per level
;                              Items sold to merchants are now identified
;                              Fixed some strange cutoffs in spell descriptions
;                              Improved Free Magic screen
;                              Improved some skill and spell icons
;                              Minor bugfixes (1 h)
;   08.07.2011 Markus Doebele  Fixed graphical glitches, file for testswitches, fixed drain life giving life over max (3 h)
;   08.07.2011 Bernd Edler     re-implemented identifying items
;                              fixed a stack of merchant screen bugs (4 h)
;   09.07.2011 Markus Doebele  Missing translations (1 h)
;   09.07.2011 Bernd Edler     fixed ranged weapon stat display
;                              new icon for summon fire/water elemental
;                              more archery fixes 
;                              let ammunition display it's enchantments (4 h)
;   10.07.2011 Johan Jansen    Fixed trader Buy button not working
;                              Fixed keyboard getting messed up after using skills from quickbar
;   11.07.2011 Markus Doebele  Made fire damage iceblocks again, made character show right icon when player is shapechanged (2 h)
;   12.07.2011 Markus Doebele  Changes for release, message when summoned items disappear, solved checksum error on linux (2 h)
;   13.07.2011 Markus Doebele  All monsters without blood have 100% poison resist now, extended roomeditor (3 h)
;   13.07.2011 Johan Jansen    New GUI procedures for buttons (only main screen buttons and menu screen buttons so far)
;                              Fixed some minor keyboard problems
;   14.07.2011 Markus Doebele  extended roomeditor, fixed weapon poisoning (1 h)
;   14.07.2011 Bernd Edler     fixed splitting and stacking of items
;                              fixed item description
;                              made fletchery give more arrows on deeper levels
;                              changed some useless arrow enchatments
;                              made inventory screen redraw after doubleclick only (6 h)
;   15.07.2011                 -------------------- 4.6.3 Released -----------------------------
;   15.07.2011 Bernd Edler     fixed description of enchanted weapons
;   16.07.2011 Markus Doebele  transformed all constants to upper case, improved release scripts to check current date (2 h)
;   16.07.2011 Johan Jansen    New system for curses. You can now have more than 1 curse active at the same time
;                              Curses now display duration
;                              Active curses can now have spell icons like active spells
;                              Added more room for active enchantments and effects by removing logo (4 h)
;                              New skill: Favoured of the Gods (extended mode only)
;   17.07.2011 Johan Jansen    New spell: Genocide
;                              Improved some spell icons
;                              Fixed bug where monster uniqueness and extinction was not saved, loaded or reset between games (3 h)
;                              Fixed crash bug when selecting Heirloom skill
;                              Fixed an exploit with the Experienced skill in multiplayer
;                              Leader, Mage Lord and Pathfinder now scale with attribute level (+1 extra bonus per 4 points)
;                              Implemented fumbling (1 h)
;                              Fixed incorrect message for Goddess of Healing and Wisdom
;   17.07.2011 Markus Doebele  Translations, csv creation simplyfied (1 h)
;   18.07.2011 Markus Doebele  Buttons for pageup/pagedown in readmes and spellmenu (2 h)
;   18.07.2011 Johan Jansen    Implemented and restructured some networking code (4 h)
;   19.07.2011 Markus Doebele  Switch tiletypes for roomeditor (1 h)
;   20.07.2011 Markus Doebele  Include Roomeditor into maincode, greater demon not below level 20 (1 h)
;   20.07.2011 Bernd Edler     fixed sdl mouse and load game procedure (2 h)
;   22.07.2011 Johan Jansen    Implemented proper crash report and error logging (less likely to get a random segfault)
;                              New save game recovery option if the game crashes (automatically tries to save game if it crashes)
;   22.07.2011 Markus Doebele  Add monsters to roomeditor (1 h)
;   23.07.2011 Johan Jansen    Fixed skill descriptions (3 h)
;                              Fixed skill screen exploit and some minor skill screen bugs
;                              Reduced download size with about 2 MB
;                              New monster trait: Paralysis
;                              Fixed level up bug
;                              Fixed bug where Defensive Fightingstyle gave +100% dodge per Attack sacrificed instead of +10%!!
;                              New features in Monster Lore screen: monster level, your actual chance to dodge or hit monster (1 h)
;                              Monster Lore now displays monster level and health bar in the main screen
;                              Fixed feather fall spell not working
;   23.07.2011 Markus Doebele  Add monsters to roomeditor (part 2), new option for new positions for tooltips in dobutton
;                              laby structure for roomeditor (3 h)
;   23.07.2011 Johan Jansen    Picking No Magic now locks Native Sorcery
;   24.07.2011 Markus Doebele  Monsters can be placed in roomeditor, fixed freemagic+experienced (3 h)
;   24.07.2011 Bernd Edler     fixed free magic and experienced skill (1 h)
;   25.07.2011 Markus Doebele  Added layers to roomeditor (tiles, monsters, items), display+place items (5 h)
;   25.07.2011 Johan Jansen    Cross-platform implementation for error handling (1 h)
;   26.07.2011 Markus Doebele  Edit/placement-mode for roomeditor (2 h)
;   26.07.2011 Johan Jansen    Fixed a division by 0 error
;                              Improved Native Magic by adding +25% cast chance
;                              No Magic is now exclusive to Goddess of Wisdom and God of Death
;                              Optimized drawing procedures
;                              Added new timeglass cursor while game is loading
;                              Fixed bug where you could activate GUI components while animations were being played
;   27.07.2011 Johan Jansen    Added new gambler NPC (3 h)
;   28.07.2011 Markus Doebele  Implement Triggers (3 h)
;   29.07.2011 Johan Jansen    New gambling game: Lucky Number Thirteen cardgame (2 h)
;                              Implemented feature request #0000292: make select field auto target nearest monster
;                              Added new skill: Diplomacy (Extended Version only)
;                              Fixed so that Gambler doesnt talk with Outcasts
;   29.07.2011 Bernd Edler     refined select field auto targeting (1 h)
;   29.07.2011 Markus Doebele  Fixed crash when resolving a trigger, witch writes roomtext again, one time triggers (2 h)
;   30.07.2011 Johan Jansen    Added new tiletype: Altar (gives bonus depending on your divinity)
;                              Minor bugfixes (2 h)
;   30.07.2011 Markus Doebele  Display new tiles in map as well, New design for wiki (part 1) (2 h)
;   31.07.2011 Johan Jansen    Fixed some graphical glitches
;                              Added new Time Magic spell: Time Snatch
;                              New time traveler items: Grenade, Laser Rifle (2 h)
;                              Fixed bigmonsters not drawing on the automap
;                              Added 4 new monsters for Basic Version (non-extended)
;                              7 new monsters (extended mode only)
;   31.07.2011 Markus Doebele  fixed some glitches, translations, Disintegration+bigmonster, actual lp+bigmonster, vars to english (3 h)
;   31.07.2011 Johan Jansen    Improved some spell icons
;                              Added some more monsters
;   31.07.2011 Bernd Edler     fixed crash in monster_lore (1 h)
;   01.08.2011 Johan Jansen    Fixed so that bigmonsters dont take full damage from AoE spells
;                              Fixed minor bug where Armor Mastery had wrong color
;   01.08.2011 Markus Doebele  translate spellconstants to english, fixed destroy iceblocks with spells (3 h)
;   02.08.2011 Markus Doebele  constant reminder of extended version, option to change language, fixed starsight (3 h)
;   03.08.2011 Markus Doebele  fixed disappearing lifebars, fixed earthquake to display monsters+items (2 h)
;                              fixed fireball on walls, new hungarian phrases, made flameburst stop on walls (1 h)
;                              fixed cloud of death
;   03.08.2011 Bernd Edler     fixed hidden treasure
;                              made invisibility and illusion effect use DisplayTranslucentSprite (2 h)
;   05.08.2011 Johan Jansen    New Load/Save system
;                              Fixed lifebars for bigmonsters
;                              Fixed bug where magical Experience Gain did not work when you had Stupid flaw selected (2 h)
;   05.08.2011 Markus Doebele  Instant death spells+bigmonsters, made only one of illusion and stoneskin effect possible
;                              hurricane+bigmonsters, fixed ambush animation, made return work in skillscreen again (3 h)
;   05.08.2011 Johan Jansen    Improved how the Genocide spell works
;   05.08.2011 Bernd Edler     made invisibility and illusion effect use DisplayTranslucentSprite (again) (2 h)
;   05.08.2011                 -------------------- 4.6.4 Released -----------------------------
;   06.08.2011 Johan Jansen    Akolyth skill now reveals Altar and Sanctum in the same way as Spelunker reveals exit
;                              Pit Traps only appear on level 10 and above now
;                              Halved the amount of Altars appearing (2 h)
;                              Fixed Weapon Mastery not preventing Fumble
;   06.08.2011 Bernd Edler     Removed unwanted transparency and garbage from character sprites (6 h)
;   06.08.2011 Markus Doebele  More translations to english (1 h)
;   07.08.2011 Johan Jansen    Fixed bug where player could destroy the exit or any other tile with a item summoning spell
;   07.08.2011 Markus Doebele  More translations to english (1 h)
;   10.08.2011 Johan Jansen    Fixed so that non-extended users can read skill descriptions
;                              Fixed teleport to old level not working properly (1 h)
;   10.08.2011 Markus Doebele  Animate book with Blender, Implemented basic book handling (5 h)
;   11.08.2011 Johan Jansen    Detailed spell descriptions in readme_spells.txt
;                              New time traveller item: Force Shield
;                              Improved and updated the tavern room (2 new tiles, tables and ale kegs)
;   11.08.2011 Markus Doebele  First thoughts about talking to npc's (1 h)
;   12.08.2011 Johan Jansen    More thoughts about talking to npc's
;   12.08.2011 Markus Doebele  Basic book structure, some more story, new rod: fumble, os/architecture usage (4 h)
;   13.08.2011 Johan Jansen    Fixed a bug where clearing highscore did not do anything!
;                              Improved extended version reminder screen
;                              Old messages are now stored in savegames
;                              You can now scroll through old message histroy (3 h)
;   13.08.2011 Markus Doebele  Pageup/down buttons for message history, display tilenames+trigger+editmode for roomeditor (6 h)
;   13.08.2011 Johan Jansen    Improved grayscale sprite support on Linux
;   14.08.2011 Johan Jansen    Fixed the Mana Trainer from not working (1 h)
;                              Improved transparent sprite support for Linux
;   14.08.2011 Markus Doebele  triggers for roomeditor finished, upload os version with highscores (3 h)
;   15.08.2011 Johan Jansen    Implemented spiderwebs (1 h)
;                              New spell effects for Blind, Magic Flame and Sleep spell
;                              Added the ability to swap between 10 different quickbars
;                              Some message GUI improvements
;   18.08.2011 Johan Jansen    New lightning engine test (3 h)
;   20.08.2011 Johan Jansen    Implemented new spell compendium screen (WIP)
;                              Fixed Destroy Rune spell not working (3 h)
;   21.08.2011 Markus Doebele  keyboard handling for the book (1 h)
;   23.08.2011 Johan Jansen    Improved and fixed some Spell Compendium stuff
;                              Fixed some LOS bugs
;                              View Invisible is now a Basic spell (was Illusion Magic)
;                              Rebalanced some illusion magic spells
;                              Fixed casting spells not working properly
;                              Added spell compendium to FAQ\Help screen
;                              Reimplemented movement routines
;                              Removed background noise in sound effect "ow.wav"
;   24.08.2011 Johan Jansen    Added ability descriptions to level up screen
;                              Fixed multiline MyDrawText with color not always working correctly
;                              Free Magic no longer offers spells you would already learn from other skills
;                              Level Up screen now displays which spells you will gain if you increase Spell Circle (3 h)
;                              Spell description now includes which school it comes from (and school icon)
;   28.08.2011 Johan Jansen    Began implementing new options screen
;   30.08.2011 Johan Jansen    Improved options screen
;                              Removed lot of old obsolete code (2 h)
;   31.08.2011 Johan Jansen    Fixed encoding for init_skills.pbi (again)
;                              Arcane Shot skill now costs 1 CP (was 2 CP)
;   01.09.2011 Johan Jansen    Reworked and improved Blind Shot skill (now called Accuracy)
;   01.09.2011 Bernd Edler     fixed map display
;                              made sound() procedure use sound volume instead of music volume setting (1 h)
;   03.09.2011 Johan Jansen    Dexterity is now Way of the Bow skill
;                              Paladin is now Way of the Gods skill
;                              Headhunter is now Way of the Shadow skill
;                              Fixed spell compendium display bug in Help screen
;                              Paladin skill now refills 1 life and mana per undead kill instead of 50% chance for gold
;                              Changed some of the default character templates (1 h)
;                              Players now start with 12 mana instead of 3
;                              Pick Pocket is no longer limited to 2 per level, but to once per monster instead
;   03.09.2011 Bernd Edler     deactivated summoned items vanishing on nexus
;   03.09.2011 Johan Jansen    Fixed some GUI glitches
;                              Added 7 new monsters for extended mode (1 h)
;   04.09.2011 Johan Jansen    Fixed save game crash
;   04.09.2011 Bernd Edler     keyboard controls for spell compendium (1 h)
;   05.09.2011 Bernd Edler     fixed German translation for skill descriptions (2 h)
;   07.09.2011 Johan Jansen    Optimized and improved memory handling
;                              Improved save game format further
;                              Some code restructuring
;                              Fixed a bug with the Merchant skill (4 h)
;   08.09.2011 Johan Jansen    Implemented new prototype world generation (enable with #DEBUG_SWITCH_TEST_WORLD_GENERATION)
;   09.09.2011 Bernd Edler     fixed spell school name display
;                              fixed black magic school selection
;                              fixed sorcery not working (2 h)
;   10.09.2011 Johan Jansen    Crash fixes
;                              Improved world generation algorithm
;                              Fixed automaps not working outdoors without light source
;                              Fixed bigger drawing area for rendering field
;                              Fixed some critical important tiles not being always indestructible (like the exit tile) (4 h)
;   12.09.2011 Johan Jansen    Crash fixes
;                              Improved victory screen when reaching level 150 (2 h)
;   13.09.2011 Bernd Edler     made LOS more generous to allow see-through diagonal walls 
;                              fixed off by one error in gettile macro (2 h)
;   14.09.2011 Johan Jansen    Some changes to the maze generation algorithms (at the moment only generates Old Maze since it has some bugs left)
;   14.09.2011 Bernd Edler     fixed the wrongly reverted gettile macro 
;                              made maze algo use proper distance calculation
;   14.09.2011 Johan Jansen    Fixed some crash bugs
;                              Made cartography properly display entrance tile (1 h)
;   15.09.2011 Johan Jansen    Major improvements and fixes to Labyrinth generation algorithm (2 h)
;   15.09.2011 Bernd Edler     improved some spell icons (3 h)
;                              split throne room into 3 specific, translated constants (2 h)
;   16.09.2011 Bernd Edler     made new maze algorithm mark main path too
;                              fixed text for trainer room
;                              fixed door to be unlocked instead of reinforced (3 h)
;   16.09.2011 Johan Jansen    Fixed not all small tiles properly drawing
;                              Fixed a very strange crash bug when exploring rooms
;                              Fixed DamageTile not properly working (destroying ice and fire)
;                              Fixed endless loop crash with the quickbar
;                              Air magic can now blow away poison clouds (3 h)
;                              Rebalanced the gambler
;   16.09.2011 Bernd Edler     fixed issue #364 (2 h)
;   17.09.2011 Markus Doebele  Integrate polish translation (part 1) (2 h)
;   18.09.2011 Markus Doebele  Integrate polish translation (part 2) (2 h)
;   18.09.2011 Johan Jansen    Translated some norwegian strings
;                              Language code restructuring (for optimized memory usage and improved readability) (2h)
;   20.09.2011 Johan Jansen    Renamed curses.pbi to init_curses.pbi and init_monsters.pbi to load_monsters.pbi
;                              Fixed some language related issues
;                              Added warning screen if checksum has disabled highscores
;   20.09.2011 Markus Doebele  Improved the book (2 h)
;   21.09.2011 Markus Doebele  Improved the book (2 h)
;   21.09.2011 Johan Jansen    Added some improvements to the book (2 h)
;   21.09.2011 Bernd Edler     cleaned up spell icons (6 h)
;   21.09.2011 Johan Jansen    Improved the way shapechanging works
;                              Fixed sound volume not working properly
;                              Added new music track (unused)
;                              Fixed "never show this screen again" button in checksum warning screen not working (1 h)
;   21.09.2011 Markus Doebele  New picture for the book, translations (1 h)
;   22.09.2011 Johan Jansen    Fixed numerous bugs, including a crash bug
;                              Some minor rebalancing (2 h)
;                              Fixed a rare macro error that could cause very strange bugs
;   22.09.2011 Markus Doebele  Spanish translation for book improved (1 h)
;   23.09.2011 Bernd Edler     fixed 2 of 3 potion problems
;                              some gfx tweaks (2 h)
;                              fixed old laby algorithm not working properly (4 h)
;                              fixed curse selection
;                              fixed 0 tile floor
;   23.09.2011 Markus Doebele  Upload crash errors to server (2 h)
;   24.09.2011 Johan Jansen    Added option to disable upload crash report
;                              Fixed sliders in options screen not working properly
;                              Module songs are now played in loop
;                              Entering a new level will now always play the theme song for that level
;                              Credits screen is now shown if game is won
;                              New song for credits screen
;                              Added 3 new dungeon songs
;                              Compressed some sound effects (3 h)
;   24.09.2011 Johan Jansen    Fixed compiler error
;                              Fixed some issues where incorrect language would get displayed
;                              Reduced monster base hit chance from 50% to 30%
;                              Increased amount of damage you gain from Strength
;                              Herb Lore now allows you to "sense" Healing Herbs, Mushrooms and Crysolites
;                              Reduced number of ambushes slightly (2 h)
;   24.09.2011 Markus Doebele  River working again, monsters to polish, bughunting, fixed 0 tiles (4 h)
;   24.09.2011 Johan Jansen    Fixed spiderwebs not burning
;                              Fixed Polish monsternames not loading
;   25.09.2011                 -------------------- 4.7.0 Released -----------------------------
;   25.09.2011 Johan Jansen    Title screen now displays if the game is compiled in 32-bit or 64-bit
;                              Stone Suffocators no longer appear below level 10
;                              Halved monster spawn rate
;                              Fixed a delay glitch and window events not properly handled
;                              Fixed HideChecksumWarning option not being properly saved
;                              Reduced number of Altars appearing and altars are now use-activated
;                              Increased player base hit chance by 20% (so on level 1 against monsters with 0 Dodge you have 50/50 chance to hit)
;                              Midas Touch costs 1 mana instead of 3
;                              Hall of the Dead have many unmarked graves now
;                              New tile: Unmarked Grave to replace the #FIELD_SKELETON2 tile (3 h)
;   25.09.2011 Bernd Edler     fixed 0 tile from dead man's gold
;                              new damage types to properly do tile damage
;                              replaced earthquake special code with generic procedures (3 h)
;   26.09.2011 Johan Jansen    Reworked how random seeds were handled. Doubled the range of random seeds by including negative seeds.
;                              Converted the final get_chance types to the new random seed system
;   26.09.2011 Bernd Edler     made open spell work again. todo : tunnel spell (2 h)
;   27.09.2011 Markus Doebele  Improved german translation, included new hungarian translations (1 h)
;   27.09.2011 Bernd Edler     updated stat description
;                              fixed room number index
;                              fixed alchemy bug
;                              made split stack clone identified flag too
;                              made select_field allow tunnel spell to work (3 h)
;   27.09.2011 Johan Jansen    Minor monster rebalancing
;                              Improved how level music was handled (fixed some bugs)
;                              Reworked how fear was handled
;                              Detect invisible player is now handled per monster instead of globally for all monsters
;                              Fixed incorrect spell duration (2 h)
;   27.09.2011 Johan Jansen    Fixed memory leak
;                              Arcane Writing skills now automatically generates a new scroll each level
;                              Arcane Writing can now craft new scrolls (cost mana and gold, can fail) (2 h)
;   28.09.2011 Johan Jansen    Song of Travels now gives +2 Speed instead of +1
;                              Helpful Winds now gives +(Spell Power) Speed instead of only +3
;                              Windmaster spell now gives +100% Speed instead of +2
;                              Fixed some infinite loop crash bugs with the quickbar
;                              Fire and Frost aura now gain +1 damage per 4 spell power
;                              Summon Demon can now only be cast once per dungeon level
;                              New graphics for Summon Demon spell
;                              Merged Speed and Swift Fingers into one Swiftness skill
;                              Awareness skill now costs only 1 CP instead of 2 CP (3 h)
;   28.09.2011 Johan Jansen    Added 7 new monsters for extended mode (1 h)
;   28.09.2011 Bernd Edler     translation and small bugs (1 h)
;   29.09.2011                 -------------------- 4.7.1 Released -----------------------------
;   29.09.2011 Markus Doebele  load/save for roomeditor (part 1) (4 h)
;   29.09.2011 Johan Jansen    New Warlock spell: Truestrike
;                              Fixed some item bugs (1 h)
;   30.09.2011 Markus Doebele  load/save for roomeditor (part 2) (4 h)
;   01.10.2011 Markus Doebele  New signal: On enter, new action: teleport here, french translation (7 h)
;   29.09.2011 Johan Jansen    Added support for multiple exits and entrances
;                              New dungeon levels are only generated when entrance to that dungeon is discovered (2 h)
;   03.09.2011 Markus Doebele  Messages to french (2 h)
;   04.09.2011 Markus Doebele  Edit tile attributes for roomeditor (3 h)
;   05.10.2011 Johan Jansen    Fixed a division by zero error when player had No Magic and used a Mana Trainer
;                              Major improvements to World Generation Algorithm
;                              Implemented Desert and Winter Biome
;                              Fixed crash bug with the wounded hero (4 h)
;   05.10.2011 Johan Jansen    Some experimental multithreaded optimizations (automatically enabled if compiled with /THREAD)
;                               - Monsters are loaded in parallel
;                               - Levels are generated in parallel when you first find the entrance to that dungeon
;                               - Big levels: Only areas close to the player are included in the end of turn update loop (we dont care about far away stuff)
;                              Further improvements on the world generation code
;   05.10.2011 Markus Doebele  Curses, monsters, missing stuff to french, bigmonster for roomeditor (3 h)
;   06.10.2011 Markus Doebele  French flag, use general routines for roomeditor (2 h)
;   07.09.2011 Markus Doebele  Set special floor for tiles, random monster+treasure, moved all readme's to a folder (4 h)
;   07.10.2011 Johan Jansen    Identified scrolls now display spell icon (again)
;   09.10.2011 Markus Doebele  Routine for input fields (1 h)
;   10.10.2011 Markus Doebele  Wait for mousereleased for roomeditor, save roommessages, rooms as folders (2 h)
;   11.10.2011 Markus Doebele  Roomeditor: use rooms ingame, clear button, convert the rooms (3 h)
;   12.10.2011 Markus Doebele  Roomeditor: random merchant, companion, converted all rooms (4 h)
;   12.10.2011 Johan Jansen    Fixed some minor issues for Scroll Lore skill
;                              Fixed numerous issues with the room editor bigmonsters (and removed some memory leaks)
;                              Various code optimization and improvements (3 h)
;   13.10.2011 Markus Doebele  Roomeditor: make use of the new rooms (3 h)
;   14.10.2011 Johan Jansen    Reworked Visions and Futuresight ability
;                              Picking up items no longer activates the tile under it (1 h)
;   14.10.2011 Markus Doebele  made readme's ingame work again, highscore start with 1 player (1 h)
;   15.10.2011 Johan Jansen    Reduced damage taken from fumble
;                              Transform Rock to Lava and Freeze Water are now more powerful than before
;                              Added monsterspawning to the world map
;                              Some minor rebalancing (3 h)
;   15.10.2011 Markus Doebele  up/down buttons for roomeditor (1 h)
;   16.10.2011 Johan Jansen    Made rooms non-extended version compatible
;                              Improved some automated code handling
;                              Optimized the title screen
;                              Monster treasure is now based on monster level rather than dungeon level
;   16.10.2011 Markus Doebele  handle special fields for new rooms, standard tile for rooms, staff pieces (3 h)
;   17.10.2011 Markus Doebele  Made bigmonsters drop staffpieces again, optimized sounds for rooms (3 h)
;   19.10.2011 Johan Jansen    Fixed monstersounds not working
;                              Improved some monster sounds
;                              Fixed some bugs
;   21.10.2011 Markus Doebele  Added 3 new pictures, yet unused (1 h)
;   09.11.2011 Markus Doebele  Integrated french translations for spells (3 h)
;   12.11.2011 Bernd Edler     Fixed Thoughness+Poison ( 1 h)
;   15.11.2011 Markus Doebele  New option for the book (1 h)
;   16.11.2011 Johan Jansen    Tweaked the treasure tables. There should be much less boring treasure in Blue Chests
;                              Food is now more likely to spawn in normal brown chests
;   19.11.2011 Markus Doebele  Small fix for purebasic 4.60 (1 h)
;   20.11.2011 Bernd Edler     Display RoD on "you are dead" screen (2 h)
;   21.11.2011 Bernd Edler     Display RoD pt.2 (1 h)
;   21.11.2011 Markus Doebele  Display spellcompendium in skill selection screen (1 h)
;   23.11.2011 Johan Jansen    New level system is more stable now
;                              Armor of Frost Resistance correctly shows that it gives frost resist instead of fire resist
;   24.11.2011 Johan Jansen    Random name generator for dungeons and towns (1 h)
;   24.11.2011 Markus Doebele  Prevent selling to trader with curse of leprechaun, survivalist double water value (1 h)
;   25.11.2011 Johan Jansen    Fixed numerous rendering and tile placement/detection bugs
;   27.11.2011 Johan Jansen    Reworked keyboard input system
;                              Fixed some crash bugs
;                              Fixed some errors in the skill screen (3 h)
;   29.11.2011 Johan Jansen    Major improvements to the room editor (4 h)
;                              Couple of more room editor fixes
;   30.11.2011 Johan Jansen    Fixed trapdoors and climbing plus a few minor bugs (2 h)
;                              Fixed up scroll lore and free magic, removed old code (2 h)
;                              Heavy Carrier skill now costs 2 CP and gives 8 additional inventory slots (1 h)
;   01.12.2011 Johan Jansen    New curse Weakness: Reduces strength to 1
;                              Mushroom of Weakness and Potion of Weakness now actually give weakness (did nothing before)
;                              Improved item description for scrolls
;                              Fixed crash bug in craft scroll
;                              Improved description of some items
;                              Identified scroll value now depends on its contents
;   03.12.2011 Johan Jansen    Fixed monster charging not working
;                              Fixed some bugs in spell screen
;                              Fixed monster spawning bug
;                              Can now use mouse scroll in level up screen
;   03.12.2011 Johan Jansen    Fixed some random item bugs
;                              2 new magic weapons
;                              Heavy Carrier is now Pack Mule skill
;   09.12.2011 Bernd Edler     Replaced all #PB_any file accesses with fixed fileID to stop crashes in 64 bit ubuntu (3 h)
;   09.12.2011 Markus Doebele  Added book icon to book option (1 h)
;   10.12.2011 Johan Jansen    Implemented a more powerful and faster A* pathfinding algorithm (8 h)
;                              Fixed desert levels
;                              Added 2 new dungeon generation algrithms (currently not used)
;   11.12.2011 Johan Jansen    Improved Archipelago level generation algorithm (2 h)
;                              Fixed up the remaining special levels (1 h)
;                              Reworked potion system
;                              Added 5 new potions
;                              Potion now display proper effect description if identified (2 h)
;   15.12.2011 Johan Jansen    Fixed impossible levels generated by old algorithm (4 h)
;                              Various bugfixes
;                              Fixed and improved multithread support
;                              Fixed key repeat not working correctly
;   23.12.2011 Johan Jansen    Fixed various rendering bugs
;                              Changed Undead into Vampirism skill (2 h)
;   28.12.2011 Markus Doebele  Translations (1 h)
;   29.12.2011 Johan Jansen    New trigger action: Place staff piece here
;                              Undead Throne room now correctly uses Lord of Undead instead of Skeleton Mage as boss
;                              New room format
;                              New checksum system: also controls Map checksums and uses less memory
;   29.12.2011 Markus Doebele  Added french, polish, hungarian, german and spanish translation to new book format (2 h)
;   30.12.2011 Johan Jansen    New spell: Identify
;                              Visions and Futuresight now works correctly again
;                              Alternate Timeline now works again
;                              Special levels now display event screen again
;                              Wounded Hero now accepts 5 Herbs
;                              Fixed bug with Haste and Helpful Winds spells giving too much Speed (2 h)
;   02.01.2012 Markus Doebele  Polish translation (1 h)
;   26.01.2012 Markus Doebele  Updated release scripts (1 h)
;   28.01.2012 Markus Doebele  Do not show players on other levels, made number keys work on linux again (1 h)
;   31.01.2012 Markus Doebele  Bugfixing: Shapechanging spells and multiplayer, no traps, waterchests (3 h)
;   01.02.2012 Markus Doebele  Bugfixing: Redraw screen after spellcasting from quickbar, wait for spell after quickbar (1 h)
;   04.02.2012 Bernd Edler     reconstructed F-key and num-key arrays to allow proper looping (1 h)
;                              fixed spell screen not closing when using mouse ( 2 min :D )
;                              fixed quickslot mouse activation ( 2 min ) 
;                              fixed mouse routing for outdoor/true light (1 h)
;   05.02.2012 Markus Doebele  Updated settings file (1 h)
;   06.02.2012 Markus Doebele  Runetraps working again (1 h)
;   07.02.2012 Bernd Edler     fixed dropping skills into quickbar
;                              fixed area spells, disintegration field, inferno area check
;                              stopped hurricane from moving walls
;                              fixed rain, dig treasure (4 h)
;   08.02.2011 Johan Jansen    Some minor rebalancing, added sling to starting equips
;                              Removed Quicksort dependencies (2 h)
;   08.02.2012 Markus Doebele  Fixed wounded hero (1 h)
;   08.02.2012 Bernd Edler     prevented placing teleports on water
;                              fixed iceblocks
;                              allowed settile to leave background alone
;                              stopped giving XP for reaching level 1
;                              prevent drawing players on wrong level of map 
;                              stopped map from trying to access non existing levels
;                              also prevented changing map level for star sight and similar
;                              fixed automap formula (5 h)
;   08.02.2011 Johan Jansen    Improved item activation and item menu logic
;                              Fixed various minor item activation bugs
;                              Fixed Weak Poison not doing anything
;                              Improved some features of the Quickbar
;   10.02.2012 Bernd Edler     Esc key for Load/Save template
;                              fixed pick_inventory
;                              stopped traders indentifying mushrooms
;                              fixed broken binary seach in random item generation
;                              allowed "useless" potions and mushrooms to be randomized too 
;                              fixed graphic glitch in inventory
;                              fixed lava to rock spell 
;                              let charging monster check all tiles in their path
;                              fixed area of screen sweeping spells (5 h)
;   11.02.2012 Bernd Edler     fixed room placement
;                              fixed ploughshare spell
;                              fixed merchant screen
;                              stopped rune traps destroying floor tiles (1 h)
;   11.02.2012 Markus Doebele  Fixed runetraps (not filling 1 row of the dungeon), made top of trees impassable (1 h)
;   12.02.2012 Bernd Edler     fixed dragging spells into quickbar (2 h)
;                              made fixed random seeds for levelgeneration
;                              added boundary check to spawn explosion (1 h)
;                              made draw_item use unaware effect only where appropiate (1 h)
;   12.02.2012 Markus Doebele  Fixed Oil refilling lamp (1 h)
;   13.02.2012 Markus Doebele  Made map types work again, made spellist with simultaneous mouse/keyboard work again (4 h)
;   14.02.2012 Markus Doebele  Made trainers work again, runetraps + water (2 h)
;   14.02.2012 Bernd Edler     fixed item stack splitting / joining 
;                              fixed gambler in rooms (2 h)
;   15.02.2012 Markus Doebele  Made laby release scripts work again+last testgames&fixes, autorouter and 2 digits (4 h)
;   15.02.2012 Bernd Edler     fixed river bugs
;                              fixed sanctum/nexus placement
;                              fixed bug in old maze algo (I hope)
;                              fixed bug in itemgetvalue / changed price formulae for potions+scrolls 
;                              stop player stepping on traps unwillingly 
;                              fixed earth sense + monster sense (8 h)
;   16.02.2012 Bernd Edler     fixed view outside borders
;                              stopped backup from monsters who have been called as backup themselves (1 h)
;   16.02.2012                 -------------------- 4.8.0 Released -----------------------------
;   19.02.2012 Markus Doebele  Improved french and made the button work, fixed trader to not pay when he has no more space
;                              made release scripts check ALL settings, made cartography show stairs (3 h)
;   20.02.2012 Markus Doebele  Translate Option buttons, display book in right language (2 h)
;   20.02.2012 Bernd Edler     refined & fixed cartograph map
;                              made tiles outside legal coords block view properly
;                              made teleport placement use FreeTile map (4 h)
;   21.02.2012 Markus Doebele  Fixed identify spell and merchant identifying scrolls, french for extended monsters (2 h)
;   22.02.2012 Markus Doebele  Started with tutorials (3 h)
;   22.02.2012 Bernd Edler     made potion mixing never have one of the ingedients as result (1 h)
;   23.02.2012 Markus Doebele  Crafting scrolls fixed, tutorials part 2, small font in other color, textwrap for bitmap font
;                              click on a bubble takes us to next chapter (3 h)
;   24.02.2012 Markus Doebele  skills tutorial, magic tutorial, translate tutorials (4 h)
;   24.02.2012 Bernd Edler     fixed templates+fast input bug 
;                              made icons for speed sliders 
;                              set minlevel for hero/divine potion preventing alchemy making them 
;                              now really made potion mixing never have one of the ingedients as result
;                              another fix for random item generation
;                              other fixes (5 h)
;   25.02.2012 Markus Doebele  fixed staffs, sound for thaumaturgie (1 h)
;   25.02.2012 Bernd Edler     made AddBackpackItem() create message about the item (3 h)
;   25.02.2012                 -------------------- 4.8.1 Released -----------------------------
;   26.02.2012 Markus Doebele  Removed binary searches as they crash the game, corrected french translation of the book
;                              made item menu work again, fixed potion mixing, show extended reminder on loading
;                              un/equipping with body skeleton fixed, fixed second player showing outside playing area
;                              fixed pickaxe (did not break), items in quickbar overwriting itemmenu (4 h)
;   27.02.2012 Bernd Edler     fixed potion order / load problem (2 h)
;   28.02.2012 Markus Doebele  Tutorial for basic game, bug in lampcode fixed (2 h)
;   29.02.2012 Bernd Edler     improved spell list position
;                              German translations (2 h)
;   02.03.2012 Markus Doebele  Integrate updated polish translation (1 h)
;   03.03.2012 Markus Doebele  Implement checking for changed maps, new switch to turn off modded stuff
;                              update hungarian translation (3 h)
;   03.03.2012                 -------------------- 4.8.2 Released -----------------------------
;   06.03.2012 Markus Doebele  Corrected some typos (1 h)
;   28.04.2012 Bernd Edler     added icons for negative status effects
;                              fixed issue 382 (8 h)
;   17.05.2012 Bernd Edler     fixed issues 394 and 390 (3 h)
;                              made crown of dragon use it's variable power rating
;                              added undead sub-type to most ghost monsters thus genocide won't work,but exorcism will (issue 387)
;                              fixed broken tile check for create anchor (issue 389) (3 h)
;   21.05.2012 Bernd Edler     first steps making laby ready for new PB version with openGL (5 h)
;   22.05.2012 Johan Jansen    fixed negative value items
;                              rebalanced enchanted arrows (no longer insanely valuable)
;                              fixed a crash bug when using Caligraphy tools (1 h)
;   22.05.2012 Bernd Edler     fixed full screen linux mouse
;                              DisplayRGBFilter emulation procedure (5 h)
;   23.05.2012 Johan Jansen    Fixed mouse grabbing on Windows
;                              Numpad Enter now also works as a normal Enter key (1 h)
;   23.05.2012 Bernd Edler     made genocide spell stop working on angels,demons and constructs
;                              made hymn of death kill with only 50% chance
;                              gave animals like slugs,spiders and such immunity to spellsongs (3 h)
;   24.05.2012 Bernd Edler     stop game crashing if no valid monster can be generated in RandomMonster() (2 h)
;   25.05.2012 Bernd Edler     made break curse spell only reduce duration if caster is not white mage 
;                              made cure poison spell only reduce amount if caster is not white mage 
;                              made genocide item require value, changed description 
;                              fixed gfx for master illusionist 
;                              made short sighted flaw still reduce radius with true light (5 h)
;   26.05.2012 Bernd Edler     improved life/mana display (2 h)
;                              made genocide remove mimics properly 
;                              short sighted now also reduces max perception (changed CP) (3 h)
;   30.05.2012 Bernd Edler     fixed error in RandomMonster
;                              stopped Djinn from destroying floor tiles
;                              smoothed out trap number progression (4 h)
;                              made monster sense skill work properly with invisible monsters
;                              created icon for outdoor vampire debuff (2 h)
;                              implemented vampire nerf: outdoor debuff, blood = thirst, changed resistances 
;                              made secret doors work properly with sense earth skill (4 h)
;                              fixed German monster names and converted files from utf-8 to latin-1 (3 h)
;   01.06.2012 Bernd Edler     refined score calculation system (3 h)
;   05.06.2012 Bernd Edler     made trap number depend on number of free tiles
;                              prevented vampires eating food and mushrooms
;                              increased healing power of blood 
;                              repaired old maze algorithm (6 h)
;   16.06.2012 Bernd Edler     updated keyboard layout info in help screen
;                              allowed to hide menu buttons -> more room to display duration effects 
;                              reduced walk animation flicker (4 h)
;   18.06.2012 Bernd Edler     skip monster's turn when entering new level to prevent unfair pk.
;   19.06.2012 Bernd Edler     implemented player <-> player trade screen (5 h)
;   21.06.2012 Bernd Edler     fixed spell weaving keyboard controls
;                              allowed capital letters with Ctrl keys to make it work for Linux windowed
;   01.07.2012 Johan Jansen    fixed a serious crash bug (invalid memory read) when starting new game twice
;                              creating scrolls now properly uses CastLimit for that spell
;                              creating scroll now also include sacrifice item cost in the cost to create scroll
;                              scroll power level now scale at spell level inside (no more Armageddon with spell power 1)
;                              craft scroll can have critical success and failure now (success doubles scroll power)
;                              creating scrolls now increases spell cast chance properly (even if it fails)
;                              scroll create chance is now affected by Sorcery and Native magic cast chance increase
;                              fixed bug where summoned Dragons gained Free Magic
;                              fixed exploit where summoned monster quickbar was not cleared (could use spells it didnt have) (2 h)
;   01.07.2012 Bernd Edler     added workaround for linux windowed double click (shift+click)
;                              removed cast limit from scroll creation (else it'd count twice as it's checked when using)
;                              removed sacrifce value addition from scroll creation (same as cast limit)
;                              removed turn ending from scoll use to allow meta magic scrolls to work
;                              fixed meta magic duration display
;   02.07.2012 Bernd Edler     made poverty flaw prevent most skill given items from spawning
;                              changed description of leylines and poverty
;   05.07.2012 Bernd Edler     proper keyboard controls for options (3 h)
;   06.07.2012 Bernd Edler     enabled keyboard controls for menu button when they are hidden (2 h)
;                              created icon for sneak mode (1 h) 
;   09.07.2012 Bernd Edler     made global effect icon list and have that updated only if required
;                              made explanatory texts for all missing effects (6 h)
;   10.07.2012 Bernd Edler     ammunition counter
;                              fixed "alternate timeline" exploit (3 h)
;                              improved discription for global spell limits
;                              allow players to switch effects list to 2 column mode (2 h)
;   11.07.2012 Johan Jansen    Added norwegian translation for all tutorials and missing strings (2 h)
;   11.07.2012 Markus Doebele  Translations (1 h)
;   11.07.2012 Johan Jansen    Feared monsters no longer run through closed doors, porticuluses or unexplored rooms (1 h)
;   11.07.2012 Bernd Edler     fixed emcumbrance number display
;                              changed "new potion" text to generic "you created:" for other skills
;                              prevented stopping item-spells and such with right clicking (2 h)
;                              fixed spell area check for several spells
;                              made extend spell divide power over all duration spells (5 * power)
;                              stopped extend spell extending effects from items
;                              made short/stable magic have effect on summoned item duration (2 h)
;   13.07.2012 Bernd Edler     denied lore+god gain from ambush/backup and similar late spawed monsters
;                              made un-equip weapon reset fighting styles
;                              made room monsters drop items
;                              made room chests get pre-generated treasure
;                              made room traps get a spot/dodge difficulty
;                              made room random traps not destroy background tile
;                              made room random traps get a spot/dodge difficulty too (3 h)
;   15.07.2012 Johan Jansen    fixed missing norwegian translations (1 h)
;   16.07.2012 Bernd Edler     made alternate timeline preserve unexplored staff piece rooms (3 h)
;   18.07.2012 Johan Jansen    reworked Create Anchor Teleport spell
;                              fixed some minor bugs
;                              some Time Magic rebalancing
;                              Anchor Teleport spell is removed (3 h)
;   19.07.2012 Bernd Edler     stopped player<->player trade with dead players
;                              changed key wait release test to more well-defined method
;                              added active plaver number to save game data (2 h)
;   20.07.2012 Bernd Edler     made it so wall tiles are darker than floor tiles also putting in some color
;                              fixed godly altar status room (3 h)
;                              fixed some more rooms
;                              made room bones tiles be proper bone lurkers (2 h)
;   28.07.2012 Bernd Edler     fixed init_messages encoding
;                              some German translations
;                              changed load/save to get/set aktivePlayer via game struct (1 h)
;   29.07.2012 Bernd Edler     implemented a lot of tile-auto-pre-selection modes for player convienience
;                              fixend German skill name collison (3 h)
;                              made #SPELL_SHOW_TRAPS area increase only linear instead of quadratic with power
;                               area now circular using neighbour() method
;   30.07.2012 Bernd Edler     removed alpha channels from sprites
;                              implemented workaround for broken small spell icons (3 h)
;   31.07.2012 Bernd Edler     made traptool/lockpicks not lose durability if targeting fails (1 h)
;   01.08.2012 Bernd Edler     fixed tutorial option 
;                              replaced  quadratic with linear formula for some other spells (1 h)
;   02.08.2012 Bernd Edler     tell "Vision" players room contents when entering new level (2 h)
;   04.08.2012 Bernd Edler     add spell weaving to effect list
;                              allowed to set weaving from main screen
;                              made all players visible for others on main view (2 h)
;   12.08.2012 Bernd Edler     made big monsters attack only once
;                              made copies of most staff piece rooms (sans staff piece)
;                              stopped DamageMonster() hitting dead monsters (4 h)
;   14.08.2012 Bernd Edler     made look / monsterlore allow to target diagonally (2 h)
;   17.08.2012 Bernd Edler     fixed display for attack area
;                              fixed thaumaturgy  (1 h)
;   26.08.2012 Bernd Edler     Added extra convienience for spell weaving usage (3 h)
;   01.09.2012 Markus Doebele  Replace boxes with a sprite (1 h)
;   04.09.2012 Bernd Edler     created MyBox and MyFrameBox procedures using Sprite3d
;                              replaced remaining occurances of box drawings with these. (3 h)
;   06.09.2012 Bernd Edler     made faechergraphik() and Spraygrafik() use sprite3d (3 h)
;   07.09.2012 Bernd Edler     made load/save game screen use temporary sprites for screen shots (1 h)
;   07.09.2012 Bernd Edler     gfx for arcane shot. allowed arcane as activated skill
;                              fixed crash with translucent replacement (2 h)
;   09.09.2012 Bernd Edler     fixed game data not resetting properly (4 h)
;   18.09.2012 Bernd Edler     replaced broken seeding with homebrew RNG (8 h)
;   20.09.2012 Bernd Edler     changed leylines into activated skill (3 h)
;   23.09.2012 Bernd Edler     fixed bug in bone lurker generation
;                              fixed magic arrow spell
;                              other small tweaks (5 h)
;   24.09.2012 Bernd Edler     enabled DoButton to use keyRepeat (1 h)
;   24.09.2012 Bernd Edler     hash values+dump procedure as preparation for external translation files (3 h)
;   25.09.2012 Bernd Edler     finished external translation files creation (2 h)
;   27.09.2012 Bernd Edler     improved external translation files with better hash for monster names (2 h)
;   01.10.2012 Bernd Edler     changed turnscounter to long 
;                              made highscore use proper max level entry (2 h)
;   06.10.2012 Bernd Edler     created proper sub-folder structure for translations and added book texts
;                              improved book text display quality and activated utf8 (3 h)
;   07.10.2012 Bernd Edler     implemented parsing of translation files (3 h)
;   09.10.2012 Bernd Edler     made game use translation file strings (8 h)
;   10.10.2012 Bernd Edler     removed final occurances of old string usage (2 h)
;   11.10.2012 Bernd Edler     updated room maps to new monsterID strings 
;                              made roomeditor replace real room files in developer mode (2 h)
;   12.10.2012 Bernd Edler     implemented cheap-ass language selection for title
;                              made load book use correct language (2 h)
;   13.10.2012 Bernd Edler     a bunch of small tweaks and fixes (2 h)
;   14.10.2012 Bernd Edler     fixed grayscale sprite
;                              MouseRepeat functionality for DoButton()
;                              some cheat protection: obscure player gold count (3 h)                      
;                              actually removed all old language structures (2 h)
;                              changed some spell circle positions
;                              fixed double bow equipping bug (2 h)
;   18.10.2012 Bernd Edler     made a proper language selection screen (3 h)
;   23.10.2012 Bernd Edler     changed first aid into activated skill like leylines
;                              grey out spells in quickbar if ususable (mana cost, cast limit)
;                              weakend song of life + regeneration spell (6 h)
;   27.10.2012 Bernd Edler     fortified checksum calculation (4 h)
;   30.10.2012 Bernd Edler     reduced usage of getstring2 to easen finding unused strings (3 h)
;   01.11.2012 Markus Doebele  Chinese version (1 h)
;   05.11.2012 Johan Jansen    Added new logging system
;                              Fixed a couple of Windows specific bugs
;                              Changed default font on Windows so that Chinese symbols are properly loaded
;                              Fixed GetGrayscale() not working properly on Windows systems (4 h)
;   12.11.2012 Markus Doebele  Convert Rooms to new language system (part 1) (1 h)
;   13.11.2012 Markus Doebele  Convert Rooms to new language system (part 2) (1 h)
;   13.11.2012 Bernd Edler     improved mouse code for PB 5.00 (3 h)
;   14.11.2012 Markus Doebele  Convert Rooms to new language system (part 3) (1 h)
;   17.11.2012 Bernd Edler     DoTextButton() procedure (2 h)
;                              made tutorials use real font+utf8 (2 h)
;   18.11.2012 Bernd Edler     made room announce screen use new language system
;                              added missing gfx entries in room files
;                              made room announce screen actually use color entry from room files
;                              put fitting color values into room files (7 h)
;                              allowed to stack equipped ammunition
;                              adjusted number of runes and nail pits (1 h)
;                              prettyfied look/lore screen (4 h)
;   20.11.2012 Bernd Edler     fixed broken "normal" release script
;                              some fixes to lore screen and credits
;                              made language option string derived (independent of file order) (2 h)
;   20.11.2012                 -------------------- 4.9.0 Released -----------------------------
;   21.11.2012 Johan Jansen    Fixed a crash bug in language selection screen
;                              Added some additional loading screens when loading items, magic, etc.
;                              added missing norwegian translations
;   23.11.2012 Markus Doebele  Solved 2 monitor problem on windows (1 h)
;   25.11.2012 Johan Jansen    Fixed multithreaded optimizations (4 h)
;                              Simplified dungeon level system (world map is therefore currently broken)
;   27.11.2012 Johan Jansen    Summoned creatures now gain 20% bonus stats per Spell Power instead of 10%
;                              Major rewrite of the player data code (6 h)
;                              Fixed a lot of sneaky minor bugs
;                              Introduced numerous bugs that needs to be adressed
;                              Code cleanup
;   28.11.2012 Johan Jansen    Fixed numerous multiplayer bugs (3 h)
;                              Improved EndTurn logic
;                              Tab key can now be used to switch between characters without ending turns
;   29.11.2012 Johan Jansen    Petrified players are now still a part of the game (they no longer disappear)
;                              Fixed crash bug for summoning spells
;                              Changed Weak Fingers into Clumsy (-2 CP, no ranged weapons and max dexterity is 10)
;                              Fixed spell casting bugs (1 h)
;   30.11.2012 Johan Jansen    Fixed Leylines and First Aid working double
;                              Added new icon for First Aid
;                              Added new Earth Magic spell: Stone to Flesh (remove petrification)
;                              Added new Star Magic spell: Aurora (1 round true light and blinds monsters)
;                              Players have +15% steal chance from Blind monsters
;                              Added proper error reporting for language loading
;                              Fixed a bug in loading language #self_name on windows (UTF-8 Byte Order Mark problem)
;                              Fixed memory leak bug that could cause crashes
;                              Fixed all norwegian translation issues (3 h)
;   30.11.2012 Johan Jansen    Fixed Break Boulder spell not working
;                              Replaced some magic numbers with constants
;                              Fixed Futuresight not working correctly
;                              Added an extra check to make sure extinct monsters never spawn
;   07.12.2012 Bernd Edler     limited log level for non-developers
;                              stopped tunnel spell working where not appropiate
;                              made DrawSpellSchoolIcon() draw nothing for special spells
;                              fixed thirst increment logic
;                              fixed level-up check
;                              fixed template screen (3 h)
;   09.12.2012 Bernd Edler     fixed load/save game (1 h)
;   11.12.2012 Bernd Edler     fixed spell compendium
;                              updated German texts
;                              fixed spell crash (4 h)
;   14.12.2012 Bernd Edler     fixed summon's appearance 
;                              fixed vampire+forsaken 
;                              fixed PvP trade (2 h)
;   30.12.2012 Markus Doebele  Highscore versions for ingame highscore, make game compile with new compiler (2 h)
;   05.01.2013 Bernd Edler     more changes for new compiler (2 h)
;   07.01.2013 Bernd Edler     fixed error in pack logic (2 h)
;   13.01.2013 Bernd Edler     Created and implemented fighting style icons (16 h)
;   17.02.2013 Bernd Edler     reworked skill activation screen so that long lists will work (4 h)
;   18.02.2013 Bernd Edler     made summons keep their items again (1 h)
;   21.02.2013 Bernd Edler     stopped crash in highscore display (1 h)
;                              removed invalid translation strings (1 h)
;   22.02.2013 Bernd Edler     made unique skills only affect OTHER players 
;                              deactivated unmotivated unique flag from "wisdom" & "experienced" (2 h)
;                              fixed bug in shield spell which made strong shields unbreakable (1 h)
;   23.02.2013 Bernd Edler     fixed scroll Identify/Scoll Lore/Free Magic (2 h)
;   24.02.2013 Bernd Edler     fixed crash from empty spell lists (1 h)
;   26.02.2013 Bernd Edler     protected save game files against editing with a salted SHA1 (3 h)
;   09.03.2013 Bernd Edler     new charge attack implementation
;                              more new skill icons
;                              bugfixes for combat training and charge gfx (8 h)
;   09.03.2013 Bernd Edler     auto-fill quickbar slots with available skills
;                              other bugfixes (3 h)
;   11.03.2013 Bernd Edler     new curse: Mana Burn
;                              allow assigning right mouse to a quick slot and target it directly (4 h)
;   12.03.2013 Bernd Edler     end the mana burn if player runs out of mana
;                              made whirlwind attack hit all 8 squares around player (2 h)
;   14.03.2013 Bernd Edler     made sprite loading free from packfile order dependency (3 h)
;   14.03.2013 Johan Jansen    Fixed graphics packer on windows
;                              Display message whenever the player takes damage (along with amount, source of damage and damage type)
;                              Display hit chance when missing (4 h)
;                              Fixed small graphics glitch on fear effect
;                              Fixed bug monsters entire turn logic was not working properly
;                              Made Blind Monster more powerful so that it is not so useless
;                              Charmed monsters will now attack other non-charmed monsters (2 h)
;                              Added new monster trait: Blind Immunity
;                              All Plant monsters are now immune to blindness
;                              Added visual effect for White Protection
;   16.03.2013 Markus Doebele  Fixed percentage display in attacks (1 h)
;   16.03.2013 Bernd Edler     new eldritch weapon spells (10 h)
;                              unified ROD string system (2 h)
;   16.03.2013 Johan Jansen    New method to generate grayscale sprites
;                              Summon Eldritch now also adds enchantments (1 per 5 spell power) (3 h)
;   17.03.2013 Markus Doebele  Translate monster book to german (1 h)
;   17.03.2013 Johan Jansen    New inventory system (4 h)
;                              New item tooltips
;   18.03.2013 Johan Jansen    Monsters now properly no longer spawn near the entrance when the player first enters a level (1 h)
;   18.03.2013 Markus Doebele  Implement books into the game part 1 (3 h)
;   18.03.2013 Johan Jansen    New skill selection screen (3 h)
;   19.03.2013 Johan Jansen    Fixed various minor bugs
;                              Added new Time Magic spell: Etheralness
;                              Rebalanced some spells: (Blessing of Stars scales, Toad spell no longer works on plants, 
;                              Toad costs 3 mana instead of 2, Cosmic blast reduced To 3 mana, Teleport reduced To 8 mana and is now 
;                              level 11 spell, Luck is now a level 2 spell instead of 4, Haste now gives additional attack instead of speed)
;                              Fixed some monster sounds (2 h)
;   19.03.2013 Markus Doebele  Spanish translations, Cleaned up translations (2 h)
;   19.03.2013 Johan Jansen    Herb Lore no longer identifies all potions (we have Alchemy for that)
;                              Various minor bugfixes
;                              Removed unused strings
;                              7 new extended version monsters (1 h)
;   22.03.2013 Johan Jansen    Fixed Danger Sense not giving +70% chance to find traps
;                              Added new trap: Alarm Trap (alerts monsters and triggers an ambush)
;                              Simplified and unified some trap logic (2 h)
;   23.03.2013 Johan Jansen    Added fountains!
;                              Minor skill rebalance and fixes
;                              Updated Trader screen to work with new Item Tooltip
;                              Added new trap: Net Trap
;                              Fixed some missing stuff for the item tooltip (6 h)
;   24.03.2013 Johan Jansen    Fixed small fumble bug
;   24.03.2013 Bernd Edler     improved item status box
;                              added right aligned mode to MyDrawText (2 h)
;                              fixed item quality display
;   24.03.2013 Johan Jansen    Fixed MyDrawText always drawing an extra line
;   02.04.2013 Bernd Edler     changed melee hit limits from 10,90 to 1,99
;                              made spell success rate grow only 1% for scroll+free magic
;                              fixed bugs with new trap code
;                              improved trap gfx (4 h)
;   04.04.2013 Johan Jansen    fixed couple of minor bugs
;                              added new skill: Parry (dodge bonus in melee = melee attack/2, double bonus with a Shield equipped)
;                              added new skill: Drunken Master (gain bonuses and heal from alcohol, starts with alcohol and can create 
;                              alcohol from certain food)
;                              3 new alcoholic beverages: Cider, Mead and Brandy (4 h)
;   04.04.2013 Bernd Edler     made nail pits removable
;                              updated German translation (1 h)
;   05.04.2013 Johan Jansen    Item tooltip now shows weapon class
;                              Added new skill: Weapons Grandmastery (2 h)
;   05.04.2013 Johan Jansen    Weapons Grandmastery now starts with each weapon type
;   06.04.2013 Bernd Edler     changed ammunition stacking
;                              updated English and German texts (3 h)
;   08.04.2013 Bernd Edler     added new elemental protection skills
;                              added spell schools into DrawSkillIcon (2 h)
;   11.04.2013 Bernd Edler     made wrapped text sprite generation work properly (2 h)
;   13.04.2013 Bernd Edler     limit mineshafts to hard numbers
;                              made message log wrap long messages properly (2 h)
;                              bugfixes (2 h)
;   14.04.2013 Bernd Edler     made code for duration spells on rings and amulets more generic
;                              made charged and duration items display properly (4 h)
;   16.04.2013 Bernd Edler     fixed detection chance procedures
;                              made trap lore skill disarm without triggering trap (1 h)
;   21.04.2013 Bernd Edler     added checksum to highscore upload
;                              added new skills to highscore upload (3 h)
;   26.04.2013 Bernd Edler     fixed satyr spell 
;                              fixed calligraphy set
;                              normalized item weight to use grams (3 h)
;   27.04.2013 Bernd Edler     tweaked item weights
;                              tweaked wand gfx
;                              fixed map display error (4 h)
;                              fixed crazy logic error (2 h)
;   28.04.2013 Bernd Edler     made quickbar items open their item menu if in inventory
;                              made identify spell work without dropping and recollecting the items
;                              made quickbar follow items properly
;                              added missing item description for calligraphy set (3 h)
;   02.05.2013 Bernd Edler     fixed wall walk,poison tile,spell screen
;                              adjusted free magic / scroll lore spell success (3 h)
;   03.05.2013 Bernd Edler     removed song of magic from alarm+net trap
;   04.05.2013 Bernd Edler     added N key as alternate for Tab as that does not work for me
;                              added help texts for alt and tab keys
;   05.05.2013 Bernd Edler     added quick save functionality
;                              made missing texts fall back to English (better than nothing) (4 h)
;   06.05.2013 Bernd Edler     removed remaining getstring2 occurances (3 h)
;   10.05.2013 Bernd Edler     fixed crashbug in trader
;                              made ghost in a bottle have pre-defined summon
;                              fixed keyboard bug in craft scroll 
;                              red frame to highlight level links in map (5 h)
;   11.05.2013 Bernd Edler     made poverty be -2 CP again
;                              change cursor in select field if not being orthogonal (1 h)
;   14.05.2013 Bernd Edler     made poverty player find less gold and removed item block (1 h)
;   15.05.2013 Bernd Edler     made trap code data driven, using flags from field() struct
;                              song of magic and flying now neither detect nor remove traps (3 h)
;   18.05.2013 Bernd Edler     new spell: star money
;                              new bones gfx
;                              some spell tweaks (4 h)
;                              changed scroll lore cost to 3 CP
;   23.05.2013 Bernd Edler     finished permadeath mode (8 h)
;   24.05.2013 Bernd Edler     changed white protection to 5:1 ratio
;                              made shield show remaining HP
;                              made shapeshifting spells change actual HP at start/end
;                              changed mercenary gfx numbers to ones looking more like the tile
;                              used unused elf girl animation for companion7 gfx (6 h)
;   28.05.2013 Bernd Edler     made "quickening" spells cost 5 steps to limit spells/turn
;                              gave spider monsters the "spider" sub-type so spider lore should actually work now
;                              made leader monsters (spiderqueen,goblin king..) be of proper type
;                              introduced new banish resistance value (2 h)
;   01.06.2013 Bernd Edler     put in inputrequester to allow special characters in player names
;                              limit scroll lore to one spell per circle
;                              removed scroll lore circle -2 limit
;                              increased scroll lore cost to 4 CP (1 h)
;   02.06.2013 Bernd Edler     free magic screen input fixed
;                              german translation
;                              changed character templates to work with changed skill costs (3 h)
;                              fixed bug in DeleteEnchantment (1 h)
;   06.06.2013 Bernd Edler     empowered time magic teleports to balance spell limit
;                              fixed bounty hunter bug
;                              made ambushes immune to save scumming
;                              new item magic cap (3 h)
;                              fixed summon creature effect bug
;   08.06.2013 Bernd Edler     made tab key player switch not change player list order (2 h)
;   15.06.2013 Bernd Edler     moved success check inside tile check for most spells
;                              so spells gets aborted on wrong tile
;                              fixed greater kobold gfx
;                              added permadeath flag to highscore upload (4 h)
;   16.06.2013 Bernd Edler     made Song of Lonelyness work properly again
;   23.06.2013 Bernd Edler     made PvP Trade screen fit for new item tooltip (4 h)
;   23.06.2013 Bernd Edler     new spell icons for special spells (3 h)
;   25.06.2013 Bernd Edler     fixed some spell bugs (3 h)
;   01.07.2013 Bernd Edler     fixed summon bugs 
;                              made true strike spell actually do something
;                              fixed attack type for monster lightning (4 h)
;   02.07.2013 Bernd Edler     fixed gfx bug with new trap system (2 h)
;   10.07.2013 Bernd Edler     fixed trap selection after level 10
;                              implemeted ice ray effect for melee (4 h)
;   28.07.2013 Bernd Edler     removed text collision in monster lore screen
;                              fixed broken monster trait display
;                              added missing monster trait strings (2 h)
;   04.08.2013 Bernd Edler     fixed issues with old messages
;                              fixed crashbug in anchor teleports
;                              fixed issues with traps and summons (8 h)
;                              new select_field mode for spells requireing a monster as target
;                              new sound effect for trap disarming (3 h)
;   09.08.2013 Bernd Edler     fixed crash from curse teleport
;                              fixed bug in EnchantWeaponSpell (2 h)
;   10.08.2013 Bernd Edler     new sound for portcullis opening
;                              bugfix: item sacrifice, summon magic arrows (3 h)
;   18.08.2013 Bernd Edler     refined reincarnation screen (1 h)
;   19.08.2013 Bernd Edler     made "reverse time" move back 1 turn instead of the start of the same
;                              made item sacrifice screen remember inventory position
;                              made item sacrifice screen aborting work
;                              fixed shield spell mouseover text
;                              allow "teleport shield" users to activate teleports manually (3 h)
;   28.08.2013 Bernd Edler     made temporal rift spell work properly
;                              fixed bug in savegames (4 h)
;   30.08.2013 Bernd Edler     fixed bugs in temporal rift and TileIsFreeForMonster() (3 h)
;   31.08.2013 Bernd Edler     added some missing LOS matrix resets
;   04.09.2013 Bernd Edler     fixed song of protection
;                              switched lullaby/song of death success rate (20%/50%) (3 h)
;   07.09.2013 Bernd Edler     fixed underflow bug in SetPlayerGold()
;                              reset creature poison/cursed status properly on creation (2 h)
;   10.09.2013 Bernd Edler     added missing boundary check in DamageTile (1 h)
;   14.09.2013 Bernd Edler     fixed ghost dance
;                              made water bones foreground so they actually work as such
;                              added water tile randomizing for rooms
;                              added initial monster status setup for rooms (4 h)
;   15.09.2013 Bernd Edler     added the new banish resistance to many monsters (priests and such) 
;                              tweaked other monster resistances
;                              new room lava lake (6 h)
;   16.09.2013 Bernd Edler     made mystic attack use attack type "banish" so 
;                               we now have monsters with partial or total resistance against it
;                              new monster: "Fish Skeleton" (1 h)
;   22.09.2013 Bernd Edler     pruned unused massage strings (2 h)
;   25.09.2013 Bernd Edler     fixed crash on "quit to title" (2 h)
;   29.09.2013 Bernd Edler     stopped white protection working against true damage and inner poison
;                              made projectile animation be faster instead of slower than walking speed (2 h)
;                              fixed exorcism
;                              allowed disintegration to target doors and boulders 
;                              allowed targeting if standing ON blocking tile (2 h)
;   03.10.2013 Bernd Edler     fixed some effect's mouseover
;                              fixed enchant creature
;                              fixed creature spell initial chance
;                              auto add creature spells to it's quickbar (3 h)
;                              fixed problem with creatue effects
;                              added two color mode to faechergraphik (2 h)
;   04.10.2013 Bernd Edler     fixed petrification
;                              capped protection spells at 100%
;                              stopped magic resistance working against stonegaze
;                              removed double & invalid translation lines (4 h)
;                              stopped GenerateRandomItem() return ID of existing unique
;                              replaced unique items in traders with GenerateRandomItem(#ITEMTYPE_OTHER)
;                              removed unique flag from heart of stone for "cheat death" spell (2 h)
;   05.10.2013 Bernd Edler     stopped rain spell creating puddles on water tiles
;                              new rain sound effect
;                              made ring sprites look less similar (4 h)
;   06.10.2013 Bernd Edler     stopped double entries in local highscore (2 h)
;   06.10.2013 Markus Doebele  Translated missing spanish strings (2 h)
;   07.10.2013 Bernd Edler     fixed buggy permadeath game loading (2 h)
;   08.10.2013 Bernd Edler     option to clear permatdeath game slot in loadsave screen
;                              console text output colors for Linux (2 h)
;   12.10.2013 Bernd Edler     proper message why PD is off when slots are full
;                              option to clear permatdeath game slot 1 in player screen (2 h)
;   13.10.2013 Bernd Edler     made pick_inventory use generic inventory procedure (2 h)
;   17.10.2013 Markus Doebele  Desura Release (2 h)
;   16.10.2013                 -------------------- 5.0.0 Released -----------------------------
;   04.11.2013 Bernd Edler     fixed crash with new beta compiler
;                              fixed myBox()
;                              fixed ring mastery crash (3 h)
;   19.11.2013 Bernd Edler     made semi transparency effect for invisibility work
;                              adapted PackerGfx for new compiler
;                              made poverty gold reduction really work
;                              made some deep river levels have river of lava instead (3 h)
;   21.11.2013 Bernd Edler     disabled broken "caves" special level 
;                              made special level-links indestructible too 
;                              fixed "clumsy" flaw (2 h)
;                              unified behaviour of invisibility: now all melee/ranged attacks
;                               and spells disrupt the effect for the same turn
;                              made effects run out only after monsters turn
;                              nerfed syphon spell to 1/4 reduction
;   24.11.2013 Bernd Edler     fixed crash from whirlwind attack
;                              made first aid work with "no magic" flaw
;                              made elemental enchantments add damage instead of dividing
;                              fixed "hall of illusion" having no teleporters
;                              made mystic attack work on "invulnerable" monsters again (3 h)
;                              fixed counterspell not ending properly
;                              made counterspell success depend on power vs. monsterlevel
;                              reduced free magic /scroll lore to +2 success gain
;                              removed invisibility from passive sneak formula
;                              added invisibility check to MonsterDoRangedAttack() (2 h)
;   30.11.2013 Bernd Edler     split some get_chance rngs into more logic units
;                              made formulas use consistent eg. (low = good) interpretation
;                              new monster ability "see invisble"
;                              increased cost for arcane power and free magic
;                              fixed arrow crafting
;                              allowed crafters to enchant magic weapons once
;                              changed blood magic to additive (1-10) beyond limit (4 h)
;                              made Illusion and Invisibility effects exclusive
;                              made alarm trap spawn ambush from non ambush types too (1 h) 
;   01.12.2013 Bernd Edler     made merchant's inventory more random so there's no longer
;                              guaranteed stone hearts and such things
;                              reduced merchant skill to once every 8 levels but non random
;                              made each merchant skill player meet different merchants
;                              made waterskin appear only rarely in trader items
;                              gave 2 waterskins as start equip so trader is not required
;                              allowed for global spell limits > 1
;                              set portal spell limit to 2
;                              changed spell limits in time school
;                              made trapdoors increase damage and item breaking with level
;                              made trapdoors destroy other items besides potions after level 50 (5 h)
;   07.12.2013 Bernd Edler     extra protection against memory manipulators
;                              nerfed "time stop" to still have duration effects & hunger
;                               for the caster, set a casting limit and hard capped at 8 turns (4 h)
;   09.12.2013 Bernd Edler     fixed bug in cast limit
;                              made trap generation data derived (3 h)
;   15.12.2013 Bernd Edler     fixed mushrooms blocking sanktum for unobservant players
;                              sped up animate projectile for smoother animation
;                              made archery use animate_projectile
;                              stopped arrows going through doors and boulders
;                              stopped spells going through doors and boulders (5 h)
;   18.12.2013 Bernd Edler     two new items: clover,antimagic sphere
;                              tweaked item stats
;                              improved text colors for special level splash screens
;                              reduced number of fletching generated arrows
;                              fixed hall of illusion generation without teleporters
;                              fixed GetEnchantmentDescription() in EnchantWeapon() (10 h)
;   30.12.2013 Bernd Edler     3 new masks: vision,purify and steel (4 h)
;   01.01.2014 Bernd Edler     made fighting styles work for melee only
;                              allowed dodge skill to dodge trap projectiles
;                              gave trapdoors (level-99)*3 % chance to tele back to entrance (2 h)
;                              reduced drunken staggering to 30% and 5% for dr.masters
;                              made drunkenness reduce spell success rate by 50 (1 h)
;   25.01.2014 Bernd Edler     work-arounds for the dreadful blurry image scaling under directX9 (4 h)
;   04.02.2014 Bernd Edler     fixed negative cost trainers
;   15.03.2014 Bernd Edler     changed gfx loading to use files directly (2 h)
;   26.03.2014 Markus Doebele  Changes for release (2 h)
;   26.03.2014 Bernd Edler     Fixed Ogg music play (2 h)
;   27.03.2014 Bernd Edler     improved release scripts - auto checksum, file mode (3 h)
;   28.03.2014 Bernd Edler     new items: sleep power,prism,music box (4 h)
;   29.03.2014 Markus Doebele  Spanish translations (1 h)
;   29.03.2014 Bernd Edler     fixed music box, adjusted animation timing (4 h)
;   30.03.2014 Bernd Edler     fixed steel ball projectile animation
;                              fixed room editor crash
;                              added hitmessage into damage_monster() (4 h)
;   30.03.2014 Markus Doebele  release stuff (2 h)
;   31.03.2014                 -------------------- 5.2.0 Released -----------------------------
;   05.04.2014 Bernd Edler     added missing checksum updates (2 h)
;   06.04.2014 Bernd Edler     made laby actually use the local settings.txt (1 h)
;   07.04.2014 Bernd Edler     fixed spell duration multiplayer (2 h)
;   10.04.2014 Bernd Edler     fixed 64/32 bit message in error handler
;                              fixed mask of perception variable effect (2 h)
;   04.05.2014 Bernd Edler     improved checksum handling
;                              made harmful tiles hurt when standing on them too (3 h)
;   18.05.2014 Bernd Edler     added Alexandre MANGIN to credits
;                              fixed harmful tile logic by disabling shared var. "bewegt" 
;                              removed duplicate translation lines
;                              made scroll generation data derived (5 h)
;   23.05.2014 Bernd Edler     improved sleeping powder
;                              sped up credits screen using sprites (3 h)
;   24.05.2014 Bernd Edler     implemented manual looping for module music (2 h)
;   25.05.2014 Bernd Edler     added lore stats to player checksum
;                              fixed plant lore not working (2 h)
;                              fixed mage lord skill not working
;                              fixed turn skip bug on game start (2 h)
;   01.06.2014 Bernd Edler     fixed fumble logic
;                              reduced cost of weapon grandmastery to 4 CP (2 h)
;   11.06.2014 Bernd Edler     fixed lamp oil crash
;                              added sound for summoned items vanishing (3 h)
;   15.06.2014                 -------------------- 5.2.1 Released -----------------------------
;   21.06.2014 Bernd Edler     tweaked music looping logic to catch them all (2 h)
;   22.06.2014 Bernd Edler     removed collision of gfx options with displayed OldMessages
;                              tweaked item amount number position (2 h)
;                              removed pixel artefacts from items (1 h)
;   06.07.2014 Bernd Edler     fixed re-casting shape shift spells (2 h)
;   10.07.2014 Bernd Edler     fixed insect swarm
;                              fixed fishing rod (4 h)
;   24.07.2014 Bernd Edler     added vampire natural batshape ability
;                              made charge attack and lame exclusive (3 h)
;   25.07.2014 Bernd Edler     added specific sounds to fumbling -
;                              especially weapon dropping so it's harder to miss (4 h)
;                              fixed fumble animation (1 h)
;   26.07.2014 Bernd Edler     added cast success reduction as alternative botch effect
;                              stopped sorcery working for scroll lore + free magic
;                              moved stone-& deathgaze monsters to deeper levels (3 h)
;   02.08.2014 Bernd Edler     added Coldice's Chinese translations (2 h)
;   03.08.2014 Bernd Edler     buffed earth sense with stone gaze immunity
;                              buffed monster sense with death gaze immunity
;                              buffed trap lore skill with +detection and +max. detection (4 h)
;   09.08.2014 Bernd Edler     reduced waterskin to 5 sips
;                              had waterskin weight change depending on water amount
;                              made weapon grandmaster ignore weight of weapons (2 h)
;   17.08.2014 Bernd Edler     buffed lock pick skill
;                              removed wrong double limit on sneak success
;                              made drunk players get sneaking penalty 
;                              made secret doors immune to disintegration (3 h)
;   24.08.2014 Bernd Edler     buffed strength derived damage a little
;                              allowed burning through spider webs using torches and candles
;                              allowed to get out from monarch rooms via sneaking (3 h)
;   03.09.2014 Bernd Edler     fixed helpful wizard
;                              fixed some black bleed-ins in tiles.png (8 h)
;   05.09.2014 Bernd Edler     fixed bug causing a small trader to spawn in every level
;                              sorted duration spell display by time left (6 h)
;   06.09.2014 Bernd Edler     fixed unmarked graves in archipelago
;                              Place some passage blockers (boulders,doors) on side passages
;                              fixed powerlevel for duration spell items
;                              repaired room meta data destroyed by room editor (8 h)
;   07.09.2014 Bernd Edler     let number flash in alarm for spells ending soon
;                              let fire mages get 1 mana back with 50% chance
;                              more black bleed-in repairs (6 h)
;   12.09.2014 Bernd Edler     made ploughshare work with full inventory
;                              mark trapdoors as detected once sombody fell through
;                              more black bleed-in repairs
;                              refined alarm flashing logic (3 h)
;   14.09.2014 Bernd Edler     set cast limit for alternative timeline
;                              made alternate timeline keep the number of nexus/sanctum charges
;                              fixed spelunker + akolyth tile detection
;                              fixed "chaos" triggered spells getting marked as item spells
;                              removed wrong double invisibility check for ranged monsters
;                              stopped damage and kill messages from off screen monsters
;                              changed magic related flaws CP & exclusivity (4 h)
;   17.09.2014 Bernd Edler     added missing magic resistance check to genocide and blow away
;                              made genocide purge temoral rift list too
;                              made level mod "no teleport" block "vanish" and "dimensional swap"
;                              also stopped load game crashing in case a monster can't spawn (3 h)
;   21.09.2014 Bernd Edler     spell school balance: moved "vanish" to star and "open" to witch (1 h)
;   28.09.2014 Bernd Edler     fixed rooms again
;                              made triggers follow monsters moved by player spells
;                              made "blow away" move by distance scaling with power instead of whole level (4 h)
;   29.09.2014 Bernd Edler     reduced armor encumbrance attack rate penalty (1 h)
;   01.10.2014 Bernd Edler     fixed broken repair cost display (2 h)
;   05.10.2014 Bernd Edler     fixed "whirling blade" giving extra attack and "swiftblade" doing nothing
;                              made "swiftblade" work only if normal attack did connect as description claims
;                              stopped "haste" spell granting two additional attacks instead of one
;                              made "haste","swiftblade" and "fast attack" all work idependently -> up to 3 extra
;                              made ranged attacks alert monsters too (4 h)
;   06.10.2014 Bernd Edler     switched "prot:lightning" and "shocking grasp" between air and witch (1 h)
;   21.10.2014 Bernd Edler     refined monster spell - player magic resistance behaviour (2 h)
;   01.11.2014 Bernd Edler     added new weapon: hammer of Peltier (1 h)
;   02.11.2014 Bernd Edler     spread weapons more over the levels and scaled their damage accordingly (10 h)
;   03.11.2014 Bernd Edler     spread eldritch weapons over the (spell) levels and scaled their damage
;                              added new weapon: The Spear of Density (4 h)
;   06.11.2014 Bernd Edler     nerfed true sight to only provide wall penetrating sight
;                              buffed night vision skill to give full view - but not through walls (3 h)
;   16.11.2014 Bernd Edler     removed collisions in skill numbers for highscore upload (3 h)
;   21.11.2014 Bernd Edler     fixed genocide not looping over all levels (1 h)
;   22.11.2014 Bernd Edler     changed weapon value calculation to be purely formula derived
;                               (too lazy to manually adjust according to changed damage)(2 h)
;                              grey-out fighting style icons depending on weapon type (2 h)
;   04.01.2015 Bernd Edler     fixed levelmod "alerted monsters" (2 h)
;                              playtesting (4 h)
;                              stopped monsterlore screen showing undetected traps (1 h)
;                              fixed levelmod "illusionary walls" (3 h)
;   08.01.2015 Bernd Edler     Added HashRand procedure for consistant unpredictability (2 h)
;   09.01.2015 Bernd Edler     made river stay away from level border by 1 tile at least
;                              fixed bug in levelmod selection
;                              added lava trickle floor gfx for lava cavern (6 h)
;   10.01.2015 Bernd Edler     fixed trigger for firedemon2 room (3 h)
;   11.01.2015 Bernd Edler     made rune trap area scale with level reaching old niveau around lvl.80 (1 h)
;                              made item (except scroll) spells ignore item sacrifice requirements (1 h)
;                              some extra comfort for fighting style activation (1 h)
;   19.02.2015 Bernd Edler     made Scroll Lore+Free Magic rise only 1% steps but start at 50% too 
;                              Spelunker now can see the exit on the map too (2 h)
;   22.02.2015 Bernd Edler     tweaked spear+axe trap damage formulae
;                              fixed spell screen flickering (2 h)
;   08.03.2015 Bernd Edler     adjusted built-in character templates to new CP costs. (2 h)
;   12.03.2015 Bernd Edler     buffed god of secrets with a public and a secret upgrade
;                              worked on skill description texts (2 h)
;   19.03.2015 Bernd Edler     fixed laggedy mouse in book screen (4 h)
;   24.03.2015 Bernd Edler     refined animation lag fix (8 h)
;   28.03.2015 Bernd Edler     fixed fire rune trap
;                              implemented a more comfortable room testing method
;                              added masks into the proper random treasure category
;                              fixed archery weapon/ammo enchantment (10 h)
;   31.03.2015 Bernd Edler     increased range of fishing rod
;                              reduced mimic dodge (7 h)
;   06.04.2015 Bernd Edler     fixed endless loop bug in random item generation
;                              split curse of vexx effects into 2 separate curses vexx/hex
;                              new/improved curse icons (8 h)
;   11.04.2015 Bernd Edler     allowed items/spells to raise attributes over the natural max. (2 h)
;   12.04.2015 Bernd Edler     added persistent versions of mechanical traps to use at deeper levels (2 h)
;   15.04.2015 Bernd Edler     fixed bug in new random item generation (2 h)
;   16.04.2015 Bernd Edler     stopped invulnerable monsters blocking crits from magic weapons
;                              made lore effects work for archery too (6 h)
;   26.04.2015 Bernd Edler     adjusted formula for attribute soft limit
;                              changed might spell to only add power instead of doubling (3 h)
;   30.04.2015 Bernd Edler     fixed bug in LabyPlayMusic()
;                              made plain robe look different from frost robe (4 h)
;   14.05.2015 Bernd Edler     improved random seed generation
;                              allowed itentifying known items via look/lore command
;                              troll gfx cleanup (3 h)
;   16.05.2015 Bernd Edler     improved room test
;                              added perma mana drain trap 
;                              fourhandedogre gfx cleanup (4 h)
;   27.05.2015 Bernd Edler     Made creatures winning the game register for their owner instead.
;   01.06.2015 Bernd Edler     made nailpit damage scale (slowly) with level
;                              nerfed trap sense spell
;                              buffed trap detection ring+amulet
;                              increased cost for shield spell
;                              made shield spell reduction come before other reductions/resistances (1 h)
;   12.06.2015 Bernd Edler     removed true damage from prismatic spray
;                              buffed up bossmonsters (2 h)
;   17.06.2015 Markus Doebele  integrate russian translation (1 h)
;   20.06.2015 Bernd Edler     work around for upside down monsters windows star view (3 h)
;                              converted Russian texts to utf-8 (3 h)
;   27.06.2015 Bernd Edler     made tutorial text bubbles scale height with text length
;                              articifially slow down frame rate for linux to work around laggy update problem
;                              made DescribeSpell use flexible height depending on text length
;                              allowed for wrapped text in food descrition
;                              fixed crashbug in language selection
;                              more text collisions removed (item tooltip, scribe scroll) (8 h)
;   04.07.2015 Bernd Edler     more text collisions removed (options,cInfo) (5 h)
;   23.07.2015                 -------------------- 5.3.0 Released -----------------------------
;   23.08.2015                 fixed local highscore entry problem (3 h)
;   25.08.2015                 fixed robes' effects
;                              spellcheck on book texts (2 h)
;   27.08.2015                 fixed playerList loop position bug
;                              fixed crashbug with arcane writing & empty spell list (3 h) 
;   30.08.2015                 removed requirement for 3d sprites (2 h)
;   09.09.2015                 changed reaction when bumping into undetected invisible mobs (3 h)
;   09.10.2015                 added effect icon for fighting unarmed (3 h)
;                              adjusted brightness of spider cave tile for better contrast (1 h)
;   20.11.2015                 upped trap detect bonus for "danger sense"
;                              show uncapped "find" stats in cinfo too
;                              added Game\staffpiecesfound into player checksums (3 h)
;   03.12.2015 Markus Doebele  added new skills to laby homepage (2 h)
;   04.12.2015 Bernd Edler     fixed archipelago (5 h)
;   08.12.2015 Bernd Edler     added cheat protection to staff piece counting
;                              made game track time actually spent playing
;                              fixed robe "breath of winter" (8 h)
;   11.12.2015 Bernd Edler     fixed quick save key (1 h)
;   15.12.2015 Bernd Edler     deactivated monster dodge if blind,sleeping or invisible player (2 h)
;   17.12.2015 Bernd Edler     moved polymorph charming from combat to movement so pacifist can do that too
;                              added missing wolf type to darkwolf and missing parse case in LoadMonsters
;                              prevented detecting hidden treasure with look/lore
;                              changed pic of "hall of undead" teleporter (6 h)
;   18.12.2015 Bernd Edler     removed softlimit from maxlife/mana - it's inconsistent there
;                              buffed magic wands and potion power
;                              reactivated potion mixing for non-alchimists
;                              removed "immune to" messages from monsters off screen (4 h)
;   30.12.2015 Bernd Edler     fixed firedemon exit (3 h)
;   02.01.2016 Bernd Edler     added missing ranged spells to vampire and nosferatu (1 h)
;   13.01.2016 Bernd Edler     added small item drawing for star sight
;                              refined fade out in light circle drawing 
;                              made prot.lightning icon match other prot. spells 
;                              changed "fly" spell icon to look less similar to water walk (3 h)
;   14.01.2016 Bernd Edler     changed some more special teleporter pix
;                              fixed double flaw deselection bug (2 h)
;   15.01.2016 Bernd Edler     fixed overpowered "witch sight" spell
;                              increased duration for "time snatch" spell
;   30.01.2016 Bernd Edler     fixed chest auto-select for key / open spell
;                              made projectile animation speed depend on distance
;                              made cinfo use DoButton
;                              fixed pixel offset for MyFrameBox 
;                              made staff piece win active button in inventory - 
;                              - so one can climb on for higher score (8 h)
;   31.01.2016 Bernd Edler     fixed gambler music bug
;                              fixed weapon throwing bug
;                              refined throwing
;                              allowed throwing of stones and steel balls
;                              made throwing accessable via quickbar (3 h)
;   10.02.2016 Bernd Edler     made greyed quickbar slots skip number drawing
;                              - so naturally grey icons look different too
;                              star money places gold in a radius around player instead of all over the level
;   18.02.2016 Bernd Edler     increased visible map area in map view
;                              changed map screen to use DoButton()
;                              fixed Fire Demon room
;                              reduced monster spawn rate
;                              made cauldron show if used already by disabling "use" menu
;                              reduced volume on monster regeneration sound (8 h)
;   20.02.2016 Bernd Edler     made grimore show if used already by disabling "use" menu
;                              fixed gfx for "Hall of Illusions" level link
;                              added +- as additional hotkeys for quickbar row switch
;                              improved game win execution (5 h)
;   04.04.2016 Bernd Edler     fixed local highscore bug
;                              added missing translation texts
;                              improved tutorial handling for long texts (4 h)
;              Markus Doebele  added real playing time to homepage highscore code (2 h)
;   05.04.2016 Bernd Edler     added option settings to allow tweaking game difficulty (3 h)
;              Markus Doebele  completed spanish translation (1 h)
;   06.04.2016 Bernd Edler     added proper monster resistance scaling for negative values
;                              reduced sneaking speed penalty to 1/3 (1 h)
;   13.04.2016 Bernd Edler     fixed 32 bit overflow problem from ElapsedMilliseconds()
;                              added ambush rate to game difficulty options (4 h)
;   20.04.2016 Bernd Edler     added new blue and green chest mimic monsters (4 h)
;   22.04.2016 Bernd Edler     added method to sanity check GetMonsterIDByName() calls (4 h)
;   02.05.2016 Markus Doebele  corrected and integrated polish translation (1 h)
;   10.05.2016 Markus Doebele  corrected and integrated french translation (1 h)
;   15.05.2016 Bernd Edler     fixed mimic detection with monsterlore skill (4 h)
;   16.05.2016 Bernd Edler     fixed bone lurker in desert
;                              added structure to prepare for multi-item containers (4 h)
;   21.05.2016 Bernd Edler     made room editor place items with default stats instead of all 0
;                               still no way to edit the stats yet.
;                              fixed "chests" room (2 h)
;   30.05.2016 Bernd Edler     improved levelup screen to remove text collisions for asian languages (2 h)
;   09.06.2016 Bernd Edler     set new version number
;                              fixed one more bug With 32 bit ElapsedMilliseconds() (1 h)
;   27.07.2016 Markus Doebele  Changes for release and short tests with 5.5 compiler (1 h)
;   07.10.2016 Bernd Edler     fixed checksum_only compile flag modus (2 h)
;   08.10.2016 Bernd Edler     increased text width for mouseover in cinfo screen
;                              added gold scaling option (2 h)
;   18.10.2016                 -------------------- 5.3.1 Released -----------------------------
;   03.11.2016 Bernd Edler     allowed for more variance in scroll power levels
;                              made cure poison potion cure remove all poison again
;   08.11.2016 Bernd Edler     fixed Blood Magic not working (1 h)
;   01.12.2016 Bernd Edler     made sturdy skill use actual strength instead of base
;                              made scrolls use player's spell power if it is higher (1 h)
;                              made crafting skill repair weapons and armour only - not tools   
;   08.06.2026 Markus Doebele  Get it compiled with new version of the compiler (1 h)
;   09.06.2026 Markus Doebele  Fix glitches (2 h)
;   10.06.2026 Markus Doebele  Fix glitches (2 h)

; To develop and release laby the following packages have to be installed:
; sudo apt-get install rpm debhelper build-essential devscripts fakeroot ruby racc libsdl-image1.2-dev libsdl-mixer1.2-dev libsdl-ttf2.0-dev libsdl-sound1.2-dev libsdl-gfx1.2-dev libsdl-net1.2-dev libstdc++5 libgtk-3-dev libgnome2-dev kdiff3 mercurial libxxf86vm-dev
; wine has to be installed and purebasic has to be installed in there
; for facebook integration: libwebkitgtk-3.0-0 libwebkitgtk-dev
; command to compile laby with debugger (linux): pbcompiler -d -dc -ds -l -c laby.pb
; to make mercurial work a file .hgrc has to be created in ~
;it looks like:
;[ui]
;username = yourusername
; fasm call has to be changed. resides in /usr/share/purebasic/compilers
;   mv /usr/share/purebasic/compilers/fasm /usr/share/purebasic/compilers/fasm2
;new script looks like this:
;#/usr/bin/sh
;/usr/share/purebasic/compilers/fasm2 -m 320000 $1 $2
; libstd has to be linked liked this:
; sudo ln -s /usr/lib/i386-linux-gnu/libstdc++.so.6.0.14 /usr/lib/libstdc++.so.6

;Compiler options:
;/LINENUMBERING           - For error handling
;/THREAD                  - For multithreading to work
;/DYNAMICCPU              - Optimization (optional)
;/UNICODE                 - Enable UTF-8


; Markus: 1885 h
; Bernd:  1973 h
; Johan:   441 h


; -------------------------------------------------------------------------
;Compiler switch to force all variables to be declared explicitly (comment to disable)
EnableExplicit

;make sure unicode is on
CompilerIf #PB_Compiler_Unicode = 0
  CompilerError "You have to enable Unicode Compiler option -> -u "
  End
CompilerEndIf

; Find out users home directory
Global LABY_ENVIRONMENT_PATH$
CompilerSelect #PB_Compiler_OS
  CompilerCase #PB_OS_Windows
    LABY_ENVIRONMENT_PATH$ = GetEnvironmentVariable("HOMEDRIVE")+GetEnvironmentVariable("HOMEPATH") + "\.lostlaby"
  CompilerCase #PB_OS_Linux
    LABY_ENVIRONMENT_PATH$ = GetEnvironmentVariable("HOME") + "/.lostlaby"
CompilerEndSelect
CreateDirectory(LABY_ENVIRONMENT_PATH$)

;Initialize logging system first so we can catch any problems
XIncludeFile "log.pbi"
InitializeLoggingSystem()

;LOG_DEBUG("path :"+LABY_ENVIRONMENT_PATH$)

; -------------------------------------------------------------------------
;Make a safeguard when errors happen (not needed in debug mode)
CompilerIf #PB_Compiler_Debugger = #False
  Declare LabyHandleError()
  OnErrorCall(@LabyHandleError())
CompilerEndIf

; -------------------------------------------------------------------------
; turn on/off debug information
XIncludeFile "testswitches.pbi"

; All constants
XIncludeFile "constants.pbi"

; All structures
XIncludeFile "structures.pbi"

; All variables 
XIncludeFile "variables.pbi"

; -------------------------------------------------------------------------
Declare DrawPlayerStatus( skip_effects.b = 0, *Player.character_data = #Null )
Declare show_buttons()
Declare keyboard_buttons()
Declare tot()
Declare levelmodtext(welcher.u)
Declare animate_projectile(aussehen.w, direction.w = 1, reduction.w = 0)
Declare gold(x.w, y.w)
Declare objekt(x.w, y.w)
Declare select_inventory(nachricht$)
Declare save_settings()
Declare.s keyboard_string(text.s, allow_space.b = #False)
Declare autoDelay(ADInput.l,ADWhat.b ,ADDelayMaxInput.l)
Declare doubleClick(eventclick.w = #False)
Declare show_old_messages()
Declare vor_bewegung()
Declare sonderfeld()
Declare harmful_tile(*Player.character_data)
Declare damage(spell.w, special.w)
Declare count_skills(player_num)
Declare GetSpellCost(*Player.character_data, SpellID.w)
Declare creature_info()
Declare animate_special_success()
Declare get_enchant_creature()
Declare gefaehrte(welcher)
Declare tutorial(at_gamestart.b = #False)
Declare clear_highscores()
Declare read_book(actual_book.w)
;Declare LoadSaveMeta()


;Screens
Declare.s SelectPlayerNameScreen(*Player.character_data, SaveTemplate.b = #False )
Declare LanguageSelectionScreen()
Declare DoInventoryScreen(called.b = 0)
Declare DisplayMerchantScreen(index.w)

;Trigger
Declare AddTrigger(*Level.World, x.w, y.w, target_x.w, target_y.w, signal.w, action.w, one_time.b)
Declare ResolveTrigger(*Level.World, signal.w, x.w, y.w)
Declare move_trigger(SourceX.w, SourceY.w, *Level.World, TargetX.w, TargetY.w)

;Tiles
Declare Destroy_Boulder(x.w,y.w,*Level.World)
Declare Destroy_Iceblock(x.w,y.w, *Level.World)
Declare Dig_Treasure(x.w,y.w,*Level.World)
Declare.b TileBlocksSight(x.w,y.w, *Level.World)
Declare TileSetItem(x.w, y.w, *Level.World, *Item.item_type )

;Inventory
Declare InitializeMushrooms()
Declare InitializePotions()
Declare RemoveItem( *Item.item_type )
Declare RemoveInventoryItem( feld.w )
Declare PlayerEquipItem(*Player.character_data, slot.w)
Declare AddBackpackItem(*Player.character_data, *Item.item_type, message.b, Equip.b = #False)
Declare chest(x.w, y.w)
Declare DropItem()
Declare ItemGetValue( *Item.item_type, IncludeDurability.b = #True )
Declare SpawnItem( ItemID.w, Amount.w = -1, Status.w = 0, PowerLevel.w = -1, Durability = #PB_Default, Duration.w = 0, Enchantments.q = #PB_Default )
Declare DisplayItemTooltip(*Item.item_type, sttx.w, stty.w)
Declare DrawItemMenu(*Player.character_data, ActivateItem.b)
Declare.s GetItemName(*Item.item_type, FullName.b = #False)
Declare PlayerUnEquipItem(*Player.character_data, slot.w)

;Special skills
Declare EnchantWeapon( AllowWeapon.b, AllowAmmunition.b )
Declare PoisonWeapon()
Declare MysticAttack(*Player.character_data)
Declare alchemie(feld.w)
Declare MixPotion(feld.w)
Declare ClimbDown(*Player.character_data)
Declare CraftWand( feld.w )
Declare stealing()
Declare ChangeFightingStyle( style_diff.w, *Player.character_data = #Null )
Declare DoSkillSelectionScreen(*Player.character_data = #Null)
Declare DescribeSkill( SkillID.w, hpos.w = 0 ) 
Declare ActivateSkill( SkillID.w )
Declare BrewAlcohol(slot.w)

;Messaging
Declare nachricht3(text1.s,anz.w,text2.s)
Declare nachricht7(text.s, farbe.w)
;Simple macros to get specified string in our preferred languages
Macro GetString(MESSAGEID) : Translations(language)\hashmap(MESSAGEID) : EndMacro
Macro GetString2(MESSAGEID) : Translations(language)\hashmap("MESSAGE_"+Right("000"+Str(MESSAGEID),4)) : EndMacro

;Utilities
Declare SortSpellList()
Declare.b IsOnScreen(posX.w, posY.w, *Player.character_data)
Declare select_field(CheckLOS.b = 1, MaxRange.b = #PB_Any, select_mode.b = #SELECT_MONSTER_TILE)
Declare LabyDelay( time.l )

Declare.b ValidLevelBounds( x.w, y.w, *Level.World )

Declare.l MyRand(seq_sel.w,range.l)
Declare get_chance (chance_type.w)
Declare los(no_tunnel.b = 0)
Declare message(text.s, farbe.w)
Declare iAbs (val.i)
Declare Max(num1.i, num2.i)
Declare Min(num1.i, num2.i)
Declare count_bits(val.u)
Macro Limit(value, minvalue, maxvalue) : Max( minvalue, Min( value, maxvalue ) )  : EndMacro

;GUI
Declare DoButton( ButtonID.w, x.w, y.w, Hotkey.w, Enabled.b = #True, Tooltip$ = "", Tooltip_x.w = 430, Tooltip_y.w = 330, KeyRepeat.w = 0 )
Declare DrawOldMessages(x.w = 3)
Declare laby_rahmen(skipdiv.w = 0, includeTopLeft.w = #False)
Declare ClearMessageWindow()
Declare DisplaySpecialLevelText(nr.w)
Declare DisplayEventScreen(SpriteID.i, Message$, SoundID.i = -1, color.l = 66047, txt2$ = "", txt3$= "")

;Graphics
Declare EndScreenDelay( Delay.l = #PB_Default )
Declare end_screen(over_item.b = 0, DragItemID.w = #Null, DragSpellID.w = #Null, DragSkillID = #Null)
Declare laby_screen( flipBuffer.b = #True, AllowQuickbar.b = #False )
Declare MyFrontColor(color.l)
Declare MyDrawText(x.w,y.w,text.s,color.l = -1, MaxWidth.w = 0, Align.b = #ALIGN_LEFT)
Declare MyTextWidth(text.s)
Declare DrawBitmapFont(s.l, x.l, y.l, w.l, h.l, t.s, offset.w = 0)
Declare DrawToolTip(s.l, x.l, y.l, w.l, h.l, t.s)
Declare DisplayDamage( offset_x.w, offset_y.w, amount.w, type.w )
Declare RenderDarkness()
Declare RenderScene(OffsetX.b = 0, OffsetY.b = 0)
Declare TextSprite(text.s, color.l, MaxWidth.w = 0, Align.b = #ALIGN_LEFT)
Declare LoadingScreen( text$, ExtraInfo$ = #Null$ )
Declare los_matrix(pl_x.w, pl_y.w)
Declare DisplayRGBFilter(x.w, y.w, width.w, height.w, r.w, g.w, b.w)

Declare draw_item_inventory(x.w, y.w, inv_pos.w, cursor_here.b, type.w, cleaner.b = #False)
Declare DrawInventoryItems(*Player.character_data, Xord.i, Yord.i, columnCount.i, pre_sel.w, quickmode.w = #False)
Declare draw_plain_frame(draw_hline.w = 0)
Declare draw_mousepointer(x.w,y.w)
Declare draw_skill_list(player_num,x,y,maxlines,firstline = 1)
Declare draw_creature(frame.b, offset.w)
Declare draw_item(name.w, x.w, y.w, offset_x.w, offset_y.w, unaware.b = 0, SmallSprite.b = #False)
Declare DrawLevelTile(*Tile.laby_tile, x.w, y.w, offset_x.w = 0, offset_y.w = 0)
Declare DrawTile(Background.a, Foreground.a, x.w, y.w, offset_x.w, offset_y.w, roomeditor.b = #False)
Declare DrawSmallTile(Background.a, Foreground.a, x.w, y.w, offset_x.b, offset_y.b, *Level.World)
Declare DrawPlayer(*Player.character_data, x.w = 5*32, y.w = 5*32, face.b = -1, OffsetX.w = 0, OffsetY.w = 0, Frame.b = 0, SmallSprite.b = #False)
Declare DrawMonster(x, y, offset_x.w, offset_y.w, *Monster.monster_type, SmallSprite.b = #False, DrawInvisible.b = #False)

Declare DisplayAutomap( mode.w )
Declare DrawScreen(x_offset.b, y_offset.b)
Declare DrawScreenSpecial(x_offset.b, y_offset.b)
Declare DrawSpellIcon(x.w, y.w, SpellID.w, SmallIcon.b = 0)
Declare DrawSkillIcon( x.w, y.w, SkillID.w, grey.b = 0 )

Declare GetTransculentSprite( SpriteID.i, Alpha.a = 128 )
Declare GetSizedSprite( SpriteID.i, Width.w = #PB_Default, Height.w = #PB_Default, QualityLevel.b = #PB_Image_Raw )
Macro GetSmallSprite( SpriteID, QUALITY = #PB_Image_Raw ) : GetSizedSprite(SpriteID, #PB_Default, #PB_Default, QUALITY) : EndMacro

;Quickbar
Declare UpdateQuickbarSpells(*Player.character_data)
Declare SetQuickbarSlot(*Player.character_data, SlotNumber.b, Type.b, Content.w)
Declare RenderQuickbar(*Player.character_data, AllowActivate.b = #True)
Declare CheckQuickbarHotkeys(*Player.character_data)
Declare UseQuickbarSlot(*Player.character_data, SlotNumber.b, RightClick.b)

;Sound
Declare LabyPlayMusic(MusicID.w, ForceReset.b = #True)
Declare LabyPlaySound( SoundID.i, RelativeVolume.f = 1.0 )
Declare LabyLoadSound( SoundID.i, FileName$, Flags.i = 0 )

;Player
Declare SpawnPlayer(PlayerID.w, IsCreature.b)
Declare RemovePlayer(*Player.character_data)
Declare PlayerGetVision(*Player.character_data)
Declare PlayerGetMaxLife(*Player.character_data)
Declare PlayerGetStrength(*Player.character_data)
Declare PlayerGetDexterity(*Player.character_data)
Declare PlayerGetLuck(*Player.character_data)
Declare PlayerGetSpellPower(*Player.character_data, SpellID.w)
Declare DamagePlayer(*Player.character_data, amount.w, type.w, reasonOfDeath.w = #ROD_OTHER, attackerID.w = #Null, ArmorPiercing.b = #False)
Declare PlayerDoPitTrap(EntranceX.w, EntranceY.w, *Player.character_data)
Declare PlayerGetAttack(*Player.character_data)
Declare PlayerGetPerception(*Player.character_data)
Declare PlayerCastSpell(*Player.character_data, SpellID.w, ItemSpell.b = #False, IgnoreCastLimit.b = #False)
Declare GivePlayerLevelUp(*Player.character_data, LevelUpModifiers.b = #False )
Declare PlayerActivateTile(*Player.character_data)
Declare PlayerAddPoison(*Player.character_data, amount.w)
Declare PlayerGetTrapDodgeChance(*Player.character_data)
Declare PlayerTriggerTrap(*Player.character_data)
Declare GenerateStatchecksum(*Player.character_data, overwrite.b = #False)
  
Macro PlayerGetInLevel(_PLAYER_PTR_) 
  Game\DungeonList(_PLAYER_PTR_\Dungeon)\LevelList(Str(_PLAYER_PTR_\Level))
EndMacro

;Combat
Declare.b CheckFumble(*Player.character_data)
Declare MonsterDoRangedAttack( *monsterPointer )
Declare DamageMonster(*Player.character_data, *monster.monster_type, amount.w, type.w, Enchantments.q = 0)
Declare PlayerDoMeleeAttack()
Declare PlayerCheckRangedAttack(*Player.character_data, *monster.monster_type, attack.w, critical.w, min_damage.w, max_damage.w, Enchantments.q )
Declare DamagePlayerWeapons(*Player.character_data, monsterID.w, weaponRight.w = 0)
Declare Throwable(*Item.item_type)

;Monster
Declare.b IsMonster( monsterID.w )
Declare MonsterHasTrait( MonsterID.w, Trait.w )
Declare.b MonsterHasType( monsterID.w, monsterType.w )
Declare CheckMonsterMagicResist( *monster.monster_type )
Declare AmbushPlayer(*Player.character_data, MonsterID.w = -1)
Declare.s GetMonsterTypeString( MonsterID.w )
Declare GenerateRandomMonster( dungeonlevel.w, randomType.b )

;Random treasure
Declare InitializeRandomTreasureTables()
Declare GenerateMundaneTreasure( TreasureLevel.w = #PB_Default )
Declare GenerateUncommonTreasure( TreasureLevel.w = #PB_Default )
Declare GenerateMagicTreasure( TreasureLevel.w = #PB_Default )
Declare GenerateRandomItem( ItemType.b, AllowMagical.b = #False, TreasureLevel.w = #PB_Default )

;Magic
Declare SpawnRay(*Player.character_data, xPos.w, yPos.w, xDir.w, yDir.w, Amount.w, Graphic.w = #FIELD_SNOW)
Declare SpawnExplosion(*Player.character_data, xPos.w, yPos.w, Amount.w = 2, Graphic.w = #FIELD_FIRE3, Size.b = 1)
Declare DamageTile(x.w, y.w, *Level.World, Amount.w, Type.w, Magic.b = #True)
Declare terminate_meta_magic()
Declare SelectFreeMagic(*Player.character_data)
Declare ShowSpellCompendium()
Declare TerminateEnchantment(SpellID.w, Source.w = #PB_Any, *Player.character_data = #Null)
Declare PlayerCanCastSpell(*Player.character_data, SpellID.w)
Declare.s GetSchoolName(School.b, GetLanguage.b = #PB_Default)
Declare DrawSpellSchoolIcon(School.b, x.w, y.w, Selected.b)
Declare IsValidCastLimit(*Player.character_data, SpellID.w, *Level.World)
Declare CreateSpellReadme()
Declare PlayerHasEnchantment(*Player.character_data, SpellID.w, SetDuration.w = 0)
Declare GetBackpackspace(*Player.character_data = #Null)
Declare Disrupt_Invisibility(*Player.character_data)

;Dirty hack... TODO: should be fixed (replace all instances of this macro with the content
Macro spell_active(__SPELL_ID__)
  PlayerHasEnchantment(*CurrentPlayer, __SPELL_ID__)
EndMacro

;Curses
Declare PlayerHasCurse(*Player.character_data, CurseID.w)

;Gambling
Declare DoCardGamblingScreen( NpcGold.l )
Declare DoDiceGamblingScreen( NpcGold.l )

;Main game loop
Declare StartNewGame()
Declare DoMainGameLoop()
Declare InitializeGame()
Declare PlayerWinGame(*Player.character_data)
Declare ResetGameData()

;Level generation
Declare GenerateLevel(DungeonID.w, LevelID.w, LevelSize.w, DungeonLevel.w, PreviousLevelType.b, LevelType.b, Multithreaded.b = #PB_Compiler_Thread)
Declare PlaceDoor(x.w, y.w, *Level.World, blockerMode.w = #False)
Declare SpawnMonster(xPos.w, yPos.w, *Level.World, monsterID.w, lifepoints.w = #PB_Default, status.w = #MONSTERSTATUS_NORMAL, duration.w = 0, room.w = 0, item_drop = #False, *mainmonster.monster_type = #Null, staffpiece.w = 0)
Declare GetTileMonster( x.w, y.w, *Level.World )
Declare SpawnRandomMonster(*Level.World, MonsterID.w, drop_item.w = #True, water_lurker.b = #False)
Declare RandomBones()
Declare SetLevelMods(*Level.World, NrMods.i)
Declare HasLevelMod(*Level.World, testmod.u)

;Rooms
Declare ExploreRoom( *Room.room_type )
Declare DescribeRoomContent( RoomType$ )
Declare PlaceRoom(*Level.World, nr_in_level.w)

;Map editor
Declare OpenMapEditor(Size.b = #DEFAULT_ROOM_SIZE, DefaultFloor.a = #FIELD_EMPTY)
Declare InsertMap(x.w, y.w, *Map.MapTemplate, *Level.World)
Declare LoadOneMap(*Room.MapTemplate, dir.s, Type.b)
Declare LoadMapList(Type.b, Local.b, List GameDir.directory_struct())
Declare SaveMap(*act_room.MapTemplate, Type.b)

;Checksums
Declare.b SaveChecksumFile()
Declare.s SaltedFileChecksum( file$ , salt$ )
Declare.s StringSHA1( string$ )
Declare.s AsciiSHA1( string$ )
;Creature
Declare CreatureGetSummoner(*Creature.character_data)

;procedures to make openGL mode compile
CompilerIf #PB_Compiler_OS = #PB_OS_Linux
  Declare DisplayTranslucentSprite(spriteID.l, x.w, y.w, opaque.w)
CompilerEndIf

; -------------------------------------------------------------------------
XIncludeFile "input.pbi"              ; Input scanning routines
XIncludeFile "tiles.pbi"              ; routines for tile handling
XIncludeFile "astar.pbi"              ; A* pathfinding algorithm
XIncludeFile "random_treasure.pbi"    ; Random treasure generation
XIncludeFile "init_curses.pbi"        ; Routines for player curses
XIncludeFile "init_creatures.pbi"     ; data for summoned creatures
XIncludeFile "init_items.pbi"         ; init items
XIncludeFile "init_fields.pbi"        ; init fields
XIncludeFile "init_spells.pbi"        ; Initialize spells
XIncludeFile "init_skills.pbi"        ; Initialize the skills array
XIncludeFile "attributes.pbi"         ; character attributes
XIncludeFile "los.pbi"                ; line of sight calculation routines
XIncludeFile "other_procs.pbi"        ; Misc Utilities
XIncludeFile "map.pbi"                ; automap handling
XIncludeFile "procs_graphics.pbi"     ; Graphic rendering procedures
XIncludeFile "movement.pbi"           ; Procedures for handling player movement
XIncludeFile "init_messages.pbi"      ; All message strings for each translation
XIncludeFile "mainscreen.pbi"         ; Draw the mainscreen
XIncludeFile "playing_piece.pbi"      ; Screen for selecting character icon
XIncludeFile "skills.pbi"             ; Screen to select skills
XIncludeFile "highscore_upload.pbi"   ; Highscores uploaden
XIncludeFile "highscore.pbi"          ; Show highscores
XIncludeFile "credits.pbi"            ; Show credits
XIncludeFile "save_games.pbi"         ; Loading and saving games
XIncludeFile "buttons.pbi"            ; Routinen fuer alle Buttons
XIncludeFile "monsterlore.pbi"        ; Monsterinfo ausgeben
XIncludeFile "monster_random.pbi"     ; Random monster algorithms
XIncludeFile "cinfo.pbi"              ; Characterinformationen anzeigen
XIncludeFile "pick_inventory.pbi"     ; Routinen die Items aus Rucksack auswaehlen
XIncludeFile "inventory.pbi"          ; Inventory
XIncludeFile "trader.pbi"             ; Merchants and Traders
XIncludeFile "levels.pbi"             ; For generating random levels
XIncludeFile "death.pbi"              ; Sterben
XIncludeFile "advance.pbi"            ; Merits and flaws from skills
XIncludeFile "options.pbi"            ; For handling the options screen
XIncludeFile "magic.pbi"              ; Magic
XIncludeFile "roomeditor.pbi"         ; Edit and create rooms
XIncludeFile "rooms.pbi"              ; All rooms
XIncludeFile "load_sounds.pbi"        ; Gepackte Sounds laden
CompilerIf #PB_Compiler_OS = #PB_OS_Linux And #PB_Compiler_Processor = #PB_Processor_x86
  XIncludeFile "load_graphics_file.pbi"; load sprites from files directly
  ;XIncludeFile "load_graphics.pbi"      ; load sprites from graphics.zip
CompilerElse
  XIncludeFile "load_graphics.pbi"      ; load sprites from graphics.zip
CompilerEndIf
XIncludeFile "load_monsters.pbi"      ; Load and initialize monsters
XIncludeFile "combat.pbi"             ; Some combat routines
XIncludeFile "event_screen.pbi"       ; For displaying special event screens
XIncludeFile "traps.pbi"              ; Handle all traps
XIncludeFile "ranged_combat.pbi"      ; Ranged combat routines
XIncludeFile "players.pbi"            ; Handle players
XIncludeFile "the_end.pbi"            ; Spielende durch Stab des letzten Buendnisses
XIncludeFile "after_turn.pbi"         ; When the player ends her turn
XIncludeFile "help.pbi"               ; Help screen
XIncludeFile "gain_experience.pbi"    ; Handle level ups
XIncludeFile "button_actions.pbi"     ; Main screen GUI
XIncludeFile "itemtest.pbi"           ; Using items
XIncludeFile "old_messages.pbi"       ; Display last 25 messages
XIncludeFile "title.pbi"              ; Startscreen
XIncludeFile "autoupdate.pbi"         ; Autoupdater
XIncludeFile "quickbar.pbi"           ; Procedures for the new quickbar system
XIncludeFile "people.pbi"             ; For handling NPC's
XIncludeFile "gambling.pbi"           ; Procedures for all the gambling mini-games
XIncludeFile "special_field.pbi"      ; Handling special tiles
XIncludeFile "check_spells.pbi"       ; Routines for all the spells
XIncludeFile "activate_skills.pbi"    ; Routines for all skills that have to be activated manually
XIncludeFile "error_handler.pbi"      ; For catching and handling errors
XIncludeFile "trigger.pbi"            ; Handle the triggers
XIncludeFile "book.pbi"               ; Read books
;XIncludeFile "conversation.pbi"       ; Talk to npcs
XIncludeFile "checksum.pbi"           ; CRC32 File Checksums to ensure no file tampering has been done
XIncludeFile "tutorial.pbi"           ; explain the game to newbies

UseSHA1Fingerprint() ; stuff for checksum calculation
;UseZipPacker() ;declare packer usage
UseBriefLZPacker()
;UseLZMAPacker()
; --------------------------------------------------------------------------------------

Procedure Main()

  Shared yplus, yplus2, zw_bild
  
  ;Thread handlers
  Protected MonsterLoadThread
  Protected SoundLoadThread
  Protected CheckForUpdateThread
  Protected StaticResourcesThread
  
  ;GUI offsets
  yplus = 12
  yplus2 = 10
  
  zw_bild = 0
  
  ;this is the master thread
  LockMutex(MasterThreadMutex)      
  
  ;Load game settings (do before initialization)
  load_settings()
 
  ;savegame metadata is kinda related to settings  
  LoadSaveGameMeta()

  CompilerIf Defined(ONLY_CHECKSUM, #PB_Constant)
    Options\LoggerLevel = 3
    ;load_monsters(#False)
    ;LoadMaps()
    ;OpenConsole()
    If SaveChecksumFile()
      LOG_INFO("Successfully updated checksum file!")
    Else
      LOG_WARNING("Create checksum file failed!")
    EndIf
    PrintN(" ")
    Delay(9999)
    CloseConsole()
    End ;exit and crash :(
  CompilerEndIf
 
  ;Open video Screen
  InitializeGraphics()
  
  ;Initialize input
  InitializeInput()
  
  ;Multithreaded startup?
  If Options\MulticoreEnabled
        
    ;Load graphics
    load_graphics()
    
    ;Launch these tasks in parallel
    StaticResourcesThread = CreateThread(@InitializeStaticResources(), #True)
    SoundLoadThread = CreateThread(@load_sounds(), #True)
    CheckForUpdateThread = CreateThread(@CheckForVersionUpdate(), #True)
            
    ;parse the translation files
    LoadLanguages()

    ;Once sounds have finished loading we can begin loading monsters
    LoadingScreen("Loading sounds...")
    WaitThread(SoundLoadThread)
    MonsterLoadThread = CreateThread(@load_monsters(), #True)
    
    ;Load highscores
    LoadingScreen("Loading high-scores...")
    read_highscores()
    
    ;Load maps into memory
    LoadingScreen("Loading monsters...")
    WaitThread(MonsterLoadThread)
    LoadMaps()
    
    LoadingScreen("Checking for updates...")
    WaitThread(CheckForUpdateThread)
    
    LoadingScreen("Almost done...")
    WaitThread(StaticResourcesThread)
  Else
    
    ;Load graphics and sounds
    load_graphics()  
    load_sounds(#False)
    
    ;Scan for updates
    CheckForVersionUpdate(#False)
    
    ;Load and initialize various static resources
    InitializeStaticResources(#False)
    
    ;parse the translation files
    LoadLanguages()
    
    ;Load monsters
    load_monsters(#False)
    
    ;Load highscores
    read_highscores()
    
    ;Load maps into memory
    LoadMaps()
  EndIf
  
  ;Loop through all monsters and draw them once (not needed anymore?)  
  ;For MonsterID = 0 To NrOfMonstersLoaded
  ;  DisplayTransparentSprite(monster(MonsterID)\sprite, 320-16, 300)
  ;Next MonsterID
  
  ;After all data files have been loaded, control checksum
  LoadChecksumFile()
  
  ;Debug stuff
  CompilerIf #DEBUG_SWITCH_WRITE_CSV
    highscore_upload(#True,"")
  CompilerEndIf
  
  CompilerIf #DEBUG_SWITCH_WRITE_XML_NPCS
    create_xml_for_npcs()
  CompilerEndIf
  
  ;CompilerIf #DEBUG_SWITCH_WRITE_LISTS
  ;  Dump_Texts()
  ;CompilerEndIf
  
  CompilerIf #DEBUG_SWITCH_ROOMS
    ForEach MapsLoaded()
      LOG_DEBUG(MapsLoaded()\name)
      LOG_DEBUG(MapsLoaded()\ImageName$)
    Next
  CompilerEndIf
  
  CompilerIf #DEBUG_SWITCH_TEST_BOOK
    ;Initialize books
    init_library()
    read_book(1)
    End
  CompilerEndIf
  
  ;Tell players if the checksum has failed
  If Not file_integrity And Not Options\HideChecksumWarning
    DisplayChecksumWarningScreen()
  EndIf
  
  ;Is there a new version out there?
  If NewGameVersionFound And messagebox("MESSAGE_1029", NewGameVersionDate$, NewGameVersionNumber$)
    RunProgram("http://www.lostlabyrinth.com/index.php?p=download")
  EndIf
  
  ;Are we a new player? Display tutorials?
  If Options\show_tutorials
    tutorial(#True)
  EndIf
  
  ;Now begin the game for the first time
  GameState = #GAMESTATE_MAIN_MENU
  CheckSaveBackup()
  
  ;Now actually enter main game loop!
  Repeat
    
    Select GameState
        
        ;Display Main Menu
      Case #GAMESTATE_MAIN_MENU
        DoMainMenu()
        
        ;Begin new game
      Case #GAMESTATE_NEW_GAME
        StartNewGame()
        
        ;Initialize playing state
      Case #GAMESTATE_INITIALIZE_GAME
        InitializeGame()
        
        ;Do playing loop
      Case #GAMESTATE_PLAYING
        DoMainGameLoop()
        
        ;Exit game properly
      Case #GAMESTATE_EXIT
        Break
        
    EndSelect
    
  ForEver
  
  ;Start shutdown procedure
  LOG_INFO("Exiting game properly...")
  
  ;PrintN("max_neighbour_offset:"+Str(max_neighbour_offset))
  ;PrintN("#NR_OF_LEVELMODS:"+Str(#NR_OF_LEVELMODS))
  
  CloseScreen()
  CompilerIf #EXTENDED_VERSION = #False
    RunProgram("http://www.lostlabyrinth.com")
  CompilerEndIf
  CloseConsole()
  End
  
EndProcedure

; --------------------------------------------------------------------------
Procedure ResetGameData()
  Protected i.w

  If Game\permadeath And GameState = #GAMESTATE_PLAYING
    quicksave();permadeath game must be saved before making new
  EndIf
  
  ;clear merchants
  ForEach Game\Merchants()
    For i = 0 To #BACKPACK_LIMIT
      RemoveItem( Game\Merchants()\Inventory[i] )         ;Free item pointers manually to prevent memory leaks
    Next
  Next
  ClearList( Game\Merchants() )
  
  ;clear Multi-item Containers
  ForEach Game\Containers()
    For i = 0 To #BACKPACK_LIMIT
      RemoveItem( Game\Containers()\Inventory[i] )         ;Free item pointers manually to prevent memory leaks
    Next
  Next
  ClearList( Game\Containers() )
  
  ;Clear all levels and free any allocated resources
  For i = 0 To ArraySize(Game\DungeonList())
    ForEach Game\DungeonList(i)\LevelList()
      FreeWorld( Game\DungeonList(i)\LevelList() )
      
    Next
    ClearMap(Game\DungeonList(i)\LevelList())
  Next i
  Dim Game\DungeonList(0)  
  
  ClearMap(Game\UniqueItems())
  ClearMap(Game\ExtinctMonsters())
  ClearList(Game\OldMessages())

  ForEach TemporalRift()
    If TemporalRift()\Monster
      FreeMemory( TemporalRift()\Monster )
    EndIf
  Next
  ClearList(TemporalRift())

  ;Reset structure
  ClearStructure(@Game, GameInstanceSave)
  
  ;Initialize pointers
  InitializeStructure(@Game, GameInstanceSave)
  
  ;Set default values
  With Game
    \LabyrinthWallID = #FIELD_WALL
    \LabyrinthFloorID = #FIELD_EMPTY
  EndWith
  
  ;Remove all players from the game
  While ListSize(PlayerList()) > 0
    RemovePlayer( FirstElement(PlayerList()) )
  Wend
  
  *CurrentPlayer = #Null
  Game\AccummulatedSeconds = 0

  
EndProcedure

; --------------------------------------------------------------------------
;Starts a new game
Procedure StartNewGame()
  Protected PlayerID.w, i.w, x, y
  Protected *FirstLevel.World
  
  CompilerIf #EXTENDED_VERSION = #False
    ShowExtendedVersionReminder()
  CompilerEndIf
  
  ;First reset all game data
  ResetGameData()
  ;SoftLimitTest()
  
  ; Start time
  Game\StartTime = FormatDate("%yyyy%mm%dd%hh%ii%ss", Date())
  
  If Game\Seed\MasterSeed
    ;Randomize seed based on the system clock and Program run time
    Game\Seed\MasterSeed = HashRand(Str(ElapsedMilliseconds())+"+"+Game\StartTime,1<<34)
  Else
    Game\Seed\MasterSeed = Random(2147483647)
  EndIf
   
  CompilerIf #DEBUG_FIXED_SEED
    Game\Seed\MasterSeed = #DEBUG_FIXED_SEED
  CompilerEndIf
  
  MySeed(Game\Seed\MasterSeed)
  LOG_DEBUG("seed\MasterSeed:"+Str(Game\Seed\MasterSeed));
  
  ;Initialize selfmade random number generators
  For i = 0 To #NR_RNGs-1
    x = Random(2) ; select seed place to be not 0
    Game\Seed\rng[ i*3 +  x  ]       = Random(#SG_PRIME-1) + 1
    Game\Seed\rng[ i*3 + (x+1) % 3 ] = Random(#SG_PRIME)
    Game\Seed\rng[ i*3 + (x+2) % 3 ] = Random(#SG_PRIME)
  Next i
  
  CompilerIf #DEBUG_SWITCH_DEVELOPER_MODE = 77 ;off for now
    For i = 1 To 100
      Protected t.l = Random(2147483647)
      Protected ss.s = NumToString(t)
      PrintN(Str(t)+" = "+ss)
      If StringToNum(ss) <> t
        PrintN("!!!!!!!!!!Halaerm!!!!!!!!!!!!!!")
      EndIf
    Next i
  CompilerEndIf
  
  ;Potion and mushroom permutations
  MySeed(Game\Seed\MasterSeed)  
  InitializePotions()
  InitializeMushrooms()
  
  Game\AllowHighscoreUpload = file_integrity

  ;reset number of generated staff pieces
  Game\StaffPieceNumber = 0
  ;put first staff piece in level 10-19
  Game\NextStaffPiece = Random(9) + 10
  
  ;set the first 3 small traders (one each in 1-3, 4-6 and  7-9)
  Game\SmallTraders = Random(2)
  If Game\SmallTraders= 2
    i = Random(1)+1 ;keep 1 distance between traders
  Else
    i = Random(2)
  EndIf
  Game\SmallTraders = Game\SmallTraders + i*3
  If i = 2
    Game\SmallTraders = Game\SmallTraders + 9 * (Random(1)+1)
  Else
    Game\SmallTraders = Game\SmallTraders + 9 * Random(2)
  EndIf
  
  ;Generate first level
  CompilerIf #DEBUG_SWITCH_TEST_WORLD_GENERATION
    ;World Map
    CreateDungeon("Worldmap", 1, 1, -1, 150)
    GenerateLevel(1, 1, 150, 0, #LEVELTYPE_WORLD_MAP, 0)
  CompilerElse
    ;Normal dungeon
    CreateDungeon("The Labyrinth", 1, #MAXLEVELS, #FIELD_RUINS_ENTRANCE, 10)
    GenerateLevel(1, 1, 10, 1, #LEVELTYPE_LABYRINTH, #LEVELTYPE_WORLD_MAP)
  CompilerEndIf
  
  ;Select number of players
  If Not SelectNumberOfPlayers()
    GameState = #GAMESTATE_MAIN_MENU
    ProcedureReturn
  EndIf
  
  ;Spawn each player
  For PlayerID = 1 To Game\NrOfPlayers
    SpawnPlayer(PlayerID, #False)
  Next PlayerID
  
  ;make sure level is finished generating at this point
  If Options\MulticoreEnabled
    While Not TryLockMutex(GenerateLevelMutex)
      LoadingScreen("Waiting for level generation thread to finish...")
      LabyDelay(100)
    Wend
    UnlockMutex(GenerateLevelMutex)
  EndIf  
  
  ;LOG_DEBUG("ArraySize(Game\DungeonList()) :"+Str(ArraySize(Game\DungeonList())))

  ;Put all players at the entrance in the first level  
  *FirstLevel = Game\DungeonList(1)\LevelList("1")
  ForEach PlayerList()
    PlayerList()\Level = *FirstLevel\LevelID
    PlayerList()\Dungeon = *FirstLevel\DungeonID
    PlayerList()\character_x = *FirstLevel\Entrance\x
    PlayerList()\character_y = *FirstLevel\Entrance\y
  Next
  
  ;Select skills and icon for each player
  ForEach PlayerList()
    Protected *Player.character_data = PlayerList()
    PushListPosition(PlayerList())
    
    ;Let players select their class
    If Not SelectSkills(*Player)
      GameState = #GAMESTATE_MAIN_MENU
      PopListPosition(PlayerList())
      ProcedureReturn
    EndIf
    
    ;ask player to input his name
    SelectPlayerNameScreen(*Player)
    
    ;Give initial stats
    InitializePlayer(*Player)
    
    PopListPosition(PlayerList())
    
    ;Generate random identification ID
    *Player\verifikation = ""
    For i = 1 To 30
      *Player\verifikation + Str(Random(9))
    Next
    
  Next
  
  ;save the actually used skill selection into the 4 special template slots
  ClearList(template_list())
  load_templates()
  ForEach PlayerList()
    SelectElement(template_list(), PlayerList()\PlayerID-1)
    template_list()\name = PlayerList()\Name
    template_list()\icon = PlayerList()\Apperance
    template_list()\ExtendedOnly = #EXTENDED_VERSION
    player_to_template( PlayerList() )
  Next
  save_templates()
  
  ;PrintN("PlayerList Size: "+Str(ListSize(PlayerList())) )
  ForEach PlayerList()
    PushListPosition(PlayerList())
    
    ;PrintN("List Player: "+Str(PlayerList()\PlayerID))
    ;PrintN("List Index: "+Str(ListIndex(PlayerList())))
    
    ;Skip dead players - should not happen in new game..
    If PlayerList()\Status <> #PLAYERSTATUS_ALIVE
      PrintN("Skip! Player: "+Str(PlayerList()\PlayerID))
      Continue
    EndIf
    
    *Player = PlayerList()
    ;PrintN("*Player: "+Str(*Player\PlayerID))
    
    ;Apply Experienced Adventurer skill
    If *Player\SkillsKnown[#SKILL_UDJAT]
      *CurrentPlayer = *Player
      ;PrintN("Udjat Player: "+Str(*Player\PlayerID))
      For i = 1 To 3
        GivePlayerLevelUp(*Player)
      Next
    EndIf
    
    ;Check if any player has Merchant skill
    ;If PlayerList()\SkillsKnown[#SKILL_HAENDLER]
    ;  Game\SkillTraderRequired = #True
    ;EndIf  
    
    
    ;Calculate max life and speed, do last so all skills are 
    ;properly applied AFTER all players have selected theirs.
    *Player\speed = PlayerGetMaxSpeed(*Player)
    *Player\Lifepoints = PlayerGetMaxLife(*Player)
    *Player\Mana = PlayerGetMaxMana(*Player)
    
     PopListPosition(PlayerList())
  Next
  
  ForEach PlayerList()
    PlayerList()\EndTurn = #False ;can get set PlayerGetX stuff somehow
  Next
  
  ;Display story of the labyrinth
  init_library()
  If Options\display_book
    read_book(0)
  EndIf
  
  ;Begin playing
  GameState = #GAMESTATE_INITIALIZE_GAME

  ;we are nice here as players simply can't prepare for monsters right around the stairs
  skip_monster_turn = #True
   
  ;First player's turn
  FirstElement(PlayerList())
  *CurrentPlayer = PlayerList()
  
EndProcedure

; --------------------------------------------------------------------------
;Stuff that always has to be done before a game is started (both loaded and new)
Procedure InitializeGame()
  Protected i.w
  
  ;clear los chache
  los_matrix(-1,-1) 
  
  ;Ready main game loop input
  main_wait_release = #True
  
  ;Play background music
  LabyPlayMusic( PlayerGetInLevel(*CurrentPlayer)\Music )
  
  ;Clear old text cache on each new game
  ClearTextCache()
  
  ;Begin main game loop
  GameState = #GAMESTATE_PLAYING
  GenerateEffectList(*CurrentPlayer)
  
  Game\LoadTime = Date() ;time stamp of start
  
EndProcedure

; --------------------------------------------------------------------------
;makes *CurrentPlayer point to next active in list after itself or NULL if there is none
Procedure NextActivePlayer()
Protected loopCount.i

  If *CurrentPlayer
    ChangeCurrentElement(PlayerList(), *CurrentPlayer)
    loopCount = 0
  Else
    ResetList(PlayerList())
    loopCount = 1
  EndIf

  ;Give turn to next availible player
  Repeat 
      
    *CurrentPlayer = NextElement(PlayerList())
    If Not *CurrentPlayer 
      If loopCount = 0
        *CurrentPlayer = FirstElement(PlayerList())
        loopCount = 1
      Else
        Break ;no more active players exist
      EndIf
    EndIf
       
    ;alive and has not ended their turn?
    If PlayerList()\Status = #PLAYERSTATUS_ALIVE And ( Not PlayerList()\EndTurn )
      ;Found our next player!
      Break
    EndIf

  ForEver  
EndProcedure
; --------------------------------------------------------------------------
;Do one update of the main game loop
Procedure DoMainGameLoop()
  Shared force, xmod, ymod
  Protected *Level.World = PlayerGetInLevel(*CurrentPlayer)
  Static ForceRedraw.b
  
  Protected over_item.b
  
  If Not ReadInput()
    If ForceRedraw <= 0
      ProcedureReturn       
    EndIf
    ForceRedraw = #False
    something_changed = #True
  Else
    ForceRedraw = #True
  EndIf
  
  ;Check for input from GUI buttons
  ReadHotkeys()
  CheckQuickbarHotkeys(*CurrentPlayer)
  zwischenbild()
  If GameState <> #GAMESTATE_PLAYING
    ProcedureReturn
  EndIf
  
  ; Auto-Toggle
  ; #PB_KEY_Space
  If Not Options\auto_toggle And LabyKeyPressed(#PB_Key_Space)
    PlayerActivateTile(*CurrentPlayer)
  EndIf
    
  ;No movement remaining means turn has ended
  If *CurrentPlayer\Speed < 1
    *CurrentPlayer\EndTurn = #True
    ;PRintN("steps = 0 -> end turn")
  EndIf
  
  ;Check movement
  If Not *CurrentPlayer\EndTurn
    ReadPlayerMovement(*CurrentPlayer)
  EndIf
  
  ;Redraw screen?
  If something_changed
    
    laby_screen(#False, #True)
    
    If MouseInput\Enabled
      If *CurrentPlayer\character_x <> *CurrentPlayer\OldPosition\x Or *CurrentPlayer\character_y <> *CurrentPlayer\OldPosition\y
        show_movement(#True)
      Else
        show_movement(#False)
      EndIf
      
      over_item = 0
      If MouseInput\x > 160 And MouseInput\x < 192 And MouseInput\y >= 160 And MouseInput\y <= 192
        
        ; over an item?
        If GetTileItem(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level)
          over_item = 1
        ElseIf fields( GetTileBackground(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level) )\interaction = #True
          over_item = 1
        ElseIf fields( GetTileForeground(*CurrentPlayer\character_x, *CurrentPlayer\character_y, *Level) )\interaction = #True
          over_item = 1 
        EndIf
        
        ;Abort charge?
        If *CurrentPlayer\charge > 0 And (over_item = 0 Or Not *CurrentPlayer\SkillsKnown[#SKILL_SWIFT])
          over_item = 2
        EndIf
      EndIf
    EndIf
    
    end_screen(over_item)
  EndIf
  
  ;Wait turn?
  If ( LabyKeyPressed(#PB_Key_Tab) Or LabyKeyPressed(#PB_Key_N) ) And 
     (Not *CurrentPlayer\EndTurn) And
     (Not PlayerHasEnchantment(*CurrentPlayer, #SPELL_TIMESTOP) )

    NextActivePlayer()
    GenerateEffectList(*CurrentPlayer)
    UpdateQuickbarSpells(*CurrentPlayer)
    laby_screen()
    LabyDelay(Options\delay_animation)    
    main_wait_release = #True
    ProcedureReturn
    
  EndIf
  
  ;End of our turn?
  If *CurrentPlayer\EndTurn
    If PlayerEndTurn(*CurrentPlayer)
      Protected *PreviousPlayer.character_data = *CurrentPlayer
      
      ;Find the next player to play
      NextActivePlayer()      
      
      ;Everyone has finished their turn, reset every player
      If Not *CurrentPlayer
        
        ForEach PlayerList()
          Protected *CheckPlayer.character_data = PlayerList()
          PushListPosition(PlayerList())
          
          ;Dead players never get a turn
          If *CheckPlayer\Status <> #PLAYERSTATUS_ALIVE
            PopListPosition(PlayerList())
            Continue
          EndIf
            
          ;Everyone alive gets a new turn again!
          With *CheckPlayer
            \EndTurn = #False
            \charge = 0
            \charge_counter = 0
            \Speed = PlayerGetMaxSpeed(*CheckPlayer)
          EndWith
          
          ;This is now our active player
          If Not *CurrentPlayer
            *CurrentPlayer = *CheckPlayer
          EndIf

          PopListPosition(PlayerList())
        Next
      EndIf
      
      ;No more valid players found?
      If Not *CurrentPlayer
        GameState = #GAMESTATE_MAIN_MENU
        If Game\permadeath
          DeletePDSlot(Game\permadeath)
        EndIf
        ProcedureReturn
      EndIf
      
      ;Redraw screen for new player turn
      GenerateEffectList(*CurrentPlayer)
      UpdateQuickbarSpells(*CurrentPlayer)
      laby_screen()
      
      ;Small delay on player change
      If *PreviousPlayer <> *CurrentPlayer
        LabyDelay(Options\delay_animation)    
        main_wait_release = #True
      EndIf
    EndIf
  EndIf
  
  ;Found all staff pieces?
  ;If Game\StaffPiecesFound = %1111111110
  ;  PlayerWinGame(CreatureGetSummoner(*CurrentPlayer))
  ;EndIf
  
EndProcedure

Procedure SpawnPlayer(PlayerID.w, CreatureType.b)
  Protected *NewPlayer.character_data
  
  *NewPlayer = AddElement(PlayerList())
  
  With *NewPlayer
    \PlayerID = PlayerID
    \creature_typ = CreatureType
    \Status = #PLAYERSTATUS_ALIVE
    \Mousepointer = PlayerID
    \spellweaving = 1
    \weaving_reset_mode = #WEAVING_RESET_END_TURN
    \face = 2
    \udjat_ben = 1
    \SchoolFilter = #SCHOOL_ALL
    \MaxInventory = #BACKPACK_LIMIT - 10
    \udjat_ben = 1
    \show_buttons = #True
    \EndTurn = #False
    
    \Lifepoints = 12
    \MaxLifepoints = 12
    \LifeLimit = 150
    \LifeGain = 3
    \Mana = 12
    \MaxMana = 12
    \ManaGain = 3
    \ManaLimit = 150
    \Attack = 1
    \Dexterity = 1
    \DexterityLimit = 15
    \Strength = 1
    \StrengthLimit = 15
    \MaxSpeed = 7
    \Speed = 7
    \SpeedLimit = 25
    \Perception = 1
    \PerceptionLimit = 15
    \Luck_score = 1
    \LuckLimit = 15
    \Power_score = 1
    \PowerLimit = 15
    \Circle = 1
    
    \Statistics\CharacterLevel = 1
    \Statistics\LevelsExplored = 1

    ClearList( \CurseList() )
    ClearList( \OldTurns() )
    ClearList( \Enchantments() )

  EndWith
  
  ProcedureReturn *NewPlayer
  
EndProcedure

Procedure RemovePlayer(*Player.character_data)
  Protected j.w
  
  ;Clear inventory (do properly to avoid memory leak)
  For j = 0 To #BACKPACK_LIMIT
    RemoveItem( *Player\Inventory[j] )
  Next
  
  ;Remove player from player list
  ChangeCurrentElement(PlayerList(), *Player)
  DeleteElement(PlayerList())
  
EndProcedure

; --------------------------------------------------------------------------------------

;Start the game!
Main()

; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; Folding = -----
; EnableUnicode
; EnableXP
; DisableDebuggers
; Warnings = Display
; EnablePurifier
; IDE Options = PureBasic 5.22 LTS (Linux - x64)
; CursorPosition = 2911
; FirstLine = 2907
; Folding = -----
; EnableUnicode
; EnableXP
; IDE Options = PureBasic 5.40 LTS (Windows - x86)
; CursorPosition = 3003
; FirstLine = 2987
; Folding = -----
; EnableXP