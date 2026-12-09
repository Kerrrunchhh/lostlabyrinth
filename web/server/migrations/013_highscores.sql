-- The high score list (highscore.pbi): one entry per character and game, the best score it reached
-- (written when the character dies or the game is won). Kept when the game is deleted.
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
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
