<?php
// Game service: turn order, movement and tile interactions, persisted in MySQL.
// Rules ported from movement.pbi (bump interactions), special_field.pbi (activate tile, chest),
// inventory.pbi (objekt, DropItem) and itemtest.pbi (keys).

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/errors.php';
require_once __DIR__ . '/labyrinth.php';
require_once __DIR__ . '/character.php';
require_once __DIR__ . '/combat.php';
require_once __DIR__ . '/inventory.php';
require_once __DIR__ . '/traps.php';
require_once __DIR__ . '/rooms.php';
require_once __DIR__ . '/merchants.php';
require_once __DIR__ . '/magic.php';
require_once __DIR__ . '/monster_ranged.php';
require_once __DIR__ . '/ranged.php';
require_once __DIR__ . '/saves.php';
require_once __DIR__ . '/creatures.php';
require_once __DIR__ . '/score.php';

final class GameService
{
    /** #MAX_QUICKBAR: slots of the quick bar */
    public const QUICKBAR = 10;

    /** Players that have not polled for this long are skipped in the turn order. */
    private const IDLE_SECONDS = 30;
    private const MAX_PLAYERS = 8;
    /** SQL condition: the player has a living character */
    private const ALIVE = "character_data IS NOT NULL AND COALESCE(JSON_UNQUOTE(JSON_EXTRACT(character_data, '$.dead')), 'false') <> 'true'";

    // ---- lobby ----------------------------------------------------------------------------

    /** @param string $mode single (nobody can join) or multi (a waiting room until the creator starts it) */
    public static function create(string $name, string $mode = 'single'): array
    {
        $name = self::cleanName($name);
        if (!in_array($mode, ['single', 'multi'], true)) throw new GameError('Unbekannte Spielart');
        db()->beginTransaction();
        try {
            $code = self::newCode();
            q('INSERT INTO games (code, seed, mode, waiting) VALUES (?, ?, ?, ?)',
                [$code, random_int(1, 2_000_000_000), $mode, $mode === 'multi' ? 1 : 0]);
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
            if ($game['mode'] === 'single') throw new GameError('Das ist ein Einzelspieler-Spiel');
            $seat = (int)q('SELECT COALESCE(MAX(seat) + 1, 0) FROM players WHERE game_id = ?', [$game['id']])->fetchColumn();
            $people = (int)q('SELECT COUNT(*) FROM players WHERE game_id = ? AND owner_id IS NULL', [$game['id']])->fetchColumn();
            if ($people >= self::MAX_PLAYERS) throw new GameError('Spiel ist voll');
            $token = self::addPlayer((int)$game['id'], $name, $seat);
            self::bumpVersion((int)$game['id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
        return ['code' => $game['code'], 'token' => $token];
    }

    /**
     * The waiting room (and the game mode for the browser): who is in the game, who created it (the host,
     * who starts it), whether it is still waiting
     */
    public static function room(string $token): array
    {
        $me = self::player($token, false, false);
        $game = q('SELECT code, mode, waiting FROM games WHERE id = ?', [$me['game_id']])->fetch();
        $players = q('SELECT id, name, seat, character_data IS NOT NULL AS ready FROM players WHERE game_id = ? AND owner_id IS NULL ORDER BY seat',
            [$me['game_id']])->fetchAll();
        $host = (int)($players[0]['id'] ?? 0);
        q('UPDATE players SET last_seen = CURRENT_TIMESTAMP WHERE id = ?', [$me['id']]);
        return [
            'code' => $game['code'], 'mode' => $game['mode'], 'waiting' => (bool)$game['waiting'],
            'me' => $me['id'], 'host' => $host === $me['id'],
            'players' => array_map(fn($p) => ['id' => (int)$p['id'], 'name' => $p['name'], 'host' => (int)$p['id'] === $host], $players),
        ];
    }

    /** The host starts a waiting multiplayer game: everyone goes on to create a character */
    public static function startGame(string $token): void
    {
        $me = self::player($token, false, false);
        $host = (int)q('SELECT id FROM players WHERE game_id = ? AND owner_id IS NULL ORDER BY seat LIMIT 1', [$me['game_id']])->fetchColumn();
        if ($host !== $me['id']) throw new GameError('Nur wer das Spiel eröffnet hat, kann es starten');
        q('UPDATE games SET waiting = 0 WHERE id = ?', [$me['game_id']]);
        self::bumpVersion($me['game_id']);
    }

    /** Leave the waiting room: a guest is taken out of the game; the host cannot leave (the game is his) */
    public static function leaveRoom(string $token): void
    {
        $me = self::player($token, false, false);
        $game = q('SELECT waiting FROM games WHERE id = ?', [$me['game_id']])->fetch();
        if (!$game['waiting']) throw new GameError('Das Spiel läuft schon');
        $host = (int)q('SELECT id FROM players WHERE game_id = ? AND owner_id IS NULL ORDER BY seat LIMIT 1', [$me['game_id']])->fetchColumn();
        if ($host === $me['id']) throw new GameError('Wer das Spiel eröffnet hat, kann den Warteraum nicht verlassen');
        q('DELETE FROM players WHERE id = ?', [$me['id']]);
        self::bumpVersion($me['game_id']);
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

    /**
     * The lobby's "continue": the games this browser has tokens for (code => token), newest first.
     * Unknown tokens are left out.
     */
    public static function myGames(array $tokens): array
    {
        $out = [];
        foreach (array_slice($tokens, 0, 50, true) as $code => $token) {
            if (!is_string($token) || !preg_match('/^[0-9a-f]{32}$/', $token)) continue;
            $p = q('SELECT p.game_id, p.name, p.depth, p.character_data, g.code, g.turn, g.mode, g.waiting,
                           (SELECT MAX(last_seen) FROM players WHERE game_id = g.id) AS seen,
                           (SELECT COUNT(*) FROM players WHERE game_id = g.id AND owner_id IS NULL) AS players
                    FROM players p JOIN games g ON g.id = p.game_id WHERE p.token = ?', [$token])->fetch();
            if (!$p || $p['code'] !== strtoupper((string)$code)) continue;
            $c = $p['character_data'] === null ? null : json_decode($p['character_data'], true);
            $out[] = ['code' => $p['code'], 'name' => $p['name'], 'depth' => (int)$p['depth'], 'turn' => (int)$p['turn'],
                'players' => (int)$p['players'], 'seen' => $p['seen'], 'mode' => $p['mode'], 'waiting' => (bool)$p['waiting'], 'life' => $c === null ? null : [$c['life'], $c['maxLife']],
                'dead' => $c !== null && !empty($c['dead']), 'saves' => (int)q('SELECT COUNT(*) FROM saves WHERE game_id = ?', [$p['game_id']])->fetchColumn()];
        }
        usort($out, fn($a, $b) => strcmp($b['seen'], $a['seen']));
        return $out;
    }

    // ---- save games (save_games.pbi) --------------------------------------------------------

    public static function saves(string $token): array
    {
        $me = self::player($token);
        return ['slots' => Saves::SLOTS, 'saves' => Saves::list($me['game_id'])];
    }

    /** SaveToSlot: any player, at any time (no turn needed); the whole game goes into the slot. */
    public static function saveGame(string $token, int $slot, string $name): void
    {
        if ($slot < 1 || $slot > Saves::SLOTS) throw new GameError('Ungültiger Speicherplatz');
        $name = mb_substr(trim(preg_replace('/[\x00-\x1f+#]/u', '', $name)), 0, 40);
        db()->beginTransaction();
        try {
            $me = self::player($token);
            q('SELECT id FROM games WHERE id = ? FOR UPDATE', [$me['game_id']]);     // wait for a running action
            if ($name === '') $name = date('d.m.Y H:i');
            Saves::write($me['game_id'], $slot, $name, $me['id'], $me['depth']);
            self::event($me['game_id'], $me['id'], 'MESSAGE_0298+ »' . $name . '«', null, 'WHITE');
            self::bumpVersion($me['game_id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    /** LoadGame: puts the whole game back for everyone, the dead live again (as they were then). */
    public static function loadGame(string $token, int $slot): void
    {
        if ($slot < 1 || $slot > Saves::SLOTS) throw new GameError('Ungültiger Speicherplatz');
        db()->beginTransaction();
        try {
            $me = self::player($token);
            q('SELECT id FROM games WHERE id = ? FOR UPDATE', [$me['game_id']]);
            $name = Saves::restore($me['game_id'], $slot);
            self::event($me['game_id'], $me['id'], 'MESSAGE_0299+ »' . $name . '« (' . $me['name'] . ')', null, 'YELLOW');
            self::bumpVersion($me['game_id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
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
        $person = $me['owner_id'] ?? $me['id'];             // polling keeps the creatures awake too
        q('UPDATE players SET last_seen = CURRENT_TIMESTAMP WHERE id = ? OR owner_id = ?', [$person, $person]);
        $game = q('SELECT * FROM games WHERE id = ?', [$me['game_id']])->fetch();

        if ((int)$game['version'] === $since && $since > 0) {
            return ['unchanged' => true, 'version' => (int)$game['version']];
        }

        $players = q(
            'SELECT id, owner_id, creature, name, seat, depth, x, y, face, appearance, gold, character_data,
                    TIMESTAMPDIFF(SECOND, last_seen, CURRENT_TIMESTAMP) AS idle
             FROM players WHERE game_id = ? ORDER BY seat',
            [$game['id']]
        )->fetchAll();
        foreach ($players as &$p) {
            foreach (['id', 'seat', 'depth', 'x', 'y', 'face', 'appearance', 'gold', 'idle'] as $k) $p[$k] = (int)$p[$k];
            $p['active'] = $p['idle'] < self::IDLE_SECONDS;
            $p['owner'] = $p['owner_id'] === null ? null : (int)$p['owner_id'];
            $p['creatureName'] = $p['creature'] ? Creatures::get($p['creature'])['hash'] . '_name' : null;
            unset($p['owner_id']);
            $c = $p['character_data'] === null ? null : json_decode($p['character_data'], true);
            if ($p['id'] === $me['id']) $c = $me['character'];
            unset($p['character_data']);
            $p['hasCharacter'] = $c !== null;
            if ($c !== null) {
                // everyone sees health; the full sheet only for the own character
                $p['life'] = $c['life'];
                $p['maxLife'] = $c['maxLife'];
                $p['dead'] = !empty($c['dead']);
                $p['petrified'] = !empty($c['dead']) && isset($c['petrified']);   // a statue (stone to flesh)
                $p['freed'] = !empty($c['freed']);           // a creature set free (not died)
                $p['inWater'] = !empty($c['inWater']);      // drawn half sunk
                $p['shape'] = Character::shapeRow($c);       // drawn as a chicken, bat, wolf, ... (PlayerSpriteMacro)
                $p['maxLife'] = Character::maxLife($c);
                if ($p['id'] === $me['id']) {
                    $c['light'] = Inventory::light($c) + Magic::light($c) ** 2;
                    $c['shapeSight'] = ($shape = Character::shape($c)) ? Character::SHAPES[$shape]['sight'] : null;   // PlayerGetVision
                    $c['maxLifeNow'] = Character::maxLife($c);
                    // PlayerGetHighScore, for the character sheet
                    $c['points'] = Score::breakdown($c, $p['gold'], count(json_decode((string)($game['staff'] ?? ''), true)['found'] ?? []));
                    $c['maxManaNow'] = Character::maxMana($c);
                    // what enchantments add to the attributes (sheet, vision)
                    $c['bonus'] = array_filter([
                        'strength' => Character::strength($c) - $c['strength'],
                        'dexterity' => Character::dexterity($c) - $c['dexterity'],
                        'attack' => Magic::enchantment($c, 'PRECISION') + Magic::enchantment($c, 'SONG_OF_BATTLES'),
                        'perception' => Character::perception($c) - $c['perception'],
                        'area' => Magic::enchantment($c, 'SONG_OF_HOPE'),
                        'luck' => Character::luck($c) - $c['luck'],
                        'power' => Curses::has($c, 'DER_HEKATE') ? 1 - $c['power']
                            : Magic::enchantment($c, 'MIGHT') + Magic::enchantment($c, 'BLESSINGS_OF_THE_STARS'),
                        'resistMagic' => Character::resist($c, 'MAGIC') - $c['resistMagic'],
                        'resistPoison' => Character::resist($c, 'POISON') - $c['resistPoison'],
                        'resistFire' => Character::resist($c, 'FIRE') - $c['resistFire'],
                        'resistCold' => Character::resist($c, 'COLD') - $c['resistCold'],
                        'resistLightning' => Character::resist($c, 'LIGHTNING') - ($c['resistLightning'] ?? 0),
                    ]);
                    // the curses with their name and picture (negative_effect.png)
                    $c['curses'] = array_map(fn($k) => $k + ['hash' => Curses::ALL[$k['curse']][0], 'icon' => Curses::ALL[$k['curse']][1]],
                        $c['curses'] ?? []);
                    $p['character'] = $c;
                    $p['spellbook'] = self::spellbook($c, (int)$me['depth']);
                    $c['enchantments'] = [...($c['enchantments'] ?? []), ...Magic::weaponSpellList($c)];   // the weapon's, for the effect list
                    $p['character'] = $c;
                    $p['freeMagic'] = Magic::freeMagicNext($c);
                    // reading a scroll: does its spell need a target (aiming like select_field), can it be cast here yet
                    $p['scrollUse'] = (object)[];
                    foreach ($c['inventory'] ?? [] as $n => $it) {
                        $key = Items::get($it['id'])['type'] === 'SCROLL' ? Items::scrollKey($it) : null;
                        if (!$key) continue;
                        $copy = $c;                 // scroll lore: could its spell be learned (the "Lernen?" of the original)
                        $p['scrollUse']->{$n} = ['target' => Magic::targetKind($key), 'ready' => Magic::implemented($key),
                            'learn' => Magic::learnScrollSpell($copy, $it) === 'MESSAGE_0483'];
                    }
                    // what can be thrown (Throwable)
                    $p['throwable'] = array_keys(array_filter($c['inventory'] ?? [], fn($it) => Ranged::throwable($it)));
                    // wands and tools: what they need (toolUse)
                    $p['itemUse'] = (object)[];
                    $got = null;
                    $charges = function () use ($me, &$got) { // the level's counters, read only when needed
                        $meta = $got ??= q('SELECT meta FROM levels WHERE game_id = ? AND depth = ?', [$me['game_id'], $me['depth']])->fetchColumn();
                        return (json_decode($meta ?: '{}', true)['charges'] ?? []) + Level::CHARGES;
                    };
                    foreach ($c['inventory'] ?? [] as $n => $it) {
                        $use = self::toolUse($it, $charges);
                        if ($use !== null) $p['itemUse']->{$n} = $use;
                    }
                    $p['combat'] = [
                        'attack' => Combat::meleeAttack($c), 'damage' => Combat::damageRange($c),
                        'crit' => Combat::criticalChance($c), 'dodge' => Combat::dodge($c, true),
                        'findDoor' => self::findDoorSkill($c, (int)$me['depth']), 'findTrap' => Traps::findSkill($c, (int)$me['depth']),
                        'armour' => array_slice(Inventory::armour($c), 0, 2), 'encumbrance' => Inventory::encumbrance($c),
                        'weight' => array_sum(array_map(fn($i) => Items::get($i['id'])['weight'] * $i['amount'], $c['inventory'] ?? [])),
                        'backpack' => Inventory::size($c),
                        'maxSpeed' => self::maxSpeed($c),
                        'sneak' => Character::sneakSkill($c),
                        // what repairing costs (crafting): backpack slot => gold
                        'repair' => (object)(Combat::has($c, 'SCHMIEDEKUNST') ? array_filter(array_map(function ($i) use ($game) {
                            $p = Items::get($i['id']);
                            return $p['durability'] && $i['durability'] < $p['durability'] && $p['type'] !== 'BOW'
                                && in_array($p['type'], ['WEAPON', 'HELMET', 'GLOVE', 'BOOTS', 'ARMOR', 'SHIELD', 'MASK'], true)
                                ? Merchants::repairCost($i, Items::effects((int)$game['seed'])) : null;
                        }, $c['inventory'] ?? []), fn($v) => $v !== null) : []),
                        'style' => Combat::style($c),
                        'styles' => array_values(array_filter(array_keys(Combat::STYLES), fn($st) => Combat::styleAllowed($c, $st))),
                    ];
                    // the bow (ranged_final): can I shoot, how well; the arcane shot if the skill is known
                    $rv = Ranged::values($c);
                    $p['ranged'] = ['ready' => $rv['weapon'] !== null && $rv['ammo'] !== null, 'bow' => $rv['weapon'] !== null,
                        'attack' => $rv['attack'], 'damage' => [$rv['min'], $rv['max']], 'crit' => $rv['crit'],
                        'arcane' => Combat::has($c, 'ARCANE_SHOT')];
                    // identified potions and mushrooms: what they do
                    $effects = Items::effects((int)$game['seed']);
                    $p['known'] = (object)array_combine($c['known'] ?? [], array_map(
                        fn($id) => Items::spellName($effects[$id] ?? null), $c['known'] ?? []));
                }
            }
        }
        unset($p);

        $row = q('SELECT id, version FROM levels WHERE game_id = ? AND depth = ?', [$game['id'], $me['depth']])->fetch() ?: ['id' => 0, 'version' => -1];
        $levelOut = null;
        if ((int)$row['id'] !== $levelId || (int)$row['version'] !== $levelVersion) {
            $level = self::loadLevel((int)$game['id'], (int)$me['depth']);
            $levelOut = [
                'id' => $level->id, 'version' => $level->version, 'depth' => $level->depth, 'size' => $level->size,
                'floorType' => $level->floorType, 'wallType' => $level->wallType,
                'type' => $level->type, 'outdoor' => LevelTypes::outdoor($level->type), 'mods' => $level->mods,
                'music' => $level->music ?? Level::pickMusic($level->depth, ($level->id * 37) % ($level->depth * 10 + 1)),
            ] + $level->clientTiles();
        }

        // all monsters of my level; the browser only draws those the player can see
        $monsters = array_map(fn($m) => [
            'id' => (int)$m['id'], 'kind' => $m['kind'], 'x' => (int)$m['x'], 'y' => (int)$m['y'],
            'hp' => (int)$m['hp'], 'status' => (int)$m['status'], 'fear' => (int)$m['fear'],
        ], q('SELECT id, kind, x, y, hp, status, fear FROM monsters WHERE game_id = ? AND depth = ?', [$game['id'], $me['depth']])->fetchAll());

        $items = array_map(fn($r) => ['x' => (int)$r['x'], 'y' => (int)$r['y']] + json_decode($r['item'], true),
            q('SELECT x, y, item FROM floor_items WHERE game_id = ? AND depth = ?', [$game['id'], $me['depth']])->fetchAll());

        // standing on a trader: his wares with prices, and what he pays for the own items
        $shop = null;
        if ($me['character'] !== null) {
            $here = self::loadLevel((int)$game['id'], (int)$me['depth']);
            $i = $here->idx($me['x'], $me['y']);
            $merchant = $here->merchants[$here->stat1[$i]] ?? null;
            if (Merchants::isTrader($here->fg[$i]) && $merchant) {
                $effects = Items::effects((int)$game['seed']);
                $c = $me['character'];
                $wares = [];
                foreach ($merchant['inventory'] as $n => $item) {
                    if (!$item) continue;
                    $label = self::itemLabel($item, true, $effects);
                    $wares[] = ['slot' => $n, 'price' => Merchants::buyPrice($c, $item, $effects), 'label' => $label] + $item;
                }
                $shop = [
                    'face' => $merchant['face'], 'wares' => $wares,
                    'sell' => array_map(fn($item) => Merchants::sellPrice($c, $item, $effects), $c['inventory'] ?? []),
                ];
            }
            // standing on a teacher: what he teaches, its price, the current value, whether he trained me already
            $which = $here->fg[$i] - F('TRAINER1') + 1;
            $choice = self::choiceHere($me, $here);
            if ($choice) $which = 0;                                             // the helpful wizard is no teacher
            if ($which >= 1 && $which <= 10 && $here->stat1[$i] === -1) {          // a companion to hire (gefaehrte)
                [$key, $price] = Creatures::COMPANIONS[$which];
                $trainer = ['which' => $which, 'hire' => Creatures::get($key)['hash'] . '_name',
                    'cost' => Combat::has($me['character'], 'FEILSCHEN') ? (int)($price * 0.75) : $price,
                    'refused' => Combat::has($me['character'], 'AUSGESTOSSEN') || Curses::has($me['character'], 'NOSFERATU')];
            } elseif ($which >= 1 && $which <= 10) {
                $c = $me['character'];
                $trainer = ['which' => $which, 'cost' => self::trainerCost($c, $which), 'value' => $c[self::TRAINER[$which][0]] ?? 0,
                    'done' => (bool)($here->stat2[$i] & (1 << $me['seat'])),
                    'refused' => Combat::has($c, 'AUSGESTOSSEN') || Curses::has($c, 'NOSFERATU')];
            }
        }

        // the log of a character starts with it: nothing from before a death or of the world before
        $run = q("SELECT COALESCE(JSON_UNQUOTE(JSON_EXTRACT(character_data, '$.firstEvent')), 0) AS firstEvent,
                         JSON_UNQUOTE(JSON_EXTRACT(character_data, '$.started')) AS started FROM players WHERE id = ?", [$person])->fetch();
        $firstEvent = (int)$run['firstEvent'];
        $events = q(
            'SELECT id, player_id, msg, arg, color FROM events WHERE game_id = ? AND id > ? ORDER BY id DESC LIMIT 50',
            [$game['id'], max($eventAfter, $firstEvent)]
        )->fetchAll();

        $out = [
            'version' => (int)$game['version'],
            'code' => $game['code'],
            'turn' => (int)$game['turn'],
            'turnPlayer' => (int)$game['turn_player'],
            'me' => (int)$me['id'],
            'run' => $run['started'] ?? '',          // my character's run (also while I steer my creature): its automap
            'players' => $players,
            'level' => $levelOut,
            'monsters' => $monsters,
            'items' => $items,
            'shop' => $shop,
            'trainer' => $trainer ?? null,
            'choice' => $choice ?? null,
            'staff' => ($st = json_decode((string)($game['staff'] ?? ''), true)) ? ['found' => $st['found'], 'won' => $st['won']] : ['found' => [], 'won' => false],
            'events' => array_reverse(array_map(fn($e) => [
                'id' => (int)$e['id'], 'player' => $e['player_id'] === null ? null : (int)$e['player_id'],
                'msg' => $e['msg'], 'arg' => $e['arg'], 'color' => $e['color'],
            ], $events)),
        ];
        // the last character died (KillPlayer: all_dead, the game is over): this last state still shows the death,
        // then the game is deleted - unless it has save games, which can still be loaded
        if (self::gameOver((int)$game['id'])) {
            q('DELETE FROM games WHERE id = ?', [$game['id']]);       // levels, monsters, events, ... go with it
            $out['over'] = true;
        }
        return $out;
    }

    /** Every character of the game is dead (creatures do not count, nor does one not yet created) and nothing saved */
    private static function gameOver(int $gameId): bool
    {
        $r = q('SELECT COUNT(*) AS people, SUM(' . self::ALIVE . ') AS alive, SUM(character_data IS NULL) AS unborn
                FROM players WHERE game_id = ? AND owner_id IS NULL', [$gameId])->fetch();
        if ((int)$r['people'] === 0 || (int)$r['alive'] > 0 || (int)$r['unborn'] > 0) return false;
        return !q('SELECT 1 FROM saves WHERE game_id = ? LIMIT 1', [$gameId])->fetchColumn();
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
        $error = Character::selectionError($skills);
        if ($error) throw new GameError(...$error);

        db()->beginTransaction();
        try {
            $me = self::player($token, false, false);
            $game = q('SELECT id, waiting FROM games WHERE id = ? FOR UPDATE', [$me['game_id']])->fetch();
            if ($game['waiting']) throw new GameError('Das Spiel hat noch nicht begonnen');
            // the adventurer exists already (a second click, another tab): just go on playing with it
            if ($me['character'] !== null && empty($me['character']['dead'])) {
                db()->rollBack();
                return;
            }
            if ($me['character'] !== null) {     // died: a new character starts from the beginning
                $me['depth'] = 1;
                q('UPDATE players SET depth = 1, gold = 0 WHERE id = ?', [$me['id']]);
                // nobody else alive: in the original the game is over (KillPlayer, all_dead), so the new
                // character gets a new world instead of the levels the dead one had already plundered
                $alive = q('SELECT COUNT(*) FROM players WHERE game_id = ? AND owner_id IS NULL AND id <> ? AND ' . self::ALIVE,
                    [$game['id'], $me['id']])->fetchColumn();
                if (!$alive) self::newWorld((int)$game['id']);
            }

            // every playing piece only once per game (SelectApperance: UsedPieces)
            $taken = q('SELECT 1 FROM players WHERE game_id = ? AND appearance = ? AND character_data IS NOT NULL AND id <> ?',
                [$game['id'], $appearance, $me['id']])->fetchColumn();
            if ($taken) throw new GameError('Diese Figur spielt schon jemand');

            // start at the entrance, or next to it if someone already stands there
            $level = self::loadLevel((int)$game['id'], $me['depth']);
            $spot = self::freeSpot($level, (int)$game['id'], $me['id'], $level->entrance['x'], $level->entrance['y'], 1);
            $character = Character::build($skills, Items::effects(self::seed((int)$game['id'])));
            $character['explored'] = [(int)$me['depth']];
            $character['spellsKnown'] = Magic::initialKnown($character);
            $character['started'] = date('Y-m-d H:i:s');   // the run, for the high score list
            $character['firstEvent'] = (int)q('SELECT COALESCE(MAX(id), 0) FROM events WHERE game_id = ?', [$game['id']])->fetchColumn();
            Score::event($character, 'NEW_LEVEL');          // the first level counts too
            q('UPDATE players SET appearance = ?, character_data = ?, x = ?, y = ? WHERE id = ?',
                [$appearance, json_encode($character), $spot['x'], $spot['y'], $me['id']]);
            if (Inventory::light($character) === 0) self::event((int)$game['id'], $me['id'], 'Tipp: Taste I öffnet den Rucksack. Zünde eine Fackel an!', null, 'YELLOW');
            self::bumpVersion((int)$game['id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    // ---- actions --------------------------------------------------------------------------

    /** Move one step: dir 1 up, 2 right, 3 down, 4 left. A step costs one point of speed; the turn ends at 0. */
    public static function move(string $token, int $dir): void
    {
        if ($dir < 1 || $dir > 4) throw new GameError('invalid direction');
        self::action($token, function (array &$me, Level $level, int $gameId) use ($dir): bool {
            $me['face'] = [1 => 0, 2 => 1, 3 => 2, 4 => 3][$dir];
            // drunk (CheckMovement): 30 % of the steps (the drunken master 5 %) go somewhere else - also into a
            // monster - or nowhere (Random(4) includes the own tile); the face keeps the intended direction
            $c = $me['character'];
            if (Character::drunk($c) && rnd(99) < (Combat::has($c, 'DRUNKEN_MASTER') ? 5 : 30)) {
                do $dir = rnd(4); while ($dir > 0 && $level->isImpassable($me['x'] + NEIGHBOUR[$dir][0], $me['y'] + NEIGHBOUR[$dir][1]));
                self::event($gameId, $me['id'], 'MESSAGE_0199', null, 'GREEN');
                if ($dir === 0) {                               // swayed on the spot: the step is gone
                    $me['character']['speed']--;
                    return $me['character']['speed'] < 1;
                }
            }
            $tx = $me['x'] + NEIGHBOUR[$dir][0];
            $ty = $me['y'] + NEIGHBOUR[$dir][1];

            $result = self::bump($me, $level, $gameId, $tx, $ty);
            if ($result !== null) return $result;
            if ($level->isImpassable($tx, $ty)) return false;

            $me['x'] = $tx;
            $me['y'] = $ty;
            $me['character']['speed']--;
            $ends = false;
            if (Traps::isTrap($level->getFg($tx, $ty))) $ends = self::triggerTrap($me, $level, $gameId);
            if ((int)$me['depth'] === $level->depth && self::harmfulTile($me, $level, $gameId)) $ends = true;
            if ((int)$me['depth'] === $level->depth && $me['x'] === $tx && $me['y'] === $ty && self::enterTile($me, $level, $gameId)) $ends = true;
            if ((int)$me['depth'] === $level->depth) self::searchSecretDoors($me, $level, $gameId);
            return $ends || $me['character']['speed'] < 1;
        });
    }

    /** End the turn without using the remaining steps (skip button, key X) */
    public static function skip(string $token): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId): bool {
            self::event($gameId, $me['id'], 'MESSAGE_0947');
            return true;
        });
    }

    /** Activate the tile the player stands on (special_field.pbi) */
    public static function activate(string $token): void
    {
        self::action($token, fn(array &$me, Level $level, int $gameId): bool => self::activateTile($me, $level, $gameId));
    }

    /** Equip or take off an item (PlayerEquipItem / PlayerUnEquipItem); does not take a turn */
    public static function equip(string $token, int $slot): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($slot): bool {
            self::slot($me, $slot);
            foreach (Inventory::toggleEquip($me['character'], $slot) as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
            return false;
        });
    }

    /** The animations of eating or drinking an item, in order: eat / drink, then heal for what heals */
    private static function consumeAnimation(array $p, ?string $spell, bool $vampire): array
    {
        $heals = in_array($spell, ['HEAL', 'TRUE_HEALING', 'EASE_PAIN'], true);
        return match (true) {
            $p['type'] === 'POTION' => $heals ? ['drink', 'heal'] : ['drink'],
            $p['type'] === 'MUSHROOM' => $heals ? ['eat', 'heal'] : ['eat'],
            $p['type'] === 'FOOD' => ['eat'],
            $p['type'] === 'ALCOHOLIC', $p['key'] === 'WASSERSCHLAUCH' => ['drink'],
            $p['key'] === 'BLOOD' => $vampire ? ['drink', 'heal'] : ['drink'],
            $p['key'] === 'KRAEUTER' => ['eat', 'heal'],
            $p['key'] === 'HORN' => ['heal'],
            default => [],
        };
    }

    /**
     * Use an item (ActivateItem): eat, drink, keys, light a torch, wands and tools, ...
     * @param ?int $x,$y  the target of a wand or tool that needs one (select_field)
     * @param ?int $with  the backpack slot of a second item (the scroll to copy with the calligraphy set)
     */
    public static function useItem(string $token, int $slot, ?int $x = null, ?int $y = null, ?int $with = null): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($slot, $x, $y, $with): bool {
            self::slot($me, $slot);
            $key = Items::get($me['character']['inventory'][$slot]['id'])['key'];
            if ($key === 'GOLDENER_SCHLUESSEL' || $key === 'SILBERNER_SCHLUESSEL') return self::useKey($me, $level, $gameId, $slot);
            $tool = self::useTool($me, $level, $gameId, $slot, $x === null ? null : [$x, $y], $with);
            if ($tool !== null) return $tool;
            $id = $me['character']['inventory'][$slot]['id'];
            $effects = Items::effects(self::seed($gameId));
            $vampire = Inventory::has($me['character'], 'VAMPIRISM');
            $r = Inventory::useItem($me['character'], $slot, $effects);
            // potions and mushrooms: the picture of their spell over the player, so everyone sees something happen
            $spell = in_array(Items::get($id)['type'], ['POTION', 'MUSHROOM'], true) ? ($effects[$id] ?? null) : null;
            $icon = $spell !== null ? (Magic::all()[$spell]['icon'] ?? null) : null;
            // eating and drinking show themselves (fx.png: the bread, the drops), healing with the heal rings after
            // it (no counterpart in the original, which only plays gulp.wav); the client closes the backpack for it
            $anim = $r['endsTurn'] ? self::consumeAnimation(Items::get($id), $spell, $vampire) : [];
            if ($anim) {
                self::event($gameId, $me['id'], '', Combat::args(['anim' => [$me['x'], $me['y'], (int)$me['depth'], ...$anim]]), 'WHITE');
                if ($icon !== null && in_array('heal', $anim, true)) $icon = null;   // the rings say it already
            }
            foreach ($r['events'] as $n => [$msg, $arg, $color]) {
                if ($n === 0 && $icon !== null && ($arg === null || str_starts_with($arg, '{'))) {
                    $arg = Combat::args(($arg ? json_decode($arg, true) : []) + ['fx' => [$me['x'], $me['y'], (int)$me['depth'], $icon]]);
                }
                self::event($gameId, $me['id'], $msg, $arg, $color);
            }
            return $r['endsTurn'];
        });
    }

    /** Wand power levels (ActivateItem #ITEMTYPE_BASTON): chance in percent to break after a spell */
    private const WAND_BREAK = [1 => 20, 2 => 10, 3 => 5];

    /** Tools that cast a spell of level 1 (PlayerCastSpell(..., #True)), and the sound when they break */
    private const TOOL_SPELLS = ['DIETRICHE' => 'OPEN', 'ZAUBEREI' => 'LIGHTNING_BOLT', 'FALLENWERKZEUG' => 'DESTROY_TRAP'];

    /**
     * What a wand or tool needs to be used, for the browser: the target kind ('tile', 'monster', 'wall', ...) to aim
     * at, whether it works in the web version yet, a second item to pick, or how often it still works on this level.
     */
    public static function toolUse(array $item, callable $charges): ?array
    {
        $p = Items::get($item['id']);
        $spell = self::toolSpell($item);
        if ($spell !== null) return ['target' => Magic::targetKind($spell), 'ready' => Magic::implemented($spell)];
        return match ($p['key']) {
            'SPITZHACKE', 'SCHAUFEL', 'ANGEL' => ['target' => 'tool', 'ready' => true],
            'SEIL', 'SEIL_MAGISCH' => ['target' => null, 'ready' => true],
            'KALLIGRAFIE_SET' => ['pick' => 'SCROLL', 'ready' => true],
            'KESSEL' => ['charges' => $charges()['cauldron'], 'ready' => true],
            'BUCH' => ['charges' => $charges()['spellbook'], 'ready' => true],
            default => null,
        };
    }

    /** The spell a wand, a spell tool or a generic charged item casts */
    private static function toolSpell(array $item): ?string
    {
        $p = Items::get($item['id']);
        if ($p['type'] === 'BASTON') return Items::spellKey($p['a1']);
        if (isset(self::TOOL_SPELLS[$p['key']])) return self::TOOL_SPELLS[$p['key']];
        if ($p['key'] === 'FORCE_SHIELD') return 'SHIELD';
        if ($p['quality'] === 'CHARGED' && $p['use'] === 'USE' && $p['a2'] > 0) return Items::spellKey($p['a2']);
        return null;
    }

    /**
     * ActivateItem for wands and tools (itemtest.pbi):
     *  - wands (#ITEMTYPE_BASTON) cast their spell (attri1) as item spell of level 5 + power x 3 (x 5 with
     *    thaumaturgy), no mana; after a cast they break with 20/10/5 % by power. Not with "no magic items".
     *  - pickaxe: breaks a boulder (stones, steel balls, an emerald) or a block of ice next to me;
     *    shovel: digs up a found treasure or an unmarked grave on or next to me; both wear by 1..10 unless
     *    spelunker / treasure hunter. Not with paws.
     *  - lockpicks, frozen lightning, trap toolkit: open / lightning bolt / destroy trap at level 1, wear by 1..10.
     *  - fishing rod: once per water tile up to 2 away, (15 + luck) % (x 2 survivalist): 95 % a fish, else an old boot.
     *  - rope: climb down a shaft (the plain rope stays there).
     *  - cauldron / libram: a random potion / a new scroll, once per level.
     *  - calligraphy set: copies a scroll (one charge); charged items (clover, prism, sleeping powder, force
     *    shield) cast their spell (attri2) with level attri3 for one charge.
     * @return ?bool  null if the item is none of these, else whether the turn ends
     */
    private static function useTool(array &$me, Level $level, int $gameId, int $slot, ?array $target, ?int $with): ?bool
    {
        $c = &$me['character'];
        $item = $c['inventory'][$slot];
        $p = Items::get($item['id']);
        $key = $p['key'];
        $say = fn(string $msg, ?string $arg = null, string $color = 'WHITE') => self::event($gameId, $me['id'], $msg, $arg, $color);
        $spell = self::toolSpell($item);
        $isTool = $spell !== null || in_array($key, ['SPITZHACKE', 'SCHAUFEL', 'ANGEL', 'SEIL', 'SEIL_MAGISCH', 'KALLIGRAFIE_SET', 'KESSEL', 'BUCH'], true);
        if (!$isTool) return null;
        $magical = $p['type'] === 'BASTON' || $p['quality'] === 'CHARGED' || in_array($key, ['KESSEL', 'BUCH', 'ZAUBEREI'], true);
        if ($magical && Inventory::has($c, 'NO_MAGIC_ITEMS')) {
            $say('MESSAGE_0801', null, 'RED');
            return false;
        }
        if (in_array($key, ['SPITZHACKE', 'SCHAUFEL', 'ANGEL', 'SEIL', 'SEIL_MAGISCH'], true) && Inventory::has($c, 'PAWS')) {
            $say('MESSAGE_0803', null, 'RED');
            return false;
        }
        // DamagePlayerItem by 1..10; a tool worn out is gone
        $wear = function (int $at, ?int $damage = null) use (&$c, $say) {
            foreach (Inventory::wear($c, $at, $damage ?? rnd(9) + 1) as $e) $say(...$e);
            if ($c['inventory'][$at]['durability'] <= 0) Inventory::take($c, $at);
        };
        // the tool's slot after a spell (a spell may add or take items): marked, then looked up
        $find = function () use (&$c): ?int {
            foreach ($c['inventory'] as $n => $it) {
                if (!empty($it['using'])) { unset($c['inventory'][$n]['using']); return $n; }
            }
            return null;
        };

        if ($spell !== null) {
            if ($p['type'] === 'BASTON') {
                $power = 5 + max(1, $item['power']) * (Inventory::has($c, 'THAUMATURGIE') ? 5 : 3);
            } elseif (isset(self::TOOL_SPELLS[$key])) {
                $power = 1;
            } else {
                $power = $key === 'FORCE_SHIELD' ? 25 : max(1, $p['a3']);
            }
            $c['inventory'][$slot]['using'] = true;
            $r = null;
            $ends = self::castWith($me, $level, $gameId, function (array &$me, array &$monsters, array $effects) use ($spell, $target, $level, $power, &$r) {
                return $r = Magic::cast($me, $spell, $target, $level, $monsters, $effects, null, $power);
            });
            $at = $find();
            if ($at === null) return $ends;
            if ($p['type'] === 'BASTON') {
                if ($r['cast'] && rnd(99) + 1 <= self::WAND_BREAK[min(3, max(1, $item['power']))]) {
                    Inventory::take($c, $at);
                    $say('MESSAGE_0034', null, 'RED');
                }
            } elseif (isset(self::TOOL_SPELLS[$key])) {
                if ($r['cast']) $wear($at);
            } else {                                        // charged: one charge, cast or not
                if (--$c['inventory'][$at]['status'] <= 0) Inventory::take($c, $at);
            }
            return $ends;
        }

        switch ($key) {
            case 'SPITZHACKE':
            case 'SCHAUFEL':
                if ($target === null) throw new GameError('Ziel fehlt');
                [$tx, $ty] = $target;
                $d = abs($tx - $me['x']) + abs($ty - $me['y']);
                $fg = $level->inBounds($tx, $ty) ? $level->getFg($tx, $ty) : -1;
                if ($key === 'SPITZHACKE') {               // select_field(#LOS_IMPASSABLE_TILE, 1, #SELECT_BOULDER)
                    if ($d !== 1 || ($fg !== F('ROCK') && $fg !== F('ICE'))) {
                        $say('MESSAGE_0233', null, 'RED');
                        return false;
                    }
                    if ($fg === F('ROCK')) {                 // Destroy_Boulder
                        $level->clearTile($tx, $ty);
                        if (!self::floorItem($gameId, (int)$me['depth'], $tx, $ty)) {
                            self::putItem($gameId, (int)$me['depth'], $tx, $ty, Magic::boulderLoot((int)$me['depth']));
                        }
                        $say('MESSAGE_0247', Combat::args(['fx' => [$tx, $ty, (int)$me['depth'], 0]]));
                    } elseif (!Fields::prop($level->getBg($tx, $ty), 'water') && rnd(1)) {
                        $level->setTile($tx, $ty, $level->getBg($tx, $ty), F('TRICKLE'));   // Destroy_Iceblock: meltwater
                    } else {
                        $level->clearTile($tx, $ty);
                    }
                    if (!Inventory::has($c, 'SPELUNKER')) $wear($slot);
                    return true;
                }
                // select_field(#LOS_NORMAL, 1, #SELECT_DIG_SITE): Dig_Treasure
                if ($d > 1 || ($fg !== F('HIDDEN_TREASURE2') && $fg !== F('UNMARKED_GRAVE'))) {
                    $say('MESSAGE_0233', null, 'RED');
                    return false;
                }
                $i = $level->idx($tx, $ty);
                $level->setTile($tx, $ty, $level->floorType, $level->stat1[$i], $level->stat2[$i]);
                $say('MESSAGE_0248', null, 'YELLOW');
                self::score($me, 'DIG_TREASURE');
                if (!Inventory::has($c, 'SCHATZJAEGER')) $wear($slot);
                return true;

            case 'ANGEL':
                if ($target === null) throw new GameError('Ziel fehlt');
                [$tx, $ty] = $target;
                if (max(abs($tx - $me['x']), abs($ty - $me['y'])) > 2 || !$level->inBounds($tx, $ty)
                    || !Magic::inSight($level, $me['x'], $me['y'], $tx, $ty)) {
                    $say('MESSAGE_0233', null, 'RED');
                    return false;
                }
                if ($level->getFg($tx, $ty) !== F('POND') && !Fields::prop($level->getBg($tx, $ty), 'water')) {
                    $say('MESSAGE_0497', null, 'RED');
                    return false;
                }
                $i = $level->idx($tx, $ty);
                if ($level->stat1[$i] !== 0) {
                    $say('MESSAGE_0494');
                    return false;
                }
                $level->stat1[$i] = 1;
                $chance = 15 + Character::luck($c);
                if (Inventory::has($c, 'UEBERLEBEN')) $chance *= 2;
                if (rnd(99) < $chance) {
                    $catch = rnd(99) < 95 ? Items::spawn(Items::id('FISCH'))
                        : ['durability' => intdiv(rnd(Items::get(Items::id('STIEFEL1'))['durability']), 2)] + Items::spawn(Items::id('STIEFEL1'));
                    if (Inventory::add($c, $catch) === null) $say('MESSAGE_0428', null, 'RED');
                    $say('MESSAGE_0496');
                } else {
                    $say('MESSAGE_0495');
                }
                // the rod wears by 1 + (max - durability) / (dexterity x 2)
                $wear($slot, 1 + intdiv($p['durability'] - $item['durability'], max(1, Character::dexterity($c) * 2)));
                return true;

            case 'SEIL':
            case 'SEIL_MAGISCH':
                if (!self::climbDown($me, $level, $gameId)) return false;
                if ($key === 'SEIL') Inventory::removeOne($me['character'], $slot);   // the plain rope stays in the shaft
                return true;

            case 'KESSEL':
            case 'BUCH':
                if ($key === 'BUCH' && Inventory::has($c, 'ILLITERATE')) {
                    $say('MESSAGE_0015', null, 'RED');
                    return false;
                }
                $counter = $key === 'KESSEL' ? 'cauldron' : 'spellbook';
                if ($level->charges[$counter] <= 0) {
                    $say('MESSAGE_0049', Combat::args(['' => '1']), 'RED');
                    return false;
                }
                $made = $key === 'KESSEL' ? Items::spawn(Items::randomOfType('POTION', true, 1)) : Items::spawn(Items::id('SCHRIFTROLLE'));
                if (!self::giveItem($me, $gameId, $made)) return false;
                $level->charges[$counter]--;
                if ($key === 'BUCH') $say('MESSAGE_1108');
                return $key === 'BUCH';                     // the cauldron costs no turn

            case 'KALLIGRAFIE_SET':
                if (Inventory::has($c, 'ILLITERATE')) {
                    $say('MESSAGE_0015', null, 'RED');
                    return false;
                }
                if ($with === null || !isset($c['inventory'][$with]) || Items::get($c['inventory'][$with]['id'])['type'] !== 'SCROLL') {
                    $say('MESSAGE_0876', null, 'YELLOW');
                    return false;
                }
                $c['inventory'][$with]['amount']++;
                if (--$c['inventory'][$slot]['status'] <= 0) Inventory::take($c, $slot);
                $say('MESSAGE_0877', null, 'YELLOW');
                return false;
        }
        return null;
    }

    /** ClimbDown (activate_skills.pbi): on a mine shaft down to the next level, arriving at its entrance */
    private static function climbDown(array &$me, Level $level, int $gameId): bool
    {
        if (!empty($me['creature'])) return false;          // summoned creatures stay with their summoner
        if ($level->getFg($me['x'], $me['y']) !== F('SHAFT')) {
            self::event($gameId, $me['id'], 'MESSAGE_1097', null, 'RED');
            return false;
        }
        self::event($gameId, $me['id'], 'MESSAGE_0005', null, 'BLUE');
        $me['depth']++;
        return true;
    }

    /** Put an item (the whole stack) on the floor where the player stands (DropItem) */
    public static function drop(string $token, int $slot): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($slot): bool {
            self::slot($me, $slot);
            $item = $me['character']['inventory'][$slot];
            if (($item['duration'] ?? 0) > 0) {                // a conjured item vanishes when dropped
                Inventory::take($me['character'], $slot);
                self::event($gameId, $me['id'], Items::get($item['id'])['hash'] . '_name+MESSAGE_0257', null, 'BLUE');
                return false;
            }
            if (self::floorItem($gameId, $me['depth'], $me['x'], $me['y']) || !self::itemFits($level, $me['x'], $me['y'])) {
                self::event($gameId, $me['id'], 'MESSAGE_0233', null, 'RED');
                return false;
            }
            self::putItem($gameId, $me['depth'], $me['x'], $me['y'], Inventory::take($me['character'], $slot));
            return true;
        });
    }

    /** Stats that can be raised on a level up (PLAYER_STAT_1..10): [value key, maximum key or number, gain key or 1] */
    public const ADVANCE = [
        1 => ['attack', 150, 1], 2 => ['dexterity', 'dexterityLimit', 1], 3 => ['strength', 'strengthLimit', 1],
        4 => ['maxLife', 'lifeLimit', 'lifeGain'], 5 => ['maxSpeed', 'speedLimit', 1], 6 => ['perception', 'perceptionLimit', 1],
        7 => ['luck', 'luckLimit', 1], 8 => ['maxMana', 'manaLimit', 'manaGain'], 9 => ['power', 'powerLimit', 1],
        10 => ['circle', 15, 1],
    ];

    /**
     * Choose the improvement of a level up (DoLevelUpScreen). Needs no turn, but every other action waits
     * until all level ups are chosen.
     */
    public static function advance(string $token, int $stat): void
    {
        if (!isset(self::ADVANCE[$stat])) throw new GameError('Ungültige Verbesserung');
        db()->beginTransaction();
        try {
            $me = self::player($token, true);
            $c = &$me['character'];
            if ($c === null || !empty($c['dead'])) throw new GameError('Kein lebender Charakter');
            if (($c['levelUps'] ?? 0) < 1) throw new GameError('Keine Verbesserung offen');
            if (Curses::has($c, 'NAMENLOS')) throw new GameError('Der namenlose Fluch verhindert jede Verbesserung');
            if ($stat >= 8 && Inventory::has($c, 'NO_MAGIC')) throw new GameError('Ohne Magie nicht möglich');
            [$key, $max, $gain] = self::ADVANCE[$stat];
            $max = is_int($max) ? $max : $c[$max];
            $gain = is_int($gain) ? $gain : $c[$gain];
            if ($c[$key] >= $max) throw new GameError('Schon am Maximum');
            $c[$key] += $gain;
            if ($stat === 4) $c['life'] += $gain;
            if ($stat === 8) $c['mana'] += $gain;
            if ($stat === 10 && Inventory::has($c, 'FREIE_MAGIE')) $c['freeMagic'][] = $c['circle'];   // SelectFreeMagic
            $c['levelUps']--;
            unset($c);
            q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($me['character']), $me['id']]);
            self::event($me['game_id'], $me['id'], 'PLAYER_STAT_' . $stat . '+ +#', (string)$me['character'][$key], 'GREEN');
            self::bumpVersion($me['game_id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    /**
     * PlayerEnterLevel, first visit of a level: a level up (not after falling through a trapdoor) and the
     * bonuses of some skills (scroll, arrows, mercenary pay, natural mana, visions of the rooms).
     */
    private static function enterLevel(array &$me, int $gameId, Level $level, bool $allowLevelUp): void
    {
        $c = &$me['character'];
        $depth = (int)$me['depth'];
        $c['inWater'] = false;                              // on the stairs
        // under the open sky (World\Outdoor): daylight, see everything, vampires weakened
        if (LevelTypes::outdoor($level->type)) $c['outdoor'] = true;
        else unset($c['outdoor']);
        if (LevelMods::has($level, LevelMods::MAGICAL_DARKNESS)) $c['darkness'] = true;
        else unset($c['darkness']);
        // a special level: its picture and text on every arrival (DisplaySpecialLevelText)
        $arrival = LevelTypes::isSpecial($level->type) ? LevelTypes::arrival($level->type) : null;
        if ($arrival && empty($c['creature'])) {
            // the whole text as the log line and the title of the picture screen ('@': no text below it)
            self::event($gameId, $me['id'], implode('+ +', $arrival['text']), Combat::args(['pic' => $arrival['pic'], 'text' => '@']), 'CYAN');
        }
        // the level modifiers, on every arrival (levelmodtext: on the picture of a shadowy hall)
        if (empty($c['creature'])) foreach ($level->mods as $mod) {
            if (!isset(LevelMods::TEXT[$mod])) continue;
            self::event($gameId, $me['id'], implode('+ +', LevelMods::TEXT[$mod]), Combat::args(['pic' => '../pb/tiles/fsi1.jpg', 'text' => '@']), 'PINK');
        }
        if (in_array($depth, $c['explored'] ?? [], true)) return;
        $c['explored'][] = $depth;
        $c['levelsExplored'] = ($c['levelsExplored'] ?? 0) + 1;
        Score::event($c, 'NEW_LEVEL');
        $c['udjatBen'] = true;
        if ($allowLevelUp) self::levelUp($me, $gameId, true);

        $give = function (int $id, int $amount = -1) use (&$me, $gameId) {
            if (count($me['character']['inventory'] ?? []) < Inventory::size($me['character'])) self::giveItem($me, $gameId, Items::spawn($id, $amount));
        };
        if (Inventory::has($c, 'ARCANE_WRITINGS')) $give(Items::id('SCHRIFTROLLE'));
        if (Inventory::has($c, 'PFEILMACHER')) {
            $special = ['KOECHER', 'PFEILE_SCHWARZ', 'ZAUBERPFEIL', 'PFEIL1', 'PFEIL2', 'PFEIL3', 'PFEIL4'][rnd(6)];
            $give(Items::id($special), 5 + intdiv($depth, 3));
            $give(Items::id('PFEIL'), 15 + (int)($depth * 0.75));
        }
        if (Inventory::has($c, 'SOELDNER')) {
            self::event($gameId, $me['id'], 'MESSAGE_0006+#+MESSAGE_0008', (string)($depth * 5), 'YELLOW');
            self::giveGold($me, $gameId, $depth * 5);
        }
        if (Inventory::has($c, 'NATURAL_MANA') && $c['levelsExplored'] % 2 === 0) {
            if ($c['maxMana'] < $c['manaLimit']) $c['maxMana']++;
            if ($c['mana'] < Character::maxMana($c)) $c['mana']++;
        }
        if (Inventory::has($c, 'VISIONEN') && $level->rooms) {
            $names = array_map(fn($r) => Rooms::$rooms[$r['type']]['path'] . '/name', $level->rooms);
            self::event($gameId, $me['id'], 'SKILL_Visions_name+: +' . implode('+, +', $names), null, 'CYAN');
        }
    }

    /** GivePlayerLevelUp: one more improvement to choose; stupidity may waste it, wisdom and the Udjat eye add one */
    private static function levelUp(array &$me, int $gameId, bool $modifiers): void
    {
        $c = &$me['character'];
        $c['characterLevel'] = ($c['characterLevel'] ?? 1) + 1;
        if ($modifiers) {
            if (Inventory::has($c, 'DUMM')) {
                $c['dumm'] = ($c['dumm'] ?? 0) + 1;
                if ($c['dumm'] > 4) {
                    $c['dumm'] = 0;
                    self::event($gameId, $me['id'], 'MESSAGE_0125', null, 'GREY');
                    return;
                }
            }
            if (!empty($c['udjatBen'])) {
                foreach ($c['inventory'] ?? [] as $n => $item) {
                    if (Items::get($item['id'])['key'] !== 'UDJAT' || $item['status'] <= 0) continue;
                    $c['udjatBen'] = false;
                    $c['inventory'][$n]['status']--;
                    self::event($gameId, $me['id'], 'MESSAGE_0062+MESSAGE_0063+ +MESSAGE_0064', null, 'GREEN');
                    self::levelUp($me, $gameId, false);
                    break;
                }
            }
            if (Inventory::has($c, 'WEISHEIT')) {
                $c['weisheit'] = ($c['weisheit'] ?? 0) + 1;
                if ($c['weisheit'] > 3) {
                    $c['weisheit'] = 0;
                    self::event($gameId, $me['id'], 'MESSAGE_0065+MESSAGE_0063+ +MESSAGE_0064', null, 'GREEN');
                    self::levelUp($me, $gameId, false);
                }
            }
        }
        $c['levelUps'] = ($c['levelUps'] ?? 0) + 1;
        self::event($gameId, $me['id'], 'MESSAGE_0050', null, 'GREEN');
    }

    /** Buy an item from the merchant the player stands on (DisplayMerchantScreen, "Buy Item"); no turn */
    public static function buy(string $token, int $slot): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($slot): bool {
            [$nr, $merchant] = self::merchantHere($me, $level);
            $item = $merchant['inventory'][$slot] ?? null;
            if (!$item) throw new GameError('Diese Ware gibt es nicht');
            $effects = Items::effects(self::seed($gameId));
            $price = Merchants::buyPrice($me['character'], $item, $effects);
            if ($price > $me['gold']) throw new GameError('Zu wenig Gold');
            $item['equipped'] = false;
            if (Inventory::add($me['character'], $item) === null) {
                self::event($gameId, $me['id'], 'MESSAGE_0428', null, 'RED');
                return false;
            }
            $me['gold'] -= $price;
            // the merchant's wares are identified
            if (in_array(Items::get($item['id'])['type'], ['POTION', 'MUSHROOM'], true)) Inventory::identify($me['character'], $item['id']);
            Inventory::learnScroll($me['character'], $item);
            $level->merchants[$nr]['inventory'][$slot] = null;
            self::event($gameId, $me['id'], 'MESSAGE_0437+' . self::itemLabel($item, true, $effects), null, 'YELLOW');
            return false;
        });
    }

    /** Sell an item (a bundle of ammunition, or one of a stack) to the merchant the player stands on; no turn */
    public static function sell(string $token, int $slot): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($slot): bool {
            [$nr, $merchant] = self::merchantHere($me, $level);
            self::slot($me, $slot);
            $c = &$me['character'];
            $item = $c['inventory'][$slot];
            $p = Items::get($item['id']);
            if ($p['key'] === 'BEUTEL' || ($item['duration'] ?? 0) > 0) throw new GameError('Das kauft der Händler nicht');
            if (Curses::has($c, 'DES_LEPRECHAUN')) {                 // trader.pbi: no deal under the leprechaun's curse
                self::event($gameId, $me['id'], 'MESSAGE_0007+' . self::itemLabel($item, true, Items::effects(self::seed($gameId))), null, 'WHITE');
                return false;
            }
            $free = array_search(null, $merchant['inventory'], true);
            if ($free === false) throw new GameError('Der Händler hat keinen Platz mehr');

            $effects = Items::effects(self::seed($gameId));
            $price = Merchants::sellPrice($c, $item, $effects);
            $stack = $p['type'] === 'AMMUNITION' ? max(1, $p['a1']) : 1;
            $label = self::itemLabel($item, Inventory::identified($c, $item), $effects);
            $sold = $item;
            $sold['equipped'] = false;
            if ($item['amount'] <= $stack) {
                array_splice($c['inventory'], $slot, 1);
            } else {
                $sold['amount'] = $stack;
                $c['inventory'][$slot]['amount'] -= $stack;
            }
            unset($sold['equipped']);
            $level->merchants[$nr]['inventory'][$free] = $sold;
            $me['gold'] += $price;
            if ($p['type'] === 'POTION') Inventory::identify($c, $item['id']);   // all but mushrooms
            self::event($gameId, $me['id'], 'MESSAGE_0438+' . $label, null, 'YELLOW');
            return false;
        });
    }

    /** @return array{0:int,1:array} number and data of the merchant on the player's tile */
    private static function merchantHere(array $me, Level $level): array
    {
        $i = $level->idx($me['x'], $me['y']);
        $nr = $level->stat1[$i];
        if (!Merchants::isTrader($level->fg[$i]) || !isset($level->merchants[$nr])) throw new GameError('Hier ist kein Händler');
        if (Inventory::has($me['character'], 'AUSGESTOSSEN') || Curses::has($me['character'], 'NOSFERATU')) {
            throw new GameError('Niemand will mit dir reden!');
        }
        return [$nr, $level->merchants[$nr]];
    }

    /** PlayerGetMaxSpeed: base speed with helpful winds and the song of travels, less the weight encumbrance */
    public static function maxSpeed(array $c): int
    {
        if (Curses::has($c, 'PARALYSE')) return 1;                    // paralysed: one step
        $shape = Character::shape($c);                                  // a shape has its own steps
        $enhanced = max(0, ($c['enhance'] ?? 0) - 1);                    // an enchanted creature: + level - 1 steps
        $base = ($shape ? Character::SHAPES[$shape]['speed'] : $c['maxSpeed']) * (Magic::enchantment($c, 'WINDMASTER') ? 2 : 1);     // windmaster doubles the base speed
        $speed = $base + $enhanced + Inventory::bonus($c, 'speed') - ($c['disease'] ?? 0) + Magic::enchantment($c, 'HELPFUL_WINDS') + Magic::enchantment($c, 'SONG_OF_TRAVELS')
            + Magic::enchantment($c, 'BLESSINGS_OF_THE_STARS') - Character::daylight($c);
        if (!empty($c['sneaking'])) $speed -= intdiv($speed, 3);       // sneaking: a third fewer steps
        return max(1, $speed - Inventory::encumbrance($c));
    }

    private static function slot(array $me, int $slot): void
    {
        if (!isset($me['character']['inventory'][$slot])) throw new GameError('Kein Gegenstand in diesem Fach');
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
            // the nameless curse: improvements wait until it is gone (gain_experience.pbi)
            if (($me['character']['levelUps'] ?? 0) > 0 && !Curses::has($me['character'], 'NAMENLOS')) {
                throw new GameError('Erst eine Verbesserung wählen');
            }
            $game = q('SELECT * FROM games WHERE id = ? FOR UPDATE', [$me['game_id']])->fetch();
            $gameId = (int)$game['id'];
            Monsters::$extinct = array_fill_keys(json_decode($game['extinct'] ?? '[]', true) ?: [], true);

            // a player whose turn it is but who went idle (or is still creating a character)
            // must not block everyone else
            if ((int)$game['turn_player'] !== (int)$me['id']) {
                $current = q('SELECT TIMESTAMPDIFF(SECOND, last_seen, CURRENT_TIMESTAMP) AS idle, (' . self::ALIVE . ') AS ready
                              FROM players WHERE id = ?', [$game['turn_player']])->fetch();
                if ($current && (int)$current['idle'] < self::IDLE_SECONDS && (int)$current['ready']) throw new GameError('not your turn');
            }

            $me = self::player($token, true);
            $level = self::loadLevel($gameId, (int)$me['depth']);
            $levelBefore = $level->packTiles() . $level->packMeta();
            $depthBefore = (int)$me['depth'];

            $endsTurn = $rule($me, $level, $gameId);

            if ($level->packTiles() . $level->packMeta() !== $levelBefore) self::saveLevel($level);
            if ((int)$me['depth'] !== $depthBefore) {
                // arrived on another level: entrance when going down, exit when going up
                $target = self::loadLevel($gameId, (int)$me['depth']);
                $at = $me['depth'] > $depthBefore ? $target->entrance : $target->exit;
                if (($me['arrive'] ?? null) === 'random') {           // teleported: anywhere on the level
                    for ($k = 0; $k < 500; $k++) {
                        $rx = rnd($target->size - 3) + 2;
                        $ry = rnd($target->size - 3) + 2;
                        if ($target->isEmpty($rx, $ry)) {
                            $at = ['x' => $rx, 'y' => $ry];
                            break;
                        }
                    }
                }
                unset($me['arrive']);
                $at = self::freeSpot($target, $gameId, $me['id'], $at['x'], $at['y'], $me['depth']);
                $me['x'] = $at['x'];
                $me['y'] = $at['y'];
                self::enterLevel($me, $gameId, $target, empty($me['noLevelUp']));
                unset($me['noLevelUp']);
                // the own creatures come along (PlayerEnterLevel: set creatures at the same position)
                if ($me['owner_id'] === null) {
                    foreach (q('SELECT id FROM players WHERE owner_id = ? AND ' . self::ALIVE, [$me['id']])->fetchAll(PDO::FETCH_COLUMN) as $cid) {
                        $spot = self::freeSpot($target, $gameId, (int)$cid, $me['x'], $me['y'], $me['depth']);
                        q('UPDATE players SET depth = ?, x = ?, y = ? WHERE id = ?', [$me['depth'], $spot['x'], $spot['y'], $cid]);
                    }
                }
            }
            if ($endsTurn) {
                self::endTurn($me, $gameId);
                $me['character']['speed'] = self::maxSpeed($me['character']);   // full steps for the next turn
            }
            self::checkDeath($me, $gameId);                  // killed outright (a monster's blow): the high score list
            // heavier backpack: never more steps left than the maximum (mainscreen.pbi)
            $me['character']['speed'] = min($me['character']['speed'], self::maxSpeed($me['character']));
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
        $mon = self::monsterAt($gameId, (int)$me['depth'], $x, $y, true);
        // a wolf meets a wolf, a bat a bat, a cat a feline: they become friends for ever (CheckMovement)
        if ($mon && (int)$mon['status'] !== Monsters::STATUS_FRIEND) {
            $def = Monsters::get($mon['kind']);
            $shape = Character::shape($me['character']);
            $kin = ['WOLFSHAPE' => 'WOLF', 'BATSHAPE' => 'BAT', 'CATSHAPE' => 'FELINE'][$shape] ?? null;
            if ($kin && Monsters::hasType($def, $kin)) {
                $mon['status'] = Monsters::STATUS_FRIEND;
                q('UPDATE monsters SET status = ?, duration = 0 WHERE id = ?', [Monsters::STATUS_FRIEND, $mon['id']]);
            }
        }
        if ($mon && (int)$mon['status'] === Monsters::STATUS_FRIEND) {
            // a charmed monster: walk past it (CheckMovement, "Du läufst vorbei!"); here it takes the player's
            // tile, as long as it can stand there (water monsters only in water, the others never)
            $here = $level->idx($me['x'], $me['y']);
            $water = Monsters::hasType(Monsters::get($mon['kind']), 'WATER');
            if ($water !== (bool)Fields::prop($level->bg[$here], 'water')) return false;
            q('UPDATE monsters SET x = ?, y = ? WHERE id = ?', [$me['x'], $me['y'], $mon['id']]);
            self::event($gameId, $me['id'], 'MESSAGE_0457', null, 'YELLOW');
            $mon = null;                                    // on with the tile itself
        }
        // sneaking past a monster that is not alert (CheckMovement, PlayerDoSneak): on success the player
        // stands on its tile as in the original; noticed, it wakes or becomes alert and the turn is over.
        // Bosses cannot be sneaked past.
        if ($mon && !empty($me['character']['sneaking'])) {
            foreach (['status', 'x', 'y'] as $k) $mon[$k] = (int)$mon[$k];
            if (Monsters::hasTrait(Monsters::get($mon['kind']), 'BOSSMONSTER')) {
                self::event($gameId, $me['id'], 'MESSAGE_1055', null, 'BLUE');
            } elseif (Character::sneaksPast($me['character'], $mon, true)) {
                self::event($gameId, $me['id'], 'MESSAGE_0001', null, 'BLUE');
                self::score($me, 'MONSTER_SNEAK');
                $mon = null;
            } else {
                $status = [Monsters::STATUS_NORMAL => Monsters::STATUS_ALERT, Monsters::STATUS_ASLEEP => Monsters::STATUS_NORMAL][$mon['status']] ?? $mon['status'];
                q('UPDATE monsters SET status = ? WHERE id = ?', [$status, $mon['id']]);
                self::event($gameId, $me['id'], 'MESSAGE_0002', null, 'RED');
                Magic::disruptInvisibility($me['character']);
                return true;
            }
        }
        if ($mon) return self::attackMonster($me, $level, $gameId, $mon);

        // other people block the way; summoned creatures walk over everyone, and everyone over them (in the
        // original no figure blocks another: CheckMovement only looks for monsters)
        $other = ($me['owner_id'] ?? null) === null && q('SELECT 1 FROM players WHERE game_id = ? AND depth = ? AND x = ? AND y = ? AND id <> ?
            AND owner_id IS NULL AND ' . self::ALIVE, [$gameId, $me['depth'], $x, $y, $me['id']])->fetchColumn();
        if ($other) return false;

        // stuck in a spider web? (CheckMovement) a burning torch or candle burns it, else dexterity may tear it
        $here = $level->idx($me['x'], $me['y']);
        if ($level->fg[$here] === F('NET')) {
            $torch = array_values(array_filter(Inventory::equipped($me['character'], 'LIGHT'),
                fn($l) => in_array(Items::get($l['id'])['key'], ['FACKEL1', 'FACKEL2', 'CANDLE'], true)));
            $aura = Magic::enchantment($me['character'], 'FIREAURA') ? Magic::spell('FIREAURA')['hash'] . '_name' : null;
            if ($torch || $aura) {                         // a torch or the aura of fire burns the web
                $level->clearTile($me['x'], $me['y']);
                self::event($gameId, $me['id'], 'MESSAGE_burn_web', Combat::args(['x' => '@' . ($aura ?? Items::get($torch[0]['id'])['hash'] . '_name')]));
            } elseif (rnd(99) + 1 < 10 + Character::dexterity($me['character']) * 5) {
                self::event($gameId, $me['id'], 'MESSAGE_0860');
            } else {
                self::event($gameId, $me['id'], 'MESSAGE_0861');
                return true;
            }
        }

        // a trap not found yet may be spotted before stepping on it (stays where it is)
        $fg = $level->fg[$i];
        if (Traps::isTrap($fg) && $level->stat2[$i] > -1 && $level->stat2[$i] < Traps::findSkill($me['character'], (int)$me['depth'])) {
            $level->stat2[$i] = -1;
            self::event($gameId, $me['id'], 'Du entdeckst eine Falle: +' . Fields::prop($fg, 'hash') . '_name', null, 'YELLOW');
            self::score($me, 'TRAP_DETECT');
            return false;
        }

        switch ($level->fg[$i]) {
            case F('WATERMONSTER'):
                // a monster lurking under the water rises (CheckMovement); the step is lost, the turn goes on
                $hash = Monsters::byNumber($level->stat1[$i]);
                $def = $hash ? Monsters::find($hash) : null;
                if (!$def || !Monsters::hasType($def, 'WATER')) $def = Monsters::random($level->depth, false, true);   // fix invalid monsters
                $status = LevelMods::has($level, LevelMods::ALERTED_MONSTERS) ? Monsters::STATUS_ALERT : $level->stat2[$i];
                $level->fg[$i] = 0;
                $level->stat1[$i] = $level->stat2[$i] = 0;
                if ($def) {
                    [$container, $item] = Monsters::treasure($def);
                    self::insertMonster($gameId, (int)$me['depth'], ['kind' => $def['hash'], 'x' => $x, 'y' => $y, 'hp' => $def['life'],
                        'status' => $status, 'skilldrop' => rnd(999), 'container' => $container, 'item' => $item]);
                    self::event($gameId, $me['id'], $def['hash'] . '+ taucht aus dem Wasser auf!',
                        Combat::args(['hop' => [$x, $y, (int)$me['depth']]]), 'RED');
                }
                return false;

            case F('QUESTIONMARK'):
                self::exploreRoom($me, $level, $gameId, $x, $y);
                return false;

            case F('ICE'):
                // a block of ice: break it with an attack, or hurt yourself on it
                if (rnd(99) + 1 < Combat::meleeAttack($me['character']) - intdiv((int)$me['depth'], 2)
                    || Magic::enchantment($me['character'], 'FIREAURA')) {
                    $level->clearTile($x, $y);
                } else {
                    self::event($gameId, $me['id'], 'MESSAGE_0003', null, 'BLUE');
                    self::hurt($me, $gameId, 1, 'COLD', 'TILE_Ice_name');
                }
                return true;

            case F('PORTCULIS2'):
                // a closed portcullis (CheckMovement): bats and birds fly through, the ethereal pass; else lift it
                // (strength x 4 %, lock picking always; paws cannot). The turn is over, the step not taken.
                $c = $me['character'];
                if (Magic::enchantment($c, 'BATSHAPE') || Magic::enchantment($c, 'BIRDSHAPE') || Magic::enchantment($c, 'ETHERALNESS')) break;
                if (Inventory::has($c, 'PAWS')) {
                    self::event($gameId, $me['id'], 'MESSAGE_0799');
                } elseif (rnd(99) + 1 < Character::strength($c) * 4 || Inventory::has($c, 'SCHLOESSER_OEFFNEN')) {
                    self::event($gameId, $me['id'], 'MESSAGE_0829');
                    $level->fg[$i] = F('PORTCULIS1');
                } else {
                    self::event($gameId, $me['id'], 'MESSAGE_0827');
                }
                return true;

            case F('DOOR2'):
                // opening a door costs no step; lock picking opens locked (not reinforced) doors
                if (Inventory::has($me['character'], 'PAWS')) {
                    self::event($gameId, $me['id'], 'MESSAGE_0800');
                } elseif ($level->stat1[$i] === 2 || Inventory::has($me['character'], 'SCHLOESSER_OEFFNEN')) {
                    if ($level->stat1[$i] === 1) self::event($gameId, $me['id'], 'MESSAGE_0524');
                    else {
                        $level->fg[$i] = F('OPEN_DOOR');
                        self::score($me, 'OPEN_DOOR');
                    }
                } else {
                    self::event($gameId, $me['id'], 'MESSAGE_0185');
                }
                return false;

            case F('HIDDEN_TREASURE'):
                // get_chance(#CHANCE_TREASURE) < PlayerGetFindTreasureSkill (placeholder value)
                if (rnd(99) + 1 < 20 + Character::perception($me['character']) * 2) {
                    $level->fg[$i] = F('HIDDEN_TREASURE2');
                    self::score($me, 'FOUND_HIDDEN_TREASURE');
                    return false;
                }
                return null;
        }

        // undead that rise from bones (CheckMovement): not while the song of death plays; under the curse of
        // Hades all bones rise (a random bone lurker without loot). The step and the rest of the turn are lost.
        if ($fg && Fields::prop($fg, 'hasBones') && !Magic::enchantment($me['character'], 'SONG_OF_DEATH')) {
            $hash = Monsters::byNumber($level->stat1[$i]);
            $def = $hash ? Monsters::find($hash) : null;
            $loot = true;
            if (!$def && Curses::has($me['character'], 'DES_HADES')) {
                $def = Monsters::random($level->depth, false, false, true);
                $loot = false;
            }
            if ($def) {
                $level->fg[$i] = 0;                         // cleartile: the floor (or the water) stays
                $level->stat1[$i] = $level->stat2[$i] = 0;
                [$container, $item] = $loot ? Monsters::treasure($def) : [0, 0];
                self::insertMonster($gameId, (int)$me['depth'], ['kind' => $def['hash'], 'x' => $x, 'y' => $y, 'hp' => $def['life'],
                    'status' => LevelMods::has($level, LevelMods::ALERTED_MONSTERS) ? Monsters::STATUS_ALERT : Monsters::STATUS_NORMAL,
                    'skilldrop' => $loot ? rnd(999) : Monsters::LATE_SPAWN,
                    'container' => $container, 'item' => $item]);
                self::event($gameId, $me['id'], $def['hash'] . '+ erhebt sich aus den Knochen!',
                    Combat::args(['hop' => [$x, $y, (int)$me['depth']]]), 'RED');
                $me['character']['speed'] = 0;
                return true;
            }
        }
        return null;
    }

    /**
     * Walking into an unexplored room (#FIELD_QUESTIONMARK): with Visions the room is only described
     * the first time, else it is explored: its contents appear and the boss rooms pull the explorer in.
     */
    private static function exploreRoom(array &$me, Level $level, int $gameId, int $x, int $y): void
    {
        $room = Rooms::at($level, $x, $y);
        if (!$room) return;
        $tpl = Rooms::$rooms[$room['type']];
        $info = Combat::args(['pic' => $tpl['picture'] ? '../pb/' . $tpl['path'] . '/' . $tpl['picture'] : '', 'text' => '@' . $tpl['path'] . '/text']);

        if ($room['visions'] && Inventory::has($me['character'], 'VISIONEN')) {
            foreach ($level->rooms as $n => $r) if ($r['nr'] === $room['nr']) $level->rooms[$n]['visions'] = false;
            self::event($gameId, $me['id'], 'SKILL_Visions_name+: +' . $tpl['path'] . '/name', $info, 'CYAN');
            return;
        }

        $out = Rooms::explore($level, $room, (int)$me['depth'] + Character::luck($me['character']));
        self::score($me, 'ROOM_EXPLORED');
        foreach ($out['monsters'] as $m) {
            $taken = q('SELECT 1 FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $me['depth'], $m['x'], $m['y']])->fetchColumn();
            if (!$taken) self::insertMonster($gameId, (int)$me['depth'], $m);
        }
        foreach ($out['items'] as $it) {
            if (!self::floorItem($gameId, $me['depth'], $it['x'], $it['y'])) self::putItem($gameId, $me['depth'], $it['x'], $it['y'], $it['item']);
        }
        if ($out['enter']) {
            $me['x'] = $out['enter']['x'];
            $me['y'] = $out['enter']['y'];
        }
        self::event($gameId, $me['id'], $tpl['path'] . '/name', $info, 'CYAN');
    }

    /** @return bool true = turn ends */
    private static function activateTile(array &$me, Level $level, int $gameId): bool
    {
        $i = $level->idx($me['x'], $me['y']);
        // the teleporter to a special level below is a way down like the stairs (GetExitTileID)
        if ($level->fg[$i] !== F('STAIRS_DOWN') && LevelTypes::isExit($level->fg[$i]) && empty($me['character']['creature'])
            && $me['x'] === $level->exit['x'] && $me['y'] === $level->exit['y']) {
            self::event($gameId, $me['id'], 'MESSAGE_0005');
            $me['depth']++;
            return true;
        }
        // creatures follow their summoner and take no stairs themselves (PlayerActivateTile: LevelLink And Not creature_typ)
        if (!empty($me['character']['creature']) && Fields::prop($level->fg[$i], 'levelLink')) return false;
        $swift = Inventory::has($me['character'], 'SWIFT');

        // an item on the floor is picked up first (objekt)
        $floor = self::floorItem($gameId, $me['depth'], $me['x'], $me['y']);
        if ($floor && !(Inventory::has($me['character'], 'UNAUFMERKSAM') && Items::get($floor['item']['id'])['type'] === 'MUSHROOM')) {
            $item = $floor['item'];
            if (Items::get($item['id'])['key'] === 'BEUTEL') {
                if (!Curses::has($me['character'], 'DES_LEPRECHAUN')) {
                    self::event($gameId, $me['id'], 'MESSAGE_0006+#+MESSAGE_0008', (string)$item['amount'], 'YELLOW');
                }
                self::giveGold($me, $gameId, $item['amount']);      // under the leprechaun's curse the bag is gone
            } elseif (!self::giveItem($me, $gameId, $item)) {
                return false;
            }
            q('DELETE FROM floor_items WHERE id = ?', [$floor['id']]);
            return !$swift;
        }

        // a trader: the browser shows his wares while the player stands here; leaving the shop ends the turn
        if (Merchants::isTrader($level->fg[$i])) {
            if (Inventory::has($me['character'], 'AUSGESTOSSEN') || Curses::has($me['character'], 'NOSFERATU')) {
                self::event($gameId, $me['id'], 'MESSAGE_0327');
            }
            return true;
        }

        // chests and gold under water (PlayerActivateTile: by the background); the water stays
        $bg = $level->bg[$i];
        if ($bg === F('WATER_CHEST') || $bg === F('WATER_GREEN_CHEST')) {
            self::openChest($me, $level, $gameId);
            return !$swift;
        }
        if ($bg === F('WATER_GOLD')) {
            $level->setTile($me['x'], $me['y'], F('WATER'));
            self::findGold($me, $gameId);
            return !$swift;
        }

        switch ($level->fg[$i]) {
            case F('GOLD'):
                $level->clearTile($me['x'], $me['y']);
                self::findGold($me, $gameId);
                return true;

            case F('TRICKLE'):
                // a trickle of rain water: a drink (not for vampires)
                if (Inventory::has($me['character'], 'VAMPIRISM')) return false;   // nothing happens, the turn goes on
                self::event($gameId, $me['id'], 'MESSAGE_0700', null, 'YELLOW');
                Inventory::drink($me['character'], 10);
                $level->clearTile($me['x'], $me['y']);
                return true;

            case F('POND'):
                // the well (PlayerCheckSpecialField, special_field.pbi): drink your fill (not vampires) and fill
                // every waterskin; ends the turn either way
                $c = &$me['character'];
                if (!Inventory::has($c, 'VAMPIRISM')) {
                    $c['thirst'] = 0;
                    self::event($gameId, $me['id'], 'MESSAGE_0011', Combat::args(['anim' => [$me['x'], $me['y'], (int)$me['depth'], 'drink']]), 'BLUE');
                }
                foreach ($c['inventory'] ?? [] as $n => $item) {
                    $p = Items::get($item['id']);
                    if ($p['key'] === 'WASSERSCHLAUCH') $c['inventory'][$n]['status'] = $p['a1'];
                }
                unset($c);
                return true;

            case F('CHEST'):
            case F('BLUECHEST2'):
            case F('GREENCHEST2'):
                self::openChest($me, $level, $gameId);
                return !$swift;

            case F('GREENCHEST1'):
                self::event($gameId, $me['id'], 'MESSAGE_0978', null, 'BLUE');
                return false;

            case F('BLUECHEST1'):
                self::event($gameId, $me['id'], 'MESSAGE_0977', null, 'BLUE');
                return false;

            case F('SANKTUM'):
                return self::sanctum($me, $level, $gameId);

            case F('NEXUS'):
                return self::nexus($me, $level, $gameId);

            case F('ALTAR'):
                return self::altar($me, $level, $gameId);

            case F('FOUNTAIN_BLUE'):
            case F('FOUNTAIN_RED'):
                return self::fountain($me, $level, $gameId);

            case F('STAFFPIECE'):
                // a piece of the staff (PlayerActivateTile): found for the whole party
                $staff = self::staff($gameId);
                $piece = $level->stat1[$i];
                if ($piece >= 1 && $piece <= 9 && !in_array($piece, $staff['found'], true)) {
                    $staff['found'][] = $piece;
                    sort($staff['found']);
                    q('UPDATE games SET staff = ? WHERE id = ?', [json_encode($staff), $gameId]);
                }
                $level->clearTile($me['x'], $me['y']);
                self::event($gameId, $me['id'], 'MESSAGE_0238', null, 'YELLOW');
                return !$swift;

            case F('TREE3'): case F('TREE4'): case F('TREE5'): case F('TREE6'):
                // a fruit tree: shaken once, (20 + luck x 5) % an apple
                if ($level->stat1[$i] === 1) return false;
                $level->stat1[$i] = 1;
                if (rnd(99) + 1 < 20 + Character::luck($me['character']) * 5
                    && Inventory::add($me['character'], Items::spawn(Items::id('APFEL'))) !== null) {
                    self::event($gameId, $me['id'], 'MESSAGE_0311', null, 'YELLOW');
                }
                return true;

            case F('SWITCH1'):
                // a switch: opens the locked doors next to the way out (the last level link of the level)
                self::event($gameId, $me['id'], 'MESSAGE_0389', null, 'WHITE');
                $level->fg[$i] = F('SWITCH2');
                $link = null;
                for ($x = 1; $x <= $level->size; $x++) for ($y = 1; $y <= $level->size; $y++) {
                    if (Fields::prop($level->getFg($x, $y), 'levelLink')) $link = [$x, $y];
                }
                if ($link) foreach ([[-1, 0], [1, 0], [0, -1], [0, 1]] as [$dx, $dy]) {
                    if ($level->getFg($link[0] + $dx, $link[1] + $dy) === F('DOOR2')) $level->fg[$level->idx($link[0] + $dx, $link[1] + $dy)] = F('OPEN_DOOR');
                }
                return false;

            case F('ALE_KEG'):
                // an ale keg: a drink of ale (like a beer from the backpack), stat1 drinks left; it may make drunk,
                // less so the strong (special_field.pbi: 2 x 35 - strength x 5, 10..90 %)
                $beer = Items::get(Items::id('BIER'));
                Inventory::drink($me['character'], $beer['a1']);
                self::event($gameId, $me['id'], 'ITEM_Beer_name', Combat::args(['anim' => [$me['x'], $me['y'], (int)$me['depth'], 'drink']]), 'YELLOW');
                if (100 - (rnd(99) + 1) < max(10, min(90, $beer['a2'] * 2 - Character::strength($me['character']) * 5))) {
                    $me['character']['drunk'] = Character::drunk($me['character']) + rnd($beer['a2']) + 1;
                }
                if (--$level->stat1[$i] <= 0) $level->clearTile($me['x'], $me['y']);
                return true;

            case F('WOUNDED_HERO2'):
                self::event($gameId, $me['id'], 'MESSAGE_0513', null, 'YELLOW');
                return false;

            case F('AMBOSS'):
                // the anvil of the forge mends everything; one time in five it breaks (PlayerCheckSpecialField)
                foreach ($me['character']['inventory'] ?? [] as $n => $item) {
                    $max = Items::get($item['id'])['durability'];
                    if ($max) $me['character']['inventory'][$n]['durability'] = $max;
                }
                self::event($gameId, $me['id'], 'MESSAGE_0412', null, 'GREY');
                if (rnd(99) + 1 < 20) {
                    $level->clearTile($me['x'], $me['y']);
                    self::event($gameId, $me['id'], 'MESSAGE_0413', null, 'GREY');
                }
                return true;

            case F('STAIRS_DOWN'):
                self::event($gameId, $me['id'], 'MESSAGE_0005');
                $me['depth']++;
                return true;

            case F('TELEPORTER'):                         // with the teleport shield: only when wanted
                if (!Magic::enchantment($me['character'], 'TELEPORT_SHIELD')) return false;
                self::teleporter($me, $level, $gameId);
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

    // ---- room people and things: the magic lamp, the wounded hero, the helpful wizard, the altar of the gods ----

    /** The gods a character may worship (an altar of the gods hears only them) */
    private const GODS = ['GOTT_DES_KRIEGES', 'GOTT_DES_TODES', 'GOETTIN_DER_WEISHEIT', 'GOETTIN_DER_HEILUNG', 'GOTT_DER_GEHEIMNISSE', 'GOTT_DES_REICHTUMS'];

    /**
     * The dialog of the tile one stands on (people.pbi, pick_inventory.pbi): the genie of the magic lamp
     * (magic_lamp), the wounded hero (wounded_hero), the helpful wizard (helpful_wizard: the mana teacher with
     * stat1 = 2), the altar of the gods (altar: an item to sacrifice). The browser shows it on Space and sends
     * the choice (choose).
     */
    private static function choiceHere(array $me, Level $level): ?array
    {
        $c = $me['character'];
        if ($c === null || !empty($c['creature'])) return null;
        $i = $level->idx($me['x'], $me['y']);
        $fg = $level->fg[$i];
        if ($fg === F('PEDESTAL_MAGIC_LAMP')) {
            return ['kind' => 'lamp', 'title' => 'MESSAGE_0989', 'text' => ['MESSAGE_0990', 'MESSAGE_1000'],
                'options' => array_map(fn($n) => "WISH_$n", range(0, 7))];
        }
        if ($fg === F('WOUNDED_HERO1')) {
            return ['kind' => 'hero', 'title' => 'MESSAGE_0508', 'text' => ['MESSAGE_0509'],
                'options' => ['MESSAGE_0510', 'MESSAGE_0511', 'MESSAGE_0507', 'MESSAGE_0512']];
        }
        if ($fg === F('TRAINER8') && $level->stat1[$i] === 2) {
            $refused = Combat::has($c, 'AUSGESTOSSEN') || Curses::has($c, 'NOSFERATU');
            return ['kind' => 'wizard', 'title' => 'MESSAGE_0338', 'text' => [$refused ? 'MESSAGE_0327' : 'MESSAGE_0339'],
                'options' => $refused ? [] : ['MESSAGE_0340', 'MESSAGE_0341', 'MESSAGE_0342', 'MESSAGE_0343']];
        }
        if ($fg === F('ALTAR2')) {
            $godless = !array_filter(self::GODS, fn($g) => Combat::has($c, $g));
            $text = $godless ? 'MESSAGE_0655' : ($level->stat1[$i] > 0 ? null : 'MESSAGE_0654');
            return ['kind' => 'altar', 'title' => 'MESSAGE_0523', 'text' => $text ? [$text] : [], 'options' => [],
                'items' => !$text, 'min' => self::sacrificeValue($c, (int)$me['depth'])];
        }
        return null;
    }

    /** altar: the least value of a gift, 7 gold per level (half for the favoured of the gods, half again for acolytes) */
    private static function sacrificeValue(array $c, int $depth): int
    {
        $min = $depth * 7;
        if (Combat::has($c, 'FAVOURED_OF_THE_GODS')) $min = intdiv($min, 2);
        if (Combat::has($c, 'AKOLYTH')) $min = intdiv($min, 2);
        return $min;
    }

    /**
     * The choice in the dialog of the tile one stands on (choiceHere): a wish, how to help the hero, what the
     * wizard shall do, which item to sacrifice (an inventory slot). One turn.
     */
    public static function choose(string $token, int $option): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($option): bool {
            $choice = self::choiceHere($me, $level);
            if (!$choice) throw new GameError('Hier ist niemand');
            if ($choice['kind'] === 'altar') return self::sacrifice($me, $level, $gameId, $option);
            if ($option < 0 || $option >= count($choice['options'])) throw new GameError('Diese Wahl gibt es nicht');
            return match ($choice['kind']) {
                'lamp' => self::wish($me, $level, $gameId, $option),
                'hero' => self::woundedHero($me, $level, $gameId, $option),
                'wizard' => self::helpfulWizard($me, $level, $gameId, $option),
            };
        });
    }

    /**
     * altar (pick_inventory.pbi): an item worth at least sacrificeValue is taken, the gods grant a level up and
     * the altar has one gift less (stat1). Too little: not heard. The godless and an altar without gifts left: a word.
     */
    private static function sacrifice(array &$me, Level $level, int $gameId, int $slot): bool
    {
        $c = &$me['character'];
        $i = $level->idx($me['x'], $me['y']);
        if (!array_filter(self::GODS, fn($g) => Combat::has($c, $g))) {
            self::event($gameId, $me['id'], 'MESSAGE_0655', null, 'TEAL');
            return true;
        }
        if ($level->stat1[$i] <= 0) {
            self::event($gameId, $me['id'], 'MESSAGE_0654', null, 'TEAL');
            return true;
        }
        $item = $c['inventory'][$slot] ?? null;
        if (!$item) throw new GameError('Kein Gegenstand');
        $value = Merchants::value($item, Inventory::identified($c, $item), Items::effects(self::seed($gameId)));
        if ($value >= self::sacrificeValue($c, (int)$me['depth'])) {
            if ($item['equipped']) $c['inventory'][$slot]['equipped'] = false;
            Inventory::removeOne($c, $slot);
            self::event($gameId, $me['id'], 'MESSAGE_0012', self::glow($me, 'BLESSINGS_OF_THE_STARS'), 'TEAL');
            self::levelUp($me, $gameId, true);
            $level->stat1[$i]--;
        } else {
            self::event($gameId, $me['id'], 'MESSAGE_0013', null, 'RED');
        }
        return true;
    }

    /**
     * wounded_hero: a healing potion (one that heals or truly heals), the spell "heal others" (2 mana) or five
     * healing herbs save him: he thanks, stays as the friendly hero and gives an uncommon treasure (level + 5).
     * "I cannot help you": nothing. The turn ends.
     */
    private static function woundedHero(array &$me, Level $level, int $gameId, int $option): bool
    {
        $c = &$me['character'];
        $success = false;
        if ($option === 0) {
            $effects = Items::effects(self::seed($gameId));
            foreach ($c['inventory'] ?? [] as $n => $item) {
                if (Items::get($item['id'])['type'] === 'POTION' && in_array($effects[$item['id']] ?? null, ['HEAL', 'TRUE_HEALING'], true)) {
                    Inventory::removeOne($c, $n);
                    $success = true;
                    break;
                }
            }
            if (!$success) self::event($gameId, $me['id'], 'MESSAGE_0517', null, 'WHITE');
        } elseif ($option === 1) {
            if (!Magic::canCast($c, 'HEAL_OTHERS')) self::event($gameId, $me['id'], 'MESSAGE_0516', null, 'WHITE');
            elseif ($c['mana'] < 2) self::event($gameId, $me['id'], 'MESSAGE_0194', null, 'WHITE');
            else {
                $c['mana'] -= 2;
                $success = true;
            }
        } elseif ($option === 2) {
            foreach ($c['inventory'] ?? [] as $n => $item) {
                if ($item['id'] === Items::id('KRAEUTER') && $item['amount'] >= 5) {
                    for ($k = 0; $k < 5; $k++) Inventory::removeOne($c, $n);
                    $success = true;
                    break;
                }
            }
            if (!$success) self::event($gameId, $me['id'], 'MESSAGE_0502', null, 'RED');
        }
        if ($success) {
            $c['inventory'] = array_values($c['inventory']);
            self::event($gameId, $me['id'], 'MESSAGE_0514+ +MESSAGE_0515', self::glow($me, 'HEAL'), 'WHITE');
            $level->fg[$level->idx($me['x'], $me['y'])] = F('WOUNDED_HERO2');
            self::giveItem($me, $gameId, Items::spawn(Items::uncommonTreasure((int)$me['depth'] + 5)));
        }
        return true;
    }

    /**
     * helpful_wizard: kills every monster of the level, destroys every trap, opens the locked doors and green
     * chests, or heals completely (life, mana, curses, poison, disease) - then he vanishes. Not for outcasts.
     */
    private static function helpfulWizard(array &$me, Level $level, int $gameId, int $option): bool
    {
        $c = &$me['character'];
        $depth = (int)$me['depth'];
        $level->clearTile($me['x'], $me['y']);
        switch ($option) {
            case 0:
                q('DELETE FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $depth]);
                self::event($gameId, $me['id'], 'MESSAGE_1047', null, 'WHITE');
                break;
            case 1:
                for ($x = 1; $x <= $level->size; $x++) for ($y = 1; $y <= $level->size; $y++) {
                    if (Fields::prop($level->getFg($x, $y), 'isTrap')) $level->clearTile($x, $y);
                }
                self::event($gameId, $me['id'], 'MESSAGE_1046', null, 'WHITE');
                break;
            case 2:
                for ($x = 1; $x <= $level->size; $x++) for ($y = 1; $y <= $level->size; $y++) {
                    $k = $level->idx($x, $y);
                    if ($level->fg[$k] === F('GREENCHEST1')) $level->fg[$k] = F('GREENCHEST2');
                    if ($level->fg[$k] === F('DOOR2')) $level->fg[$k] = F('DOOR1');
                }
                self::event($gameId, $me['id'], 'MESSAGE_1048', null, 'WHITE');
                break;
            default:
                self::restore($c);
                self::event($gameId, $me['id'], 'MESSAGE_0046', self::glow($me, 'HEAL'), 'WHITE');
        }
        self::event($gameId, $me['id'], 'MESSAGE_0344', null, 'WHITE');
        return true;
    }

    /** Full life and mana, no curses, poison or disease (the wizard's healing, the first wish) */
    private static function restore(array &$c): void
    {
        Curses::remove($c);
        $c['poison'] = 0;
        $c['disease'] = $c['diseaseTurns'] = 0;
        $c['life'] = Character::maxLife($c);
        $c['mana'] = Character::maxMana($c);
    }

    /**
     * magic_lamp: the genie grants a wish - for good with (45 + luck x 4) %, else it turns against the wisher.
     * The lamp is gone from its pedestal. 0 life and mana (or the curse of Vexx), 1 gold and valuables (or golden
     * dragons, golems and mimics around), 2 experience (or monsters around), 3 the way down (or trapdoors around),
     * 4 all enemies dead (or all of them undead), 5 immortality for 40 turns (or turned to stone), 6 freedom for
     * the genie (the lamp to keep, or walls and an angry djinn), 7 nothing.
     */
    private static function wish(array &$me, Level $level, int $gameId, int $wish): bool
    {
        $c = &$me['character'];
        $depth = (int)$me['depth'];
        [$x, $y] = [$me['x'], $me['y']];
        $good = 45 + Character::luck($c) * 4 > rnd(99) + 1;
        $level->fg[$level->idx($x, $y)] = F('PEDESTAL_EMPTY');
        self::event($gameId, $me['id'], "WISH_$wish", Combat::args(['fx' => [$x, $y, $depth, Magic::spell('SUMMON_DJINNI')['icon'] ?? 0]]), 'CYAN');
        if ($wish === 7) return true;

        // who and what is where: monsters (all their tiles) and players
        $occupied = [];
        $monsters = q('SELECT id, x, y, kind FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetchAll();
        foreach ($monsters as $m) foreach (Monsters::cells($m) as [$cx, $cy]) if ($level->inBounds($cx, $cy)) $occupied[$level->idx($cx, $cy)] = true;
        foreach (q('SELECT x, y FROM players WHERE game_id = ? AND depth = ? AND ' . self::ALIVE, [$gameId, $depth])->fetchAll() as $p) {
            $occupied[$level->idx((int)$p['x'], (int)$p['y'])] = true;
        }
        $empty = fn(int $tx, int $ty) => $level->inBounds($tx, $ty) && !$level->fg[$level->idx($tx, $ty)]
            && !Fields::prop($level->bg[$level->idx($tx, $ty)], 'blockWalk') && !isset($occupied[$level->idx($tx, $ty)]);
        $spawn = function (?array $m, int $tx, int $ty, int $status, ?int $hp = null) use ($level, $gameId, $depth, &$occupied, $empty) {
            if (!$m || isset(Monsters::$extinct[$m['hash']])) return;
            foreach (Monsters::cells(['kind' => $m['hash'], 'x' => $tx, 'y' => $ty]) as [$cx, $cy]) if (!$empty($cx, $cy)) return;
            self::insertMonster($gameId, $depth, ['kind' => $m['hash'], 'x' => $tx, 'y' => $ty, 'hp' => $hp ?? $m['life'],
                'status' => $status, 'skilldrop' => Monsters::LATE_SPAWN]);
            foreach (Monsters::cells(['kind' => $m['hash'], 'x' => $tx, 'y' => $ty]) as [$cx, $cy]) $occupied[$level->idx($cx, $cy)] = true;
        };
        // the room before the pedestal: x - 2 .. x + 3, y - 1 .. y + 4 (not the wisher's tile)
        $around = [];
        for ($i = -2; $i <= 3; $i++) for ($j = -1; $j <= 4; $j++) if ($i || $j) $around[] = [$x + $i, $y + $j];

        switch ($wish) {
            case 0:
                if ($good) {
                    self::restore($c);
                    $c['hunger'] = $c['thirst'] = 0;
                } else {
                    Curses::add($c, 'VEXX', max(40, $depth));
                    self::event($gameId, $me['id'], Curses::name('VEXX'), null, 'RED');
                }
                break;
            case 1:
                if ($good) {
                    for ($i = -2; $i <= 3; $i++) for ($j = -1; $j <= 4; $j++) {
                        if ($empty($x + $i, $y + $j + 1)) $level->fg[$level->idx($x + $i, $y + $j + 1)] = F('GOLD');
                    }
                } else {
                    foreach ([[1, 0], [-1, 0], [1, 1], [-1, 1]] as [$dx, $dy]) if ($level->inBounds($x + $dx, $y + $dy)) $level->clearTile($x + $dx, $y + $dy);
                    foreach ($around as [$tx, $ty]) {
                        switch (rnd(5)) {
                            case 0: $spawn(Monsters::find('monsters/goldendragon/'), $tx, $ty, Monsters::STATUS_NORMAL); break;
                            case 1: $spawn(Monsters::find('monsters/crystalgolem/'), $tx, $ty, Monsters::STATUS_NORMAL); break;
                            case 2: $spawn(Monsters::find('monsters/mimic/'), $tx, $ty, Monsters::STATUS_NORMAL); break;
                            case 3: if ($empty($tx, $ty)) $level->fg[$level->idx($tx, $ty)] = F('GOLD'); break;
                            case 4: $spawn(Monsters::find('monsters/ambergolem/'), $tx, $ty, Monsters::STATUS_NORMAL); break;
                        }
                    }
                }
                break;
            case 2:
                if ($good) self::levelUp($me, $gameId, true);
                else foreach ($around as [$tx, $ty]) $spawn(Monsters::random($depth), $tx, $ty, Monsters::STATUS_NORMAL);
                break;
            case 3:
                if ($good) {
                    [$me['x'], $me['y']] = [$level->exit['x'], $level->exit['y']];
                } else {
                    // trapdoors on the open tiles around (walls stay)
                    foreach ($around as [$tx, $ty]) {
                        if ($level->inBounds($tx, $ty) && !$level->isImpassable($tx, $ty) && !isset($occupied[$level->idx($tx, $ty)])) {
                            $level->setTile($tx, $ty, $level->floorType, F('TRAPDOOR2'), rnd(99));
                        }
                    }
                }
                break;
            case 4:
                if ($good) {
                    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND status <> ?', [$gameId, $depth, Monsters::STATUS_FRIEND]);
                } else {
                    foreach ($monsters as $m) {
                        if (Monsters::hasType(Monsters::get($m['kind']), 'UNDEAD')) continue;
                        $u = Monsters::random($depth, false, false, false, 'UNDEAD');
                        if ($u) q('UPDATE monsters SET kind = ?, hp = ? WHERE id = ?', [$u['hash'], $u['life'], $m['id']]);
                    }
                }
                break;
            case 5:
                if ($good) {
                    Magic::addEnchantment($c, 'INVULNERABILITY', 1, 40, -1);
                    Magic::addEnchantment($c, 'WARD_AGAINST_MAGIC', 20, 40, -1);
                } else {
                    self::petrify($me, $gameId);
                }
                break;
            case 6:
                if ($good) {
                    self::putItem($gameId, $depth, $x, $y, Items::spawn(Items::id('WUNDERLAMPE')));
                } else {
                    // walls around the room, and the djinn in it
                    for ($i = 1; $i <= 5; $i++) {
                        foreach ([[$x + $i - 3, $y - 1], [$x - 2, $y + $i - 2], [$x + 2, $y + $i - 2], [$x + $i - 3, $y + 4]] as [$wx, $wy]) {
                            if (!$level->inBounds($wx, $wy)) continue;
                            $level->setTile($wx, $wy, F('WALL3'));
                            q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $depth, $wx, $wy]);
                            unset($occupied[$level->idx($wx, $wy)]);
                        }
                    }
                    $djinn = Monsters::find('monsters/djinn/');
                    if ($djinn) {
                        q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $depth, $x, $y + 2]);
                        unset($occupied[$level->idx($x, $y + 2)]);
                        if ($level->inBounds($x, $y + 2)) $level->setTile($x, $y + 2, $level->floorType);
                        $spawn($djinn, $x, $y + 2, Monsters::STATUS_ALERT, max($djinn['life'], $depth * 4));
                    }
                }
                break;
        }
        return true;
    }

    /**
     * Telekinesis (check_spells.pbi: gold(), chest(), objekt() on the target tile): gold, a chest - also under
     * water - and an item on the floor come to the caster as if he stood there.
     */
    private static function telekinesis(array &$me, Level $level, int $gameId, int $x, int $y): void
    {
        [$ox, $oy] = [$me['x'], $me['y']];
        [$me['x'], $me['y']] = [$x, $y];                    // (the pick-up works on "my" tile)
        $i = $level->idx($x, $y);
        if (in_array($level->bg[$i], [F('WATER_CHEST'), F('WATER_GREEN_CHEST')], true)) {
            self::openChest($me, $level, $gameId);
        } elseif ($level->bg[$i] === F('WATER_GOLD')) {
            $level->setTile($x, $y, F('WATER'));
            self::findGold($me, $gameId);
        }
        if ($level->fg[$i] === F('GOLD')) {
            $level->clearTile($x, $y);
            self::findGold($me, $gameId);
        } elseif (in_array($level->fg[$i], [F('CHEST'), F('BLUECHEST2'), F('GREENCHEST2')], true)) {
            self::openChest($me, $level, $gameId);
        }
        $floor = self::floorItem($gameId, $me['depth'], $x, $y);
        if ($floor) {
            $item = $floor['item'];
            if (Items::get($item['id'])['key'] === 'BEUTEL') {
                if (!Curses::has($me['character'], 'DES_LEPRECHAUN')) {
                    self::event($gameId, $me['id'], 'MESSAGE_0006+#+MESSAGE_0008', (string)$item['amount'], 'YELLOW');
                }
                self::giveGold($me, $gameId, $item['amount']);
                q('DELETE FROM floor_items WHERE id = ?', [$floor['id']]);
            } elseif (self::giveItem($me, $gameId, $item)) {
                q('DELETE FROM floor_items WHERE id = ?', [$floor['id']]);
            }
        }
        [$me['x'], $me['y']] = [$ox, $oy];                  // (the action saves the level)
    }

    /** PetrifyPlayer: stone skin against it (sense of earth, the protection spell), the gods' favour, luck - or stone */
    private static function petrify(array &$me, int $gameId): void
    {
        $c = &$me['character'];
        if (Magic::enchantment($c, 'PROTECTION_PETRIFY') || Inventory::has($c, 'ERDE_SPUEREN')) {
            self::event($gameId, $me['id'], 'MESSAGE_0266', null, 'GREY');
        } elseif (Inventory::has($c, 'FAVOURED_OF_THE_GODS') && rnd(1)) {
            self::event($gameId, $me['id'], 'MESSAGE_0429+ (+SKILL_Favoured_of_the_Gods_name+)', null, 'YELLOW');
        } elseif (rnd(99) + 1 <= min(Character::luck($c) * 10, 90)) {
            self::event($gameId, $me['id'], 'MESSAGE_0429', null, 'RED');
        } else {
            self::event($gameId, $me['id'], 'SPELL_Petrify_name+!', null, 'RED');
            $c['petrified'] = max(1, $c['life']);            // a statue: stone to flesh brings it back with this life
            $c['life'] = 0;
        }
    }

    /**
     * sonderfeld: a headstone (stat1 = 1: not yet searched) holds for 30 % an ambush of the undead, gold or an
     * item; a laboratory a potion and a bookcase a scroll, (20 + luck x 5) % (searched once, stat1 = 1; with room
     * in the backpack; the leprechaun's curse finds nothing). Each search ends the turn.
     */
    private static function search(array &$me, Level $level, int $gameId, int $type): bool
    {
        $c = &$me['character'];
        $i = $level->idx($me['x'], $me['y']);
        $depth = (int)$me['depth'];
        if ($type === F('HEADSTONE')) {
            if ($level->stat1[$i] !== 1) return false;
            $level->stat1[$i] = 0;
            if (rnd(99) + 1 >= 30) {
                self::event($gameId, $me['id'], 'MESSAGE_0445', null, 'WHITE');
                return true;
            }
            $r = rnd(7);
            if ($r <= 2) {
                self::event($gameId, $me['id'], 'MESSAGE_0004', null, 'RED');
                self::ambush($me, $level, $gameId, Monsters::random($depth, false, false, false, 'UNDEAD'));
            } elseif ($r <= 4) {
                self::findGold($me, $gameId);
            } elseif (count($c['inventory'] ?? []) < Inventory::size($c)) {
                self::giveItem($me, $gameId, Items::spawn(Items::mundaneTreasure($depth)));
            }
            return true;
        }
        if ($level->stat1[$i] === 1 || count($c['inventory'] ?? []) >= Inventory::size($c)) return false;
        if (Curses::has($c, 'DES_LEPRECHAUN')) {
            self::event($gameId, $me['id'], 'MESSAGE_0007', null, 'GREY');
            return true;
        }
        $level->stat1[$i] = 1;
        if (rnd(99) + 1 < 20 + Character::luck($c) * 5) {
            $id = $type === F('LABORATORY2') ? Items::randomOfType('POTION', true, $depth) : Items::id('SCHRIFTROLLE');
            self::giveItem($me, $gameId, Items::spawn($id));
        }
        return true;
    }

    // ---- holy places and fountains (PlayerActivateTile, special_field.pbi) ------------------------

    /** Spell picture over the player, for the event of a holy place */
    private static function glow(array $me, string $spell): string
    {
        return Combat::args(['fx' => [$me['x'], $me['y'], (int)$me['depth'], Magic::spell($spell)['icon'] ?? 0]]);
    }

    /**
     * Sanctum: heals fully (Akolyth: also mana, poison and enchantments); the goddesses of healing and
     * wisdom give two points of max life / mana once per player. stat1: charges in the low 4 bits,
     * above them one bit per player who got the gift. Godless characters are ignored.
     */
    private static function sanctum(array &$me, Level $level, int $gameId): bool
    {
        $c = &$me['character'];
        $i = $level->idx($me['x'], $me['y']);
        $healer = Combat::has($c, 'GOETTIN_DER_HEILUNG');
        $wise = Combat::has($c, 'GOETTIN_DER_WEISHEIT');
        $acolyte = Combat::has($c, 'AKOLYTH');
        if ($c['life'] >= Character::maxLife($c) && !$acolyte && !$healer && !$wise) return false;
        if (Combat::has($c, 'GOTTLOS') || Curses::has($c, 'DES_OSIRIS')) {   // godless or under the curse of Osiris
            self::event($gameId, $me['id'], 'MESSAGE_0143');
            return false;
        }
        $bit = (1 << $me['seat']) * 16;
        if (($healer || $wise) && !($level->stat1[$i] & $bit)) {
            $level->stat1[$i] += $bit;
            if ($healer) {
                $c['maxLife'] = min($c['maxLife'] + 2, $c['lifeLimit']);
                $c['life'] = min($c['life'] + 2, Character::maxLife($c));
                self::event($gameId, $me['id'], 'MESSAGE_0323', null, 'YELLOW');
            }
            if ($wise) {
                $c['maxMana'] = min($c['maxMana'] + 2, $c['manaLimit']);
                $c['mana'] = min($c['mana'] + 2, Character::maxMana($c));
                self::event($gameId, $me['id'], 'MESSAGE_0324', null, 'YELLOW');
            }
        }
        $used = false;
        if ($c['life'] < Character::maxLife($c) || $wise) {
            $used = true;
            $c['life'] = Character::maxLife($c);
        }
        if ($acolyte) {
            $used = true;
            Magic::terminate($c, fn($e) => $e['source'] === 0);
            $c['poison'] = 0;
            [$c['disease'], $c['diseaseTurns']] = [0, 0];
            Curses::remove($c);
            $c['mana'] = Character::maxMana($c);
        }
        if (!$used) return false;
        self::event($gameId, $me['id'], 'TILE_Sanctum_name', self::glow($me, 'HEAL'), 'CYAN');
        $level->stat1[$i]--;
        if (($level->stat1[$i] & 15) === 0) {
            self::event($gameId, $me['id'], 'MESSAGE_0259', null, 'BLUE');
            $level->clearTile($me['x'], $me['y']);
        }
        return true;
    }

    /** Nexus (the pentagram): refills the mana and ends all own enchantments; 3 charges */
    private static function nexus(array &$me, Level $level, int $gameId): bool
    {
        $c = &$me['character'];
        if ($c['mana'] >= Character::maxMana($c) || Combat::has($c, 'DISJUNCT')) return false;
        if (Curses::has($c, 'DES_SETH')) return false;                 // the curse of Seth: the nexus does not work
        $c['mana'] = Character::maxMana($c);
        Magic::terminate($c, fn($e) => $e['source'] === 0);
        self::event($gameId, $me['id'], 'TILE_Nexus_name', self::glow($me, 'MANA'), 'CYAN');
        $i = $level->idx($me['x'], $me['y']);
        $level->stat1[$i]--;
        if ($level->stat1[$i] <= 0) {
            self::event($gameId, $me['id'], 'MESSAGE_0258', null, 'BLUE');
            $level->clearTile($me['x'], $me['y']);
        }
        return true;
    }

    /**
     * Holy altar: a pious character (acolyte or follower of a god) gets the blessing of the god,
     * power 15 (doubled for acolytes and the favoured of the gods); the altar is used up.
     */
    private static function altar(array &$me, Level $level, int $gameId): bool
    {
        $c = &$me['character'];
        $has = fn(string $k) => Combat::has($c, $k);
        $gods = ['GOETTIN_DER_HEILUNG', 'GOETTIN_DER_WEISHEIT', 'GOTT_DES_KRIEGES', 'GOTT_DER_GEHEIMNISSE',
                 'GOTT_DES_REICHTUMS', 'GOTT_DES_TODES', 'AKOLYTH'];
        $god = null;
        foreach ($gods as $g) if ($has($g)) { $god = $g; break; }
        if ($god === null) {
            self::event($gameId, $me['id'], 'MESSAGE_0143', null, 'BLUE');
            return false;
        }
        $level->fg[$level->idx($me['x'], $me['y'])] = 0;
        $power = 15;
        if ($has('AKOLYTH')) $power *= 2;
        if ($has('FAVOURED_OF_THE_GODS')) $power *= 2;
        $spell = match ($god) {
            'GOETTIN_DER_HEILUNG' => 'EASE_PAIN', 'GOETTIN_DER_WEISHEIT' => 'WARD_AGAINST_MAGIC',
            'GOTT_DES_KRIEGES' => 'POWER_STRIKE', 'GOTT_DER_GEHEIMNISSE' => 'WITCH_SIGHT',
            'GOTT_DES_REICHTUMS' => 'MIDAS_TOUCH', 'GOTT_DES_TODES' => 'VAMPIRIC_AURA', default => 'LUCK_SPELL',
        };
        if ($god === 'GOETTIN_DER_HEILUNG') $c['life'] = min(Character::maxLife($c), $c['life'] + $power);
        elseif ($god === 'GOTT_DES_REICHTUMS') self::giveGold($me, $gameId, $power * 10);
        else Magic::addEnchantment($c, $spell, $power, $power, -1);
        self::event($gameId, $me['id'], 'MESSAGE_0145+ (+' . Magic::spell($spell)['hash'] . '_name+)', self::glow($me, $spell), 'CYAN');
        return false;
    }

    /**
     * Fountain: a drink (red = blood), then the roll of the fountain plus luck decides:
     * permanent loss, foul water, a water demon, poison, a curse, gold, invisibility, mana, healing
     * or a permanent gain. The fountain runs dry.
     */
    private static function fountain(array &$me, Level $level, int $gameId): bool
    {
        $c = &$me['character'];
        $i = $level->idx($me['x'], $me['y']);
        Inventory::drink($c, 80, $level->fg[$i] === F('FOUNTAIN_RED'));
        $say = function (string $msg, ?string $arg = null, string $color = 'WHITE') use ($me, $gameId) {
            self::event($gameId, $me['id'], $msg, $arg, $color);
        };
        $spell = function (string $key, int $power) use (&$c, $say, $me) {
            $first = true;
            Inventory::castItemSpell($c, $key, $power, function (string $msg, ?string $arg = null, string $color = 'WHITE') use ($say, $me, $key, &$first) {
                if ($first && $arg === null && isset(Magic::all()[$key])) $arg = self::glow($me, $key);
                $first = false;
                $say($msg, $arg, $color);
            });
        };
        $roll = max(0, min(100, $level->stat1[$i] + Character::luck($c)));
        if ($roll <= 7) {
            $spell(['LOSE_MAGIC_RESIST', 'LOSE_MANA', 'LOSE_POISON_RESIST', 'LOSE_LIFE'][rnd(3)], 1);
        } elseif ($roll <= 25) {
            if (!Combat::has($c, 'GIFTRESISTENZ') && !Combat::has($c, 'TOUGHNESS')) {
                $c['hunger'] = ($c['hunger'] ?? 0) + 100;
                $c['thirst'] = ($c['thirst'] ?? 0) + 100;
                $say('MESSAGE_0038', null, 'RED');
            } else {
                $skill = Combat::has($c, 'TOUGHNESS') ? 'TOUGHNESS' : 'GIFTRESISTENZ';
                $say('MESSAGE_0038+ (+' . Skills::$byId[Skills::id($skill)]['hash'] . '_name+)', null, 'YELLOW');
            }
        } elseif ($roll <= 30) {
            self::ambush($me, $level, $gameId, Monsters::find('monsters/waterdemon/'));
        } elseif ($roll <= 40) {
            Inventory::addPoison($c, (int)$me['depth']);
            $say('MESSAGE_0040', null, 'GREEN');
        } elseif ($roll <= 50) {
            $say('MESSAGE_0029+: +' . Curses::name(Curses::add($c, null, (int)$me['depth'])), null, 'GREY');
        } elseif ($roll <= 60) {
            $say('MESSAGE_FOUNTAIN_GOLD', null, 'YELLOW');
            self::findGold($me, $gameId);
        } elseif ($roll <= 64) {
            $say('MESSAGE_0444', null, 'PURPLE');
            $spell('INVISIBILITY', 15);
        } elseif ($roll <= 74) {
            $spell('MANA', 1);
        } elseif ($roll <= 94) {
            $spell('HEAL', 10);
        } else {
            $spell(['GAIN_LIFE', 'GAIN_MAGIC_RESIST', 'GAIN_POISON_RESIST', 'GAIN_LIFE'][rnd(3)], 1);
        }
        $level->fg[$i] = F('FOUNTAIN_EMPTY');
        return false;
    }

    /** Melee attack on a monster (CheckMovement -> PlayerDoMeleeAttack). @return bool turn ends */
    private static function attackMonster(array &$me, Level $level, int $gameId, array $mon): bool
    {
        if (Combat::has($me['character'], 'KEIN_ANGRIFF')) {
            self::event($gameId, $me['id'], 'MESSAGE_0708', null, 'RED');
            return false;
        }
        if (self::fumble($me, $level, $gameId)) return true;              // CheckFumble: no blow, the turn is over
        $int = function (array $m): array {
            foreach (['id', 'x', 'y', 'hp', 'status', 'skilldrop', 'duration', 'fear', 'poison', 'container', 'item'] as $k) $m[$k] = (int)($m[$k] ?? 0);
            return $m;
        };
        $mon = $int($mon);
        $depth = (int)$me['depth'];
        // one blow (PlayerDoMeleeAttack), stored at once; true: the monster died
        $blow = function (array &$m) use (&$me, $level, $gameId, $depth): bool {
            $r = Combat::playerAttack($me['character'], $me['name'], $m, $depth, [$me['x'], $me['y']]);
            foreach ($r['events'] as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
            self::monsterHit($me, $level, $gameId, $m, $r);
            if (!isset($r['explode']) && !isset($r['iceray'])) return $r['killed'];
            // an explosive weapon: fire on the 3x3 tiles around the monster (SpawnExplosion); an ice ray weapon:
            // frost from the player up to 5 tiles on in a straight line (SpawnRay, not diagonally)
            [$mx, $my] = [$m['x'], $m['y']];
            self::castWith($me, $level, $gameId, function (array &$me, array &$monsters) use ($r, $level, $mx, $my, $depth) {
                $out = ['events' => [], 'hits' => [], 'endsTurn' => true];
                if (isset($r['explode'])) {
                    $out['events'][] = ['', Combat::args(['area' => [$mx, $my, $depth, Magic::spell('FIREBALL')['icon'] ?? 0, 1]]), 'WHITE'];
                    for ($ox = -1; $ox <= 1; $ox++) for ($oy = -1; $oy <= 1; $oy++) {
                        Magic::damageTile($me, $level, $monsters, $mx + $ox, $my + $oy, $r['explode'], 'FIRE', false, $out);
                    }
                }
                [$dx, $dy] = [$mx - $me['x'], $my - $me['y']];
                if (isset($r['iceray']) && ($dx === 0 || $dy === 0)) {
                    for ($i = 1; $i <= 5 && !$level->isImpassable($me['x'] + $i * $dx, $me['y'] + $i * $dy); $i++);
                    $i--;
                    if ($i > 0) Ranged::iceRay($me, $level, $monsters, $me['x'] + $i * $dx, $me['y'] + $i * $dy, $dx, $dy, $r['iceray'], $out);
                }
                return $out;
            });
            return $r['killed'] || !q('SELECT 1 FROM monsters WHERE id = ?', [$m['id']])->fetchColumn();
        };

        // the whirlwind attack and the sweeping style hit every monster around, the diagonals too
        // (CheckMovement: neighbours 8, 4, 7, 3, 6, 2, 5, 1); else only the one walked into
        $style = Combat::style($me['character']);
        if (Combat::has($me['character'], 'RUNDSCHLAG') || $style === 'SWEEPING_ATTACK') {
            $killed = false;
            // the swing (swing.png, movement.pbi) when more than one monster stands around
            $around = 0;
            for ($n = 1; $n <= 8; $n++) {
                if (self::monsterAt($gameId, $depth, $me['x'] + NEIGHBOUR[$n][0], $me['y'] + NEIGHBOUR[$n][1])) $around++;
            }
            if ($around > 1) self::event($gameId, $me['id'], '', Combat::args(['anim' => [$me['x'], $me['y'], $depth, 'swing']]), 'WHITE');
            foreach ([8, 4, 7, 3, 6, 2, 5, 1] as $n) {
                $row = self::monsterAt($gameId, $depth, $me['x'] + NEIGHBOUR[$n][0], $me['y'] + NEIGHBOUR[$n][1]);
                if (!$row || (int)$row['status'] === Monsters::STATUS_FRIEND || isset($struck[(int)$row['id']])) continue;
                $struck[(int)$row['id']] = true;            // a giant is hit once
                $m = $int($row);
                $dead = $blow($m);
                if ($m['id'] === $mon['id']) [$mon, $killed] = [$m, $dead];
            }
        } else {
            $killed = $blow($mon);
        }
        // more blows at the same monster: the swift blade after a hit, the fast attack, haste
        $more = [
            $style === 'SWIFTBLADE' && ($me['character']['misses'] ?? 0) === 0,
            Combat::has($me['character'], 'FLINKE_ATTACKE'),
            Magic::enchantment($me['character'], 'HASTE') > 0,
        ];
        foreach ($more as $again) if ($again && !$killed) $killed = $blow($mon);
        $r = ['killed' => $killed];

        // the monster survived: it may call reinforcements, another one of its kind next to the player
        $def = Monsters::get($mon['kind']);
        if (!$r['killed'] && Monsters::hasTrait($def, 'BACKUP') && $mon['skilldrop'] < Monsters::LATE_SPAWN && rnd(99) < 60
            && self::ambush($me, $level, $gameId, $def)) {
            self::event($gameId, $me['id'], 'MESSAGE_0036', null, 'RED');
        }
        return true;
    }

    /**
     * CheckFumble: before a blow, 5 % - 0.25 % per attack - 0.1 % per luck of a fumble; not for grandmasters, nor
     * with the mastery of the weapon in hand, nor unarmed with unarmed combat, half the time not with a shield and
     * armour mastery. The weapon is damaged (10..20), dropped next to the player, hurts the player (1 + its damage)
     * or the player cannot dodge this turn (the curse of Athene, 1 turn), or the monsters strike once more.
     * The turn is over. @return bool fumbled
     */
    private static function fumble(array &$me, Level $level, int $gameId): bool
    {
        $c = &$me['character'];
        if (Combat::has($c, 'WEAPONS_GRANDMASTERY')) return false;
        $weapons = [];
        $shield = false;
        foreach ($c['inventory'] ?? [] as $n => $i) {
            if (!$i['equipped']) continue;
            $type = Items::get($i['id'])['type'];
            if ($type === 'WEAPON') $weapons[] = $n;
            if ($type === 'SHIELD') $shield = true;
        }
        if ($shield && Combat::has($c, 'KAMPF_IN_RUESTUNG') && rnd(1)) return false;
        $slot = $weapons[0] ?? null;
        if (count($weapons) > 1 && Combat::has($c, 'TWOHANDED_FIGHTING') && rnd(1)) $slot = $weapons[1];   // the other hand
        $mastery = ['AXE' => 'AXTKAMPF', 'LONGBLADE' => 'SCHWERTKAMPF', 'POLEARM' => 'SPEERKAMPF', 'HAMMER' => 'HAMMERKAMPF'];
        if ($slot !== null) {
            $class = Items::get($c['inventory'][$slot]['id'])['class'] ?? '';
            if (isset($mastery[$class]) && Combat::has($c, $mastery[$class])) return false;
        } elseif (Combat::has($c, 'WAFFENLOSER_KAMPF')) {
            return false;
        }
        $attack = Character::attackRating($c);                       // PlayerGetAttack
        if (rnd(10000) > 500 - $attack * 25 - Character::luck($c) * 10) return false;

        for ($tries = 0; $tries < 20; $tries++) {
            $kind = $slot !== null ? rnd(4) : 2 + rnd(2);
            if ($kind === 0) {
                foreach (Inventory::wear($c, $slot, 10 + rnd(10)) as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
                self::event($gameId, $me['id'], 'MESSAGE_0841', null, 'RED');
                break;
            }
            if ($kind === 1) {
                for ($n = 0, $done = false; $n <= 4 && !$done; $n++) {
                    [$x, $y] = [$me['x'] + NEIGHBOUR[$n][0], $me['y'] + NEIGHBOUR[$n][1]];
                    if (!$level->inBounds($x, $y) || !self::itemFits($level, $x, $y) || self::floorItem($gameId, (int)$me['depth'], $x, $y)) continue;
                    $item = $c['inventory'][$slot];
                    $item['equipped'] = false;
                    array_splice($c['inventory'], $slot, 1);
                    self::putItem($gameId, (int)$me['depth'], $x, $y, $item);
                    self::event($gameId, $me['id'], 'MESSAGE_0842', null, 'RED');
                    $done = true;
                }
                if ($done) break;
                continue;                                   // nowhere to drop it: another fumble
            }
            if ($kind === 2) {
                $damage = 1 + ($slot !== null ? Items::get($c['inventory'][$slot]['id'])['a2'] : 0);
                self::event($gameId, $me['id'], 'MESSAGE_0843', null, 'RED');
                self::hurt($me, $gameId, $damage, 'NORMAL', 'MESSAGE_ROD_Fumble');
                self::checkDeath($me, $gameId);
                break;
            }
            if ($kind === 3) {
                Curses::add($c, 'DER_ATHENE', 1);
                self::event($gameId, $me['id'], 'MESSAGE_0844', null, 'RED');
                break;
            }
            self::event($gameId, $me['id'], 'MESSAGE_0845', null, 'RED');
            self::monsterTurn($me, $gameId, true);
            break;
        }
        return true;
    }

    // ---- magic --------------------------------------------------------------------------------

    /**
     * Cast a spell (PlayerCastSpell); spells with a target need the tile (x, y).
     * Without enough mana, over the limit or without a target nothing happens and the turn goes on.
     */
    public static function cast(string $token, string $spell, ?int $x, ?int $y, ?int $reagent = null): void
    {
        self::action($token, fn(array &$me, Level $level, int $gameId): bool => self::castWith($me, $level, $gameId,
            fn(array &$me, array &$monsters, array $effects) => Magic::cast($me, $spell, $x === null ? null : [$x, $y], $level, $monsters, $effects, $reagent)));
    }

    /**
     * Shoot with the equipped bow or sling (FireRangedWeapon): at the tile (x, y) in a straight line, or
     * without a target in the facing direction; $arcane: the arcane shot (1 mana instead of an arrow).
     * Without bow or fitting ammunition nothing happens and the turn goes on.
     */
    public static function shoot(string $token, ?int $x, ?int $y, bool $arcane = false): void
    {
        self::action($token, fn(array &$me, Level $level, int $gameId): bool => self::castWith($me, $level, $gameId,
            fn(array &$me, array &$monsters, array $effects) => Ranged::fire($me, $x === null ? null : [$x, $y], $level, $monsters, $arcane)));
    }

    /**
     * Throw a dagger, axe, spear, stone or steel ball from the backpack at a monster in a straight line
     * (inventory.pbi throw). A thrown weapon lands on the monster's tile or the first free one next to it
     * (neighbour 0..4); without room it is lost.
     */
    public static function throwItem(string $token, int $slot, int $x, int $y): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($slot, $x, $y): bool {
            self::slot($me, $slot);
            $depth = (int)$me['depth'];
            return self::castWith($me, $level, $gameId, function (array &$me, array &$monsters, array $effects) use ($slot, $x, $y, $level, $gameId, $depth) {
                $r = Ranged::throwItem($me, $slot, [$x, $y], $level, $monsters);
                if (isset($r['thrown'])) {
                    [$tx, $ty, $item] = $r['thrown'];
                    foreach (array_slice(NEIGHBOUR, 0, 5) as [$dx, $dy]) {
                        if (!$level->inBounds($tx + $dx, $ty + $dy) || !self::itemFits($level, $tx + $dx, $ty + $dy)
                            || self::floorItem($gameId, $depth, $tx + $dx, $ty + $dy)) continue;
                        self::putItem($gameId, $depth, $tx + $dx, $ty + $dy, $item);
                        break;
                    }
                }
                return $r;
            });
        });
    }

    /**
     * Read a scroll (UseItem #OBJECT_SCHRIFTROLLE): its spell is cast without mana; the scroll is used up
     * and its kind known when the spell works. Not with "no magic items", not when illiterate.
     */
    public static function readScroll(string $token, int $slot, ?int $x, ?int $y, ?int $reagent = null): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($slot, $x, $y, $reagent): bool {
            $c = &$me['character'];
            self::slot($me, $slot);
            $item = $c['inventory'][$slot];
            if (Items::get($item['id'])['type'] !== 'SCROLL') throw new GameError('Das ist keine Schriftrolle');
            if (Inventory::has($c, 'NO_MAGIC_ITEMS')) {
                self::event($gameId, $me['id'], 'MESSAGE_0801', null, 'RED');
                return false;
            }
            if (Inventory::has($c, 'ILLITERATE')) {
                self::event($gameId, $me['id'], 'MESSAGE_0015', null, 'RED');
                return false;
            }
            // mark the scroll: a sacrificed reagent before it in the backpack moves it up
            $c['inventory'][$slot]['reading'] = true;
            $r = null;
            $ends = self::castWith($me, $level, $gameId, function (array &$me, array &$monsters, array $effects) use ($item, $x, $y, $level, $reagent, &$r) {
                return $r = Magic::castScroll($me, $item, $x === null ? null : [$x, $y], $level, $monsters, $effects, $reagent);
            });
            foreach ($c['inventory'] as $n => $it) {
                if (empty($it['reading'])) continue;
                unset($c['inventory'][$n]['reading']);
                if (($r['special'] ?? -1) > 0) {
                    Inventory::learnScroll($c, $it);
                    Inventory::removeOne($c, $n);
                }
                break;
            }
            return $ends;
        });
    }

    /** Scroll lore: learn the spell of a scroll in the backpack, the scroll is used up; no turn */
    public static function learnScroll(string $token, int $slot): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($slot): bool {
            $c = &$me['character'];
            self::slot($me, $slot);
            $item = $c['inventory'][$slot];
            if (Items::get($item['id'])['type'] !== 'SCROLL') throw new GameError('Das ist keine Schriftrolle');
            $msg = Magic::learnScrollSpell($c, $item);
            if ($msg === null) throw new GameError('Diesen Zauber kannst du nicht lernen');
            if ($msg === 'MESSAGE_0483') {
                Inventory::learnScroll($c, $item);
                Inventory::removeOne($c, $slot);
                self::event($gameId, $me['id'], 'MESSAGE_0483+ (+' . Magic::all()[Items::scrollKey($item)]['hash'] . '_name+)', null, 'PURPLE');
            } else {
                self::event($gameId, $me['id'], $msg, null, $msg === 'MESSAGE_0015' ? 'RED' : 'BLUE');
            }
            return false;
        });
    }

    /** Free magic: choose the spell for the next circle waiting (SelectFreeMagic); any time, no turn */
    public static function freeMagic(string $token, string $spell): void
    {
        db()->beginTransaction();
        try {
            $me = self::player($token, true);
            $c = &$me['character'];
            if ($c === null || !empty($c['dead'])) throw new GameError('Kein lebender Charakter');
            Magic::learnFreeMagic($c, $spell);
            unset($c);
            q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($me['character']), $me['id']]);
            self::event($me['game_id'], $me['id'], 'SKILL_Free_Magic_name+: +' . Magic::all()[$spell]['hash'] . '_name', null, 'PURPLE');
            self::bumpVersion($me['game_id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    /**
     * SetQuickbarSlot: put a spell on a slot (1..10) of the quick bar; the same spell again empties the slot,
     * a spell is on one slot only. Any time, no turn.
     */
    /**
     * ActivateSkill: the skills with an action of their own. First aid, contact to the leylines and the
     * vampire's bat are cast like spells; the mystic attack hits a monster in a straight line for
     * 3 + depth/3 + 0..2*depth/3 (banishing) and costs 1 life; diplomacy bribes a neighbouring human,
     * dragon, demon, angel or undead (3 x its level in gold, 2 x with haggling; without $confirm only the
     * price is returned); pick pockets steals from a neighbouring human that is not alert.
     * @return array data for the browser (the price of a bribe)
     */
    public static function skill(string $token, string $skill, ?int $x, ?int $y, bool $confirm = false): array
    {
        if ($skill === 'DISMISS') {                         // a creature sets itself free (ActivateSkill #SKILL_DISMISS)
            self::action($token, function (array &$me, Level $level, int $gameId): bool {
                if (empty($me['character']['creature'])) throw new GameError('Nur eine Kreatur kann sich entlassen');
                $me['character']['dead'] = true;
                $me['character']['freed'] = true;           // set free, not died: no death notice
                $me['character']['life'] = 0;
                self::event($gameId, $me['id'], 'MESSAGE_0667', null, 'YELLOW');
                return true;
            });
            return [];
        }
        $spell = array_search($skill, Magic::SKILL_SPELLS, true);
        if ($spell !== false) {
            self::cast($token, $spell, null, null);
            return [];
        }
        if ($skill === 'KLETTERN') {                        // ClimbDown: down a mine shaft without a rope
            self::action($token, function (array &$me, Level $level, int $gameId): bool {
                if (!Combat::has($me['character'], 'KLETTERN')) throw new GameError('Diese Fertigkeit hast du nicht');
                return self::climbDown($me, $level, $gameId);
            });
            return [];
        }
        if (!in_array($skill, ['MYSTISCHE_ATTACKE', 'DIPLOMACY', 'PICK_POCKETS'], true)) throw new GameError('Unbekannte Fertigkeit');
        $out = [];
        self::action($token, function (array &$me, Level $level, int $gameId) use ($skill, $x, $y, $confirm, &$out): bool {
            $c = &$me['character'];
            if (!Combat::has($c, $skill)) throw new GameError('Diese Fertigkeit hast du nicht');
            if ($x === null || $y === null) throw new GameError('Kein Ziel');
            $depth = (int)$me['depth'];
            $row = self::monsterAt($gameId, $depth, $x, $y, true);
            $mon = null;
            if ($row) {
                $mon = $row;
                foreach (['id', 'x', 'y', 'hp', 'status', 'skilldrop', 'duration', 'fear', 'poison', 'flags', 'container', 'item'] as $k) $mon[$k] = (int)($mon[$k] ?? 0);
            }
            $def = $mon ? Monsters::get($mon['kind']) : null;
            $near = abs($x - $me['x']) + abs($y - $me['y']) === 1;

            if ($skill === 'MYSTISCHE_ATTACKE') {
                if (!Magic::inSight($level, $me['x'], $me['y'], $x, $y)) {
                    self::event($gameId, $me['id'], 'MESSAGE_0233', null, 'BLUE');
                    return false;
                }
                if ($c['life'] <= 1) {
                    self::event($gameId, $me['id'], 'MESSAGE_0409');
                    return false;
                }
                if (!$mon) {
                    self::event($gameId, $me['id'], 'MESSAGE_0246');
                    return false;
                }
                self::event($gameId, $me['id'], 'SKILL_Mystic_Attack_name', Combat::args(['shot' => [$me['x'], $me['y'], $x, $y, $depth, 'projectiles', 96, 128, 32, 32]]), 'CYAN');
                $damage = 3 + intdiv($depth, 3) + rnd(intdiv($depth * 2, 3));
                $r = Combat::damageMonster($c, $me['name'], $mon, $damage, 'BANISH', $depth);
                foreach ($r['events'] as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
                self::monsterHit($me, $level, $gameId, $mon, $r);
                self::hurt($me, $gameId, 1, 'TRUE', 'SKILL_Mystic_Attack_name');
                Magic::disruptInvisibility($c);
                self::checkDeath($me, $gameId);
                return true;
            }

            if (!$near || !$mon) {
                self::event($gameId, $me['id'], 'MESSAGE_0600', null, 'BLUE');
                return false;
            }

            if ($skill === 'DIPLOMACY') {
                $kinds = array_filter(['HUMAN', 'DRAGON', 'DEMON', 'ANGEL', 'UNDEAD'], fn($t) => Monsters::hasType($def, $t));
                if (!$kinds || $mon['status'] === Monsters::STATUS_FRIEND) {
                    self::event($gameId, $me['id'], 'MESSAGE_0750', null, 'RED');
                    return false;
                }
                $cost = (Combat::has($c, 'FEILSCHEN') ? 2 : 3) * $def['minlevel'];
                $out = ['cost' => $cost, 'monster' => $def['hash'], 'gold' => $me['gold']];
                if (!$confirm) return false;
                if ($me['gold'] < $cost) throw new GameError('Nicht genug Gold');
                $me['gold'] -= $cost;
                q('UPDATE monsters SET status = ?, duration = 0 WHERE id = ?', [Monsters::STATUS_FRIEND, $mon['id']]);
                self::event($gameId, $me['id'], '#m+: +MESSAGE_0749+ −' . $cost . ' +MESSAGE_0156', Combat::args(['m' => '@' . $def['hash']]), 'YELLOW');
                return true;
            }

            // pick pockets (stealing): humans only, once each, not alert; dexterity x 8 + luck x 6 %, blind + 50,
            // asleep + 30, at most 90 %; noticed, the monster becomes alert
            if (($mon['flags'] & Monsters::FLAG_PICKPOCKET) || Monsters::hasTrait($def, 'NOPICKPOCKET') || !Monsters::hasType($def, 'HUMAN')) {
                self::event($gameId, $me['id'], 'MESSAGE_0197', null, 'BLUE');
                return false;
            }
            if (count($c['inventory'] ?? []) >= Inventory::size($c)) {
                self::event($gameId, $me['id'], 'MESSAGE_0428', null, 'BLUE');
                return false;
            }
            if ($mon['status'] === Monsters::STATUS_ALERT) {
                self::event($gameId, $me['id'], 'MESSAGE_0522', null, 'BLUE');
                return false;
            }
            $chance = Character::dexterity($c) * 8 + Character::luck($c) * 6 + Inventory::bonus($c, 'steal')
                + ($mon['status'] === Monsters::STATUS_BLIND ? 50 : 0) + ($mon['status'] === Monsters::STATUS_ASLEEP ? 30 : 0);
            if (rnd(99) + 1 < min(90, $chance)) {
                $level2 = $def['minlevel'] + Character::luck($c);
                $luck = Character::luck($c);
                if (Monsters::hasTrait($def, 'MAGICTREASURE') && rnd(99) + 1 < 80 + $luck) $id = Items::magicTreasure($level2);
                elseif (Monsters::hasTrait($def, 'TREASURE') && rnd(99) + 1 < 50 + $luck) $id = Items::uncommonTreasure($level2);
                else $id = Items::mundaneTreasure($level2);
                self::giveItem($me, $gameId, Items::spawn($id));
                q('UPDATE monsters SET flags = flags | ? WHERE id = ?', [Monsters::FLAG_PICKPOCKET, $mon['id']]);
            } else {
                self::event($gameId, $me['id'], 'MESSAGE_0261', null, 'BLUE');
                q('UPDATE monsters SET status = ? WHERE id = ?', [Monsters::STATUS_ALERT, $mon['id']]);
            }
            return true;
        });
        return $out;
    }

    /** Gems for weapons, and what they give ammunition instead (EnchantWeapon) */
    private const AMMO_GEM = [512 => Ranged::EXPLODING, 64 => Ranged::TRUESTRIKE, 2 => Ranged::ICERAY];

    /**
     * The crafting skills (activate_skills.pbi), each one turn when it works:
     *  ALCHEMIE        slot: a mushroom becomes a random potion (alchemie); or a potion mixed with the potion
     *                  in slot $with (MixPotion: the potion (A + B) mod (n - 2) of the table, skipping both;
     *                  heroism and divinity explode, 2 fire damage)
     *  THAUMATURGIE    slot: a gem becomes a random wand or staff (CraftWand)
     *  ARCANE_WRITINGS $spell: a castable spell of circle 1..15 (no songs) becomes a scroll for circle x 15 gold
     *                  and the spell's mana (CraftScroll)
     *  SCHMIEDEKUNST / PFEILMACHER  slot: a weapon / ammunition not enchanted yet, $with: the gem to sacrifice
     *                  (EnchantWeapon; for ammunition fire aura -> exploding, light -> true strike, frost aura -> ice ray)
     */
    public static function craft(string $token, string $skill, ?int $slot, ?int $with, ?string $spell): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($skill, $slot, $with, $spell): bool {
            $c = &$me['character'];
            if (!Combat::has($c, $skill)) throw new GameError('Diese Fertigkeit hast du nicht');
            $inv = $c['inventory'] ?? [];
            $item = $slot !== null ? ($inv[$slot] ?? null) : null;
            $type = $item ? Items::get($item['id'])['type'] : null;
            $say = fn(string $msg, ?string $arg = null, string $color = 'WHITE') => self::event($gameId, $me['id'], $msg, $arg, $color);

            if ($skill === 'DRUNKEN_MASTER') {
                // BrewAlcohol (activate_skills.pbi): grapes or cherries -> wine, bread -> beer, honey -> mead, apples
                // and pears -> cider. (In the original the skill only offers drinks, which cannot be brewed, so it never
                // works; honey even gives honey. Here what was meant.)
                $brew = ['TRAUBEN' => 'WEIN', 'KIRSCHEN' => 'WEIN', 'BROT' => 'BIER', 'HONIG' => 'MEAD',
                    'APFEL' => 'CIDER', 'APFEL_GRUEN' => 'CIDER', 'BIRNE' => 'CIDER'][$item ? Items::get($item['id'])['key'] : ''] ?? null;
                if (!$brew) {
                    $say('MESSAGE_1049', null, 'RED');
                    return false;
                }
                Inventory::removeOne($c, $slot);
                self::giveItem($me, $gameId, Items::spawn(Items::id($brew)));
                self::event($gameId, $me['id'], '', Combat::args(['anim' => [$me['x'], $me['y'], (int)$me['depth'], 'drink']]), 'GREEN');
                return true;
            }

            if ($skill === 'ALCHEMIE') {
                if ($type === 'MUSHROOM') {
                    Inventory::removeOne($c, $slot);
                    self::giveItem($me, $gameId, Items::spawn(Items::randomOfType('POTION', true, 1)));
                    return true;
                }
                $other = $with !== null ? ($inv[$with] ?? null) : null;
                if ($type !== 'POTION' || !$other || $with === $slot || Items::get($other['id'])['type'] !== 'POTION') {
                    $say('MESSAGE_0727', null, 'RED');
                    return false;
                }
                $effects = Items::effects(self::seed($gameId));
                if (($effects[$item['id']] ?? null) === ($effects[$other['id']] ?? null)) {
                    $say('MESSAGE_0727', null, 'RED');
                    return false;
                }
                $list = Items::potionList();
                $n = ($item['id'] + $other['id']) % (count($list) - 2);
                $rest = array_values(array_filter($list, fn($id) => $id !== $item['id'] && $id !== $other['id']));
                $new = $rest[$n] ?? $rest[0];
                foreach ([max($slot, $with), min($slot, $with)] as $s) Inventory::removeOne($c, $s);
                if (in_array($effects[$new] ?? null, ['HEROISM', 'DIVINITY'], true)) {
                    $say('MESSAGE_0732', null, 'RED');
                    self::hurt($me, $gameId, 2, 'FIRE', 'MESSAGE_0732');
                    self::checkDeath($me, $gameId);
                } else {
                    self::giveItem($me, $gameId, Items::spawn($new));
                }
                return true;
            }

            if ($skill === 'THAUMATURGIE') {
                if ($type !== 'EMERALD') {
                    $say('MESSAGE_0605', null, 'RED');
                    return false;
                }
                Inventory::removeOne($c, $slot);
                self::giveItem($me, $gameId, Items::spawn(Items::randomOfType('BASTON', true, 150)));
                return true;
            }

            if ($skill === 'ARCANE_WRITINGS') {
                $s = $spell !== null ? (Magic::all()[$spell] ?? null) : null;
                if (!$s || $s['level'] < 1 || $s['level'] > 15 || ($s['school'] ?? null) === 'BARD' || !Magic::canCast($c, $spell)) {
                    throw new GameError('Diesen Zauber kannst du nicht aufschreiben');
                }
                $price = $s['level'] * 15;
                $mana = Magic::cost($c, $spell);
                if ($me['gold'] < $price) throw new GameError('Nicht genug Gold ({price} nötig)', ['price' => $price]);
                if ($c['mana'] < $mana) throw new GameError('Nicht genug Mana');
                if (count($inv) >= Inventory::size($c)) throw new GameError('Dein Rucksack ist voll');
                $me['gold'] -= $price;
                $c['mana'] -= $mana;
                $events = [];
                $success = Magic::trySpell($c, $spell, $events);
                foreach ($events as [$msg, $arg, $color]) $say($msg, $arg, $color);
                if (!$success) {
                    $say('MESSAGE_0758', null, 'RED');
                    return true;
                }
                $power = 1 + (intdiv($s['level'], 2) + rnd(intdiv($s['level'], 3))) * $success;
                $scroll = Items::spawn(Items::id('SCHRIFTROLLE'));
                $scroll['status'] = $s['id'];
                $scroll['power'] = $power | 256;                    // self-made
                self::giveItem($me, $gameId, $scroll);
                return true;
            }

            if ($skill === 'SCHMIEDEKUNST' || $skill === 'PFEILMACHER') {
                $ammo = $type === 'AMMUNITION';
                $base = $item ? (int)Items::get($item['id'])['enchantments'] : 0;
                $ench = $item ? (int)($item['enchantments'] ?? $base) : 0;
                $valid = ($type === 'WEAPON' && Combat::has($c, 'SCHMIEDEKUNST')) || ($ammo && Combat::has($c, 'PFEILMACHER'));
                $gem = $with !== null ? ($inv[$with] ?? null) : null;
                if (!$valid || $ench > $base || !$gem || Items::get($gem['id'])['type'] !== 'EMERALD') {
                    $say('MESSAGE_1049', null, 'BLUE');
                    return false;
                }
                $effect = (int)Items::get($gem['id'])['enchantments'];
                if ($ammo) $effect = self::AMMO_GEM[$effect] ?? $effect;
                if ($ench & $effect) {
                    $say('MESSAGE_1049', null, 'BLUE');
                    return false;
                }
                $c['inventory'][$slot]['enchantments'] = $ench | $effect | Ranged::MAGIC;
                $c['inventory'][$slot]['equipped'] = false;
                Inventory::removeOne($c, $with);
                $say('MESSAGE_0567', null, 'CYAN');
                return true;
            }
            throw new GameError('Unbekannte Fertigkeit');
        });
    }

    /** Repair a weapon or a piece of armour with the crafting skill for gold (reparieren): one turn */
    public static function repair(string $token, int $slot): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId) use ($slot): bool {
            $c = &$me['character'];
            if (!Combat::has($c, 'SCHMIEDEKUNST')) throw new GameError('Diese Fertigkeit hast du nicht');
            $item = $c['inventory'][$slot] ?? null;
            $p = $item ? Items::get($item['id']) : null;
            if (!$p || !$p['durability'] || $item['durability'] >= $p['durability']
                || !in_array($p['type'], ['WEAPON', 'HELMET', 'GLOVE', 'BOOTS', 'ARMOR', 'SHIELD', 'MASK'], true)) {
                throw new GameError('Das lässt sich nicht reparieren');
            }
            $cost = Merchants::repairCost($item, Items::effects(self::seed($gameId)));
            if ($me['gold'] < $cost) {
                self::event($gameId, $me['id'], 'MESSAGE_1096', null, 'RED');
                return false;
            }
            $me['gold'] -= $cost;
            $c['inventory'][$slot]['durability'] = $p['durability'];
            self::event($gameId, $me['id'], $p['hash'] . '_name+: repariert (−+#+ +MESSAGE_0156+)', (string)$cost, 'WHITE');
            return true;
        });
    }

    /**
     * Spell weaving (the spell book's weaving buttons): the level 1..9 and when it goes back to 1
     * (OFF never, TURN at the end of the turn, USE after a weavable spell); only with the skill, no turn.
     */
    public static function setWeaving(string $token, ?int $level, ?string $reset): void
    {
        db()->beginTransaction();
        try {
            $me = self::player($token, true);
            $c = &$me['character'];
            if ($c === null || !empty($c['dead'])) throw new GameError('Kein lebender Charakter');
            if (!Combat::has($c, 'ZAUBERWEBEN')) throw new GameError('Du beherrschst kein Zauberweben');
            if ($level !== null) $c['spellweaving'] = max(1, min(9, $level));
            if ($reset !== null) {
                if (!in_array($reset, ['OFF', 'TURN', 'USE'], true)) throw new GameError('Ungültig');
                $c['weaveReset'] = $reset;
            }
            unset($c);
            q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($me['character']), $me['id']]);
            self::bumpVersion($me['game_id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    /**
     * The teachers (people.pbi: lehrer): [the value trained, its limit, the price per point of the value,
     * how far it rises]. The price is the value x 30 (life and mana: by their gain per level; speed x 5,
     * circle x 50), a quarter less with haggling.
     */
    private const TRAINER = [
        1 => ['luck', 'luckLimit', 30, 1], 2 => ['attack', null, 30, 1], 3 => ['dexterity', 'dexterityLimit', 30, 1],
        4 => ['strength', 'strengthLimit', 30, 1], 5 => ['maxLife', 'lifeLimit', 30, 3], 6 => ['maxSpeed', 'speedLimit', 5, 1],
        7 => ['perception', 'perceptionLimit', 30, 1], 8 => ['maxMana', 'manaLimit', 30, 3], 9 => ['power', 'powerLimit', 30, 1],
        10 => ['circle', null, 50, 1],
    ];

    private static function trainerCost(array $c, int $which): int
    {
        [$stat, , $factor] = self::TRAINER[$which];
        $base = match ($which) {
            5 => intdiv($c['maxLife'], max(1, $c['lifeGain'] ?? 1)),
            8 => intdiv($c['maxMana'], max(1, $c['manaGain'] ?? 1)),
            default => $c[$stat] ?? 0,
        };
        $cost = max(1, $base) * $factor;
        return Combat::has($c, 'FEILSCHEN') ? (int)($cost * 0.75) : $cost;
    }

    /**
     * The staff of the last covenant (Game\NextStaffPiece, StaffPieceNumber, StaffPiecesFound): number of pieces
     * placed so far, the level of the next one (10..19 at first, then 10..19 more each), the pieces found, won
     */
    private static function staff(int $gameId): array
    {
        $staff = json_decode((string)q('SELECT staff FROM games WHERE id = ?', [$gameId])->fetchColumn(), true);
        if (!$staff) {
            $staff = ['number' => 0, 'next' => 10 + random_int(0, 9), 'found' => [], 'won' => false];
            q('UPDATE games SET staff = ? WHERE id = ?', [json_encode($staff), $gameId]);
        }
        return $staff;
    }

    /**
     * Put the staff together (the backpack screen, all nine pieces found): the game is won for everyone
     * (PlayerWinGame). No turn needed.
     */
    public static function assemble(string $token): void
    {
        db()->beginTransaction();
        try {
            $me = self::player($token);
            q('SELECT id FROM games WHERE id = ? FOR UPDATE', [$me['game_id']]);
            $staff = self::staff($me['game_id']);
            if (count($staff['found']) < 9) throw new GameError('Noch fehlen Teile des Stabes');
            if (!$staff['won']) {
                $staff['won'] = true;
                q('UPDATE games SET staff = ? WHERE id = ?', [json_encode($staff), $me['game_id']]);
                // PlayerWinGame: every living character goes into the high score list
                foreach (q('SELECT token FROM players WHERE game_id = ? AND owner_id IS NULL AND character_data IS NOT NULL', [$me['game_id']])->fetchAll(PDO::FETCH_COLUMN) as $t) {
                    $p = self::player($t, false, false);
                    if (empty($p['character']['dead'])) self::recordHighscore($p, (int)$me['game_id'], true);
                }
                self::event($me['game_id'], $me['id'], 'Der Stab des letzten Bundes ist vollständig – das Labyrinth ist bezwungen!', null, 'YELLOW');
                self::bumpVersion($me['game_id']);
            }
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    /**
     * Hire the companion one stands on (gefaehrte): he becomes the player's creature (replacing one he had) next
     * to him, the tile is empty afterwards. Not for outcasts nor under the curse of Nosferatu. One turn.
     */
    public static function hire(string $token): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId): bool {
            if ($me['owner_id'] !== null) throw new GameError('Eine Kreatur heuert niemanden an');
            $c = $me['character'];
            $i = $level->idx($me['x'], $me['y']);
            $which = $level->fg[$i] - F('TRAINER1') + 1;
            if ($which < 1 || $which > 10 || $level->stat1[$i] !== -1) throw new GameError('Hier ist kein Gefährte');
            if (Combat::has($c, 'AUSGESTOSSEN') || Curses::has($c, 'NOSFERATU')) {
                self::event($gameId, $me['id'], 'MESSAGE_0327', null, 'GREY');
                return true;
            }
            [$key, $price] = Creatures::COMPANIONS[$which];
            if (Combat::has($c, 'FEILSCHEN')) $price = (int)($price * 0.75);
            if ($me['gold'] < $price) {
                self::event($gameId, $me['id'], 'MESSAGE_0215', null, 'YELLOW');
                return false;
            }
            $me['gold'] -= $price;
            $level->clearTile($me['x'], $me['y']);
            $spot = self::freeSpot($level, $gameId, 0, min($level->size - 1, $me['x'] + 1), min($level->size - 1, $me['y'] + 1), (int)$me['depth']);
            self::summonCreature($me, $gameId, $key, $spot['x'], $spot['y'], 0);
            self::event($gameId, $me['id'], 'MESSAGE_0280', null, 'WHITE');
            return true;
        });
    }

    /**
     * Be trained by the teacher one stands on (lehrer): pay and one point more (two for fast learners), once per
     * teacher and player; not for outcasts nor under the curse of Nosferatu. One turn.
     */
    public static function train(string $token): void
    {
        self::action($token, function (array &$me, Level $level, int $gameId): bool {
            $c = &$me['character'];
            $i = $level->idx($me['x'], $me['y']);
            $which = $level->fg[$i] - F('TRAINER1') + 1;
            if ($which < 1 || $which > 10 || $level->stat1[$i] === -1) throw new GameError('Hier ist kein Lehrer');
            if (Combat::has($c, 'AUSGESTOSSEN') || Curses::has($c, 'NOSFERATU')) {
                self::event($gameId, $me['id'], 'MESSAGE_0327', null, 'GREY');
                return true;
            }
            if ($level->stat2[$i] & (1 << $me['seat'])) {
                self::event($gameId, $me['id'], 'MESSAGE_0232');
                return false;
            }
            $cost = self::trainerCost($c, $which);
            if ($me['gold'] < $cost) {
                self::event($gameId, $me['id'], 'MESSAGE_0215', null, 'YELLOW');
                return false;
            }
            [$stat, $limit, , $step] = self::TRAINER[$which];
            $magic = in_array($which, [8, 9, 10], true);
            for ($n = 0; $n < (Combat::has($c, 'FAST_LEARNER') ? 2 : 1); $n++) {
                $max = $which === 10 ? 15 : ($limit ? $c[$limit] : PHP_INT_MAX);
                if ($c[$stat] >= $max || ($magic && Combat::has($c, 'NO_MAGIC'))) {
                    self::event($gameId, $me['id'], 'MESSAGE_1056', null, 'RED');
                    continue;
                }
                $c[$stat] = min($max, $c[$stat] + $step);
                if ($which === 5) $c['life'] = min($c['life'] + 3, $c['maxLife']);
                if ($which === 8) $c['mana'] = min($c['mana'] + 3, $c['maxMana']);
                $me['gold'] -= $cost;
                $level->stat2[$i] |= 1 << $me['seat'];
                self::event($gameId, $me['id'], 'MESSAGE_0217', null, 'PURPLE');
            }
            return true;
        });
    }

    /**
     * Choose a fighting style (ActivateSkill #SKILL_FIGHTSTYLE_*): needs fighting techniques and the weapon
     * the style is made for; no turn needed.
     */
    public static function setStyle(string $token, string $style): void
    {
        db()->beginTransaction();
        try {
            $me = self::player($token, true);
            $c = &$me['character'];
            if ($c === null || !empty($c['dead'])) throw new GameError('Kein lebender Charakter');
            if (!Combat::styleAllowed($c, $style)) throw new GameError('Diese Kampftechnik geht nicht (Fertigkeit oder Waffe fehlt)');
            $c['style'] = $style;
            unset($c);
            q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($me['character']), $me['id']]);
            self::event($me['game_id'], $me['id'], 'SKILL_Fighting_Styles_name+: +' . self::styleHash($style), null, 'YELLOW');
            self::bumpVersion($me['game_id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    /** The name key of a fighting style (the skill FIGHTSTYLE_<style>) */
    private static function styleHash(string $style): string
    {
        Skills::load();
        return Skills::$byId[Skills::id('FIGHTSTYLE_' . $style)]['hash'] . '_name';
    }

    /**
     * ActivateSkill(#SKILL_SCHLEICHEN): sneaking on or off, without a turn; not for who cannot sneak.
     * The steps left shrink to the new maximum.
     */
    public static function sneak(string $token): void
    {
        db()->beginTransaction();
        try {
            $me = self::player($token, true);
            $c = &$me['character'];
            if ($c === null || !empty($c['dead'])) throw new GameError('Kein lebender Charakter');
            if (empty($c['sneaking']) && Combat::has($c, 'NO_SNEAK')) throw new GameError('Du kannst nicht schleichen');
            $c['sneaking'] = empty($c['sneaking']);
            $c['speed'] = min($c['speed'], self::maxSpeed($c));
            unset($c);
            q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($me['character']), $me['id']]);
            self::bumpVersion($me['game_id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    public static function setQuickbar(string $token, int $slot, ?string $spell): void
    {
        if ($slot < 1 || $slot > self::QUICKBAR) throw new GameError('Ungültiges Feld');
        if ($spell !== null) Magic::spell($spell);
        db()->beginTransaction();
        try {
            $me = self::player($token, true);
            $c = &$me['character'];
            if ($c === null) throw new GameError('Kein Charakter');
            $bar = array_pad($c['quickbar'] ?? [], self::QUICKBAR, null);
            if ($spell !== null && $bar[$slot - 1] === $spell) $spell = null;
            foreach ($bar as $n => $k) if ($k === $spell) $bar[$n] = null;
            $bar[$slot - 1] = $spell;
            $c['quickbar'] = $bar;
            unset($c);
            q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($me['character']), $me['id']]);
            self::bumpVersion($me['game_id']);
            db()->commit();
        } catch (Throwable $e) {
            db()->rollBack();
            throw $e;
        }
    }

    /** The spell itself, from the book or a scroll: monsters and other players loaded, the results stored */
    /**
     * The monsters of a level by "x,y"; a giant's other tiles point to the same entry (references), so a blow or
     * spell at any part of it hits the whole monster
     */
    private static function loadMonsters(int $gameId, int $depth): array
    {
        $monsters = [];
        foreach (q('SELECT * FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetchAll() as $m) {
            foreach (['id', 'x', 'y', 'hp', 'status', 'skilldrop', 'duration', 'fear', 'poison'] as $k) $m[$k] = (int)($m[$k] ?? 0);
            $monsters["{$m['x']},{$m['y']}"] = $m;
        }
        foreach (array_keys($monsters) as $k) {
            foreach (Monsters::cells($monsters[$k]) as [$cx, $cy]) {
                if ("$cx,$cy" !== $k && !isset($monsters["$cx,$cy"])) $monsters["$cx,$cy"] = &$monsters[$k];
            }
        }
        return $monsters;
    }

    /** The monster covering a tile (a giant covers several), or null */
    private static function monsterAt(int $gameId, int $depth, int $x, int $y, bool $lock = false): ?array
    {
        $rows = q('SELECT * FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?' . ($lock ? ' FOR UPDATE' : ''),
            [$gameId, $depth, $x - 3, $x, $y - 3, $y])->fetchAll();
        foreach ($rows as $m) {
            if ((int)$m['x'] === $x && (int)$m['y'] === $y) return $m;
            foreach (Monsters::cells($m) as [$cx, $cy]) if ($cx === $x && $cy === $y) return $m;
        }
        return null;
    }

    private static function castWith(array &$me, Level $level, int $gameId, callable $cast): bool
    {
        $monsters = self::loadMonsters($gameId, (int)$me['depth']);
        // the other characters, for the spells on players (heal others, resurrection)
        Magic::$players = [];
        foreach (q('SELECT id, name, depth, x, y, character_data FROM players WHERE game_id = ? AND id <> ? AND character_data IS NOT NULL FOR UPDATE',
                   [$gameId, $me['id']])->fetchAll() as $p) {
            Magic::$players[(int)$p['id']] = ['id' => (int)$p['id'], 'name' => $p['name'], 'depth' => (int)$p['depth'],
                'x' => (int)$p['x'], 'y' => (int)$p['y'], 'character' => json_decode($p['character_data'], true)];
        }
        $before = array_map(fn($p) => json_encode($p['character']), Magic::$players);
        // the items on the floor here (telekinesis)
        Magic::$floorItems = [];
        foreach (q('SELECT x, y FROM floor_items WHERE game_id = ? AND depth = ?', [$gameId, $me['depth']])->fetchAll() as $f) {
            Magic::$floorItems[$f['x'] . ',' . $f['y']] = true;
        }
        $r = $cast($me, $monsters, Items::effects(self::seed($gameId)));
        foreach (Magic::$players as $id => $p) {
            if (json_encode($p['character']) !== $before[$id]) {
                q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($p['character']), $id]);
            }
        }
        Magic::$players = [];
        if (isset($r['genocide'])) {                        // GenocideMonster: gone from every level, never spawned again
            q('DELETE FROM monsters WHERE game_id = ? AND kind = ?', [$gameId, $r['genocide']]);
            $extinct = array_keys(Monsters::$extinct);
            $extinct[] = $r['genocide'];
            q('UPDATE games SET extinct = ? WHERE id = ?', [json_encode(array_values(array_unique($extinct))), $gameId]);
        }
        foreach ($r['events'] as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
        if (isset($r['summon'])) self::summonCreature($me, $gameId, ...$r['summon']);
        if (isset($r['telekinesis'])) self::telekinesis($me, $level, $gameId, ...$r['telekinesis']);
        foreach ($r['hits'] as [$k, $hit]) {
            if ($hit['hit']) self::monsterHit($me, $level, $gameId, $monsters[$k], $hit);
        }
        foreach ($r['clearItems'] ?? [] as [$cx, $cy]) {    // disintegrated with the tile
            q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $me['depth'], $cx, $cy]);
        }
        foreach ($r['items'] ?? [] as [$ix, $iy, $item]) {  // what a broken boulder leaves
            if (!self::floorItem($gameId, $me['depth'], $ix, $iy)) self::putItem($gameId, $me['depth'], $ix, $iy, $item);
        }
        if (!empty($r['descend'])) $me['depth']++;         // feather fall down a shaft: to the next level's entrance
        if (!empty($r['moved'])) {                         // teleport, dimensional swap: not onto someone else
            $at = self::freeSpot($level, $gameId, $me['id'], $me['x'], $me['y'], (int)$me['depth']);
            [$me['x'], $me['y']] = [$at['x'], $at['y']];
        }
        self::checkDeath($me, $gameId);
        return $r['endsTurn'];
    }

    /** The spells this character can cast, for the spell book: key => [chance, cost] */
    private static function spellbook(array $c, int $depth): array
    {
        $book = [];
        foreach (Magic::all() as $key => $s) {
            if (!Magic::canCast($c, $key) || isset(Magic::SKILL_SPELLS[$key])) continue;   // skills: not in the book
            $book[$key] = [
                'chance' => Magic::castChance($c, $key), 'cost' => Magic::cost($c, $key),
                'ready' => Magic::implemented($key), 'target' => Magic::targetKind($key),
                'limit' => Magic::castLimitReached($c, $key, $depth),
            ] + (Magic::reagent($key) ? ['reagent' => Magic::reagent($key)] : []);
        }
        return $book;
    }

    /** Store a monster after a hit; a dead one is removed, drops its loot and may open a room's exit. */
    private static function monsterHit(array &$me, Level $level, int $gameId, array $mon, array $r): void
    {
        if (!$r['killed']) {
            // (the kind too: the toad spell turns a monster into a toad)
            q('UPDATE monsters SET kind = ?, x = ?, y = ?, hp = ?, status = ?, duration = ?, fear = ?, poison = ?, skilldrop = ? WHERE id = ?',
                [$mon['kind'], $mon['x'], $mon['y'], $mon['hp'], $mon['status'], $mon['duration'] ?? 0, $mon['fear'] ?? 0, $mon['poison'] ?? 0,
                 $mon['skilldrop'] ?? 0, $mon['id']]);
            return;
        }
        self::score($me, 'MONSTER_KILL');
        // the vampiric aura: a kill within (power) steps heals 1 (KillMonster)
        $aura = Magic::enchantment($me['character'], 'VAMPIRIC_AURA');
        if ($aura && abs($mon['x'] - $me['x']) + abs($mon['y'] - $me['y']) <= $aura) {
            $me['character']['life'] = min(Character::maxLife($me['character']), $me['character']['life'] + 1);
        }
        q('DELETE FROM monsters WHERE id = ?', [$mon['id']]);
        foreach (Rooms::resolve($level, Rooms::SIGNAL_MONSTER_DIES, $mon['x'], $mon['y']) as $what) {
            self::event($gameId, $me['id'], $what, null, 'YELLOW');
        }
        // MonsterDropTreasure: the loot decided when it was spawned
        $item = (int)($mon['item'] ?? 0);
        $container = (int)($mon['container'] ?? 0);
        if ($item) {
            if (!$container && $item > 0) {
                if (!self::floorItem($gameId, $me['depth'], $mon['x'], $mon['y']) && self::itemFits($level, $mon['x'], $mon['y'])) {
                    self::putItem($gameId, $me['depth'], $mon['x'], $mon['y'], Items::spawn($item));
                }
            } elseif ($container && $level->isEmpty($mon['x'], $mon['y'])) {
                $level->setTile($mon['x'], $mon['y'], $level->bg[$level->idx($mon['x'], $mon['y'])], $container, $item);
            }
        }
        if ($r['dropGold'] && $level->isEmpty($mon['x'], $mon['y'])) {
            $level->setTile($mon['x'], $mon['y'], $level->bg[$level->idx($mon['x'], $mon['y'])], F('GOLD'));
        }
        if ($r['gold']) self::giveGold($me, $gameId, $r['gold']);
        $def = Monsters::get($mon['kind']);
        if (Monsters::hasTrait($def, 'EXPLODES') && empty($r['noExplode'])) self::explode($me, $level, $gameId, (int)$mon['x'], (int)$mon['y'], $def['damage']);
    }

    /**
     * KillMonster -> SpawnExplosion(#Null, x, y, strength): an exploding monster burns the 3x3 tiles around where it
     * died; every player in there takes the monster's strength as fire damage, every monster too (which may
     * explode in turn), and what fire destroys burns.
     */
    private static function explode(array &$me, Level $level, int $gameId, int $mx, int $my, int $amount): void
    {
        $depth = (int)$me['depth'];
        $source = 'MESSAGE_ROD_Explosion';
        self::event($gameId, $me['id'], $source, Combat::args(['area' => [$mx, $my, $depth, Magic::spell('FIREBALL')['icon'] ?? 0, 1]]), 'RED');
        foreach (q('SELECT * FROM players WHERE game_id = ? AND depth = ? AND id <> ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ? AND character_data IS NOT NULL AND '
                   . self::ALIVE . ' FOR UPDATE', [$gameId, $depth, $me['id'], $mx - 1, $mx + 1, $my - 1, $my + 1])->fetchAll() as $p) {
            foreach (['id', 'x', 'y', 'depth'] as $k) $p[$k] = (int)$p[$k];
            $p['owner_id'] = $p['owner_id'] === null ? null : (int)$p['owner_id'];
            $p['character'] = json_decode($p['character_data'], true);
            self::hurt($p, $gameId, $amount, 'FIRE', $source);
            self::checkDeath($p, $gameId);
            q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($p['character']), $p['id']]);
        }
        $hitMe = abs($me['x'] - $mx) <= 1 && abs($me['y'] - $my) <= 1;
        if ($hitMe) self::hurt($me, $gameId, $amount, 'FIRE', $source);
        self::castWith($me, $level, $gameId, function (array &$me, array &$monsters) use ($level, $mx, $my, $amount) {
            $out = ['events' => [], 'hits' => [], 'endsTurn' => true];
            for ($ox = -1; $ox <= 1; $ox++) for ($oy = -1; $oy <= 1; $oy++) {
                Magic::damageTile($me, $level, $monsters, $mx + $ox, $my + $oy, $amount, 'FIRE', false, $out);
            }
            return $out;
        });
    }

    /** PlayerEndTurn: monsters, then hunger, thirst, poison and light */
    private static function endTurn(array &$me, int $gameId): void
    {
        if (self::checkDeath($me, $gameId)) return;
        self::songs($me, $gameId);
        self::checkAmbush($me, $gameId);
        self::monsterTurn($me, $gameId);
        if (self::checkDeath($me, $gameId)) return;
        $level = self::loadLevel($gameId, (int)$me['depth']);
        self::harmfulTile($me, $level, $gameId);
        if (self::checkDeath($me, $gameId)) return;
        // the level modifier "mana drain" (MANASCHWUND): one point of mana a turn
        if (LevelMods::has($level, LevelMods::MANA_DRAIN) && $me['character']['mana'] > 0) $me['character']['mana']--;
        foreach (Inventory::endTurn($me['character'], $me['name']) as [$msg, $arg, $color]) {
            $a = $arg !== null && str_starts_with($arg, '{') ? json_decode($arg, true) : null;
            if (isset($a['self'])) {                     // hunger, thirst, poison: the splash where I stand
                [$amount, $type] = $a['self'];
                unset($a['self']);
                $arg = Combat::args($a + ['at' => [$me['x'], $me['y'], (int)$me['depth'], $amount, $type]]);
            }
            self::event($gameId, $me['id'], $msg, $arg, $color);
        }
        Magic::tick($me['character']);
        if (($me['character']['weaveReset'] ?? 'OFF') === 'TURN') $me['character']['spellweaving'] = 1;   // #WEAVING_RESET_END_TURN
        if (self::checkDeath($me, $gameId)) return;
        // chrono shield, last of all: the life lost since the end of the previous turn may come back
        $c = &$me['character'];
        if (isset($c['lastLife']) && $c['life'] < $c['lastLife'] && Magic::enchantment($c, 'CHRONOSHIELD') > rnd(99)) {
            $c['life'] = min($c['lastLife'], Character::maxLife($c));
            self::event($gameId, $me['id'], Magic::spell('CHRONOSHIELD')['hash'] . '_name+!', null, 'ORANGE');
        }
        $c['lastLife'] = $c['life'];
    }

    /**
     * The songs in PlayerEndTurn: wealth gives a gold piece every turn, life heals 1 every third turn;
     * the lullaby puts monsters within 6 tiles to sleep (50 %; not the deaf, sleep immune or already sleeping),
     * the hymn of death kills animals and humans within 6 tiles (20 %; not the deaf, nor who resists banishing).
     */
    private static function songs(array &$me, int $gameId): void
    {
        $c = &$me['character'];
        $song = Magic::song($c);
        if ($song === 'SONG_OF_WEALTH') self::giveGold($me, $gameId, 1);
        if ($song === 'SONG_OF_LIFE' && !Combat::has($c, 'VAMPIRISM')) {
            $turn = (int)q('SELECT turn FROM games WHERE id = ?', [$gameId])->fetchColumn();
            if ($turn % 3 === 0) $c['life'] = min(Character::maxLife($c), $c['life'] + 1);
        }
        if ($song !== 'LULLABY_OF_SLEEP' && $song !== 'HYMN_OF_DEATH') return;

        $depth = (int)$me['depth'];
        $level = self::loadLevel($gameId, $depth);
        $before = $level->packTiles() . $level->packMeta();
        $rows = q('SELECT * FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ? ORDER BY y, x',
            [$gameId, $depth, $me['x'] - 6, $me['x'] + 6, $me['y'] - 6, $me['y'] + 6])->fetchAll();
        foreach ($rows as $m) {
            foreach (['id', 'x', 'y', 'hp', 'status', 'skilldrop', 'duration', 'fear', 'poison'] as $k) $m[$k] = (int)($m[$k] ?? 0);
            $def = Monsters::get($m['kind']);
            if (Monsters::hasTrait($def, 'DEAF')) continue;
            $at = ['fx' => [$m['x'], $m['y'], $depth, Magic::spell($song)['icon'] ?? 0]];
            if ($song === 'LULLABY_OF_SLEEP') {
                if (Monsters::hasTrait($def, 'SLEEPIMMUNE') || in_array($m['status'], [Monsters::STATUS_ASLEEP, Monsters::STATUS_FRIEND], true) || rnd(99) >= 50) continue;
                $m['status'] = Monsters::STATUS_ASLEEP;
                self::event($gameId, $me['id'], '#m+: +#s', Combat::args(['m' => '@' . $def['hash'], 's' => '@' . Magic::spell($song)['hash'] . '_name'] + $at), 'CYAN');
                self::monsterHit($me, $level, $gameId, $m, ['killed' => false]);
                continue;
            }
            if (!Monsters::hasType($def, 'ANIMAL') && !Monsters::hasType($def, 'HUMAN')) continue;
            if (rnd(99) >= 20) continue;
            $r = Combat::banish($c, $m, $depth);
            if (!$r['killed']) continue;                        // resisted: quietly
            self::event($gameId, $me['id'], '#s', Combat::args(['s' => '@' . Magic::spell($song)['hash'] . '_name'] + $at), 'CYAN');
            foreach ($r['events'] as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
            self::monsterHit($me, $level, $gameId, $m, $r);
        }
        if ($level->packTiles() . $level->packMeta() !== $before) self::saveLevel($level);
    }

    /**
     * After a player's turn (PlayerEndTurn): the monsters next to him attack (DoAllMonsterAttacks),
     * then maybe a new monster appears somewhere out of sight (spawn rate 1 + depth / 7 percent).
     */
    /** @param bool $attacksOnly only the monsters' attacks (DoAllMonsterAttacks, e.g. after a fumble) */
    private static function monsterTurn(array &$me, int $gameId, bool $attacksOnly = false): void
    {
        $depth = (int)$me['depth'];
        $level = self::loadLevel($gameId, $depth);
        $levelBefore = $level->packTiles();
        $monsters = self::loadMonsters($gameId, $depth);
        $before = [];
        foreach ($monsters as $k => $m) if ($k === "{$m['x']},{$m['y']}") $before[$k] = $m;   // copies, without the giants' parts

        $effects = null;
        $label = function (array $item) use (&$effects, $gameId, $me) {
            $effects ??= Items::effects(self::seed($gameId));
            return self::itemLabel($item, Inventory::identified($me['character'], $item), $effects);
        };
        Combat::$leaders = Monsters::leaders($monsters);

        // melee: the monsters next to the player hit, spellcasters cast instead half of the time
        $queue = [];
        $acted = [];                                         // BigMonsterList: a giant strikes once
        for ($i = 1; $i <= 4 && empty($me['character']['dead']); $i++) {
            $k = ($me['x'] + NEIGHBOUR[$i][0]) . ',' . ($me['y'] + NEIGHBOUR[$i][1]);
            if (!isset($monsters[$k]) || isset($acted[$monsters[$k]['id']])) continue;
            $acted[$monsters[$k]['id']] = true;
            if (MonsterRanged::castsInstead($monsters[$k])) {
                $queue[] = $k;
                continue;
            }
            // sneaking: a monster that is not alert may not notice the player (DoAllMonsterAttacks)
            if (Character::sneaksPast($me['character'], $monsters[$k])) {
                self::event($gameId, $me['id'], 'MESSAGE_0701', null, 'BLUE');
                continue;
            }
            $lifeBefore = $me['character']['life'];
            foreach (Combat::monsterAttack($me['character'], $me['name'], $monsters[$k], [$me['x'], $me['y'], $depth], false, MonsterRanged::stealer($label)) as [$msg, $arg, $color]) {
                self::event($gameId, $me['id'], $msg, $arg, $color);
            }
            $bond = $lifeBefore - $me['character']['life'];       // the life bond: the damage taken hurts the monster too
            // auras of fire and frost strike back at whoever attacks in melee
            foreach (['FIREAURA' => 'FIRE', 'BREATH_OF_WINTER' => 'ICE'] as $aura => $type) {
                $power = Magic::enchantment($me['character'], $aura);
                if (!$power || !empty($monsters[$k]['dead']) || in_array($monsters[$k]['status'], [Monsters::STATUS_ASLEEP, Monsters::STATUS_FRIEND], true)
                    || ($monsters[$k]['fear'] ?? 0) > 0) continue;
                $r = Combat::damageMonster($me['character'], $me['name'], $monsters[$k], $power, $type, $depth);
                foreach ($r['events'] as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
                if ($r['killed']) {
                    self::monsterHit($me, $level, $gameId, $monsters[$k], $r);
                    $monsters[$k]['dead'] = true;
                }
            }
            if ($bond > 0 && empty($monsters[$k]['dead']) && Magic::enchantment($me['character'], 'LIFEBOND')) {
                $r = Combat::damageMonster($me['character'], $me['name'], $monsters[$k], $bond, 'TRUE', $depth);
                foreach ($r['events'] as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
                if ($r['killed']) {
                    self::monsterHit($me, $level, $gameId, $monsters[$k], $r);
                    $monsters[$k]['dead'] = true;
                }
            }
        }

        // ranged: shots, breath, gazes, spells and charges (MonsterDoRangedAttack)
        Combat::$leaders = Monsters::leaders($monsters);     // one may have died
        foreach ([...$queue, ...MonsterRanged::attackers($me, $level, $monsters)] as $k) {
            if (!empty($me['character']['dead'])) break;
            if (!isset($monsters[$k]) || !empty($monsters[$k]['dead'])) continue;
            if (!in_array($k, $queue, true)) {              // a giant seen along several tiles shoots once
                if (isset($acted[$monsters[$k]['id']])) continue;
                $acted[$monsters[$k]['id']] = true;
            }
            foreach (MonsterRanged::attack($me, $k, $level, $monsters, $label) as [$msg, $arg, $color]) {
                self::event($gameId, $me['id'], $msg, $arg, $color);
            }
        }
        // charmed monsters attack a neighbour that is not charmed (after_turn.pbi, CharmedMonsterDoAttack)
        foreach ($attacksOnly ? [] : array_keys($monsters) as $k) {
            if (!empty($me['character']['dead'])) break;
            $friend = $monsters[$k];
            if (!empty($friend['dead']) || $friend['status'] !== Monsters::STATUS_FRIEND) continue;
            for ($n = 1; $n <= 4; $n++) {
                $t = ($friend['x'] + NEIGHBOUR[$n][0]) . ',' . ($friend['y'] + NEIGHBOUR[$n][1]);
                if (!isset($monsters[$t]) || !empty($monsters[$t]['dead']) || $monsters[$t]['status'] === Monsters::STATUS_FRIEND) continue;
                [$events, $killed] = Combat::charmedAttack($friend, $monsters[$t], $depth);
                foreach ($events as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
                if ($killed) self::event($gameId, $me['id'], Monsters::get($monsters[$t]['kind'])['hash'] . '+MESSAGE_0627', null, 'BLUE');
                self::monsterHit($me, $level, $gameId, $monsters[$t], ['killed' => $killed, 'gold' => 0, 'dropGold' => false]);
                if ($killed) $monsters[$t]['dead'] = true;
                else $before[$t] = $monsters[$t];             // stored already
                break;
            }
        }
        if (!empty($me['teleported'])) {                     // teleported to the entrance
            unset($me['teleported']);
            $at = self::freeSpot($level, $gameId, $me['id'], $me['x'], $me['y'], $depth);
            [$me['x'], $me['y']] = [$at['x'], $at['y']];
        }

        // store what changed: hp (drained, healed, burnt), a charge, monsters killed or summoned
        $byId = [];
        foreach ($before as $m) $byId[$m['id']] = $m;
        foreach ($monsters as $m) {
            if (!isset($m['id'])) {
                self::insertMonster($gameId, $depth, $m);
                continue;
            }
            unset($byId[$m['id']]);
            $old = $before["{$m['x']},{$m['y']}"] ?? null;
            if (!empty($m['dead'])) {
                q('DELETE FROM monsters WHERE id = ?', [$m['id']]);
            } elseif (!$old || $old['id'] !== $m['id'] || $old['hp'] !== $m['hp'] || $old['status'] !== $m['status']) {
                q('UPDATE monsters SET x = ?, y = ?, hp = ?, status = ? WHERE id = ?', [$m['x'], $m['y'], $m['hp'], $m['status'], $m['id']]);
            }
        }
        // poisoned monsters lose 1 + poison / 10 life (true damage; the player gets the kill) and as much poison
        foreach ($attacksOnly ? [] : q('SELECT * FROM monsters WHERE game_id = ? AND depth = ? AND poison > 0', [$gameId, $depth])->fetchAll() as $m) {
            foreach (['id', 'x', 'y', 'hp', 'status', 'skilldrop', 'duration', 'fear', 'poison'] as $k) $m[$k] = (int)$m[$k];
            $dose = 1 + intdiv($m['poison'], 10);
            $r = Combat::damageMonster($me['character'], $me['name'], $m, $dose, 'TRUE', $depth);
            foreach ($r['events'] as [$msg, $arg, $color]) self::event($gameId, $me['id'], $msg, $arg, $color);
            if (!$r['killed']) $m['poison'] = max(0, $m['poison'] - $dose);
            self::monsterHit($me, $level, $gameId, $m, $r);
        }
        if ($level->packTiles() !== $levelBefore) self::saveLevel($level);
        if ($attacksOnly) return;

        // fear, blindness and charms wear off (after_turn.pbi; a charm without duration lasts for ever)
        q('UPDATE monsters SET fear = fear - 1 WHERE game_id = ? AND depth = ? AND fear > 0', [$gameId, $depth]);
        q('UPDATE monsters SET duration = duration - 1, status = IF(duration = 0, ?, status) WHERE game_id = ? AND depth = ? AND status IN (?, ?, ?) AND duration > 0',
            [Monsters::STATUS_NORMAL, $gameId, $depth, Monsters::STATUS_BLIND, Monsters::STATUS_FRIEND, Monsters::STATUS_SWARM]);

        self::duplicate($gameId, $depth, $level, $me);

        // 1 % + 1 % per 7 levels a new monster after each turn (+ 10 % with the level modifier "many monsters"), of the
        // level's kind (GenerateSpecialMonster); then the leaders call their followers: while a spider, goblinoid or
        // undead leader lives here, with 50 % each a spider, goblinoid or undead (the original passes the level's
        // address as its depth there, a slip: here the depth)
        $calls = [];
        if (1 + intdiv($depth, 7) + (LevelMods::has($level, LevelMods::MONSTERS) ? 10 : 0) >= rnd(99) + 1) {
            $calls[] = LevelTypes::hasOwnMonsters($level->type) ? LevelTypes::monster($level->type, $depth) : Monsters::random($depth);
        }
        $leaders = Monsters::leaders(q('SELECT kind FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetchAll());
        foreach (['SPIDER' => LevelTypes::SPIDERLAIR, 'GOBLINOID' => LevelTypes::GOBLIN_LAIR, 'UNDEAD' => LevelTypes::HALL_OF_THE_DEAD] as $kin => $lair) {
            if (isset($leaders[$kin]) && rnd(1)) $calls[] = LevelTypes::monster($lair, $depth);
        }
        $calls = array_filter($calls);
        if (!$calls) return;
        $occupied = [];
        $watchers = [];
        foreach (q('SELECT id, x, y, character_data FROM players WHERE game_id = ? AND depth = ? AND ' . self::ALIVE, [$gameId, $depth])->fetchAll() as $p) {
            [$x, $y, $c] = (int)$p['id'] === $me['id']
                ? [$me['x'], $me['y'], $me['character']]
                : [(int)$p['x'], (int)$p['y'], json_decode($p['character_data'], true)];
            $occupied[$level->idx($x, $y)] = true;
            $watchers[] = [$x, $y, Character::vision($c)];
        }
        foreach (q('SELECT x, y, kind FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetchAll() as $m) {
            foreach (Monsters::cells($m) as [$cx, $cy]) if ($level->inBounds($cx, $cy)) $occupied[$level->idx($cx, $cy)] = true;
        }
        foreach ($calls as $kind) {
            $m = Monsters::spawnRandom($level, $kind, $occupied, $watchers, [], false);
            if (!$m) continue;
            if (LevelMods::has($level, LevelMods::ALERTED_MONSTERS)) $m['status'] = Monsters::STATUS_ALERT;
            self::insertMonster($gameId, $depth, $m);
            foreach (Monsters::cells($m) as [$cx, $cy]) if ($level->inBounds($cx, $cy)) $occupied[$level->idx($cx, $cy)] = true;
        }
    }

    /**
     * after_turn.pbi: a multiplying monster (VERMEHREND) that is not afraid splits with 5 % every turn, onto the
     * first free tile of its four neighbours (a water monster onto water); the clone has full life and no loot.
     */
    private static function duplicate(int $gameId, int $depth, Level $level, array $me): void
    {
        $rows = q('SELECT x, y, kind, fear FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetchAll();
        $occupied = null;
        foreach ($rows as $m) {
            $def = Monsters::find($m['kind']);
            if (!$def || !Monsters::hasTrait($def, 'DUPLICATE') || (int)$m['fear'] > 0 || rnd(99) >= 5) continue;
            if (isset(Monsters::$extinct[$def['hash']])) continue;
            if ($occupied === null) {
                $occupied = [];
                foreach (q('SELECT x, y FROM players WHERE game_id = ? AND depth = ? AND ' . self::ALIVE, [$gameId, $depth])->fetchAll() as $p) {
                    $occupied[$level->idx((int)$p['x'], (int)$p['y'])] = true;
                }
                $occupied[$level->idx($me['x'], $me['y'])] = true;
                foreach ($rows as $o) foreach (Monsters::cells($o) as [$cx, $cy]) if ($level->inBounds($cx, $cy)) $occupied[$level->idx($cx, $cy)] = true;
            }
            for ($k = 1; $k <= 4; $k++) {
                $x = (int)$m['x'] + NEIGHBOUR[$k][0];
                $y = (int)$m['y'] + NEIGHBOUR[$k][1];
                if (!$level->inBounds($x, $y) || !Monsters::tileIsFree($level, $x, $y, $occupied, Monsters::hasType($def, 'WATER'))) continue;
                self::insertMonster($gameId, $depth, ['kind' => $def['hash'], 'x' => $x, 'y' => $y, 'hp' => $def['life'],
                    'status' => Monsters::STATUS_NORMAL, 'skilldrop' => Monsters::LATE_SPAWN]);
                $occupied[$level->idx($x, $y)] = true;
                break;
            }
        }
    }

    private static function insertMonster(int $gameId, int $depth, array $m): void
    {
        q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop, container, item) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [$gameId, $depth, $m['x'], $m['y'], $m['kind'], $m['hp'], $m['status'], $m['skilldrop'], $m['container'] ?? 0, $m['item'] ?? 0]);
    }

    // ---- traps and harmful tiles -----------------------------------------------------------

    /**
     * A character with no life left dies (KillPlayer). Whoever marked him dead (a monster's blow, a spell, this),
     * a dead player's creatures die with him and he goes onto the high score list, once ('mourned').
     * @return bool dead
     */
    private static function checkDeath(array &$me, int $gameId): bool
    {
        $c = &$me['character'];
        if ($c === null) return false;
        if (empty($c['dead'])) {
            if ($c['life'] >= 1) {
                unset($c['mourned'], $c['petrified']);         // alive (again, resurrected): may die once more
                return false;
            }
            foreach (Combat::killPlayer($c) as [$msg, $arg, $color]) {
                // a creature does not die like a person ("Du bist tot!"): KillPlayer only ends its turn
                if ($msg === 'MESSAGE_0083' && !empty($me['creature'])) $msg = Creatures::get($me['creature'])['hash'] . '_name+ ist gestorben!';
                self::event($gameId, $me['id'], $msg, $arg, $color);
            }
            if (empty($c['dead'])) {                          // a heart stone or reincarnation
                unset($c['petrified']);
                return false;
            }
        }
        if (($me['owner_id'] ?? null) === null && empty($c['mourned'])) {
            $c['mourned'] = true;
            self::killCreatures((int)$me['id']);
            self::recordHighscore($me, $gameId, false);
        }
        return true;
    }

    /**
     * PlayerGetFindDoorSkill: perception x 10 - depth (PlayerGetSearchSkill), +30 with earth sense (which also lifts
     * the limit from 90 to 100 %), nothing for the unobservant
     */
    public static function findDoorSkill(array $c, int $depth): int
    {
        if (Inventory::has($c, 'UNAUFMERKSAM')) return 0;
        $find = Character::perception($c) * 10 - $depth;
        $max = 90;
        if (Inventory::has($c, 'ERDE_SPUEREN')) {
            $find += 30;
            $max = 100;
        }
        return max(0, min($max, $find));
    }

    /**
     * sonderfeld, "Look for secret doors": after every step the four tiles around; a secret door whose difficulty
     * (stat1, 0..99) is below the find skill becomes an open door frame, an illusionary wall a visible one.
     * The god of secrets (for a creature: its summoner's) gives +1 maximum life with (101 - depth) % up to the
     * limit, and 1 in 100 a magic, 1 in 100 an uncommon treasure of depth + 20 on the door.
     */
    private static function searchSecretDoors(array &$me, Level $level, int $gameId): void
    {
        $depth = (int)$me['depth'];
        $detect = self::findDoorSkill($me['character'], $depth);
        for ($k = 1; $k <= 4; $k++) {
            $x = $me['x'] + NEIGHBOUR[$k][0];
            $y = $me['y'] + NEIGHBOUR[$k][1];
            if (!$level->inBounds($x, $y)) continue;
            $i = $level->idx($x, $y);
            $tile = $level->fg[$i];
            if (($tile !== F('SECRET_DOOR') && $tile !== F('ILLU_WALL_UNDETECTED')) || $level->stat1[$i] >= $detect) continue;
            $level->setTile($x, $y, $level->floorType, $tile === F('ILLU_WALL_UNDETECTED') ? F('ILLU_WALL_DETECTED') : F('DOOR1'));
            self::event($gameId, $me['id'], $tile === F('SECRET_DOOR') ? 'Du entdeckst eine Geheimtür!' : 'Du durchschaust eine Illusion: +TILE_Wall_Illusion_name',
                Combat::args(['fx' => [$x, $y, $depth, 0]]), 'YELLOW');

            // the god of secrets: the summoner's when a creature found it
            $owner = ($me['owner_id'] ?? null) === null ? null : (int)$me['owner_id'];
            $sc = $owner === null ? $me['character'] : json_decode((string)q('SELECT character_data FROM players WHERE id = ? FOR UPDATE', [$owner])->fetchColumn(), true);
            if ($sc && Inventory::has($sc, 'GOTT_DER_GEHEIMNISSE')) {
                if ($sc['maxLife'] < $sc['lifeLimit'] && rnd(99) + 1 < 101 - $depth) {
                    $sc['maxLife']++;
                    self::event($gameId, $owner ?? $me['id'], 'MESSAGE_0325', null, 'YELLOW');
                }
                $roll = rnd(99) + 1;
                if (($roll === 1 || $roll === 2) && !self::floorItem($gameId, $depth, $x, $y)) {
                    $id = $roll === 1 ? Items::magicTreasure($depth + 20) : Items::uncommonTreasure($depth + 20);
                    self::putItem($gameId, $depth, $x, $y, Items::spawn($id));
                }
                if ($owner === null) $me['character'] = $sc;
                else q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($sc), $owner]);
            }
            self::score($me, 'FOUND_SECRET_DOOR');
        }
    }

    /** ScoreEvent: points for the player; what a creature does scores for its summoner */
    private static function score(array &$me, string $event): void
    {
        if (($me['owner_id'] ?? null) === null) {
            Score::event($me['character'], $event);
            return;
        }
        $row = q('SELECT character_data FROM players WHERE id = ? FOR UPDATE', [$me['owner_id']])->fetch();
        if (!$row || $row['character_data'] === null) return;
        $c = json_decode($row['character_data'], true);
        Score::event($c, $event);
        q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($c), $me['owner_id']]);
    }

    /** The staff pieces the group found */
    private static function staffPieces(int $gameId): int
    {
        $staff = json_decode((string)q('SELECT staff FROM games WHERE id = ?', [$gameId])->fetchColumn(), true);
        return count($staff['found'] ?? []);
    }

    /**
     * highscore_entry: the character's score goes into the list when it dies or the game is won; a character
     * already listed only replaces its entry with a better score. Characters without points (never on a level)
     * stay out.
     */
    private static function recordHighscore(array $me, int $gameId, bool $won): void
    {
        $c = $me['character'];
        if (!$c || !empty($c['creature']) || ($me['owner_id'] ?? null) !== null) return;
        $gold = (int)q('SELECT gold FROM players WHERE id = ?', [$me['id']])->fetchColumn();
        if (isset($me['gold'])) $gold = (int)$me['gold'];
        $score = Score::breakdown($c, $gold, self::staffPieces($gameId));
        if ($score['total'] < 1) return;
        $run = (string)($c['started'] ?? 'old');
        $old = q('SELECT id, score FROM highscores WHERE game_id = ? AND player_id = ? AND run = ?', [$gameId, $me['id'], $run])->fetch();
        if ($old && (int)$old['score'] >= $score['total'] && !$won) return;
        $party = (int)q('SELECT COUNT(*) FROM players WHERE game_id = ? AND owner_id IS NULL AND character_data IS NOT NULL', [$gameId])->fetchColumn();
        $data = [
            'points' => $score, 'stats' => $c['stats'] ?? [], 'skills' => $c['skills'] ?? [],
            'level' => $c['characterLevel'] ?? 1, 'circle' => $c['circle'] ?? 0,
            'attributes' => array_intersect_key($c, array_flip(['maxLife', 'maxMana', 'attack', 'dexterity', 'strength', 'maxSpeed',
                'perception', 'luck', 'power'])),
        ];
        $depth = max([(int)$me['depth'], ...array_map('intval', $c['explored'] ?? [])]);
        if ($old) q('DELETE FROM highscores WHERE id = ?', [$old['id']]);
        q('INSERT INTO highscores (game_id, player_id, run, name, party, score, depth, gold, appearance, won, data, started_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [$gameId, $me['id'], $run, $me['name'], max(1, $party), $score['total'], $depth, $gold, (int)($me['appearance'] ?? 0),
             $won ? 1 : 0, json_encode($data), $c['started'] ?? null]);
    }

    /** The high score list (show_highscore): the best entries, all or for one number of players */
    public static function highscores(?int $party = null): array
    {
        $rows = $party
            ? q('SELECT * FROM highscores WHERE party = ? ORDER BY score DESC, ended_at LIMIT ' . Score::LIST, [$party])->fetchAll()
            : q('SELECT * FROM highscores ORDER BY score DESC, ended_at LIMIT ' . Score::LIST)->fetchAll();
        return array_map(fn($r) => [
            'name' => $r['name'], 'party' => (int)$r['party'], 'score' => (int)$r['score'], 'depth' => (int)$r['depth'],
            'gold' => (int)$r['gold'], 'appearance' => (int)$r['appearance'], 'won' => (bool)$r['won'],
            'data' => json_decode((string)$r['data'], true), 'started' => $r['started_at'], 'ended' => $r['ended_at'],
        ], $rows);
    }

    /** KillPlayer: the creatures of a dead player die with him */
    private static function killCreatures(int $ownerId): void
    {
        foreach (q('SELECT id, character_data FROM players WHERE owner_id = ?', [$ownerId])->fetchAll() as $row) {
            $c = json_decode($row['character_data'], true);
            $c['dead'] = true;
            q('UPDATE players SET character_data = ? WHERE id = ?', [json_encode($c), $row['id']]);
        }
    }

    /**
     * SummonCreature: the summoner's creature (one at most, a new summoning replaces it) appears on the tile, its
     * turn right after the summoner's
     */
    private static function summonCreature(array $me, int $gameId, string $key, int $x, int $y, int $power): void
    {
        $owner = $me['owner_id'] ?? $me['id'];
        $ownerRow = $me['owner_id'] === null ? $me : self::playerById($owner);
        $c = Creatures::character($key, $power, $ownerRow['character']);
        $appearance = Creatures::isCompanion($key) ? Creatures::graphic($key) : ($key === 'DOPPELGANGER' ? (int)$ownerRow['appearance'] : 0);
        $existing = q('SELECT id FROM players WHERE owner_id = ? FOR UPDATE', [$owner])->fetchColumn();
        if ($existing) {
            q('UPDATE players SET creature = ?, depth = ?, x = ?, y = ?, face = 2, appearance = ?, character_data = ? WHERE id = ?',
                [$key, $me['depth'], $x, $y, $appearance, json_encode($c), $existing]);
        } else {
            $seat = (int)$ownerRow['seat'];
            q('UPDATE players SET seat = seat + 1 WHERE game_id = ? AND seat > ? ORDER BY seat DESC', [$gameId, $seat]);
            q('INSERT INTO players (game_id, owner_id, creature, token, name, seat, depth, x, y, face, appearance, character_data)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 2, ?, ?)',
                [$gameId, $owner, $key, bin2hex(random_bytes(16)), $ownerRow['name'], $seat + 1, $me['depth'], $x, $y, $appearance, json_encode($c)]);
        }
        self::event($gameId, $me['id'], Creatures::get($key)['hash'] . '_name', Combat::args(['fx' => [$x, $y, (int)$me['depth'], 0]]), 'CYAN');
    }

    private static function playerById(int $id): array
    {
        $token = q('SELECT token FROM players WHERE id = ?', [$id])->fetchColumn();
        return self::player($token, false, false);
    }

    /** Damage from a trap or tile, with the message and the splash on the map. @return int damage done */
    private static function hurt(array &$me, int $gameId, int $amount, string $type, string $source, bool $piercing = false): int
    {
        $done = Combat::damagePlayer($me['character'], $amount, $type, $piercing);
        $typeKey = ['NORMAL' => 'MESSAGE_DAMAGE_TYPE_PHYSICAL', 'FIRE' => 'MESSAGE_DAMAGE_TYPE_FIRE', 'COLD' => 'MESSAGE_DAMAGE_TYPE_COLD',
                    'POISON' => 'MESSAGE_DAMAGE_TYPE_POISON', 'TRUE' => 'MESSAGE_DAMAGE_TYPE_TRUE'][$type];
        self::event($gameId, $me['id'], "MESSAGE_DAMAGE_SUFFERED+ (+$typeKey+)", Combat::args([
            'm' => '@' . $source, 'p' => $me['name'], 'd' => (string)$done, 'at' => [$me['x'], $me['y'], (int)$me['depth'], $done, $type],
        ]), 'RED');
        return $done;
    }

    /**
     * The spear, axe or dart of a trap flies out of the first wall next to the player (test_for_wall,
     * animate_projectile(type, -1)); the picture from projektile.png by the direction it flies.
     */
    private static function trapShot(Level $level, int $x, int $y, int $depth, int $tile): string
    {
        for ($k = 1; $k <= 4; $k++) {
            [$dx, $dy] = NEIGHBOUR[$k];
            $wall = !$level->inBounds($x + $dx, $y + $dy) || Fields::prop($level->getBg($x + $dx, $y + $dy), 'blockWalk');
            if ($wall) break;
        }
        // flying direction: from the wall to the player
        $dir = $dx < 0 ? 'right' : ($dx > 0 ? 'left' : ($dy < 0 ? 'down' : 'up'));
        [$sx, $sy] = match (true) {
            $tile === F('SPEARTRAP2') || $tile === F('SPEARTRAP_PERMA') =>
                ['right' => [32, 64], 'left' => [96, 64], 'down' => [64, 64], 'up' => [0, 64]][$dir],
            $tile === F('AXETRAP2') || $tile === F('AXETRAP_PERMA') => [0, 32],
            default => ['right' => [32, 160], 'left' => [96, 160], 'down' => [64, 160], 'up' => [0, 160]][$dir],
        };
        return Combat::args(['shot' => [$x + $dx, $y + $dy, $x, $y, $depth, 'projectiles', $sx, $sy, 32, 32]]);
    }

    /**
     * PlayerTriggerTrap: the player stepped on a trap. Found traps are easier to dodge and get disarmed
     * with trap lore; traps that do not persist are gone afterwards.
     * @return bool turn ends
     */
    private static function triggerTrap(array &$me, Level $level, int $gameId): bool
    {
        $c = &$me['character'];
        $depth = (int)$me['depth'];
        $x = $me['x'];
        $y = $me['y'];
        $i = $level->idx($x, $y);
        $tile = $level->fg[$i];
        $flags = Traps::flags($tile);
        $name = Fields::prop($tile, 'hash') . '_name';
        $dodgeDiff = $level->stat1[$i];
        $dodge = Traps::dodgeChance($c, $depth);

        // the song of magic waltzes over rune traps; flying (the spell, bat or bird shape) over the pits (trapdoor
        // and nail pit, #TILE_FLYOVER): nothing happens, the trap is neither found nor gone (traps.pbi)
        if (($flags & Traps::RUNETRAP) && Magic::enchantment($c, 'SONG_OF_MAGIC')) return false;
        if (($flags & Traps::FLYOVER) && self::flying($c)) return false;

        if ($level->stat2[$i] < 0) {                       // already found
            $dodge += 30;
            if (Inventory::has($c, 'FALLENKUNDE')) {
                $level->clearTile($x, $y);
                self::event($gameId, $me['id'], 'MESSAGE_0953', null, 'BLUE');
                self::score($me, 'TRAP_DISARMED');
                return false;
            }
        }

        if ($flags & Traps::PERSISTS) {
            if ($level->stat2[$i] >= 0) $level->stat2[$i] = -1;   // a trap that went off is known
        } else {
            $level->clearTile($x, $y);
        }

        if (($flags & Traps::DODGABLE) && $dodgeDiff < $dodge) {
            self::event($gameId, $me['id'], "MESSAGE_0180+(+$name+)");
            self::score($me, 'TRAP_DODGED');
            $learn = true;
            if ($flags & Traps::PERSISTS) {                // no training by dodging the same trap again and again
                $learn = $level->stat2[$i] !== -2;
                $level->stat2[$i] = -2;
            }
            if ($learn && Traps::learn($c)) self::event($gameId, $me['id'], 'MESSAGE_0625+MESSAGE_0622', null, 'PURPLE');
            return true;
        }

        self::score($me, 'TRAP_TRIGGERED');
        $chance = fn() => rnd(99) + 1;
        $fierce = LevelMods::has($level, LevelMods::FIERCE_TRAPS) ? 2 : 1;     // the level modifier: twice the harm
        switch ($tile) {
            case F('SPEARTRAP2'):
            case F('SPEARTRAP_PERMA'):
            case F('AXETRAP2'):
            case F('AXETRAP_PERMA'):
            case F('DARTTRAP2'):
            case F('DARTTRAP_PERMA'):
                [$damage, $msg] = match ($tile) {
                    F('SPEARTRAP2'), F('SPEARTRAP_PERMA') => [rnd(intdiv($depth * 4, 7)) + 3, 'MESSAGE_0017'],
                    F('AXETRAP2'), F('AXETRAP_PERMA') => [rnd(intdiv($depth * 2, 3)) + max(6, ($depth - 75) * 2), 'MESSAGE_0018'],
                    default => [2 + rnd(1 + intdiv($depth, 10)), 'MESSAGE_0019'],
                };
                self::event($gameId, $me['id'], '', self::trapShot($level, $x, $y, $depth, $tile));
                if (Inventory::has($c, 'DODGE') && rnd(1)) {
                    self::event($gameId, $me['id'], 'MESSAGE_0178', null, 'RED');
                    break;
                }
                self::event($gameId, $me['id'], $msg, null, 'RED');
                $done = self::hurt($me, $gameId, $damage * $fierce, 'NORMAL', $name);
                if ($done > 0 && ($tile === F('DARTTRAP2') || $tile === F('DARTTRAP_PERMA'))) {
                    Inventory::addPoison($c, 7 + intdiv($depth, 3));     // poisoned dart
                }
                break;

            case F('TRAPDOOR2'):
                // PlayerDoPitTrap: fall one level deeper, potions may break
                self::hurt($me, $gameId, (intdiv($depth * $depth, 120) + rnd(5) + 1) * $fierce, 'TRUE', $name);
                self::event($gameId, $me['id'], 'MESSAGE_0022', null, 'RED');
                $broken = [];
                $effects = Items::effects(self::seed($gameId));
                foreach ($c['inventory'] ?? [] as $n => $item) {
                    $type = Items::get($item['id'])['type'];
                    if ($type !== 'POTION' && $type !== 'ALCOHOLIC') continue;
                    $count = 0;
                    for ($k = 0; $k < $item['amount']; $k++) if ($chance() <= 20 + intdiv($depth * 2, 3)) $count++;
                    if (!$count) continue;
                    $broken[] = self::itemLabel($item, Inventory::identified($c, $item), $effects);
                    $c['inventory'][$n]['amount'] -= $count;
                }
                $c['inventory'] = array_values(array_filter($c['inventory'] ?? [], fn($it) => $it['amount'] > 0));
                if ($broken) self::event($gameId, $me['id'], 'MESSAGE_0348+' . implode('+, +', array_slice($broken, 0, 4)));
                if (!self::checkDeath($me, $gameId)) {
                    // from level 100 on more and more pits (by their place), and every pit on a level of secret
                    // doors, lead back to the entrance instead of deeper
                    if (abs(crc32("$depth,{$x},{$y}")) % 100 < ($depth - 99) * 3 || LevelMods::has($level, LevelMods::SECRET_DOORS)) {
                        self::event($gameId, $me['id'], 'MESSAGE_0521', null, 'BLUE');
                        [$me['x'], $me['y']] = [$level->entrance['x'], $level->entrance['y']];
                    } else {
                        $me['depth']++;
                        $me['noLevelUp'] = true;   // PlayerEnterLevel(..., AllowLevelUp = #False)
                    }
                }
                break;

            case F('NET_TRAP'):
                // spider webs on and around the player
                self::event($gameId, $me['id'], "MESSAGE_ACTIVATE_TRAP+(+$name+)", Combat::args(['field' => [$x, $y, $depth, F('NET_TRAP')]]), 'RED');
                for ($k = 0; $k <= 4; $k++) {
                    $nx = $x + NEIGHBOUR[$k][0];
                    $ny = $y + NEIGHBOUR[$k][1];
                    if ($level->isEmpty($nx, $ny)) $level->setTile($nx, $ny, $level->getBg($nx, $ny), F('NET'));
                }
                break;

            case F('ALARM_TRAP'):
            case F('ALARM_TRAP_PERMA'):
                // an ambush next to the player, and every monster nearby is alert
                self::event($gameId, $me['id'], "MESSAGE_ACTIVATE_TRAP+(+$name+)", Combat::args(['field' => [$x, $y, $depth, F('ALARM_TRAP')]]), 'RED');
                self::ambush($me, $level, $gameId, Monsters::random((int)($depth * 1.1)));
                q('UPDATE monsters SET status = ? WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ? AND status <> ?',
                    [Monsters::STATUS_ALERT, $gameId, $depth, $x - 5, $x + 5, $y - 5, $y + 5, Monsters::STATUS_FRIEND]);
                break;

            case F('RUNETRAP_CURSE2'):
                // sometimes back to an older level, otherwise a curse
                if ($depth >= 3 && $chance() > 85) {
                    self::event($gameId, $me['id'], 'MESSAGE_0663');
                    $me['depth'] = max(1, $depth - 1 - rnd(1));
                    $me['arrive'] = 'random';
                } else {                                        // a random curse, 400 turns (more from depth 100 on)
                    $curse = Curses::add($c, null, $fierce * 100 * (intdiv(rnd($depth), 100) + 4));
                    self::event($gameId, $me['id'], 'MESSAGE_0020+: +' . Curses::name($curse), null, 'GREY');
                }
                break;

            case F('RUNETRAP_POISON2'):
            case F('RUNETRAP_FIRE2'):
            case F('RUNETRAP_ICE2'):
                // the runes cover the surroundings with poison clouds, fire or ice (70 % of the free tiles)
                $color = $tile === F('RUNETRAP_POISON2') ? 'GREEN' : 'RED';
                self::event($gameId, $me['id'], 'MESSAGE_0020', null, $color);
                [$newTile, $damage] = match ($tile) {
                    F('RUNETRAP_POISON2') => [F('POISONEOUS'), 1 + intdiv($depth * $fierce, 5)],
                    F('RUNETRAP_FIRE2') => [F('FIRE2'), 1 + intdiv($depth * $fierce, 6)],
                    default => [F('ICE'), 0],
                };
                $todo = intdiv($depth * $fierce * 3, 4);
                foreach (self::spiral() as [$dx, $dy]) {
                    if ($todo <= 0) break;
                    $nx = $x + $dx;
                    $ny = $y + $dy;
                    if (!$level->inBounds($nx, $ny)) continue;
                    if ($level->isEmpty($nx, $ny)) {
                        if (rnd(99) < 70) {                  // skip some, so hidden things stay hidden
                            $level->setTile($nx, $ny, $level->getBg($nx, $ny), $newTile, $damage);
                            $todo--;
                        }
                    } elseif ($newTile === F('POISONEOUS') && $level->getFg($nx, $ny) === F('POISONEOUS')) {
                        $level->stat1[$level->idx($nx, $ny)] += $damage;
                        $todo--;
                    }
                }
                $level->setTile($x, $y, $level->getBg($x, $y), $newTile, $damage);
                break;

            case F('MANALOSS2'):
            case F('MANALOSS_PERMA'):
                self::event($gameId, $me['id'], 'MESSAGE_0023', null, 'BLUE');
                $c['mana'] = 0;
                break;

            case F('NAILPIT'):
                if (Inventory::equipped($c, 'BOOTS')) {
                    self::event($gameId, $me['id'], 'MESSAGE_0832');
                } else {
                    self::event($gameId, $me['id'], 'MESSAGE_0831', null, 'RED');
                    $done = self::hurt($me, $gameId, 1 + intdiv($depth * 100, 3500), 'NORMAL', $name, true);
                    // deep down the nails carry a disease (poison resistance protects)
                    if ($depth > 49 && $done > 0 && rnd(199) < $depth - 49 && rnd(99) + 1 >= Character::resist($c, 'POISON')) {
                        $c['disease'] = ($c['disease'] ?? 0) + 1;
                        $c['diseaseTurns'] = ($c['diseaseTurns'] ?? 0) + rnd(intdiv($depth, 3)) + 1;
                        self::event($gameId, $me['id'], 'MESSAGE_0825+!', null, 'GREEN');
                    }
                }
                break;
        }
        return true;
    }

    /**
     * Fire, campfires and poison clouds hurt whoever stands in them, on entering and at the end of the turn (harmful_tile).
     * @return bool turn ends
     */
    private static function harmfulTile(array &$me, Level $level, int $gameId): bool
    {
        $i = $level->idx($me['x'], $me['y']);
        $type = $level->fg[$i] ?: $level->bg[$i];
        if ($type === F('POISONEOUS')) {
            Inventory::addPoison($me['character'], $level->stat1[$i]);
        } elseif ($type === F('FIRE1') || $type === F('CAMPFIRE')) {   // a small fire: 1, nothing with breath of winter
            if (!Magic::enchantment($me['character'], 'BREATH_OF_WINTER')) self::hurt($me, $gameId, 1, 'FIRE', 'TILE_Fire_name');
            return true;
        } elseif ($type === F('FIRE2')) {                   // breath of winter: half the damage
            $winter = Magic::enchantment($me['character'], 'BREATH_OF_WINTER');
            self::hurt($me, $gameId, $winter ? 1 + intdiv($level->stat1[$i], 2) : $level->stat1[$i], 'FIRE', 'TILE_Fire_name');
            return true;
        }
        return false;
    }

    /** Flying (the fly spell, bat or bird shape): over water and lava without touching them */
    private static function flying(array $c): bool
    {
        return Magic::enchantment($c, 'FLY') || Magic::enchantment($c, 'BATSHAPE') || Magic::enchantment($c, 'BIRDSHAPE');
    }

    /**
     * Stepping onto lava or water (PlayerCheckSpecialField, on_waterfield). Lava burns 3 (5 with the breath of
     * winter, sic). Water quenches the thirst (not of vampires) and fills the water skins; who neither flies
     * nor walks on water is in the water, and without swimming loses 1 life (2 with the curse of Poseidon)
     * and the rest of the turn.
     * @return bool turn ends
     */
    private static function enterTile(array &$me, Level $level, int $gameId): bool
    {
        $c = &$me['character'];
        $i = $level->idx($me['x'], $me['y']);
        $type = $level->fg[$i] ?: $level->bg[$i];
        $ends = false;
        if (in_array($type, [F('HEADSTONE'), F('LABORATORY2'), F('BOOKS2')], true) && !Magic::enchantment($c, 'ETHERALNESS')) {
            return self::search($me, $level, $gameId, $type);
        }
        if ($type === F('PORTCULIS1') && !Magic::enchantment($c, 'ETHERALNESS')) {   // the portcullis drops behind me
            $level->fg[$i] = F('PORTCULIS2');
            self::event($gameId, $me['id'], '', Combat::args(['sound' => 'metal.wav']));
            return false;
        }
        if ($type === F('TELEPORTER')) {                  // to its partner, unless shielded (then Space)
            if (Magic::enchantment($c, 'TELEPORT_SHIELD')) self::event($gameId, $me['id'], 'MESSAGE_1050', null, 'PURPLE');
            else self::teleporter($me, $level, $gameId);
            return false;
        }
        if ($type === F('LAVA') && !self::flying($c)) {
            self::hurt($me, $gameId, Magic::enchantment($c, 'BREATH_OF_WINTER') ? 5 : 3, 'FIRE', 'TILE_Lava_name');
            $ends = true;
        }
        if (!Fields::prop($type, 'water')) {
            $c['inWater'] = false;
            return $ends;
        }
        if (!Combat::has($c, 'VAMPIRISM')) $c['thirst'] = 0;
        foreach ($c['inventory'] ?? [] as $n => $it) {
            $p = Items::get($it['id']);
            if ($p['key'] === 'WASSERSCHLAUCH') $c['inventory'][$n]['status'] = $p['a1'];
        }
        $c['inWater'] = !self::flying($c) && !Magic::enchantment($c, 'WALK_ON_WATER');
        if ($c['inWater'] && !Combat::has($c, 'SCHWIMMEN')) {
            self::hurt($me, $gameId, Curses::has($c, 'DES_POSEIDON') ? 2 : 1, 'TRUE', 'MESSAGE_ROD_Drown');
            $ends = true;
        }
        return $ends;
    }

    /**
     * A teleporter sends to its partner (stat1, stat2: TeleportPlayer); someone standing there: next to it.
     */
    private static function teleporter(array &$me, Level $level, int $gameId): void
    {
        $i = $level->idx($me['x'], $me['y']);
        [$tx, $ty] = [$level->stat1[$i], $level->stat2[$i]];
        if (!$level->inBounds($tx, $ty) || ($tx === $me['x'] && $ty === $me['y'])) return;
        $depth = (int)$me['depth'];
        // TeleportPlayer (magic.pbi): the green stars glimmer on the old porter, then on the new one
        // (Sternchen(156, 156, 4)); my view stays on the old porter until its stars are over (hold)
        self::event($gameId, $me['id'], 'TILE_Teleporter_name', Combat::args(['anim' => [$me['x'], $me['y'], $depth, 'stars'], 'hold' => 1]), 'PURPLE');
        // the original puts the player on the partner whatever stands there; here a monster or another player
        // there pushes to the nearest free tile, a summoned creature does not (it shares tiles like when walking)
        $at = self::freeSpot($level, $gameId, $me['id'], $tx, $ty, $depth, true);
        [$me['x'], $me['y']] = [$at['x'], $at['y']];
        self::event($gameId, $me['id'], '', Combat::args(['anim' => [$me['x'], $me['y'], $depth, 'stars']]), 'PURPLE');
    }

    /**
     * AmbushPlayer: a monster appears on a free tile next to the player, alert, without loot. Water monsters
     * only rise from the water, land monsters only on land, fliers anywhere. With $randomDepth a random
     * ambusher of that level is chosen: from the water ones if more free water than land is around.
     */
    private static function ambush(array $me, Level $level, int $gameId, ?array $monster, int $randomDepth = 0): bool
    {
        if (!$monster && !$randomDepth) return false;
        $occupied = [];
        foreach (q('SELECT x, y, kind FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $me['depth']])->fetchAll() as $m) {
            foreach (Monsters::cells($m) as [$cx, $cy]) if ($level->inBounds($cx, $cy)) $occupied[$level->idx($cx, $cy)] = true;
        }
        foreach (q('SELECT x, y FROM players WHERE game_id = ? AND depth = ? AND ' . self::ALIVE, [$gameId, $me['depth']])->fetchAll() as $p) {
            $occupied[$level->idx((int)$p['x'], (int)$p['y'])] = true;
        }
        $land = $water = [];
        for ($k = 1; $k <= 4; $k++) {
            $nx = $me['x'] + NEIGHBOUR[$k][0];
            $ny = $me['y'] + NEIGHBOUR[$k][1];
            if (!$level->inBounds($nx, $ny)) continue;
            if (Monsters::tileIsFree($level, $nx, $ny, $occupied)) $land[] = [$nx, $ny];
            if (Monsters::tileIsFree($level, $nx, $ny, $occupied, true)) $water[] = [$nx, $ny];
        }
        if (!$monster) {
            if (!$land && !$water) return false;
            $monster = Monsters::random($randomDepth, true, count($water) > count($land));
            if (!$monster) return false;
        }
        $free = Monsters::hasType($monster, 'WATER') ? $water : $land;
        if (Monsters::hasTrait($monster, 'FLYING')) $free = array_merge($land, $water);
        if (!$free) return false;
        [$nx, $ny] = $free[rnd(count($free) - 1)];
        self::insertMonster($gameId, (int)$me['depth'], ['kind' => $monster['hash'], 'x' => $nx, 'y' => $ny, 'hp' => $monster['life'],
            'status' => Monsters::STATUS_ALERT, 'skilldrop' => Monsters::LATE_SPAWN]);
        return true;
    }

    /**
     * The ambush in PlayerEndTurn: a counter grows by 100 every turn (not while the song of loneliness
     * plays); after 30 quiet turns the chance is (counter - 3000) in 10000. Sensing danger calls off
     * half of them. An ambush monster of the level (or of the number of levels explored, if more)
     * appears next to the player and the counter starts again.
     */
    private static function checkAmbush(array &$me, int $gameId): void
    {
        $c = &$me['character'];
        if (Magic::enchantment($c, 'SONG_OF_LONELINESS')) return;
        $c['ambush'] = ($c['ambush'] ?? 0) + (Curses::has($c, 'DES_MARDUK') ? 200 : 100);   // Marduk: twice as often
        $chance = $c['ambush'] - 3000;
        $depth = (int)$me['depth'];
        $level = self::loadLevel($gameId, $depth);
        if (LevelMods::has($level, LevelMods::AMBUSHES)) $chance *= 2;          // the level modifier "ambushes"
        if ($chance <= 0 || rnd(10000) >= $chance) return;
        if (Inventory::has($c, 'GEFAHREN_SPUEREN') && rnd(99) < 50) {
            $c['ambush'] = 0;
            return;
        }
        if (self::ambush($me, $level, $gameId, null, max($depth, $c['levelsExplored'] ?? 0))) {
            self::event($gameId, $me['id'], 'MESSAGE_0004', null, 'RED');
            $c['ambush'] = 0;
        }
    }

    /** Offsets around a tile, nearest first (the neighbour table beyond the eight surrounding tiles) */
    private static function spiral(): array
    {
        static $list = null;
        if ($list) return $list;
        $list = [];
        for ($dx = -8; $dx <= 8; $dx++) for ($dy = -8; $dy <= 8; $dy++) if ($dx || $dy) $list[] = [$dx, $dy];
        usort($list, fn($a, $b) => ($a[0] ** 2 + $a[1] ** 2) <=> ($b[0] ** 2 + $b[1] ** 2));
        return $list;
    }

    // ---- items --------------------------------------------------------------------------------

    /** chest(): the item inside (stat1), or a new one if the chest was empty; the chest stays if the backpack is full */
    private static function openChest(array &$me, Level $level, int $gameId): void
    {
        $c = $me['character'];
        if (Curses::has($c, 'DER_ASTARTE')) {                          // the curse of Astarte: nothing to find
            self::event($gameId, $me['id'], 'MESSAGE_0179', null, 'GREY');
            return;
        }
        if (count($c['inventory'] ?? []) >= Inventory::size($c)) {
            self::event($gameId, $me['id'], 'MESSAGE_0428', null, 'RED');
            return;
        }
        $i = $level->idx($me['x'], $me['y']);
        $id = $level->stat1[$i];
        if ($id <= 0) {
            $treasureLevel = $me['depth'] + Character::luck($c);
            $id = match (true) {
                $level->fg[$i] === F('BLUECHEST2') => Items::uncommonTreasure($treasureLevel),
                $level->fg[$i] === F('GREENCHEST2'), $level->bg[$i] === F('WATER_GREEN_CHEST') => Items::magicTreasure($treasureLevel),
                default => Items::mundaneTreasure($treasureLevel),
            };
        }
        if (!self::giveItem($me, $gameId, Items::spawn($id))) return;
        self::score($me, 'LOOT_CHEST');
        if (in_array($level->bg[$i], [F('WATER_CHEST'), F('WATER_GREEN_CHEST')], true)) $level->setTile($me['x'], $me['y'], F('WATER'));
        else $level->clearTile($me['x'], $me['y']);
    }

    /** AddBackpackItem with the "you find" message. @return bool false if the backpack is full */
    private static function giveItem(array &$me, int $gameId, array $item): bool
    {
        $item['equipped'] = false;
        if (Inventory::add($me['character'], $item) === null) {
            self::event($gameId, $me['id'], 'MESSAGE_0428', null, 'RED');
            return false;
        }
        $name = self::itemLabel($item, Inventory::identified($me['character'], $item), Items::effects(self::seed($gameId)));
        if ($item['amount'] > 1) self::event($gameId, $me['id'], 'MESSAGE_0006+# +' . $name, (string)$item['amount'], 'YELLOW');
        else self::event($gameId, $me['id'], 'MESSAGE_0006+' . $name, null, 'YELLOW');
        return true;
    }

    /** Message parts naming an item; potions and mushrooms only show their effect once identified */
    private static function itemLabel(array $item, bool $known, array $effects): string
    {
        $id = $item['id'];
        $p = Items::get($id);
        if ($p['type'] === 'SCROLL') {                      // GetItemName: "Schriftrolle (spell)" once identified
            $spell = Items::spellName(Items::scrollKey($item));
            return $known && $spell ? 'MESSAGE_0658+ (+' . $spell . '+)' : 'MESSAGE_0584';
        }
        if ($p['type'] === 'POTION') {
            return $known ? 'MESSAGE_0734+ (+' . (Items::spellName($effects[$id] ?? null) ?? 'MESSAGE_0722') . '+)' : 'MESSAGE_0586';
        }
        if ($p['type'] === 'MUSHROOM') {
            return 'MESSAGE_0585+ (+' . ($known ? (Items::spellName($effects[$id] ?? null) ?? 'MESSAGE_0722') : 'MESSAGE_0553') . '+)';
        }
        return $p['hash'] . '_name';
    }

    /**
     * Golden and silver keys on a locked door, blue or green chest on or next to the player's tile
     * (ActivateItem, #OBJECT_GOLDENER_SCHLUESSEL). The key is used up.
     */
    private static function useKey(array &$me, Level $level, int $gameId, int $slot): bool
    {
        $golden = Items::get($me['character']['inventory'][$slot]['id'])['key'] === 'GOLDENER_SCHLUESSEL';
        foreach ([[0, 0], [0, -1], [1, 0], [0, 1], [-1, 0]] as [$dx, $dy]) {
            $x = $me['x'] + $dx;
            $y = $me['y'] + $dy;
            if (!$level->inBounds($x, $y)) continue;
            $i = $level->idx($x, $y);
            switch ($level->fg[$i]) {
                case F('DOOR2'):
                    if ($level->stat1[$i] === 2) continue 2;
                    if ($level->stat1[$i] === 1) {               // jammed: no key fits
                        self::event($gameId, $me['id'], 'MESSAGE_0524');
                        return false;
                    }
                    $level->fg[$i] = F('OPEN_DOOR');
                    self::score($me, 'UNLOCK_DOOR');
                    break;
                case F('GREENCHEST1'):
                    if (!$golden && !Inventory::has($me['character'], 'SCHLOESSER_OEFFNEN')) {
                        self::event($gameId, $me['id'], 'MESSAGE_0978', null, 'BLUE');
                        return false;
                    }
                    $level->fg[$i] = F('GREENCHEST2');
                    self::score($me, 'UNLOCK_CHEST');
                    break;
                case F('BLUECHEST1'):
                    $level->fg[$i] = F('BLUECHEST2');
                    self::score($me, 'UNLOCK_CHEST');
                    break;
                default:
                    continue 2;
            }
            Inventory::removeOne($me['character'], $slot);
            return true;
        }
        self::event($gameId, $me['id'], 'MESSAGE_0255');
        return false;
    }

    /** @return ?array{id:int,item:array} */
    private static function floorItem(int $gameId, int $depth, int $x, int $y): ?array
    {
        $row = q('SELECT id, item FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $depth, $x, $y])->fetch();
        return $row ? ['id' => (int)$row['id'], 'item' => json_decode($row['item'], true)] : null;
    }

    /** TileIsFreeForItem: walkable, and no chest, gold or stairs there */
    private static function itemFits(Level $level, int $x, int $y): bool
    {
        if ($level->isImpassable($x, $y)) return false;
        $fg = $level->fg[$level->idx($x, $y)];
        return $fg === 0 || in_array($fg, [F('OPEN_DOOR'), F('NET')], true);
    }

    private static function putItem(int $gameId, int $depth, int $x, int $y, array $item): void
    {
        unset($item['equipped']);
        q('INSERT INTO floor_items (game_id, depth, x, y, item) VALUES (?, ?, ?, ?, ?)', [$gameId, $depth, $x, $y, json_encode($item)]);
    }

    private static function seed(int $gameId): int
    {
        return (int)q('SELECT seed FROM games WHERE id = ?', [$gameId])->fetchColumn();
    }

    /** PlayerFindGold: amount = 1 + chance(0..255) * (50 + luck) / 512 */
    private static function findGold(array &$me, int $gameId): void
    {
        if (Curses::has($me['character'], 'DES_LEPRECHAUN')) {
            self::event($gameId, $me['id'], 'MESSAGE_0007', null, 'GREY');
            return;
        }
        $amount = 1 + intdiv(rnd(255) * (50 + Character::luck($me['character'])), 512);
        $me['gold'] += $amount;
        self::event($gameId, $me['id'], 'MESSAGE_0006+#+MESSAGE_0008', (string)$amount, 'YELLOW');
    }

    /** PlayerGiveGold: the curse of the leprechaun takes it away */
    private static function giveGold(array &$me, int $gameId, int $amount): void
    {
        if (Curses::has($me['character'], 'DES_LEPRECHAUN')) self::event($gameId, $me['id'], 'MESSAGE_0007', null, 'GREY');
        else $me['gold'] += $amount;
    }

    /**
     * Nearest walkable tile to x,y (breadth-first) that no monster and no other living character occupies.
     * @return array{x:int,y:int}
     */
    private static function freeSpot(Level $level, int $gameId, int $exceptId, int $x, int $y, int $depth = 1, bool $creaturesShare = false): array
    {
        $taken = [];
        // $creaturesShare: summoned creatures share tiles with everyone, as when walking (bump)
        $who = !$creaturesShare ? '' : (q('SELECT owner_id FROM players WHERE id = ?', [$exceptId])->fetchColumn() !== null
            ? ' AND FALSE' : ' AND owner_id IS NULL');
        foreach (q('SELECT x, y FROM players WHERE game_id = ? AND depth = ? AND id <> ? AND ' . self::ALIVE . $who,
            [$gameId, $depth, $exceptId])->fetchAll() as $p) {
            $taken[$level->idx((int)$p['x'], (int)$p['y'])] = true;
        }
        foreach (q('SELECT x, y, kind FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetchAll() as $m) {
            foreach (Monsters::cells($m) as [$cx, $cy]) if ($level->inBounds($cx, $cy)) $taken[$level->idx($cx, $cy)] = true;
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
    /**
     * A new world for a game everyone died in: a new seed (levels, item looks), no levels, monsters, items on the
     * floor or creatures; the staff quest and the extinct monsters start over. Levels are built again on arrival.
     */
    private static function newWorld(int $gameId): void
    {
        q('UPDATE games SET seed = ?, staff = NULL, extinct = NULL WHERE id = ?', [random_int(1, 2_000_000_000), $gameId]);
        q('DELETE FROM levels WHERE game_id = ?', [$gameId]);
        q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
        q('DELETE FROM floor_items WHERE game_id = ?', [$gameId]);
        q('DELETE FROM players WHERE game_id = ? AND owner_id IS NOT NULL', [$gameId]);
    }

    private static function loadLevel(int $gameId, int $depth): Level
    {
        $row = q('SELECT * FROM levels WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetch();
        if (!$row) {
            $seed = (int)q('SELECT seed FROM games WHERE id = ?', [$gameId])->fetchColumn();
            // the next staff piece: its room on the level it is due (GenerateLabyrinth, "Force a staff piece")
            $staff = self::staff($gameId);
            $staffRoom = $depth >= $staff['next'] && $staff['number'] < 9 ? Rooms::staffRoom($staff['number'] + 1) : null;
            // the level type: what the way down of the level above promised (its stat1), else a labyrinth
            $type = LevelTypes::LABYRINTH;
            $above = $depth > 1 ? q('SELECT size, floor_type, wall_type, exit_x, exit_y, tiles FROM levels WHERE game_id = ? AND depth = ?',
                [$gameId, $depth - 1])->fetch() : null;
            if ($above) {
                $up = new Level((int)$above['size'], $depth - 1, (int)$above['floor_type'], (int)$above['wall_type']);
                $up->unpackTiles($above['tiles']);
                $i = $up->idx((int)$above['exit_x'], (int)$above['exit_y']);
                if (LevelTypes::isExit($up->fg[$i]) && $up->fg[$i] !== F('STAIRS_DOWN') && LevelTypes::isSpecial($up->stat1[$i])) $type = $up->stat1[$i];
                if ($up->fg[$i] === F('STAIRS_DOWN') && $up->stat1[$i] === LevelTypes::THIEVES_NEST) $type = LevelTypes::THIEVES_NEST;
            }
            $level = generate_labyrinth($depth, $seed + $depth * 7919, $seed, $staffRoom, $type, $staff);
            if ($staffRoom && in_array($staffRoom, array_column($level->rooms, 'type'), true)) {
                $staff['number']++;
                $staff['next'] = 10 + random_int(0, 9) + 10 * $staff['number'];
                q('UPDATE games SET staff = ? WHERE id = ?', [json_encode($staff), $gameId]);
            }
            mt_srand(); // back to unpredictable randomness for gameplay
            q(
                'INSERT INTO levels (game_id, depth, size, floor_type, wall_type, entrance_x, entrance_y, exit_x, exit_y, tiles, meta)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                [$gameId, $depth, $level->size, $level->floorType, $level->wallType,
                 $level->entrance['x'], $level->entrance['y'], $level->exit['x'], $level->exit['y'], $level->packTiles(), $level->packMeta()]
            );
            $level->id = (int)db()->lastInsertId();
            $level->music ??= Level::pickMusic($depth, random_int(0, $depth * 10));   // after the seeded generation
            q('UPDATE levels SET meta = ? WHERE id = ?', [$level->packMeta(), $level->id]);
            foreach ($level->monsters as $m) self::insertMonster($gameId, $depth, $m);
            foreach ($level->items as $it) self::putItem($gameId, $depth, $it['x'], $it['y'], $it['item']);
            return $level;
        }
        $level = new Level((int)$row['size'], (int)$row['depth'], (int)$row['floor_type'], (int)$row['wall_type']);
        $level->id = (int)$row['id'];
        $level->version = (int)$row['version'];
        $level->entrance = ['x' => (int)$row['entrance_x'], 'y' => (int)$row['entrance_y']];
        $level->exit = ['x' => (int)$row['exit_x'], 'y' => (int)$row['exit_y']];
        $level->unpackTiles($row['tiles']);
        $level->unpackMeta($row['meta'] ?? null);
        return $level;
    }

    private static function saveLevel(Level $level): void
    {
        q('UPDATE levels SET tiles = ?, meta = ?, version = version + 1 WHERE id = ?', [$level->packTiles(), $level->packMeta(), $level->id]);
    }

    /**
     * The player of a token. $acting: when it is the turn of a creature this player owns, the creature instead
     * (its owner steers it, SummonCreature: the creature is a player of its own in the turn order).
     */
    private static function player(string $token, bool $lock = false, bool $acting = true): array
    {
        $row = q('SELECT * FROM players WHERE token = ?' . ($lock ? ' FOR UPDATE' : ''), [$token])->fetch();
        if (!$row) throw new GameError('unknown player');
        if ($acting && $row['owner_id'] === null) {
            $turn = q('SELECT p.id FROM games g JOIN players p ON p.id = g.turn_player WHERE g.id = ? AND p.owner_id = ?',
                [$row['game_id'], $row['id']])->fetchColumn();
            if ($turn) $row = q('SELECT * FROM players WHERE id = ?' . ($lock ? ' FOR UPDATE' : ''), [$turn])->fetch();
        }
        $row['owner_id'] = $row['owner_id'] === null ? null : (int)$row['owner_id'];
        if ($row['owner_id'] !== null && $row['character_data'] !== null) {   // the owner's enchant creature spell
            $owner = json_decode((string)q('SELECT character_data FROM players WHERE id = ?', [$row['owner_id']])->fetchColumn(), true) ?? [];
            $cd = json_decode($row['character_data'], true);
            $cd['enhance'] = Creatures::enhancement($owner);
            $row['character_data'] = json_encode($cd);
        }
        foreach (['id', 'game_id', 'seat', 'depth', 'x', 'y', 'face', 'gold', 'appearance'] as $k) $row[$k] = (int)$row[$k];
        $row['character'] = $row['character_data'] === null ? null : json_decode($row['character_data'], true);
        if ($row['character'] !== null && !isset($row['character']['inventory'])) {
            // created before there were items: give the starting equipment, with the torch already burning
            // as it did back then (stored with the next action)
            $fresh = Character::build($row['character']['skills'], Items::effects(self::seed($row['game_id'])));
            foreach (['inventory', 'known', 'hunger', 'thirst', 'poison'] as $k) $row['character'][$k] = $fresh[$k];
            unset($row['character']['weapon'], $row['character']['light']);
            foreach ($row['character']['inventory'] as $n => $i) {
                if (Items::get($i['id'])['type'] === 'LIGHT') {
                    Inventory::toggleEquip($row['character'], $n);
                    break;
                }
            }
        }
        // created before level ups: every level down to the current one counts as visited
        if ($row['character'] !== null && !isset($row['character']['explored'])) {
            $row['character']['explored'] = range(1, max(1, $row['depth']));
        }
        // created before magic: the starting cast chances
        if ($row['character'] !== null && !isset($row['character']['spellsKnown'])) {
            $row['character']['spellsKnown'] = Magic::initialKnown($row['character']);
        }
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
