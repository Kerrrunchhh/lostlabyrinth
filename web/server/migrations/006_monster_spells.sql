-- Spells on monsters: blindness (status 3) lasts 'duration' turns, fear keeps a monster from attacking.
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
ALTER TABLE monsters
  ADD COLUMN duration SMALLINT NOT NULL DEFAULT 0 AFTER status,   -- turns left of blindness
  ADD COLUMN fear     SMALLINT NOT NULL DEFAULT 0 AFTER duration; -- turns left of fear
