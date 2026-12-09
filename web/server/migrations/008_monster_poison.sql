-- Poisoned monsters (the poison bolt): they lose 1 + poison/10 life and as much poison every turn.
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
ALTER TABLE monsters ADD COLUMN poison SMALLINT NOT NULL DEFAULT 0 AFTER fear;
