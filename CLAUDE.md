# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build Commands

The compiler is `pbcompiler` (PureBasic), located at `/home/markus/Downloads/purebasic/compilers/pbcompiler` (already on PATH via `.claude/settings.json`).

```bash
# Build Extended Version (default)
cd pb && pbcompiler -l -dc -u -o EXTENDED_VERSION=1 -e laby laby.pb

# Build Normal Version
cd pb && pbcompiler -l -dc -u -o EXTENDED_VERSION=0 -e laby laby.pb

# Rebuild checksum file (run after building extended)
cd pb && pbcompiler -l -u -o EXTENDED_VERSION=1 -o ONLY_CHECKSUM=1 -e checksum laby.pb && ./checksum
```

Flags: `-l` = create listing, `-dc` = C backend, `-u` = Unicode, `-o` = define constant, `-e` = output executable name.

## Release Process

Run `./release64extended.sh` or `./release64normal.sh` from the repo root. These scripts check preconditions before compiling:

- All debug switches in `pb/testswitches.pbi` must be `#False`
- `pb/settings.txt` must have: `logging_level = 3`, `video = 0` (windowed), sound/music on, `versioncheck = 1`, etc.
- Date in `pb/constants.pbi` (`#LASTCHANGE`) must match today
- `debian-extended/changelog` and `laby.spec` must contain the current version

## Architecture

**Entry point**: `pb/laby.pb` — includes all `.pbi` modules via `XIncludeFile`. The main game loop lives here.

**Core modules** (loaded in order from the project file):
- `pb/constants.pbi` — all `#CONSTANT` definitions; version numbers (`#PROGRAMVERSION`, `#SAVEGAME_VERSION`, etc.)
- `pb/structures.pbi` — all `Structure` definitions: `monster_type`, `item_type`, `character_data`, `room_type`, `LanguageEntry`, etc.
- `pb/testswitches.pbi` — compile-time debug flags; **must all be `#False` for release**
- `pb/variables.pbi` — global `Global` variables and arrays

**Build variants**: `#EXTENDED_VERSION` constant (0 or 1) gates extended content (special levels, extra music) throughout the codebase via `CompilerIf`.

**Level generation** (`pb/levelgeneration/`): separate modules per biome — `labyrinth.pbi`, `caves.pbi`, `dungeon.pbi`, `desert.pbi`, `town.pbi`, `worldmap.pbi`, `archpielgo.pbi`.

**Gameplay subsystems** (each is a `.pbi` include):
- Combat: `combat.pbi`, `ranged_combat.pbi`, `magic.pbi`, `check_spells.pbi`
- Player: `players.pbi`, `attributes.pbi`, `skills.pbi`, `advance.pbi`, `inventory.pbi`
- World: `levels.pbi`, `map.pbi`, `rooms.pbi`, `tiles.pbi`, `los.pbi` (line-of-sight), `astar.pbi` (pathfinding)
- UI: `mainscreen.pbi`, `buttons.pbi`, `input.pbi`, `graphics.pbi`, `load_graphics.pbi`
- Data init: `init_creatures.pbi`, `init_items.pbi`, `init_skills.pbi`, `init_spells.pbi`, `init_messages.pbi`

**Alternative compiler** (`elice/`): An alternative compiler for the game that transpiles the PureBasic source to C++ and then compiles it. Built with `make` in `elice/`.

**Localisation**: `pb/languages/<lang>/` directories (german, english, spanish, french, norwegian, polish, russian, hungarian, chinese, japanese). Translations are loaded into `LanguageEntry` map structures at runtime.

**Runtime data** (under `pb/`): `monsters/`, `maps/`, `books/`, `sounds/`, `music/`, `licences/` — bundled into releases, not compiled.

**Save/config location**: `~/.lostlaby/` (created at first run).

## Key Constants to Know

When changing game mechanics, these in `constants.pbi` control version compatibility:
- `#SAVEGAME_VERSION` — increment when save format changes
- `#TEMPLATE_VERSION` — increment when skill count/order changes
- `#SETTINGS_VERSION` — increment when options change
- `#ROOM_VERSION` — increment when room file format changes
