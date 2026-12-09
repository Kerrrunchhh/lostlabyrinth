-- Save games (SaveToSlot / DoLoadSaveScreen in save_games.pbi): up to 10 named slots per game,
-- each a compressed snapshot of the whole game (players, levels, monsters, floor items).
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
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
