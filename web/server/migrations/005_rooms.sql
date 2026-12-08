-- Rooms and merchants: per level the special rooms (still unexplored or not), the triggers they
-- left behind (e.g. "boss dies -> door opens") and the merchants with their wares, as JSON.
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
ALTER TABLE levels
  ADD COLUMN meta MEDIUMTEXT NULL AFTER tiles;   -- {"rooms":[...],"triggers":[...],"merchants":{...}}
