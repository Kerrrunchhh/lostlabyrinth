-- Monsters: one row per living monster. Event arguments get longer (hit messages carry several values).
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
CREATE TABLE IF NOT EXISTS monsters (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  game_id       INT UNSIGNED NOT NULL,
  depth         SMALLINT UNSIGNED NOT NULL,
  x             SMALLINT NOT NULL,
  y             SMALLINT NOT NULL,
  kind          VARCHAR(64)  NOT NULL,                 -- monster hash, e.g. monsters/goblin/
  hp            SMALLINT     NOT NULL,
  status        TINYINT UNSIGNED NOT NULL DEFAULT 0,   -- 0 normal, 1 alert, 2 asleep
  skilldrop     SMALLINT UNSIGNED NOT NULL DEFAULT 0,  -- 0..999 random, 1000 = late spawn without loot
  UNIQUE KEY monster_tile (game_id, depth, x, y),
  FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE events MODIFY arg VARCHAR(255) NULL;
