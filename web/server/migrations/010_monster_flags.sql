-- Monster flags (#MONSTERFLAG_*): 1 = already pickpocketed (stealing in activate_skills.pbi).
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
ALTER TABLE monsters ADD COLUMN flags SMALLINT NOT NULL DEFAULT 0 AFTER poison;
