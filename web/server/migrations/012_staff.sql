-- The staff of the last covenant (Game\NextStaffPiece, StaffPieceNumber, StaffPiecesFound): which piece comes next,
-- on which level, the pieces found and whether the game is won, as JSON.
-- Run once as an admin (e.g. root in phpMyAdmin: database lostlaby -> SQL).
ALTER TABLE games ADD COLUMN staff TEXT NULL AFTER extinct;
