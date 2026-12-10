-- Game modes and the waiting room: a single player game cannot be joined; a multiplayer game waits until
-- the player who created it starts it (the others join with the invitation link meanwhile).
-- Existing games stay joinable and running. Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
ALTER TABLE games
  ADD COLUMN mode    VARCHAR(8) NOT NULL DEFAULT 'multi' AFTER staff,
  ADD COLUMN waiting TINYINT(1) NOT NULL DEFAULT 0 AFTER mode;
