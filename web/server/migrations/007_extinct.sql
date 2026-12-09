-- Monsters wiped out by the genocide spell (JSON list of monster kinds), never spawned again in this game
ALTER TABLE games ADD COLUMN extinct TEXT NULL AFTER turn;
