-- Lost Labyrinth web: MySQL schema (MySQL 8 / MariaDB 10.5+)

CREATE TABLE IF NOT EXISTS games (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code          CHAR(6)      NOT NULL UNIQUE,          -- join code shown to players
  seed          INT UNSIGNED NOT NULL,                 -- master seed, level seed = seed + depth * 7919
  version       INT UNSIGNED NOT NULL DEFAULT 0,       -- bumped on every change, clients poll for it
  turn_player   INT UNSIGNED NULL,                     -- players.id whose turn it is
  turn          INT UNSIGNED NOT NULL DEFAULT 0,
  extinct       TEXT         NULL,                     -- JSON list of monster kinds wiped out by genocide
  staff         TEXT         NULL,                     -- JSON: the staff of the last covenant {number, next, found, won}
  mode          VARCHAR(8)   NOT NULL DEFAULT 'multi', -- single: nobody can join; multi
  waiting       TINYINT(1)   NOT NULL DEFAULT 0,       -- multi: still in the waiting room until the host starts it
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS players (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  game_id       INT UNSIGNED NOT NULL,
  owner_id      INT UNSIGNED NULL,                     -- a summoned creature or companion: who steers it
  creature      VARCHAR(32)  NULL,                     -- its #CREATURE_* key (SKELETON, COMPANION2, ...)
  token         CHAR(32)     NOT NULL UNIQUE,          -- secret, kept in the browser's localStorage
  name          VARCHAR(32)  NOT NULL,
  seat          TINYINT UNSIGNED NOT NULL,             -- turn order
  depth         SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  x             SMALLINT     NOT NULL,
  y             SMALLINT     NOT NULL,
  face          TINYINT UNSIGNED NOT NULL DEFAULT 2,
  appearance    TINYINT UNSIGNED NOT NULL DEFAULT 1,   -- row in characters.png
  gold          INT UNSIGNED NOT NULL DEFAULT 0,
  character_data JSON        NULL,                     -- skills + attributes, NULL until the character is created
  last_seen     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY seat_in_game (game_id, seat),
  FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- One row per generated level. Tile layers are packed and compressed into one BLOB:
-- bg[n] fg[n] (1 byte each) + stat1[n] stat2[n] (int16 LE each), n = (size+1)^2
CREATE TABLE IF NOT EXISTS levels (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  game_id       INT UNSIGNED NOT NULL,
  depth         SMALLINT UNSIGNED NOT NULL,
  size          SMALLINT UNSIGNED NOT NULL,
  floor_type    TINYINT UNSIGNED NOT NULL,
  wall_type     TINYINT UNSIGNED NOT NULL,
  entrance_x    SMALLINT NOT NULL,
  entrance_y    SMALLINT NOT NULL,
  exit_x        SMALLINT NOT NULL,
  exit_y        SMALLINT NOT NULL,
  tiles         MEDIUMBLOB NOT NULL,
  meta          MEDIUMTEXT NULL,                       -- JSON: rooms, triggers, merchants (Level::meta)
  version       INT UNSIGNED NOT NULL DEFAULT 0,       -- clients re-download tiles only when this changes
  UNIQUE KEY level_in_game (game_id, depth),
  FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Message log shown to all players of a game (texts are language keys, translated in the browser)
CREATE TABLE IF NOT EXISTS events (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  game_id       INT UNSIGNED NOT NULL,
  player_id     INT UNSIGNED NULL,
  msg           VARCHAR(255) NOT NULL,                 -- e.g. MESSAGE_0185
  arg           VARCHAR(255) NULL,                     -- optional value (gold amount, ...) or JSON {"a":..} for #a placeholders
  color         VARCHAR(8)   NOT NULL DEFAULT 'WHITE',
  KEY by_game (game_id, id),
  FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Living monsters (monster_type in structures.pbi); dead ones are deleted
CREATE TABLE IF NOT EXISTS monsters (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  game_id       INT UNSIGNED NOT NULL,
  depth         SMALLINT UNSIGNED NOT NULL,
  x             SMALLINT NOT NULL,
  y             SMALLINT NOT NULL,
  kind          VARCHAR(64)  NOT NULL,                 -- monster hash, e.g. monsters/goblin/
  hp            SMALLINT     NOT NULL,
  status        TINYINT UNSIGNED NOT NULL DEFAULT 0,   -- 0 normal, 1 alert, 2 asleep, 3 blind
  duration      SMALLINT     NOT NULL DEFAULT 0,       -- turns left of blindness
  fear          SMALLINT     NOT NULL DEFAULT 0,       -- turns left of fear: no attacks
  poison        SMALLINT     NOT NULL DEFAULT 0,       -- poison: 1 + poison/10 damage and as much less per turn
  flags         SMALLINT     NOT NULL DEFAULT 0,       -- #MONSTERFLAG_*: 1 = already pickpocketed
  skilldrop     SMALLINT UNSIGNED NOT NULL DEFAULT 0,  -- 0..999 random, 1000 = late spawn without loot
  container     SMALLINT NOT NULL DEFAULT 0,           -- loot: tile left behind (gold, chest), 0 = item on the floor
  item          SMALLINT NOT NULL DEFAULT 0,           -- loot: item id, -1 = gold, 0 = nothing
  UNIQUE KEY monster_tile (game_id, depth, x, y),
  FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Items lying on the floor, at most one per tile (TileSetItem)
CREATE TABLE IF NOT EXISTS floor_items (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  game_id       INT UNSIGNED NOT NULL,
  depth         SMALLINT UNSIGNED NOT NULL,
  x             SMALLINT NOT NULL,
  y             SMALLINT NOT NULL,
  item          VARCHAR(255) NOT NULL,                 -- item instance as JSON (id, amount, status, power, durability)
  UNIQUE KEY floor_item_tile (game_id, depth, x, y),
  FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Save games: named slots, each a compressed snapshot of the whole game (save_games.pbi)
CREATE TABLE IF NOT EXISTS saves (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  game_id       INT UNSIGNED NOT NULL,
  slot          TINYINT UNSIGNED NOT NULL,             -- 1..10
  name          VARCHAR(40)  NOT NULL,
  format        SMALLINT UNSIGNED NOT NULL,            -- Saves::FORMAT (#SAVEGAME_VERSION), older ones cannot be loaded
  player_id     INT UNSIGNED NULL,                     -- who saved
  depth         SMALLINT UNSIGNED NOT NULL,            -- level of who saved, shown in the list
  turn          INT UNSIGNED NOT NULL,
  data          MEDIUMBLOB   NOT NULL,                 -- gzcompress(JSON)
  saved_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY save_slot (game_id, slot),
  FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- The high score list: one entry per character and game, the best score it reached
CREATE TABLE IF NOT EXISTS highscores (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  game_id       INT UNSIGNED NOT NULL,
  player_id     INT UNSIGNED NOT NULL,
  run           VARCHAR(40)  NOT NULL,                 -- which character of that player (a new one after death)
  name          VARCHAR(32)  NOT NULL,
  party         TINYINT UNSIGNED NOT NULL,             -- number of players in the game (Game\NrOfPlayers)
  score         INT UNSIGNED NOT NULL,
  depth         SMALLINT UNSIGNED NOT NULL,            -- deepest level reached
  gold          INT UNSIGNED NOT NULL,
  appearance    TINYINT UNSIGNED NOT NULL,
  won           TINYINT(1)   NOT NULL DEFAULT 0,
  data          JSON         NULL,                     -- attributes, skills, points, statistics
  started_at    TIMESTAMP    NULL,
  ended_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY one_run (game_id, player_id, run),
  KEY by_score (score)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
