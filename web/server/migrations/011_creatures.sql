-- Summoned creatures and companions (SummonCreature in magic.pbi): an extra player in the turn order,
-- steered by its owner. Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
ALTER TABLE players
  ADD COLUMN owner_id INT UNSIGNED NULL AFTER game_id,     -- the player who summoned or hired it, NULL for people
  ADD COLUMN creature VARCHAR(32) NULL AFTER owner_id;     -- #CREATURE_* key, e.g. SKELETON
