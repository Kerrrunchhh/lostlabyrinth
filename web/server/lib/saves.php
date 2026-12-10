<?php
// Save games (save_games.pbi): SaveToSlot writes the whole game into one of #MAX_SAVE_GAMES slots,
// LoadGame puts it back. Here a slot holds a compressed snapshot of all rows of the game:
// players (position, gold, character), levels (tiles, rooms, merchants), monsters, floor items,
// the turn order and the extinct monster kinds. The message log is not part of it.
// Both run inside the caller's transaction, with the games row locked.

require_once __DIR__ . '/db.php';

final class Saves
{
    /** #MAX_SAVE_GAMES */
    public const SLOTS = 10;
    /** Snapshot format; raise it when the rows change so that old saves are refused (#SAVEGAME_VERSION) */
    public const FORMAT = 1;

    /** All saves of a game for the load/save screen, slot => entry (free slots missing). */
    public static function list(int $gameId): array
    {
        $out = [];
        foreach (q('SELECT s.slot, s.name, s.format, s.depth, s.turn, s.saved_at, p.name AS player
                    FROM saves s LEFT JOIN players p ON p.id = s.player_id
                    WHERE s.game_id = ? ORDER BY s.slot', [$gameId])->fetchAll() as $r) {
            $out[] = ['slot' => (int)$r['slot'], 'name' => $r['name'], 'depth' => (int)$r['depth'], 'turn' => (int)$r['turn'],
                'date' => $r['saved_at'], 'player' => $r['player'], 'valid' => (int)$r['format'] === self::FORMAT];
        }
        return $out;
    }

    public static function snapshot(int $gameId): array
    {
        $game = q('SELECT turn, turn_player, extinct, staff FROM games WHERE id = ?', [$gameId])->fetch();
        $players = q('SELECT id, owner_id, creature, token, name, seat, depth, x, y, face, appearance, gold, character_data FROM players WHERE game_id = ? ORDER BY seat',
            [$gameId])->fetchAll();
        $levels = q('SELECT depth, size, floor_type, wall_type, entrance_x, entrance_y, exit_x, exit_y, tiles, meta
                     FROM levels WHERE game_id = ? ORDER BY depth', [$gameId])->fetchAll();
        foreach ($levels as &$l) $l['tiles'] = base64_encode($l['tiles']);
        unset($l);
        $monsters = q('SELECT depth, x, y, kind, hp, status, duration, fear, poison, flags, skilldrop, container, item
                       FROM monsters WHERE game_id = ?', [$gameId])->fetchAll();
        $items = q('SELECT depth, x, y, item FROM floor_items WHERE game_id = ?', [$gameId])->fetchAll();
        return ['game' => $game, 'players' => $players, 'levels' => $levels, 'monsters' => $monsters, 'items' => $items];
    }

    public static function write(int $gameId, int $slot, string $name, int $playerId, int $depth): void
    {
        $snap = self::snapshot($gameId);
        $data = gzcompress(json_encode($snap, JSON_THROW_ON_ERROR), 6);
        q('INSERT INTO saves (game_id, slot, name, format, player_id, depth, turn, data) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
           ON DUPLICATE KEY UPDATE name = VALUES(name), format = VALUES(format), player_id = VALUES(player_id),
               depth = VALUES(depth), turn = VALUES(turn), data = VALUES(data), saved_at = CURRENT_TIMESTAMP',
            [$gameId, $slot, $name, self::FORMAT, $playerId, $depth, (int)$snap['game']['turn'], $data]);
    }

    /**
     * Put a slot back. Levels, monsters and floor items are replaced as a whole (the levels get new ids,
     * so every browser downloads them again); players are updated in place and keep their tokens.
     * Who joined after the save keeps his character as it is.
     * @return string the save's name
     */
    public static function restore(int $gameId, int $slot): string
    {
        $row = q('SELECT name, format, data FROM saves WHERE game_id = ? AND slot = ?', [$gameId, $slot])->fetch();
        if (!$row) throw new GameError('Leerer Speicherplatz');
        if ((int)$row['format'] !== self::FORMAT) throw new GameError('Spielstand einer älteren Version');
        $snap = json_decode(gzuncompress($row['data']), true, 512, JSON_THROW_ON_ERROR);

        q('UPDATE games SET turn = ?, turn_player = ?, extinct = ?, staff = ? WHERE id = ?',
            [$snap['game']['turn'], $snap['game']['turn_player'], $snap['game']['extinct'], $snap['game']['staff'] ?? null, $gameId]);
        foreach (['monsters', 'floor_items', 'levels'] as $t) q("DELETE FROM $t WHERE game_id = ?", [$gameId]);
        foreach ($snap['levels'] as $l) {
            q('INSERT INTO levels (game_id, depth, size, floor_type, wall_type, entrance_x, entrance_y, exit_x, exit_y, tiles, meta)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                [$gameId, $l['depth'], $l['size'], $l['floor_type'], $l['wall_type'], $l['entrance_x'], $l['entrance_y'],
                 $l['exit_x'], $l['exit_y'], base64_decode($l['tiles']), $l['meta']]);
        }
        foreach ($snap['monsters'] as $m) {
            q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, duration, fear, poison, flags, skilldrop, container, item)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                [$gameId, $m['depth'], $m['x'], $m['y'], $m['kind'], $m['hp'], $m['status'], $m['duration'], $m['fear'],
                 $m['poison'], $m['flags'] ?? 0, $m['skilldrop'], $m['container'], $m['item']]);
        }
        foreach ($snap['items'] as $i) {
            q('INSERT INTO floor_items (game_id, depth, x, y, item) VALUES (?, ?, ?, ?, ?)', [$gameId, $i['depth'], $i['x'], $i['y'], $i['item']]);
        }
        // the creatures as they were (summoned later ones are gone), the turn order as it was
        q('DELETE FROM players WHERE game_id = ? AND owner_id IS NOT NULL', [$gameId]);
        q('UPDATE players SET seat = seat + 100 WHERE game_id = ?', [$gameId]);
        foreach ($snap['players'] as $p) {
            if (($p['owner_id'] ?? null) === null) {
                if (isset($p['seat'])) q('UPDATE players SET seat = ? WHERE id = ? AND game_id = ?', [$p['seat'], $p['id'], $gameId]);
                continue;
            }
            q('INSERT INTO players (id, game_id, owner_id, creature, token, name, seat, depth, x, y, face, appearance, gold, character_data)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                [$p['id'], $gameId, $p['owner_id'], $p['creature'], $p['token'], $p['name'], $p['seat'], $p['depth'], $p['x'], $p['y'],
                 $p['face'], $p['appearance'], $p['gold'], $p['character_data']]);
        }
        foreach ($snap['players'] as $p) {
            q('UPDATE players SET depth = ?, x = ?, y = ?, face = ?, appearance = ?, gold = ?, character_data = ? WHERE id = ? AND game_id = ?',
                [$p['depth'], $p['x'], $p['y'], $p['face'], $p['appearance'], $p['gold'], $p['character_data'], $p['id'], $gameId]);
        }
        // the log starts again with the loaded game: nothing of the time that was thrown away (GameService::state)
        q("UPDATE players SET character_data = JSON_SET(character_data, '$.firstEvent', CAST(? AS UNSIGNED)) WHERE game_id = ? AND character_data IS NOT NULL",
            [(int)q('SELECT COALESCE(MAX(id), 0) FROM events WHERE game_id = ?', [$gameId])->fetchColumn(), $gameId]);
        return $row['name'];
    }
}
