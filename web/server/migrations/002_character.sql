-- Character creation: skills and attributes live in one JSON column.
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
ALTER TABLE players
  ADD COLUMN character_data JSON NULL AFTER gold,
  DROP COLUMN luck,
  DROP COLUMN perception,
  DROP COLUMN light;
