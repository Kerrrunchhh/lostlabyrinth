<?php
// Game service: turn order, movement and tile interactions, persisted in MySQL.
// Rules ported from movement.pbi (bump interactions) and special_field.pbi (activate tile).

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/labyrinth.php';
require_once __DIR__ . '/character.php';
require_once __DIR__ . '/combat.php';

final class GameError extends RuntimeException {}

final class GameService
{
    /** Players that have not polled for this long are skipped in the turn order. */
    private const IDLE_SECONDS = 30;
    private const MAX_PLAYERS = 8;
    /** SQL condition: the player has a living character */
    private const ALIVE = "character_data IS NOT NULL AND COALESCE(JSON_UNQUOTE(JSON_EXTRACT(character_data, '$.dead')), 'false') <> 'true'";

    // ---- lobby ----------------------------------------------------------------------------

    public static function create(string $name): array
    {
        $name = self::cleanName($name);
        db()->beginTransaction();
        try {
            $code = self::newCode();
            q('INSERT INTO games (code, seed) VALUES (?, ?)', [$code, random_int(1, 2_000_000_000)]);
            $gameId = (int)db()->lastInsertId();
            $token = self::addPlayer($gameId, $name, 0);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
        return ['code' => $code, 'token' => $token];
    }

    public static function join(string $code, string $name): array
    {
        $name = self::cleanName($name);
        db()->beginTransaction();
        try {
            $game = q('SELECT * FROM games WHERE code = ? FOR UPDATE', [strtoupper(trim($code))])->fetch();
            if (!$game) throw new GameError('Spiel nicht gefunden');
            $seat = (int)q('SELECT COALESCE(MAX(seat) + 1, 0) FROM players WHERE game_id = ?', [$game['id']])->fetchColumn();
            if ($seat >= self::MAX_PLAYERS) throw new GameError('Spiel ist voll');
            $token = self::addPlayer((int)$game['id'], $name, $seat);
            self::bumpVersion((int)$game['id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
        return ['code' => $game['code'], 'token' => $token];
    }

    private static function addPlayer(int $gameId, string $name, int $seat): string
    {
        $level = self::loadLevel($gameId, 1);
        $token = bin2hex(random_bytes(16));
        q(
            'INSERT INTO players (game_id, token, name, seat, depth, x, y, appearance) VALUES (?, ?, ?, ?, 1, ?, ?, ?)',
            [$gameId, $token, $name, $seat, $level->entrance['x'], $level->entrance['y'], $seat % 5]
        );
        $playerId = (int)db()->lastInsertId();
        if ($seat === 0) q('UPDATE games SET turn_player = ? WHERE id = ?', [$playerId, $gameId]);
        return $token;
    }

    // ---- state for polling clients --------------------------------------------------------

    /**
     * @param int $since        game version the client already has
     * @param int $levelId      level the client has tiles for
     * @param int $levelVersion version of those tiles
     * @param int $eventAfter   last event id the client has
     */
    public static function state(string $token, int $since, int $levelId, int $levelVersion, int $eventAfter): array
    {
        $me = self::player($token);
        q('UPDATE players SET last_seen = CURRENT_TIMESTAMP WHERE id = ?', [$me['id']]);
        $game = q('SELECT * FROM games WHERE id = ?', [$me['game_id']])->fetch();

        if ((int)$game['version'] === $since && $since > 0) {
            return ['unchanged' => true, 'version' => (int)$game['version']];
        }

        $players = q(
            'SELECT id, name, seat, depth, x, y, face, appearance, gold, character_data,
                    TIMESTAMPDIFF(SECOND, last_seen, CURRENT_TIMESTAMP) AS idle
             FROM players WHERE game_id = ? ORDER BY seat',
            [$game['id']]
        )->fetchAll();
        foreach ($players as &$p) {
            foreach (['id', 'seat', 'depth', 'x', 'y', 'face', 'appearance', 'gold', 'idle'] as $k) $p[$k] = (int)$p[$k];
            $p['active'] = $p['idle'] < self::IDLE_SECONDS;
            $c = $p['character_data'] === null ? null : json_decode($p['character_data'], true);
            unset($p['character_data']);
            $p['hasCharacter'] = $c !== null;
            if ($c !== null) {
                // everyone sees health; the full sheet only for the own character
                $p['life'] = $c['life'];
                $p['maxLife'] = $c['maxLife'];
                $p['dead'] = !empty($c['dead']);
                if ($p['id'] === $me['id']) {
                    $p['character'] = $c;
                    $p['combat'] = [
                        'attack' => Combat::meleeAttack($c), 'damage' => Combat::damageRange($c),
                        'crit' => Combat::criticalChance($c), 'dodge' => Combat::dodge($c, true),
                    ];
                }
            }
        }
        unset($p);

        $row = q('SELECT id, version FROM levels WHERE game_id = ? AND depth = ?', [$game['id'], $me['depth']])->fetch();
        $levelOut = null;
        if ((int)$row['id'] !== $levelId || (int)$row['version'] !== $levelVersion) {
            $level = self::loadLevel((int)$game['id'], (int)$me['depth']);
            $levelOut = [
                'id' => $level->id, 'version' => $level->version, 'depth' => $level->depth, 'size' => $level->size,
                'floorType' => $level->floorType, 'wallType' => $level->wallType,
            ] + $level->clientTiles();
        }

        // all monsters of my level; the browser only draws those the player can see
        $monsters = array_map(fn($m) => [
            'id' => (int)$m['id'], 'kind' => $m['kind'], 'x' => (int)$m['x'], 'y' => (int)$m['y'],
            'hp' => (int)$m['hp'], 'status' => (int)$m['status'],
        ], q('SELECT id, kind, x, y, hp, status FROM monsters WHERE game_id = ? AND depth = ?', [$game['id'], $me['depth']])->fetchAll());

        $events = q(
            'SELECT id, player_id, msg, arg, color FROM events WHERE game_id = ? AND id > ? ORDER BY id DESC LIMIT 50',
            [$game['id'], $eventAfter]
        )->fetchAll();

        return [
            'version' => (int)$game['version'],
            'code' => $game['code'],
            'turn' => (int)$game['turn'],
            'turnPlayer' => (int)$game['turn_player'],
            'me' => (int)$me['id'],
            'players' => $players,
            'level' => $levelOut,
            'monsters' => $monsters,
            'events' => array_reverse(array_map(fn($e) => [
                'id' => (int)$e['id'], 'player' => $e['player_id'] === null ? null : (int)$e['player_id'],
                'msg' => $e['msg'], 'arg' => $e['arg'], 'color' => $e['color'],
            ], $events)),
        ];
    }

    // ---- character creation ---------------------------------------------------------------

    /**
     * Choose appearance and skills (SelectApperance + SelectSkills + InitializePlayer).
     * Allowed once per player, and again after the character died (starts over on level 1);
     * does not need the turn.
     */
    public static function createCharacter(string $token, int $appearance, array $skills): void
    {
        if ($appearance < 0 || $appearance >= Character::APPEARANCES) throw new GameError('Ungültiges Aussehen');
        $error = Character::validate($skills);
        if ($error) throw new GameError($error);

        db()->beginTransaction();
        try {
            $me = self::player($token);
            $game = q('SELECT id FROM games WHERE id = ? FOR UPDATE', [$me['game_id']])->fetch();
            if ($me['character'] !== null && empty($me['character']['dead'])) throw new GameError('Charakter existiert schon');
            if ($me['character'] !== null) {     // died: a new character starts from the beginning
                $me['depth'] = 1;
                q('UPDATE players SET depth = 1, gold = 0 WHERE id = ?', [$me['id']]);
            }

            // every playing piece only once per game (SelectApperance: UsedPieces)
            $taken = q('SELECT 1 FROM players WHERE game_id = ? AND appearance = ? AND character_data IS NOT NULL AND id <> ?',
                [$game['id'], $appearance, $me['id']])->fetchColumn();
            if ($taken) throw new GameError('Diese Figur spielt schon jemand');

            // start at the entrance, or next to it if someone already stands there
            $level = self::loadLevel((int)$game['id'], $me['depth']);
            $spot = self::freeSpot($level, (int)$game['id'], $me['id'], $level->entrance['x'], $level->entrance['y'], 1);
            q('UPDATE players SET appearance = ?, character_data = ?, x = ?, y = ? WHERE id = ?',
                [$appearance, json_encode(Character::build($skills)), $spot['x'], $spot['y'], $me['id']]);
            self::bumpVersion((int)$game['id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    // ---- actions --------------------------------------------------------------------------

    /** Move one step: dir 1 up, 2 right, 3 down, 4 left */
    public static function move(string $token, int $dir): void
    {
        if ($dir < 1 || $dir > 4) throw new GameError('invalid direction');
        self::action($token, function (array &$me, Level $level, int $gameId) use ($dir): bool {
            $me['face'] = [1 => 0, 2 => 1, 3 => 2, 4 => 3][$dir];
            $tx = $me['x'] + NEIGHBOUR[$dir][0];
            $ty = $me['y'] + NEIGHBOUR[$dir][1];

            $result = self::bump($me, $level, $gameId, $tx, $ty);
            if ($result !== null) return $result;
            if ($level->isImpassable($tx, $ty)) return false;

            $me['x'] = $tx;
            $me['y'] = $ty;
            return true;
        });
    }

    /** Activate the tile the player stands on (special_field.pbi) */
    public static function activate(string $token): void
    {
        self::action($token, fn(array &$me, Level $level, int $gameId): bool => self::activateTile($me, $level, $gameId));
    }

    /**
     * Common frame for an action: lock the game, check whose turn it is, run the rule,
     * save player + level, pass the turn on if the action ended it.
     * @param callable $rule fn(array &$me, Level $level, int $gameId): bool  true = turn ends
     */
    private static function action(string $token, callable $rule): void
    {
        db()->beginTransaction();
        try {
            $me = self::player($token);
            if ($me['character'] === null) throw new GameError('Erst einen Charakter erstellen');
            if (!empty($me['character']['dead'])) throw new GameError('Du bist tot');
            $game = q('SELECT * FROM games WHERE id = ? FOR UPDATE', [$me['game_id']])->fetch();
            $gameId = (int)$game['id'];

            // a player whose turn it is but who went idle (or is still creating a character)
            // must not block everyone else
            if ((int)$game['turn_player'] !== (int)$me['id']) {
                $current = q('SELECT TIMESTAMPDIFF(SECOND, last_seen, CURRENT_TIMESTAMP) AS idle, (' . self::ALIVE . ') AS ready
                              FROM players WHERE id = ?', [$game['turn_player']])->fetch();
                if ($current && (int)$current['idle'] < self::IDLE_SECONDS && (int)$current['ready']) throw new GameError('not your turn');
            }

            $me = self::player($token, true);
            $level = self::loadLevel($gameId, (int)$me['depth']);
            $levelBefore = $level->packTiles();
            $depthBefore = (int)$me['depth'];

            $endsTurn = $rule($me, $level, $gameId);

            if ($level->packTiles() !== $levelBefore) self::saveLevel($level);
            if ((int)$me['depth'] !== $depthBefore) {
                // arrived on another level: entrance when going down, exit when going up
                $target = self::loadLevel($gameId, (int)$me['depth']);
                $at = $me['depth'] > $depthBefore ? $target->entrance : $target->exit;
                $at = self::freeSpot($target, $gameId, $me['id'], $at['x'], $at['y'], $me['depth']);
                $me['x'] = $at['x'];
                $me['y'] = $at['y'];
            }
            if ($endsTurn) self::monsterTurn($me, $gameId);
            q(
                'UPDATE players SET depth = ?, x = ?, y = ?, face = ?, gold = ?, character_data = ?, last_seen = CURRENT_TIMESTAMP WHERE id = ?',
                [$me['depth'], $me['x'], $me['y'], $me['face'], $me['gold'], json_encode($me['character']), $me['id']]
            );

            if ($endsTurn) {
                q('UPDATE games SET turn = turn + 1, turn_player = ? WHERE id = ?', [self::nextPlayer($gameId, (int)$me['seat']), $gameId]);
            } elseif ((int)$game['turn_player'] !== (int)$me['id']) {
                q('UPDATE games SET turn_player = ? WHERE id = ?', [$me['id'], $gameId]); // took over from an idle player
            }
            self::bumpVersion($gameId);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    /** Next active player with a living character after $seat (wrapping); falls back to the same player. */
    private static function nextPlayer(int $gameId, int $seat): int
    {
        $rows = q(
            'SELECT id, seat, TIMESTAMPDIFF(SECOND, last_seen, CURRENT_TIMESTAMP) AS idle
             FROM players WHERE game_id = ? AND ' . self::ALIVE . ' ORDER BY seat',
            [$gameId]
        )->fetchAll();
        if (!$rows) return (int)q('SELECT id FROM players WHERE game_id = ? AND seat = ?', [$gameId, $seat])->fetchColumn();
        $after = array_values(array_filter($rows, fn($r) => (int)$r['seat'] > $seat));
        $before = array_values(array_filter($rows, fn($r) => (int)$r['seat'] <= $seat));
        foreach (array_merge($after, $before) as $r) {
            if ((int)$r['idle'] < self::IDLE_SECONDS || (int)$r['seat'] === $seat) return (int)$r['id'];
        }
        return (int)$rows[0]['id'];
    }

    // ---- rules ----------------------------------------------------------------------------

    /**
     * Interactions when walking into a tile (subset of movement.pbi).
     * @return ?bool null = continue moving, true/false = consumed (turn ends / does not end)
     */
    private static function bump(array &$me, Level $level, int $gameId, int $x, int $y): ?bool
    {
        if (!$level->inBounds($x, $y)) return false;
        $i = $level->idx($x, $y);

        // walking into a monster attacks it (CheckMovement)
        $mon = q('SELECT * FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ? FOR UPDATE',
            [$gameId, $me['depth'], $x, $y])->fetch();
        if ($mon) return self::attackMonster($me, $level, $gameId, $mon);

        // other players block the way
        $other = q('SELECT 1 FROM players WHERE game_id = ? AND depth = ? AND x = ? AND y = ? AND id <> ? AND ' . self::ALIVE,
            [$gameId, $me['depth'], $x, $y, $me['id']])->fetchColumn();
        if ($other) return false;

        switch ($level->fg[$i]) {
            case F('DOOR2'):
                if ($level->stat1[$i] === 2) {           // unlocked
                    $level->fg[$i] = F('OPEN_DOOR');
                    return true;
                }
                self::event($gameId, $me['id'], $level->stat1[$i] === 1 ? 'MESSAGE_0524' : 'MESSAGE_0185');
                return false;

            case F('HIDDEN_TREASURE'):
                // get_chance(#CHANCE_TREASURE) < PlayerGetFindTreasureSkill (placeholder value)
                if (rnd(99) + 1 < 20 + $me['character']['perception'] * 2) {
                    $level->fg[$i] = F('HIDDEN_TREASURE2');
                    return false;
                }
                return null;
        }
        return null;
    }

    /** @return bool true = turn ends */
    private static function activateTile(array &$me, Level $level, int $gameId): bool
    {
        $i = $level->idx($me['x'], $me['y']);
        switch ($level->fg[$i]) {
            case F('GOLD'):
                $level->clearTile($me['x'], $me['y']);
                self::findGold($me, $gameId);
                return true;

            case F('HIDDEN_TREASURE2'):
                // revealed treasure turns into what it contains
                $level->fg[$i] = $level->stat1[$i];
                $level->stat1[$i] = 0;
                return self::activateTile($me, $level, $gameId);

            case F('CHEST'):
            case F('BLUECHEST2'):
            case F('GREENCHEST2'):
                // TODO: chest() gives items; until the item system (init_items.pbi) is ported it gives gold
                $level->clearTile($me['x'], $me['y']);
                self::findGold($me, $gameId);
                return true;

            case F('GREENCHEST1'):
                self::event($gameId, $me['id'], 'MESSAGE_0978', null, 'BLUE');
                return false;

            case F('BLUECHEST1'):
                self::event($gameId, $me['id'], 'MESSAGE_0977', null, 'BLUE');
                return false;

            case F('STAIRS_DOWN'):
                self::event($gameId, $me['id'], 'MESSAGE_0005');
                $me['depth']++;
                return true;

            case F('STAIRS_UP'):
                if ($me['depth'] > 1) {
                    $me['depth']--;
                    return true;
                }
                return false;
        }
        return false;
    }

    /** Melee attack on a monster (CheckMovement -> PlayerDoMeleeAttack). @return bool turn ends */
    private static function attackMonster(array &$me, Level $level, int $gameId, array $mon): bool
    {
        if (Combat::has($me['character'], 'KEIN_ANGRIFF')) {
            self::event($gameId, $me['id'], 'MESSAGE_0708', null, 'RED');
            return false;
        }
        foreach (['id', 'x', 'y', 'hp', 'status', 'skilldrop'] as $k) $mon[$k] = (int)$mon[$k];
        $r = Combat::playerAttack($me['character'], $me['name'], $mon, (int)$me['depth']);
        foreach ($r['events'] as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);

        if ($r['killed']) {
            q('DELETE FROM monsters WHERE id = ?', [$mon['id']]);
            if ($r['dropGold'] && $level->isEmpty($mon['x'], $mon['y'])) {
                $level->setTile($mon['x'], $mon['y'], $level->bg[$level->idx($mon['x'], $mon['y'])], F('GOLD'));
            }
            $me['gold'] += $r['gold'];
        } else {
            q('UPDATE monsters SET hp = ?, status = ? WHERE id = ?', [$mon['hp'], $mon['status'], $mon['id']]);
        }
        return true;
    }

    /**
     * After a player's turn (PlayerEndTurn): the monsters next to him attack (DoAllMonsterAttacks),
     * then maybe a new monster appears somewhere out of sight (spawn rate 1 + depth / 7 percent).
     */
    private static function monsterTurn(array &$me, int $gameId): void
    {
        $depth = (int)$me['depth'];
        for ($i = 1; $i <= 4 && empty($me['character']['dead']); $i++) {
            $mon = q('SELECT * FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?',
                [$gameId, $depth, $me['x'] + NEIGHBOUR[$i][0], $me['y'] + NEIGHBOUR[$i][1]])->fetch();
            if (!$mon) continue;
            $mon['status'] = (int)$mon['status'];
            foreach (Combat::monsterAttack($me['character'], $me['name'], $mon, [$me['x'], $me['y'], $depth]) as [$msg, $arg, $color]) {
                self::event($gameId, $me['id'], $msg, $arg, $color);
            }
        }

        if (1 + intdiv($depth, 7) < rnd(99) + 1) return;
        $level = self::loadLevel($gameId, $depth);
        $occupied = [];
        $watchers = [];
        foreach (q('SELECT id, x, y, character_data FROM players WHERE game_id = ? AND depth = ? AND ' . self::ALIVE, [$gameId, $depth])->fetchAll() as $p) {
            [$x, $y, $c] = (int)$p['id'] === $me['id']
                ? [$me['x'], $me['y'], $me['character']]
                : [(int)$p['x'], (int)$p['y'], json_decode($p['character_data'], true)];
            $occupied[$level->idx($x, $y)] = true;
            $watchers[] = [$x, $y, Character::vision($c)];
        }
        foreach (q('SELECT x, y FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetchAll() as $m) {
            $occupied[$level->idx((int)$m['x'], (int)$m['y'])] = true;
        }
        $m = Monsters::spawnRandom($level, Monsters::random($depth), $occupied, $watchers, [], false);
        if ($m) self::insertMonster($gameId, $depth, $m);
    }

    private static function insertMonster(int $gameId, int $depth, array $m): void
    {
        q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
            [$gameId, $depth, $m['x'], $m['y'], $m['kind'], $m['hp'], $m['status'], $m['skilldrop']]);
    }

    /** PlayerFindGold: amount = 1 + chance(0..255) * (50 + luck) / 512 */
    private static function findGold(array &$me, int $gameId): void
    {
        $amount = 1 + intdiv(rnd(255) * (50 + (int)$me['character']['luck']), 512);
        $me['gold'] += $amount;
        self::event($gameId, $me['id'], 'MESSAGE_0006+#+MESSAGE_0008', (string)$amount, 'YELLOW');
    }

    /**
     * Nearest walkable tile to x,y (breadth-first) that no monster and no other living character occupies.
     * @return array{x:int,y:int}
     */
    private static function freeSpot(Level $level, int $gameId, int $exceptId, int $x, int $y, int $depth = 1): array
    {
        $taken = [];
        foreach (q('SELECT x, y FROM players WHERE game_id = ? AND depth = ? AND id <> ? AND ' . self::ALIVE,
            [$gameId, $depth, $exceptId])->fetchAll() as $p) {
            $taken[$level->idx((int)$p['x'], (int)$p['y'])] = true;
        }
        foreach (q('SELECT x, y FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetchAll() as $m) {
            $taken[$level->idx((int)$m['x'], (int)$m['y'])] = true;
        }
        $queue = [[$x, $y]];
        $seen = [$level->idx($x, $y) => true];
        while ($queue) {
            [$cx, $cy] = array_shift($queue);
            if (!isset($taken[$level->idx($cx, $cy)])) return ['x' => $cx, 'y' => $cy];
            for ($i = 1; $i <= 4; $i++) {
                $nx = $cx + NEIGHBOUR[$i][0];
                $ny = $cy + NEIGHBOUR[$i][1];
                if (!$level->inBounds($nx, $ny) || isset($seen[$level->idx($nx, $ny)]) || $level->isImpassable($nx, $ny)) continue;
                $seen[$level->idx($nx, $ny)] = true;
                $queue[] = [$nx, $ny];
            }
        }
        return ['x' => $x, 'y' => $y]; // everything full: share the tile
    }

    // ---- persistence helpers ----------------------------------------------------------------

    /** Load a level, generating and storing it on first visit. */
    private static function loadLevel(int $gameId, int $depth): Level
    {
        $row = q('SELECT * FROM levels WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetch();
        if (!$row) {
            $seed = (int)q('SELECT seed FROM games WHERE id = ?', [$gameId])->fetchColumn();
            $level = generate_labyrinth($depth, $seed + $depth * 7919);
            mt_srand(); // back to unpredictable randomness for gameplay
            q(
                'INSERT INTO levels (game_id, depth, size, floor_type, wall_type, entrance_x, entrance_y, exit_x, exit_y, tiles)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                [$gameId, $depth, $level->size, $level->floorType, $level->wallType,
                 $level->entrance['x'], $level->entrance['y'], $level->exit['x'], $level->exit['y'], $level->packTiles()]
            );
            $level->id = (int)db()->lastInsertId();
            foreach ($level->monsters as $m) self::insertMonster($gameId, $depth, $m);
            return $level;
        }
        $level = new Level((int)$row['size'], (int)$row['depth'], (int)$row['floor_type'], (int)$row['wall_type']);
        $level->id = (int)$row['id'];
        $level->version = (int)$row['version'];
        $level->entrance = ['x' => (int)$row['entrance_x'], 'y' => (int)$row['entrance_y']];
        $level->exit = ['x' => (int)$row['exit_x'], 'y' => (int)$row['exit_y']];
        $level->unpackTiles($row['tiles']);
        return $level;
    }

    private static function saveLevel(Level $level): void
    {
        q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$level->packTiles(), $level->id]);
    }

    private static function player(string $token, bool $lock = false): array
    {
        $row = q('SELECT * FROM players WHERE token = ?' . ($lock ? ' FOR UPDATE' : ''), [$token])->fetch();
        if (!$row) throw new GameError('unknown player');
        foreach (['id', 'game_id', 'seat', 'depth', 'x', 'y', 'face', 'gold', 'appearance'] as $k) $row[$k] = (int)$row[$k];
        $row['character'] = $row['character_data'] === null ? null : json_decode($row['character_data'], true);
        return $row;
    }

    private static function event(int $gameId, ?int $playerId, string $msg, ?string $arg = null, string $color = 'WHITE'): void
    {
        q('INSERT INTO events (game_id, player_id, msg, arg, color) VALUES (?, ?, ?, ?, ?)', [$gameId, $playerId, $msg, $arg, $color]);
    }

    private static function bumpVersion(int $gameId): void
    {
        q('UPDATE games SET version = version + 1 WHERE id = ?', [$gameId]);
    }

    private static function cleanName(string $name): string
    {
        $name = trim(preg_replace('/[\x00-\x1f]/u', '', $name));
        if ($name === '') throw new GameError('Name fehlt');
        return mb_substr($name, 0, 32);
    }

    private static function newCode(): string
    {
        $chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O, 1/I
        do {
            $code = '';
            for ($i = 0; $i < 6; $i++) $code .= $chars[random_int(0, strlen($chars) - 1)];
        } while (q('SELECT 1 FROM games WHERE code = ?', [$code])->fetchColumn());
        return $code;
    }
}
