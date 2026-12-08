-- Items: loot carried by monsters and items lying on the floor.
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
ALTER TABLE monsters
  ADD COLUMN container SMALLINT NOT NULL DEFAULT 0 AFTER skilldrop,   -- loot: tile left behind (gold, chest), 0 = item on the floor
  ADD COLUMN item      SMALLINT NOT NULL DEFAULT 0 AFTER container;   -- loot: item id, -1 = gold, 0 = nothing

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

-- item names in messages make them longer
ALTER TABLE events MODIFY msg VARCHAR(255) NOT NULL;
