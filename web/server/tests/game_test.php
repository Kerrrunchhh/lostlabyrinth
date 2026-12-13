<?php
// Integration test against a real MySQL database. Uses a SEPARATE test database:
//   LOSTLABY_CONFIG=/path/to/test-config.php php web/server/tests/game_test.php
// It creates games in that database (they are not cleaned up).

require_once __DIR__ . '/../lib/game.php';

if (!getenv('LOSTLABY_CONFIG')) {
    fwrite(STDERR, "Set LOSTLABY_CONFIG to a test database config, this test writes data.\n");
    exit(2);
}

$fail = 0;
function check(string $name, callable $fn): void
{
    global $fail;
    try {
        $fn();
        echo "PASS $name\n";
    } catch (Throwable $e) {
        $fail++;
        echo "FAIL $name: {$e->getMessage()} ({$e->getFile()}:{$e->getLine()})\n";
    }
}
function ok(bool $c, string $msg): void
{
    if (!$c) throw new RuntimeException($msg);
}
function expectError(callable $fn, string $contains): void
{
    try {
        $fn();
    } catch (GameError $e) {
        ok(str_contains($e->getMessage(), $contains), "wrong error: {$e->getMessage()}");
        return;
    }
    throw new RuntimeException("expected error '$contains'");
}
function st(string $token): array
{
    return GameService::state($token, 0, 0, -1, 0);
}
function me(array $s): array
{
    foreach ($s['players'] as $p) if ($p['id'] === $s['me']) return $p;
    throw new RuntimeException('me missing');
}
/** first direction from the player's tile that is walkable and not occupied by another player, or 0 */
function freeDir(array $s, Level $l): int
{
    $p = me($s);
    for ($d = 1; $d <= 4; $d++) {
        $x = $p['x'] + NEIGHBOUR[$d][0];
        $y = $p['y'] + NEIGHBOUR[$d][1];
        $occupied = false;
        foreach ($s['players'] as $o) {
            if ($o['id'] !== $p['id'] && $o['depth'] === $p['depth'] && $o['x'] === $x && $o['y'] === $y) $occupied = true;
        }
        if ($l->inBounds($x, $y) && !$l->isImpassable($x, $y) && !$occupied) return $d;
    }
    return 0;
}
function loadLevelRow(int $gameId, int $depth): int
{
    return (int)q('SELECT id FROM levels WHERE game_id = ? AND depth = ?', [$gameId, $depth])->fetchColumn();
}

function serverLevel(int $levelId): Level
{
    $row = q('SELECT * FROM levels WHERE id = ?', [$levelId])->fetch();
    $l = new Level((int)$row['size'], (int)$row['depth'], (int)$row['floor_type'], (int)$row['wall_type']);
    $l->unpackTiles($row['tiles']);
    $l->unpackMeta($row['meta']);
    $l->entrance = ['x' => (int)$row['entrance_x'], 'y' => (int)$row['entrance_y']];
    $l->exit = ['x' => (int)$row['exit_x'], 'y' => (int)$row['exit_y']];
    return $l;
}

$a = $b = null;

check('create + join: the waiting room until Alice starts; a single player game cannot be joined', function () use (&$a, &$b) {
    $solo = GameService::create('Einsam');
    expectError(fn() => GameService::join($solo['code'], 'Bob'), 'Einzelspieler');
    ok(!GameService::room($solo['token'])['waiting'] && GameService::room($solo['token'])['mode'] === 'single', 'single player game waits');

    $a = GameService::create('Alice', 'multi');
    ok(strlen($a['code']) === 6 && strlen($a['token']) === 32, 'bad code/token');
    $b = GameService::join(strtolower($a['code']), 'Bob');
    ok($b['code'] === $a['code'], 'joined other game');
    $carl = GameService::join($a['code'], 'Carl');
    $room = GameService::room($b['token']);
    ok($room['waiting'] && !$room['host'] && array_column($room['players'], 'name') === ['Alice', 'Bob', 'Carl'], json_encode($room));
    ok(GameService::room($a['token'])['host'] && $room['players'][0]['host'], 'Alice is not the host');
    expectError(fn() => GameService::createCharacter($a['token'], 3, []), 'noch nicht begonnen');
    expectError(fn() => GameService::startGame($b['token']), 'Nur wer');
    expectError(fn() => GameService::leaveRoom($a['token']), 'nicht verlassen');
    GameService::leaveRoom($carl['token']);
    ok(count(GameService::room($a['token'])['players']) === 2, 'Carl is still there');
    GameService::startGame($a['token']);
    ok(!GameService::room($b['token'])['waiting'], 'not started');
    expectError(fn() => GameService::leaveRoom($b['token']), 'läuft schon');
    $s = st($a['token']);
    ok(count($s['players']) === 2, 'expected 2 players');
    ok($s['turnPlayer'] === $s['me'], 'creator should start');
    ok($s['level'] !== null && $s['level']['depth'] === 1 && $s['level']['size'] === 10, 'level 1 missing');
    ok(me($s)['x'] === me(st($b['token']))['x'], 'both start at the entrance');
});

check('no actions before the character exists, appearance unique', function () use (&$a, &$b) {
    expectError(fn() => GameService::move($a['token'], 1), 'Charakter');
    expectError(fn() => GameService::createCharacter($a['token'], 3, [Skills::id('NO_MAGIC'), Skills::id('MANA')]), 'schließen sich aus');
    GameService::createCharacter($a['token'], 3, Skills::$data['templates'][0]['skills']); // warrior
    $before = me(st($a['token']));
    GameService::createCharacter($a['token'], 4, []);   // a second click: the adventurer goes on, nothing new
    $after = me(st($a['token']));
    ok($after['appearance'] === $before['appearance'] && $after['character']['skills'] === $before['character']['skills'], 'the existing adventurer was replaced');
    expectError(fn() => GameService::createCharacter($b['token'], 3, []), 'spielt schon jemand');

    $s = st($a['token']);
    ok(me($s)['hasCharacter'] && me($s)['character']['maxLife'] === 21, 'warrior stats missing');
    ok(me($s)['appearance'] === 3, 'appearance not stored');
    $bob = array_values(array_filter($s['players'], fn($p) => $p['id'] !== $s['me']))[0];
    ok(!$bob['hasCharacter'] && !isset($bob['character']), 'Bob has no character yet');
});

check('a player still creating a character does not block the turn', function () use (&$a, &$b) {
    // make Bob the turn holder while he has no character: Alice may act
    $bobId = me(st($b['token']))['id'];
    q('UPDATE games SET turn_player = ? WHERE id = (SELECT game_id FROM players WHERE id = ?)', [$bobId, $bobId]);
    $s = st($a['token']);
    $l = serverLevel($s['level']['id']);
    for ($d = 1; $d <= 4; $d++) {
        $x = me($s)['x'] + NEIGHBOUR[$d][0];
        $y = me($s)['y'] + NEIGHBOUR[$d][1];
        if ($l->isImpassable($x, $y)) break;
    }
    GameService::move($a['token'], $d); // wall bump: allowed, does not end the turn
    ok(st($a['token'])['turnPlayer'] === me(st($a['token']))['id'], 'Alice should hold the turn now');

    GameService::createCharacter($b['token'], 7, []); // Bob: no skills, 14 points unspent
    $other = array_values(array_filter(st($a['token'])['players'], fn($p) => $p['id'] === $bobId))[0];
    ok($other['hasCharacter'] && $other['maxLife'] === 12 && !isset($other['character']), 'others see only life of Bob');
    ok($other['x'] !== me(st($a['token']))['x'] || $other['y'] !== me(st($a['token']))['y'], 'Bob was placed on Alice');
});

check('join errors', function () {
    expectError(fn() => GameService::join('ZZZZZZ', 'X'), 'nicht gefunden');
    expectError(fn() => GameService::create('   '), 'Name');
});

check('turn order: Bob cannot move first, Alice walks her steps, then Bob', function () use (&$a, &$b) {
    $s = st($a['token']);
    $l = serverLevel($s['level']['id']);
    expectError(fn() => GameService::move($b['token'], 1), 'not your turn');

    // Alice may be blocked by walls; if Bob stands in the only way out of a dead end, move him to the exit
    $dir = freeDir($s, $l);
    if (!$dir) {
        q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$l->exit['x'], $l->exit['y'], $b['token']]);
        $s = st($a['token']);
        $dir = freeDir($s, $l);
    }
    ok($dir > 0, 'no free direction at the entrance');
    // (nothing in the way that a step would only bump into: a door, a chest, a monster)
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    [$tx, $ty] = [me($s)['x'] + NEIGHBOUR[$dir][0], me($s)['y'] + NEIGHBOUR[$dir][1]];
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1 AND x = ? AND y = ?', [$gameId, $tx, $ty]);
    if ($l->getFg($tx, $ty)) {
        $l->fg[$l->idx($tx, $ty)] = 0;
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
    }
    GameService::move($a['token'], $dir);
    $s2 = st($a['token']);
    ok(me($s2)['x'] !== me($s)['x'] || me($s2)['y'] !== me($s)['y'], 'Alice did not move');
    ok($s2['turnPlayer'] === $s2['me'] && me($s2)['character']['speed'] === me($s)['character']['speed'] - 1, 'a step costs one, Alice still on');
    // the last step ends the turn
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.speed", 1) WHERE token = ?', [$a['token']]);
    GameService::move($a['token'], [1 => 3, 2 => 4, 3 => 1, 4 => 2][$dir]);   // and back
    $s2 = st($a['token']);
    ok($s2['turnPlayer'] !== $s2['me'], 'turn did not pass to Bob');
    ok(me($s2)['character']['speed'] === me($s2)['combat']['maxSpeed'], 'steps not refilled: ' . me($s2)['character']['speed'] . '/' . me($s2)['combat']['maxSpeed']);
    ok($s2['turn'] === 1, 'turn counter');
    expectError(fn() => GameService::move($a['token'], $dir), 'not your turn');
});

check('bumping a wall does not end the turn', function () use (&$b) {
    $s = st($b['token']);
    $l = serverLevel($s['level']['id']);
    $p = me($s);
    for ($d = 1; $d <= 4; $d++) {
        $x = $p['x'] + NEIGHBOUR[$d][0];
        $y = $p['y'] + NEIGHBOUR[$d][1];
        if ($l->isImpassable($x, $y) && $l->getFg($x, $y) !== F('DOOR2')) break;
    }
    ok($d <= 4, 'Bob has no wall next to him');
    GameService::move($b['token'], $d);
    $s2 = st($b['token']);
    ok($s2['turnPlayer'] === $s2['me'], 'turn passed on a wall bump');
    ok(me($s2)['x'] === $p['x'] && me($s2)['y'] === $p['y'], 'moved into a wall');
});

check('unchanged state is cheap', function () use (&$a) {
    $s = st($a['token']);
    $again = GameService::state($a['token'], $s['version'], $s['level']['id'], $s['level']['version'], PHP_INT_MAX);
    ok(!empty($again['unchanged']), 'expected unchanged');
});

check('locked door: message, no turn; unlocked door opens and is stored', function () use (&$a, &$b) {
    $s = st($b['token']);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $p = me($s);
    // any neighbour inside the level that nobody stands on (walls are fine, the door replaces them)
    $alice = me(st($GLOBALS['a']['token']));
    for ($dir = 1; $dir <= 4; $dir++) {
        $x = $p['x'] + NEIGHBOUR[$dir][0];
        $y = $p['y'] + NEIGHBOUR[$dir][1];
        $monster = array_filter($s['monsters'], fn($m) => $m['x'] === $x && $m['y'] === $y);
        if ($l->inBounds($x, $y) && !($alice['x'] === $x && $alice['y'] === $y) && !$monster) break;
    }
    ok($dir <= 4, 'no neighbour tile for the door');

    // put a locked door in Bob's way
    $l->setTile($x, $y, $l->floorType, F('DOOR2'), 0);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    $before = st($b['token']);
    GameService::move($b['token'], $dir);
    $after = GameService::state($b['token'], 0, 0, -1, (int)(end($before['events'])['id'] ?? 0));
    ok($after['turnPlayer'] === $after['me'], 'locked door ended the turn');
    ok(in_array('MESSAGE_0185', array_column($after['events'], 'msg'), true), 'no locked message');

    // unlock it: bumping opens it, costs no step
    $l->setTile($x, $y, $l->floorType, F('DOOR2'), 2);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    $speed = me(st($b['token']))['character']['speed'];
    GameService::move($b['token'], $dir);
    ok(serverLevel($levelId)->getFg($x, $y) === F('OPEN_DOOR'), 'door not opened in DB');
    ok(me(st($b['token']))['character']['speed'] === $speed, 'opening cost a step');

    // X: Bob ends his turn
    GameService::skip($b['token']);
    ok(st($b['token'])['turnPlayer'] !== me(st($b['token']))['id'], 'skip did not end the turn');
});

check('gold on activate, stairs down creates level 2', function () use (&$a) {
    $s = st($a['token']);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $p = me($s);

    // gold under Alice
    $l->setTile($p['x'], $p['y'], $l->floorType, F('GOLD'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    GameService::activate($a['token']);
    $s = st($a['token']);
    ok(me($s)['gold'] >= 1 && me($s)['gold'] <= 28, 'gold amount out of range: ' . me($s)['gold']);
    ok(serverLevel($levelId)->getFg($p['x'], $p['y']) === 0, 'gold not removed');

    // Bob's turn now; let him pass by bumping... simply make Bob idle-free: give turn back via Bob's move
    q('UPDATE games SET turn_player = ? WHERE id = (SELECT game_id FROM players WHERE id = ?)', [$s['me'], $s['me']]);

    // stairs down under Alice
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType, F('STAIRS_DOWN'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    GameService::activate($a['token']);
    $s = st($a['token']);
    ok(me($s)['depth'] === 2, 'not on level 2');
    ok($s['level']['depth'] === 2 && $s['level']['size'] === 11, 'level 2 not sent');
    $l2 = serverLevel($s['level']['id']);
    ok(me($s)['x'] === $l2->entrance['x'] && me($s)['y'] === $l2->entrance['y'], 'not at the entrance of level 2');

    // first visit of level 2: a level up waits; nothing else goes until it is chosen
    $c = me($s)['character'];
    ok(($c['levelUps'] ?? 0) === 1, 'no level up: ' . json_encode($c['levelUps'] ?? null));
    ok($c['explored'] === [1, 2], 'explored: ' . json_encode($c['explored']));
    q('UPDATE games SET turn_player = ? WHERE id = (SELECT game_id FROM players WHERE id = ?)', [$s['me'], $s['me']]);
    expectError(fn() => GameService::skip($a['token']), 'Verbesserung');
    expectError(fn() => GameService::advance($a['token'], 11), 'Ungültig');
    GameService::advance($a['token'], 4);   // life: + life gain, also the current life
    $c2 = me(st($a['token']))['character'];
    ok($c2['maxLife'] === $c['maxLife'] + $c['lifeGain'] && $c2['life'] === $c['life'] + $c['lifeGain'], 'life not raised');
    ok($c2['levelUps'] === 0, 'level up not used');
    expectError(fn() => GameService::advance($a['token'], 1), 'Keine Verbesserung');

    // back up and down again: no second level up
    $l2->setTile($l2->entrance['x'], $l2->entrance['y'], $l2->floorType, F('STAIRS_UP'));
    GameService::activate($a['token']);
    ok(me(st($a['token']))['depth'] === 1, 'not back on level 1');
    q('UPDATE games SET turn_player = ? WHERE id = (SELECT game_id FROM players WHERE id = ?)', [$s['me'], $s['me']]);
    $l1 = serverLevel($levelId);
    $p1 = me(st($a['token']));
    $l1->setTile($p1['x'], $p1['y'], $l1->floorType, F('STAIRS_DOWN'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l1->packTiles(), $levelId]);
    GameService::activate($a['token']);
    $c3 = me(st($a['token']))['character'];
    ok(me(st($a['token']))['depth'] === 2 && $c3['levelUps'] === 0, 'level up again on a known level');
});

check('level up: limits, stupidity, wisdom', function () use (&$a) {
    $id = me(st($a['token']))['id'];
    $set = fn(string $json) => q("UPDATE players SET character_data = JSON_MERGE_PATCH(character_data, ?) WHERE id = ?", [$json, $id]);
    $set('{"levelUps": 1, "dexterity": 15, "dexterityLimit": 15}');
    expectError(fn() => GameService::advance($a['token'], 2), 'Maximum');
    GameService::advance($a['token'], 1);
    $set('{"levelUps": 0}');
});

check('idle player is skipped', function () use (&$a, &$b) {
    // make Bob idle, give the turn to Bob: Alice may act anyway
    q('UPDATE players SET last_seen = NOW() - INTERVAL 5 MINUTE WHERE token = ?', [$b['token']]);
    $bobId = me(st($b['token']))['id'];
    q('UPDATE players SET last_seen = NOW() - INTERVAL 5 MINUTE WHERE token = ?', [$b['token']]); // st() refreshed it
    q('UPDATE games SET turn_player = ? WHERE id = (SELECT game_id FROM players WHERE id = ?)', [$bobId, $bobId]);
    $s = st($a['token']);
    $l = serverLevel($s['level']['id']);
    GameService::move($a['token'], freeDir($s, $l));
    $s2 = st($a['token']);
    ok($s2['turnPlayer'] === $s2['me'], 'turn should come back to Alice while Bob is idle');
});

check('walking into a monster attacks it; monsters next to the player strike back', function () use (&$a, &$b) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $l = serverLevel($s['level']['id']);
    $p = me($s);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    // a sturdy goblin that will not die from one blow
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 500, 0, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/']);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    q('UPDATE players SET last_seen = NOW() WHERE token = ?', [$b['token']]); // Bob is back from idling

    $last = (int)(end($s['events'])['id'] ?? 0);
    GameService::move($a['token'], $dir);
    $after = GameService::state($a['token'], 0, 0, -1, $last);
    ok(me($after)['x'] === $p['x'] && me($after)['y'] === $p['y'], 'Alice walked into the monster');
    ok($after['turnPlayer'] !== $after['me'], 'attack did not end the turn');
    $msgs = array_column($after['events'], 'msg');
    ok(in_array('MESSAGE_hit', $msgs, true) || in_array('MESSAGE_0016+ (+MESSAGE_0615+#a+%)', $msgs, true), 'no hit/miss message: ' . implode(' | ', $msgs));
    $goblin = array_values(array_filter($after['monsters'], fn($m) => $m['x'] === $x && $m['y'] === $y));
    if (!$goblin) {   // a critical hit kills at once
        ok(in_array('monsters/goblin/+MESSAGE_0627', $msgs, true), 'goblin vanished without dying');
        return;
    }
    $strike = array_filter($msgs, fn($m) => str_starts_with($m, 'MESSAGE_DAMAGE_TAKEN') || $m === 'MESSAGE_0291' || $m === 'MESSAGE_0178');
    ok(count($strike) >= 1, 'goblin did not strike back: ' . implode(' | ', $msgs));
    if (in_array('MESSAGE_hit', $msgs, true)) ok($goblin[0]['hp'] < 500 && $goblin[0]['status'] === 1, 'hit goblin not hurt/alert');

    // finish it off: 1 hp left, keep attacking until it dies
    q('UPDATE monsters SET hp = 1 WHERE game_id = ? AND x = ? AND y = ? AND depth = ?', [$gameId, $x, $y, $p['depth']]);
    for ($i = 0; $i < 50; $i++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.dead", false) WHERE token = ?', [$a['token']]);
        GameService::move($a['token'], $dir);
        if (!q('SELECT 1 FROM monsters WHERE game_id = ? AND x = ? AND y = ? AND depth = ?', [$gameId, $x, $y, $p['depth']])->fetchColumn()) break;
    }
    ok($i < 50, 'goblin never died');
    $msgs = array_column(GameService::state($a['token'], 0, 0, -1, $last)['events'], 'msg');
    ok(in_array('monsters/goblin/+MESSAGE_0627', $msgs, true), 'no kill message');
});

check('a dead character cannot act, is skipped, and may start over', function () use (&$a, &$b) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 0, "$.dead", true), last_seen = NOW() WHERE token = ?', [$a['token']]);
    q('UPDATE players SET last_seen = NOW() WHERE token = ?', [$b['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    expectError(fn() => GameService::move($a['token'], 1), 'tot');
    ok(me(st($a['token']))['dead'] === true, 'dead flag not in state');

    // Bob may act although the dead Alice holds the turn, and the turn does not go back to her
    $bs = st($b['token']);
    $bl = serverLevel($bs['level']['id']);
    $bd = freeDir($bs, $bl);
    q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    GameService::move($b['token'], $bd ?: 1);
    ok(st($b['token'])['turnPlayer'] === me(st($b['token']))['id'], 'turn went to the dead player');

    // new character: back on level 1 at the entrance, alive, no gold; Bob still lives, so the world stays
    $levels = q('SELECT id FROM levels WHERE game_id = ? ORDER BY id', [$gameId])->fetchAll(PDO::FETCH_COLUMN);
    GameService::createCharacter($a['token'], 11, []);
    $me = me(st($a['token']));
    ok(!$me['dead'] && $me['depth'] === 1 && $me['gold'] === 0 && $me['life'] === 12, 'new character wrong: ' . json_encode($me));
    ok(q('SELECT id FROM levels WHERE game_id = ? ORDER BY id', [$gameId])->fetchAll(PDO::FETCH_COLUMN) === $levels, 'world replaced although Bob lives');
});

check('everyone dead: the new character gets a new world (KillPlayer all_dead ends the game)', function () {
    $g = GameService::create('Wiedergeboren');
    GameService::createCharacter($g['token'], 4, []);
    GameService::activate($g['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    // the dead one had been on level 2, plundered level 1 and left a monster and an item there
    $l1 = loadLevelRow($gameId, 1);
    $p = q('SELECT id, x, y FROM players WHERE token = ?', [$g['token']])->fetch();
    q('UPDATE players SET depth = 2 WHERE id = ?', [$p['id']]);
    GameService::activate($g['token']);
    q('INSERT INTO floor_items (game_id, depth, x, y, item) VALUES (?, 1, ?, ?, ?)', [$gameId, $p['x'], $p['y'], $old = json_encode(Items::spawn(1) + ['mark' => 'old world'])]);
    q('UPDATE games SET staff = ?, extinct = ? WHERE id = ?', ['{"number":3,"next":40,"found":[1,2,3],"won":false}', '["x"]', $gameId]);
    $seed = (int)q('SELECT seed FROM games WHERE id = ?', [$gameId])->fetchColumn();
    ok((int)q('SELECT COUNT(*) FROM levels WHERE game_id = ?', [$gameId])->fetchColumn() === 2, 'two levels expected before');

    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 0, "$.dead", true) WHERE id = ?', [$p['id']]);
    q('INSERT INTO events (game_id, player_id, msg) VALUES (?, ?, ?)', [$gameId, $p['id'], 'MESSAGE_0083']);
    GameService::createCharacter($g['token'], 5, []);
    // a new log: nothing of the dead one (also after reloading the page)
    $msgs = array_column(GameService::state($g['token'], 0, 0, -1, 0)['events'], 'msg');
    ok(!in_array('MESSAGE_0083', $msgs, true), 'old messages in the new log: ' . json_encode($msgs));
    $game = q('SELECT seed, staff, extinct FROM games WHERE id = ?', [$gameId])->fetch();
    ok((int)$game['seed'] !== $seed && empty(json_decode((string)$game['staff'], true)['found'] ?? []) && $game['extinct'] === null, 'game not reset: ' . json_encode($game));
    $levels = q('SELECT id, depth FROM levels WHERE game_id = ?', [$gameId])->fetchAll();
    ok(count($levels) === 1 && (int)$levels[0]['depth'] === 1 && (int)$levels[0]['id'] !== $l1, 'levels not rebuilt: ' . json_encode($levels));
    ok(!q('SELECT COUNT(*) FROM floor_items WHERE game_id = ? AND item = ?', [$gameId, $old])->fetchColumn(), 'old floor item remains');
    $s = st($g['token']);
    ok($s['level']['id'] === (int)$levels[0]['id'] && me($s)['depth'] === 1 && !me($s)['dead'], 'new character not on the new level 1');
});

check('the last one dead and nothing saved: the game is over and deleted; with a save game it stays', function () {
    $died = function (string $name, bool $saved) {
        $g = GameService::create($name);
        GameService::createCharacter($g['token'], 4, []);
        $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
        if ($saved) GameService::saveGame($g['token'], 1, 'Sicher ist sicher');
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 0, "$.dead", true) WHERE token = ?', [$g['token']]);
        return [$g, $gameId, GameService::state($g['token'], 0, 0, -1, 0)];
    };
    [$g, $gameId, $s] = $died('Letzter', false);
    ok(!empty($s['over']) && me($s)['dead'], 'the last state does not say the game is over');
    ok(!q('SELECT COUNT(*) FROM games WHERE id = ?', [$gameId])->fetchColumn(), 'the game is still there');
    ok(!q('SELECT COUNT(*) FROM levels WHERE game_id = ?', [$gameId])->fetchColumn(), 'its levels are still there');
    expectError(fn() => GameService::state($g['token'], 0, 0, -1, 0), 'unknown player');

    [$g, $gameId, $s] = $died('Vorsichtig', true);
    ok(empty($s['over']) && q('SELECT COUNT(*) FROM games WHERE id = ?', [$gameId])->fetchColumn(), 'a game with a save game was deleted');

    // multiplayer: one dead, the other alive: nothing ends
    $h = GameService::create('Erster', 'multi');
    $j = GameService::join($h['code'], 'Zweite');
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$h['token']])->fetchColumn();
    GameService::startGame($h['token']);
    GameService::createCharacter($h['token'], 6, []);
    GameService::createCharacter($j['token'], 7, []);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 0, "$.dead", true) WHERE token = ?', [$h['token']]);
    ok(empty(GameService::state($h['token'], 0, 0, -1, 0)['over']), 'over while a fellow lives');
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 0, "$.dead", true) WHERE token = ?', [$j['token']]);
    ok(!empty(GameService::state($j['token'], 0, 0, -1, 0)['over']) && !q('SELECT COUNT(*) FROM games WHERE id = ?', [$gameId])->fetchColumn(), 'both dead: not over');
});

check('drunk: steps go astray (30 %), the ale keg makes drunk, the drunken master brews', function () {
    $g = GameService::create('Zecher');
    GameService::createCharacter($g['token'], 3, [Skills::id('DRUNKEN_MASTER')]);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    $s = st($g['token']);
    $p = me($s);
    // an open floor of 7 x 7 around the adventurer
    $l = serverLevel($s['level']['id']);
    $cx = max(4, min($l->size - 5, $p['x']));
    $cy = max(4, min($l->size - 5, $p['y']));
    for ($dx = -3; $dx <= 3; $dx++) for ($dy = -3; $dy <= 3; $dy++) $l->setTile($cx + $dx, $cy + $dy, $l->floorType, 0);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
    q('DELETE FROM floor_items WHERE game_id = ?', [$gameId]);
    $set = function (callable $fn) use ($g) {
        $c = json_decode((string)q('SELECT character_data FROM players WHERE token = ?', [$g['token']])->fetchColumn(), true);
        $fn($c);
        q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $g['token']]);
    };
    $turn = fn() => q('UPDATE games SET turn_player = (SELECT id FROM players WHERE token = ?) WHERE id = ?', [$g['token'], $gameId]);

    // brewing: bread becomes beer
    $set(function (array &$c) { $c['inventory'] = []; Inventory::add($c, Items::spawn(Items::id('BROT'))); });
    $turn();
    GameService::craft($g['token'], 'DRUNKEN_MASTER', 0, null, null);
    $keys = array_map(fn($i) => Items::get($i['id'])['key'], me(st($g['token']))['character']['inventory']);
    ok($keys === ['BIER'], 'bread not brewed into beer: ' . json_encode($keys));

    // a drunk without the skill: about 30 % of the steps go astray or sway on the spot
    $astray = 0;
    for ($i = 0; $i < 60; $i++) {
        q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$cx, $cy, $g['token']]);
        $set(function (array &$c) { $c['skills'] = []; $c['drunk'] = 99; $c['speed'] = 7; });
        $turn();
        GameService::move($g['token'], 2);                  // east
        $m = me(st($g['token']));
        if ($m['x'] !== $cx + 1 || $m['y'] !== $cy) $astray++;
    }
    ok($astray >= 6 && $astray <= 35, "steps astray: $astray of 60");

    // the ale keg: with little strength mostly drunk
    $drunk = false;
    for ($i = 0; $i < 20 && !$drunk; $i++) {
        $l = serverLevel($s['level']['id']);
        $l->setTile($cx, $cy, $l->floorType, F('ALE_KEG'), 5);
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
        q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$cx, $cy, $g['token']]);
        $set(function (array &$c) { $c['drunk'] = 0; $c['strength'] = 1; });
        $turn();
        GameService::activate($g['token']);
        $drunk = (me(st($g['token']))['character']['drunk'] ?? 0) > 0;
    }
    ok($drunk, 'the ale keg never made drunk');
});

check('telekinesis fetches gold and an item; insects swarm for a while', function () {
    $g = GameService::create('Hexe');
    GameService::createCharacter($g['token'], 4, [Skills::id('ILLUSIONSMAGIE'), Skills::id('DRUIDENMAGIE'), Skills::id('ERDMAGIE')]);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    q('DELETE FROM floor_items WHERE game_id = ?', [$gameId]);
    $s = st($g['token']);
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $cx = max(4, min($l->size - 5, $p['x']));
    $cy = max(4, min($l->size - 5, $p['y']));
    for ($dx = -3; $dx <= 3; $dx++) for ($dy = -3; $dy <= 3; $dy++) $l->setTile($cx + $dx, $cy + $dy, $l->floorType, 0);
    $l->setTile($cx + 3, $cy, $l->floorType, F('GOLD'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
    q('INSERT INTO floor_items (game_id, depth, x, y, item) VALUES (?, ?, ?, ?, ?)',
        [$gameId, $p['depth'], $cx, $cy + 2, json_encode(Items::spawn(Items::id('BROT')))]);
    q('UPDATE players SET x = ?, y = ?, gold = 0 WHERE token = ?', [$cx, $cy, $g['token']]);
    $set = function (callable $fn) use ($g) {
        $c = json_decode((string)q('SELECT character_data FROM players WHERE token = ?', [$g['token']])->fetchColumn(), true);
        $fn($c);
        q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $g['token']]);
    };
    $turn = fn() => q('UPDATE games SET turn_player = (SELECT id FROM players WHERE token = ?) WHERE id = ?', [$g['token'], $gameId]);
    $master = function (array &$c) {
        $c['circle'] = 15; $c['mana'] = $c['maxMana'] = 500; $c['inventory'] = []; $c['life'] = $c['maxLife'];
        $c['power'] = $c['powerLimit'] = 5;              // the swarm lasts power x special turns: more than this one
        foreach (['TELEKINESIS', 'SWARM', 'STONE_TO_FLESH'] as $k) $c['spellsKnown'][$k] = 100;
    };

    for ($i = 0; $i < 20 && me(st($g['token']))['gold'] === 0; $i++) {
        $set($master);
        $turn();
        GameService::cast($g['token'], 'TELEKINESIS', $cx + 3, $cy);
    }
    $m = me(st($g['token']));
    ok($m['gold'] > 0 && $m['x'] === $cx && $m['y'] === $cy, 'gold fetched, I stay: ' . json_encode([$m['gold'], $m['x'], $m['y']]));
    ok(serverLevel($s['level']['id'])->getFg($cx + 3, $cy) === 0, 'the gold is gone from the floor');
    for ($i = 0; $i < 20 && me(st($g['token']))['character']['inventory'] === []; $i++) {
        $set(function (array &$c) use ($master) { $master($c); });
        $turn();
        GameService::cast($g['token'], 'TELEKINESIS', $cx, $cy + 2);
    }
    $keys = array_map(fn($it) => Items::get($it['id'])['key'], me(st($g['token']))['character']['inventory']);
    ok($keys === ['BROT'], 'the bread came: ' . json_encode($keys));
    ok((int)q('SELECT COUNT(*) FROM floor_items WHERE game_id = ?', [$gameId])->fetchColumn() === 0, 'not on the floor any more');

    // swarm: status 5 with a duration that counts down each turn
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 500, 0, 0)',
        [$gameId, $p['depth'], $cx - 3, $cy, 'monsters/goblin/']);
    $mon = fn() => q('SELECT status, duration FROM monsters WHERE game_id = ? AND x = ? AND y = ?', [$gameId, $cx - 3, $cy])->fetch();
    for ($i = 0; $i < 20 && (int)$mon()['status'] !== Monsters::STATUS_SWARM; $i++) {
        $set($master);
        $turn();
        GameService::cast($g['token'], 'SWARM', $cx - 3, $cy);
    }
    $before = $mon();
    ok((int)$before['status'] === Monsters::STATUS_SWARM && (int)$before['duration'] > 0, 'swarmed: ' . json_encode($before));
    ok(in_array(Monsters::STATUS_SWARM, array_column(st($g['token'])['monsters'], 'status'), true), 'the browser sees the swarm');
    q('UPDATE monsters SET duration = 1 WHERE game_id = ? AND x = ? AND y = ?', [$gameId, $cx - 3, $cy]);
    $turn();
    GameService::skip($g['token']);
    ok((int)$mon()['status'] === Monsters::STATUS_NORMAL, 'the insects are gone: ' . json_encode($mon()));
});

check('items: chest, equip, drop, pick up, eat, key', function () use (&$a, &$b) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $myTurn = function () use ($s, $gameId, $b) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET last_seen = NOW() WHERE token = ?', [$b['token']]);
        q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    };
    $inv = fn() => me(st($a['token']))['character']['inventory'];
    $slotOf = fn(string $key) => array_search(Items::id($key), array_column($inv(), 'id'), true);
    $p = me($s);
    ok(count($p['character']['inventory']) >= 8 && isset($s['items']), 'starting inventory / floor items in state');
    ok(count((array)$p['known']) === 1, 'the healing potion is known');
    ok($p['character']['light'] === 0, 'torch not lit');

    // a chest with a longsword under Alice
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType, F('CHEST'), Items::id('LONGSWORD'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $myTurn();
    $last = (int)(end($s['events'])['id'] ?? 0);
    GameService::activate($a['token']);
    ok($slotOf('LONGSWORD') !== false, 'longsword not in the backpack');
    ok(serverLevel($levelId)->getFg($p['x'], $p['y']) === 0, 'chest not removed');
    $msgs = array_column(GameService::state($a['token'], 0, 0, -1, $last)['events'], 'msg');
    ok(in_array('MESSAGE_0006+ITEM_Longsword_name', $msgs, true), 'no find message: ' . implode(' | ', $msgs));

    // equip: no turn needed
    $myTurn();
    GameService::equip($a['token'], $slotOf('FACKEL1'));
    $s2 = st($a['token']);
    ok(me($s2)['character']['light'] === 9, 'torch not burning');
    ok($s2['turnPlayer'] === $s2['me'], 'equipping ended the turn');
    GameService::equip($a['token'], $slotOf('LONGSWORD'));
    ok(me(st($a['token']))['combat']['damage'][0] === 5, 'longsword not in use: ' . json_encode(me(st($a['token']))['combat']));

    // drop and pick up again
    GameService::drop($a['token'], $slotOf('LONGSWORD'));
    ok($slotOf('LONGSWORD') === false, 'still carried');
    $floor = array_values(array_filter(st($a['token'])['items'], fn($i) => $i['x'] === $p['x'] && $i['y'] === $p['y']));
    ok($floor && $floor[0]['id'] === Items::id('LONGSWORD'), 'not on the floor');
    $myTurn();
    GameService::activate($a['token']);
    ok($slotOf('LONGSWORD') !== false, 'not picked up');
    ok(!array_filter(st($a['token'])['items'], fn($i) => $i['x'] === $p['x'] && $i['y'] === $p['y']), 'still on the floor');

    // eat: turns made Alice a little hungry
    $myTurn();
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.hunger", 150) WHERE token = ?', [$a['token']]);
    $last = (int)(end(st($a['token'])['events'])['id'] ?? 0);
    GameService::useItem($a['token'], $slotOf('HUEHNCHEN'));
    $anims = array_values(array_filter(array_map(fn($e) => json_decode($e['arg'] ?? '', true)['anim'] ?? null,
        GameService::state($a['token'], 0, 0, -1, $last)['events'])));
    ok(array_slice($anims[0] ?? [], 3) === ['eat'], 'eating shows the bread: ' . json_encode($anims));
    $c = me(st($a['token']))['character'];
    ok($c['hunger'] === 51, 'chicken: 150 - 100 + 1 turn = 51, got ' . $c['hunger']);
    ok($c['inventory'][$slotOf('HUEHNCHEN')]['amount'] === 2, 'chicken not eaten');

    // golden key opens a locked blue chest next to... on the tile
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType, F('BLUECHEST1'), Items::id('HELM1'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    $c = me(st($a['token']))['character'];
    Inventory::add($c, Items::spawn(Items::id('GOLDENER_SCHLUESSEL')));
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    $myTurn();
    GameService::useItem($a['token'], $slotOf('GOLDENER_SCHLUESSEL'));
    ok(serverLevel($levelId)->getFg($p['x'], $p['y']) === F('BLUECHEST2'), 'chest not unlocked');
    ok($slotOf('GOLDENER_SCHLUESSEL') === false, 'key not used up');
});

check('traps: spotted, triggered, trapdoor', function () use (&$a, &$b) {
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $setup = function (int $trap, int $dodge, int $find) use ($a, $b, $gameId) {
        $s = st($a['token']);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET last_seen = NOW() WHERE token = ?', [$b['token']]);
        q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.maxLife", 99, "$.speed", 7) WHERE token = ?', [$a['token']]);
        $s = st($a['token']);
        $l = serverLevel($s['level']['id']);
        $dir = freeDir($s, $l);
        $p = me($s);
        $x = $p['x'] + NEIGHBOUR[$dir][0];
        $y = $p['y'] + NEIGHBOUR[$dir][1];
        $l->setTile($x, $y, $l->floorType, $trap, $dodge, $find);
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
        q('DELETE FROM floor_items WHERE game_id = ? AND x = ? AND y = ?', [$gameId, $x, $y]);
        return [$s, $dir, $x, $y];
    };

    // easy to find: Alice spots it and stays where she is
    [$s, $dir, $x, $y] = $setup(F('SPEARTRAP2'), 99, 0);
    GameService::move($a['token'], $dir);
    $s2 = st($a['token']);
    ok(me($s2)['x'] === me($s)['x'] && me($s2)['y'] === me($s)['y'], 'walked onto a spotted trap');
    ok(serverLevel($s['level']['id'])->stat2[serverLevel($s['level']['id'])->idx($x, $y)] === -1, 'not marked as found');
    $fg = array_values(unpack('C*', base64_decode($s2['level']['fg'])));
    ok($fg[serverLevel($s['level']['id'])->idx($x, $y)] === F('SPEARTRAP2'), 'found trap not sent to the browser');
    ok($s2['turnPlayer'] === $s2['me'], 'spotting ended the turn');

    // hidden and hard to dodge: it goes off, hurts, is gone, the turn ends
    [$s, $dir, $x, $y] = $setup(F('SPEARTRAP2'), 99, 99);
    $last = (int)(end($s['events'])['id'] ?? 0);
    GameService::move($a['token'], $dir);
    $s2 = GameService::state($a['token'], 0, 0, -1, $last);
    ok(me($s2)['x'] === $x && me($s2)['y'] === $y, 'did not step onto the trap');
    ok(in_array('MESSAGE_0017', array_column($s2['events'], 'msg'), true), 'no spear trap message: ' . implode(' | ', array_column($s2['events'], 'msg')));
    ok(serverLevel($s['level']['id'])->getFg($x, $y) === 0, 'spear trap still there');
    $shots = array_filter(array_map(fn($e) => json_decode($e['arg'] ?? '', true)['shot'] ?? null, $s2['events']));
    $shot = array_values($shots)[0] ?? null;
    ok($shot && $shot[2] === $x && $shot[3] === $y && abs($shot[0] - $x) + abs($shot[1] - $y) === 1 && $shot[5] === 'projectiles',
        'no spear flying out of the wall: ' . json_encode($shot));
    ok($s2['turnPlayer'] !== $s2['me'], 'trap did not end the turn');

    // in bird shape over the trapdoor: flown over, nothing happens (traps.pbi: #TILE_FLYOVER, also bat shape and fly)
    [$s, $dir, $x, $y] = $setup(F('TRAPDOOR2'), 99, 99);
    $depth = me($s)['depth'];
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.enchantments", CAST(? AS JSON)) WHERE token = ?',
        [json_encode([['spell' => 'BIRDSHAPE', 'power' => 1, 'turns' => 50]]), $a['token']]);
    GameService::move($a['token'], $dir);
    $s2 = st($a['token']);
    ok(me($s2)['depth'] === $depth && me($s2)['x'] === $x && me($s2)['y'] === $y, 'the bird fell through the trapdoor');
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.enchantments", JSON_ARRAY()) WHERE token = ?', [$a['token']]);

    // trapdoor: one level down
    [$s, $dir, $x, $y] = $setup(F('TRAPDOOR2'), 99, 99);
    $depth = me($s)['depth'];
    GameService::move($a['token'], $dir);
    ok(me(st($a['token']))['depth'] === $depth + 1, 'did not fall a level deeper');
    ok((me(st($a['token']))['character']['levelUps'] ?? 0) === 0, 'level up after falling through a trapdoor');
    ok(serverLevel($s['level']['id'])->getFg($x, $y) === F('TRAPDOOR2'), 'trapdoor should stay');
});

check('rooms: walking into the question marks explores the room', function () use (&$a, &$b) {
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $s = st($a['token']);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.maxLife", 99, "$.speed", 7) WHERE token = ?', [$a['token']]);
    q('UPDATE players SET depth = 1 WHERE token = ?', [$b['token']]);   // out of the way
    $s = st($a['token']);
    $l = serverLevel($s['level']['id']);
    $p = me($s);
    ok($l->size >= 10, 'level too small for a room');
    // an 8x8 room right next to Alice
    $dir = $p['x'] + 8 <= $l->size ? 2 : 4;
    $rx = $dir === 2 ? $p['x'] + 1 : $p['x'] - 8;
    $ry = max(0, min($p['y'] - 3, $l->size - 7));
    for ($i = 0; $i < 8; $i++) for ($j = 0; $j < 8; $j++) $l->setTile($rx + $i, $ry + $j, $l->floorType, F('QUESTIONMARK'), 0, 1);
    $l->rooms = [['nr' => 1, 'type' => 'gold', 'x' => $rx, 'y' => $ry, 'visions' => true]];
    q('UPDATE levels SET tiles = ?, meta = ? WHERE id = ?', [$l->packTiles(), $l->packMeta(), $s['level']['id']]);

    $last = (int)(end($s['events'])['id'] ?? 0);
    GameService::move($a['token'], $dir);
    $s2 = GameService::state($a['token'], 0, 0, -1, $last);
    $l2 = serverLevel($s['level']['id']);
    ok(in_array('maps/rooms/gold/name', array_column($s2['events'], 'msg'), true), 'no room message: ' . implode(' | ', array_column($s2['events'], 'msg')));
    $qm = 0;
    $gold = 0;
    for ($i = 0; $i < 8; $i++) for ($j = 0; $j < 8; $j++) {
        if ($l2->getFg($rx + $i, $ry + $j) === F('QUESTIONMARK')) $qm++;
        if ($l2->getFg($rx + $i, $ry + $j) === F('GOLD')) $gold++;
    }
    ok($qm === 0, "question marks left: $qm");
    ok($gold > 0, 'no gold in the gold room');
    ok(!empty($l2->rooms[0]['explored']), 'room not marked as explored');
    ok($s2['turnPlayer'] === $s2['me'], 'exploring ended the turn');
    ok(me($s2)['x'] === $p['x'] && me($s2)['y'] === $p['y'], 'moved while exploring');
});

check('merchant: wares on his tile, buy, sell, leaving ends the turn', function () use (&$a, &$b) {
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $s = st($a['token']);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    q('UPDATE players SET gold = 100, character_data = JSON_SET(character_data, "$.speed", 7) WHERE token = ?', [$a['token']]);
    $s = st($a['token']);
    $l = serverLevel($s['level']['id']);
    $dir = freeDir($s, $l);
    $p = me($s);
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    $merchant = ['face' => F('TRADER9'), 'inventory' => array_fill(0, Merchants::SLOTS, null)];
    $merchant['inventory'][0] = Items::spawn(Items::id('LAMPE1'));
    $nr = $l->addMerchant($merchant);
    $l->setTile($x, $y, $l->floorType, F('TRADER9'), $nr);
    q('UPDATE levels SET tiles = ?, meta = ? WHERE id = ?', [$l->packTiles(), $l->packMeta(), $s['level']['id']]);
    q('DELETE FROM floor_items WHERE game_id = ? AND x = ? AND y = ?', [$gameId, $x, $y]);
    expectError(fn() => GameService::buy($a['token'], 0), 'kein Händler');

    GameService::move($a['token'], $dir);
    $s = st($a['token']);
    ok($s['shop'] !== null && count($s['shop']['wares']) === 1 && $s['shop']['wares'][0]['slot'] === 0, 'shop: ' . json_encode($s['shop']));
    $price = $s['shop']['wares'][0]['price'];
    ok($price > 0 && $price <= 100, "price $price");
    $count = count(me($s)['character']['inventory']);

    GameService::buy($a['token'], 0);
    $s = st($a['token']);
    ok(me($s)['gold'] === 100 - $price, 'gold after buying: ' . me($s)['gold']);
    ok(count(me($s)['character']['inventory']) === $count + 1, 'lamp not in the backpack');
    ok(!$s['shop']['wares'], 'still for sale');
    expectError(fn() => GameService::buy($a['token'], 0), 'gibt es nicht');

    $slot = count(me($s)['character']['inventory']) - 1;
    $back = $s['shop']['sell'][$slot];
    ok($back === intdiv(Merchants::value(Items::spawn(Items::id('LAMPE1')), true, []), 2), "sell price $back");
    GameService::sell($a['token'], $slot);
    $s = st($a['token']);
    ok(me($s)['gold'] === 100 - $price + $back, 'gold after selling');
    ok(count($s['shop']['wares']) === 1, 'merchant did not get the lamp');
    ok($s['turnPlayer'] === $s['me'], 'trading ended the turn');

    GameService::activate($a['token']);
    ok(st($a['token'])['turnPlayer'] !== $s['me'], 'leaving the shop did not end the turn');
});

check('magic: spell book, arcane bolt kills a monster, moonlight, mana and turn', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    ok(isset($p['spellbook']['MOONLIGHT']) && $p['spellbook']['MOONLIGHT']['cost'] === 1 && !isset($p['spellbook']['HEAL']), 'book: ' . json_encode(array_keys($p['spellbook'])));

    // circle 5, all basic spells known for sure, plenty of mana
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.circle", 5, "$.mana", 50, "$.maxMana", 50,
        "$.spellsKnown.ARCANE_BOLT", 100, "$.spellsKnown.MOONLIGHT", 100, "$.life", 99, "$.maxLife", 99, "$.dead", false) WHERE token = ?', [$a['token']]);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 1, 0, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/']);

    $last = (int)(end($s['events'])['id'] ?? 0);
    $killed = false;
    for ($i = 0; $i < 20 && !$killed; $i++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.dead", false, "$.mana", 50) WHERE token = ?', [$a['token']]);
        GameService::cast($a['token'], 'ARCANE_BOLT', $x, $y);
        $killed = !q('SELECT 1 FROM monsters WHERE game_id = ? AND x = ? AND y = ? AND depth = ?', [$gameId, $x, $y, $p['depth']])->fetchColumn();
    }
    ok($killed, 'goblin survived 20 bolts');
    $after = GameService::state($a['token'], 0, 0, -1, $last);
    $msgs = array_column($after['events'], 'msg');
    ok(in_array('monsters/goblin/+MESSAGE_0627', $msgs, true), 'no kill message: ' . implode(' | ', $msgs));
    ok(me($after)['character']['mana'] < 50, 'no mana spent');
    ok($after['turnPlayer'] !== $after['me'] || count($after['players']) === 1, 'casting did not end the turn');

    // a target off the straight line: nothing happens, the turn stays
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::cast($a['token'], 'ARCANE_BOLT', $p['x'] + 1, $p['y'] + 1);
    ok(st($a['token'])['turnPlayer'] === $s['me'], 'diagonal target ended the turn');
    expectError(fn() => GameService::cast($a['token'], 'FIREBALL', null, null), 'beherrschst');

    // moonlight: an enchantment that lights up and counts down
    do {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        GameService::cast($a['token'], 'MOONLIGHT', null, null);
        $c = me(st($a['token']))['character'];
    } while (!$c['enchantments']);
    ok($c['enchantments'][0]['spell'] === 'MOONLIGHT' && $c['light'] >= 9, 'light: ' . json_encode($c['enchantments']) . ' ' . $c['light']);
});

check('fear and blindness wear off turn by turn; the browser sees them', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x IN (0, 1) AND y = 0', [$gameId, $p['depth']]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, duration, fear, skilldrop) VALUES (?, ?, 0, 0, ?, 5, 3, 1, 0, 0), (?, ?, 1, 0, ?, 5, 0, 0, 2, 0)',
        [$gameId, $p['depth'], 'monsters/goblin/', $gameId, $p['depth'], 'monsters/goblin/']);
    $seen = array_values(array_filter(st($a['token'])['monsters'], fn($m) => $m['y'] === 0 && $m['x'] <= 1));
    ok(count($seen) === 2 && $seen[0]['status'] + $seen[1]['status'] === 3 && $seen[0]['fear'] + $seen[1]['fear'] === 2, json_encode($seen));
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.dead", false) WHERE token = ?', [$a['token']]);
    GameService::skip($a['token']);
    $m = q('SELECT x, status, duration, fear FROM monsters WHERE game_id = ? AND depth = ? AND y = 0 AND x <= 1 ORDER BY x', [$gameId, $p['depth']])->fetchAll();
    ok((int)$m[0]['status'] === 0 && (int)$m[0]['duration'] === 0, 'still blind: ' . json_encode($m[0]));
    ok((int)$m[1]['fear'] === 1, 'fear: ' . json_encode($m[1]));
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x IN (0, 1) AND y = 0', [$gameId, $p['depth']]);
});

check('stone to flesh: a petrified fellow is shown as a statue and lives again with the life he had', function () use (&$a, &$b) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $row = fn(string $token) => q('SELECT depth, x, y, character_data FROM players WHERE token = ?', [$token])->fetch();
    $saved = [$a['token'] => $row($a['token']), $b['token'] => $row($b['token'])];
    $char = fn(string $token) => json_decode((string)$row($token)['character_data'], true);
    $put = fn(string $token, array $c) => q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $token]);
    try {
        // Alice and Bob side by side in the middle of the level, nothing in between
        $l = serverLevel($s['level']['id']);
        $p['x'] = $p['y'] = intdiv($l->size, 2);
        $l->clearTile($p['x'], $p['y']);
        $l->clearTile($p['x'] + 1, $p['y']);
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
        q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$p['x'], $p['y'], $a['token']]);
        q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 3', [$gameId, $p['depth'], $p['x'], $p['y']]);
        q('UPDATE players SET depth = ?, x = ?, y = ? WHERE token = ?', [$p['depth'], $p['x'] + 1, $p['y'], $b['token']]);
        $put($b['token'], ['life' => 0, 'dead' => true, 'petrified' => 17] + $char($b['token']));
        $bob = array_values(array_filter(st($a['token'])['players'], fn($o) => $o['id'] !== $s['me'] && $o['x'] === $p['x'] + 1 && $o['y'] === $p['y']));
        ok($bob && $bob[0]['petrified'] === true, 'shown as a statue: ' . json_encode($bob[0] ?? null));
        for ($i = 0; $i < 20 && isset($char($b['token'])['petrified']); $i++) {
            $c = $char($a['token']);
            $c['life'] = 99; $c['dead'] = false; $c['circle'] = 15; $c['mana'] = $c['maxMana'] = 500;
            $c['skills'][] = Skills::id('ERDMAGIE');
            $c['spellsKnown']['STONE_TO_FLESH'] = 100;
            $put($a['token'], $c);
            q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
            GameService::cast($a['token'], 'STONE_TO_FLESH', $p['x'] + 1, $p['y']);
        }
        $c = $char($b['token']);
        ok(!isset($c['petrified']) && $c['life'] === 17 && $c['dead'] === false, 'alive again: ' . json_encode([$c['life'], $c['dead'], $c['petrified'] ?? null]));
    } finally {
        foreach ($saved as $token => $r) q('UPDATE players SET depth = ?, x = ?, y = ?, character_data = ? WHERE token = ?', [$r['depth'], $r['x'], $r['y'], $r['character_data'], $token]);
    }
});

check('a fire-breathing monster three tiles away burns the player at the end of the turn', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    // a straight line of 3 open tiles from Alice
    $spot = null;
    for ($d = 1; $d <= 4 && !$spot; $d++) {
        $free = true;
        for ($i = 1; $i <= 3; $i++) {
            $x = $p['x'] + NEIGHBOUR[$d][0] * $i;
            $y = $p['y'] + NEIGHBOUR[$d][1] * $i;
            if (!$l->inBounds($x, $y) || $l->isImpassable($x, $y)) $free = false;
        }
        if ($free) $spot = [$p['x'] + NEIGHBOUR[$d][0] * 3, $p['y'] + NEIGHBOUR[$d][1] * 3];
    }
    if (!$spot) {                                      // make room: clear the tiles to the right
        for ($i = 1; $i <= 3; $i++) $l->clearTile($p['x'] + $i, $p['y']);
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
        $spot = [$p['x'] + 3, $p['y']];
    }
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 50, 0, 0)',
        [$gameId, $p['depth'], $spot[0], $spot[1], 'monsters/efreet/']);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.maxLife", 99, "$.dead", false, "$.resistFire", 0) WHERE token = ?', [$a['token']]);
    $last = (int)(end($s['events'])['id'] ?? 0);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::skip($a['token']);
    $after = GameService::state($a['token'], 0, 0, -1, $last);
    $msgs = array_column($after['events'], 'msg');
    ok(in_array('MESSAGE_0313', $msgs, true), 'no fire breath: ' . implode(' | ', $msgs));
    ok(me($after)['character']['life'] < 99, 'not burnt');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $spot[0], $spot[1]]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.dead", false) WHERE token = ?', [$a['token']]);
});

check('ambush after a long quiet time; a giant rat calls reinforcements', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $near = fn() => (int)q('SELECT COUNT(*) FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) = 1',
        [$gameId, $p['depth'], $p['x'], $p['y']])->fetchColumn();
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 999, "$.maxLife", 999, "$.dead", false, "$.ambush", 20000) WHERE token = ?', [$a['token']]);
    $last = (int)(end($s['events'])['id'] ?? 0);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::skip($a['token']);
    $after = GameService::state($a['token'], 0, 0, -1, $last);
    ok(in_array('MESSAGE_0004', array_column($after['events'], 'msg'), true) && $near() === 1, 'no ambush');
    ok((me($after)['character']['ambush'] ?? -1) === 0, 'counter not reset');

    // reinforcements: hit a tough giant rat until it calls another one
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $dir = freeDir($s, $l);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 999, 0, 0)',
        [$gameId, $p['depth'], $p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1], 'monsters/giantrat/']);
    $called = false;
    for ($i = 0; $i < 30 && !$called; $i++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 999, "$.dead", false, "$.ambush", 0) WHERE token = ?', [$a['token']]);
        $last = (int)(end(st($a['token'])['events'])['id'] ?? 0);
        GameService::move($a['token'], $dir);
        $called = in_array('MESSAGE_0036', array_column(GameService::state($a['token'], 0, 0, -1, $last)['events'], 'msg'), true);
    }
    ok($called && $near() >= 2, 'no reinforcements in 30 blows');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.maxLife", 99, "$.dead", false) WHERE token = ?', [$a['token']]);
});

check('songs at the end of the turn: wealth pays, the lullaby puts a rat to sleep, the hymn of death kills it', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $sing = function (string $song) use ($a) {
        $e = json_encode([['spell' => $song, 'power' => 1, 'duration' => Magic::ENDLESS, 'source' => Magic::META_MAGIC]]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.enchantments", CAST(? AS JSON), "$.life", 999,
           "$.maxLife", 999, "$.dead", false, "$.ambush", 0) WHERE token = ?', [$e, $a['token']]);
    };
    $turn = function () use ($a, $s, $gameId) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        GameService::skip($a['token']);
    };
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 14', [$gameId, $p['depth'], $p['x'], $p['y']]);

    $sing('SONG_OF_WEALTH');
    $gold = (int)q('SELECT gold FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $turn();
    ok((int)q('SELECT gold FROM players WHERE token = ?', [$a['token']])->fetchColumn() === $gold + 1, 'no gold from the song of wealth');

    // a giant rat (an animal) three tiles away, out of reach
    $dir = freeDir($s, $l);
    [$rx, $ry] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];   // next to her, but asleep it does not bite
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 999, 0, 0)',
        [$gameId, $p['depth'], $rx, $ry, 'monsters/giantrat/']);
    $rat = fn() => q('SELECT status FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $rx, $ry])->fetchColumn();
    $sing('LULLABY_OF_SLEEP');
    for ($i = 0; $i < 20 && (int)$rat() !== Monsters::STATUS_ASLEEP; $i++) $turn();
    ok((int)$rat() === Monsters::STATUS_ASLEEP, 'the rat does not fall asleep');

    $sing('HYMN_OF_DEATH');
    for ($i = 0; $i < 40 && $rat() !== false; $i++) $turn();
    ok($rat() === false, 'the hymn of death does not kill the rat');
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.enchantments", JSON_ARRAY(), "$.life", 99, "$.maxLife", 99) WHERE token = ?', [$a['token']]);
});

check('time and warlock magic: dimensional swap moves the monster, a conjured sword vanishes when dropped', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $known = json_encode(array_fill_keys(['DIMENSIONAL_SWAP', 'ELDRITCH_SWORD'], 100));
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.circle", 15, "$.mana", 500, "$.maxMana", 500, "$.life", 999,
        "$.maxLife", 999, "$.dead", false, "$.skills", JSON_ARRAY_APPEND(JSON_EXTRACT(character_data, "$.skills"), "$", CAST(? AS UNSIGNED), "$", CAST(? AS UNSIGNED)),
        "$.spellsKnown", JSON_MERGE_PATCH(JSON_EXTRACT(character_data, "$.spellsKnown"), CAST(? AS JSON))) WHERE token = ?',
        [Skills::id('WARLOCK'), Skills::id('TIME_MAGIC'), $known, $a['token']]);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $dir = freeDir($s, $l);
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 999, 2, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/']);
    for ($i = 0, $at = fn() => [me(st($a['token']))['x'], me(st($a['token']))['y']]; $i < 20 && $at() !== [$x, $y]; $i++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 999, "$.mana", 500) WHERE token = ?', [$a['token']]);
        GameService::cast($a['token'], 'DIMENSIONAL_SWAP', $x, $y);
    }
    $now = me(st($a['token']));
    ok($now['x'] === $x && $now['y'] === $y, 'not swapped');
    ok((bool)q('SELECT 1 FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $p['x'], $p['y']])->fetchColumn(),
        'the goblin is not where Alice was');

    $sword = fn() => array_values(array_filter(me(st($a['token']))['character']['inventory'], fn($i) => ($i['duration'] ?? 0) > 0));
    for ($i = 0; $i < 20 && !$sword(); $i++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 999, "$.mana", 500) WHERE token = ?', [$a['token']]);
        GameService::cast($a['token'], 'ELDRITCH_SWORD', null, null);
    }
    ok(count($sword()) === 1 && $sword()[0]['equipped'], 'no sword in hand');
    $slot = array_search(true, array_map(fn($i) => ($i['duration'] ?? 0) > 0, me(st($a['token']))['character']['inventory']), true);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    // (the level may have put something on this tile already: count, do not just look)
    $floor = fn() => (int)q('SELECT COUNT(*) FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetchColumn();
    $before = $floor();
    GameService::drop($a['token'], $slot);
    ok($sword() === [] && $floor() === $before, 'the sword did not vanish');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.maxLife", 99) WHERE token = ?', [$a['token']]);
});

check('elements: an aura of fire burns an attacking goblin to death, a broken boulder leaves stones', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $dir = freeDir($s, $l);
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 1, 1, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/']);
    $aura = json_encode([['spell' => 'FIREAURA', 'power' => 5, 'duration' => 50, 'source' => 0]]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.enchantments", CAST(? AS JSON), "$.life", 999, "$.maxLife", 999,
        "$.dead", false) WHERE token = ?', [$aura, $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::skip($a['token']);
    ok(!q('SELECT 1 FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetchColumn(),
        'the goblin survived the aura');

    // a boulder next to Alice
    $level = serverLevel($s['level']['id']);
    $level->setTile($x, $y, $level->getBg($x, $y), F('ROCK'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$level->packTiles(), $s['level']['id']]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    $known = json_encode(['BREAK_BOWLDER' => 100]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.circle", 15, "$.skills", JSON_ARRAY_APPEND(JSON_EXTRACT(character_data, "$.skills"), "$", CAST(? AS UNSIGNED)),
        "$.spellsKnown", JSON_MERGE_PATCH(JSON_EXTRACT(character_data, "$.spellsKnown"), CAST(? AS JSON))) WHERE token = ?',
        [Skills::id('ERDMAGIE'), $known, $a['token']]);
    for ($i = 0; $i < 20 && serverLevel($s['level']['id'])->getFg($x, $y) === F('ROCK'); $i++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 999, "$.mana", 500, "$.maxMana", 500) WHERE token = ?', [$a['token']]);
        GameService::cast($a['token'], 'BREAK_BOWLDER', $x, $y);
    }
    ok(serverLevel($s['level']['id'])->getFg($x, $y) === 0, 'the boulder is still there');
    ok((bool)q('SELECT 1 FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetchColumn(), 'nothing left behind');
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.enchantments", JSON_ARRAY(), "$.life", 99, "$.maxLife", 99) WHERE token = ?', [$a['token']]);
});

check('reagents: genocide paid from the money bag wipes out goblins on every level and they are never spawned again', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $known = json_encode(['GENOCIDE' => 100]);
    q('UPDATE players SET gold = 5000, character_data = JSON_SET(character_data, "$.circle", 15, "$.mana", 500, "$.maxMana", 500, "$.life", 999,
        "$.maxLife", 999, "$.dead", false, "$.inventory", JSON_ARRAY(CAST(? AS JSON)),
        "$.skills", JSON_ARRAY_APPEND(JSON_EXTRACT(character_data, "$.skills"), "$", CAST(? AS UNSIGNED), "$", CAST(? AS UNSIGNED)),
        "$.spellsKnown", JSON_MERGE_PATCH(JSON_EXTRACT(character_data, "$.spellsKnown"), CAST(? AS JSON))) WHERE token = ?',
        [json_encode(Items::spawn(Items::id('BEUTEL'))), Skills::id('SCHWARZE_MAGIE'), Skills::id('HOHE_MAGIE'), $known, $a['token']]);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $dir = freeDir($s, $l);
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 999, 2, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/']);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, 3, 3, ?, 10, 0, 0)',
        [$gameId, $p['depth'] + 7, 'monsters/goblin/']);
    $goblins = fn() => (int)q('SELECT COUNT(*) FROM monsters WHERE game_id = ? AND kind = ?', [$gameId, 'monsters/goblin/'])->fetchColumn();
    for ($i = 0; $i < 30 && $goblins(); $i++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 999, "$.mana", 500) WHERE token = ?', [$a['token']]);
        GameService::cast($a['token'], 'GENOCIDE', $x, $y, 0);
    }
    ok($goblins() === 0, 'goblins left');
    ok(in_array('monsters/goblin/', json_decode(q('SELECT extinct FROM games WHERE id = ?', [$gameId])->fetchColumn(), true), true), 'not extinct');
    ok((int)q('SELECT gold FROM players WHERE token = ?', [$a['token']])->fetchColumn() < 5000, 'the bag paid nothing');
    Monsters::$extinct = ['monsters/goblin/' => true];
    for ($i = 0; $i < 300; $i++) ok((Monsters::random(5)['hash'] ?? '') !== 'monsters/goblin/', 'a goblin was spawned');
    Monsters::$extinct = [];
    q('UPDATE games SET extinct = NULL WHERE id = ?', [$gameId]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.maxLife", 99, "$.inventory", JSON_ARRAY()) WHERE token = ?', [$a['token']]);
});

check('holy places: nexus refills mana, sanctum heals, both vanish; altar ignores the godless; fountain runs dry', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $put = function (string $field, int $stat1 = 0) use ($levelId, $p) {
        $l = serverLevel($levelId);
        $l->setTile($p['x'], $p['y'], $l->floorType, F($field), $stat1);
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    };
    $fg = fn() => serverLevel($levelId)->getFg($p['x'], $p['y']);
    $turn = fn() => q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);

    $turn();
    $put('NEXUS', 1);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.mana", 0, "$.maxMana", 20, "$.dead", false, "$.life", 50, "$.maxLife", 99) WHERE token = ?', [$a['token']]);
    GameService::activate($a['token']);
    $c = me(st($a['token']))['character'];
    ok($c['mana'] === 20, 'mana ' . $c['mana']);
    ok($fg() === 0, 'nexus with its last charge should vanish');

    $turn();
    $put('SANKTUM', 3);
    GameService::activate($a['token']);
    $c = me(st($a['token']))['character'];
    ok($c['life'] === $c['maxLife'], 'life ' . $c['life']);
    ok($fg() === F('SANKTUM') && serverLevel($levelId)->getStat1($p['x'], $p['y']) === 2, 'two charges left');

    $turn();
    $put('ALTAR');
    GameService::activate($a['token']);
    ok($fg() === F('ALTAR'), 'altar used by a character without a god');

    $turn();
    $put('FOUNTAIN_BLUE', 80);
    GameService::activate($a['token']);
    ok($fg() === F('FOUNTAIN_EMPTY'), 'fountain did not run dry');
    $turn();
    $l = serverLevel($levelId);
    $l->clearTile($p['x'], $p['y']);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
});


check('curses and spells on players: Alice heals and resurrects Bob; paralysis, the leprechaun and the nameless curse', function () use (&$a, &$b) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $known = json_encode(['HEAL_OTHERS' => 100, 'RESURRECTION' => 100]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.circle", 15, "$.mana", 500, "$.maxMana", 500, "$.life", 99,
        "$.maxLife", 99, "$.dead", false, "$.skills", JSON_ARRAY_APPEND(JSON_EXTRACT(character_data, "$.skills"), "$", CAST(? AS UNSIGNED)),
        "$.spellsKnown", JSON_MERGE_PATCH(JSON_EXTRACT(character_data, "$.spellsKnown"), CAST(? AS JSON))) WHERE token = ?',
        [Skills::id('WEISSE_MAGIE'), $known, $a['token']]);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $dir = freeDir($s, $l);
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    q('UPDATE players SET depth = ?, x = ?, y = ?, character_data = JSON_SET(character_data, "$.life", 3, "$.maxLife", 40, "$.dead", false) WHERE token = ?',
        [$p['depth'], $x, $y, $b['token']]);
    $bob = fn() => json_decode(q('SELECT character_data FROM players WHERE token = ?', [$b['token']])->fetchColumn(), true);
    $turn = fn() => q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    for ($i = 0; $i < 20 && $bob()['life'] === 3; $i++) {
        $turn();
        GameService::cast($a['token'], 'HEAL_OTHERS', $x, $y);
    }
    ok($bob()['life'] > 3, 'Bob was not healed');

    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 0, "$.dead", true) WHERE token = ?', [$b['token']]);
    for ($i = 0; $i < 20 && !empty($bob()['dead']); $i++) {
        $turn();
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.mana", 500, "$.castCount", JSON_OBJECT()) WHERE token = ?', [$a['token']]);
        GameService::cast($a['token'], 'RESURRECTION', null, null);
    }
    ok(empty($bob()['dead']) && $bob()['maxLife'] === 20 && $bob()['life'] === 20, 'Bob is not back: ' . json_encode([$bob()['life'], $bob()['maxLife']]));
    q('UPDATE players SET depth = 1, x = 2, y = 2 WHERE token = ?', [$b['token']]);

    $curse = fn(string $k) => q('UPDATE players SET character_data = JSON_SET(character_data, "$.curses", JSON_ARRAY(JSON_OBJECT("curse", ?, "duration", 50))) WHERE token = ?',
        [$k, $a['token']]);
    $curse('PARALYSE');
    $me = me(st($a['token']));
    ok($me['combat']['maxSpeed'] === 1 && $me['character']['curses'][0]['icon'] === 14, 'paralysed: one step, with its picture');

    $curse('DES_LEPRECHAUN');
    $turn();
    $gold = me(st($a['token']))['gold'];
    $l = serverLevel($s['level']['id']);
    $l->setTile($p['x'], $p['y'], $l->getBg($p['x'], $p['y']), F('GOLD'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
    GameService::activate($a['token']);
    ok(me(st($a['token']))['gold'] === $gold, 'the leprechaun let me keep the gold');

    $curse('NAMENLOS');
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.levelUps", 1) WHERE token = ?', [$a['token']]);
    $turn();
    GameService::skip($a['token']);                      // no improvement needed first
    expectError(fn() => GameService::advance($a['token'], 1), 'namenlose');
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.levelUps", 0, "$.curses", JSON_ARRAY()) WHERE token = ?', [$a['token']]);
});

check('witchcraft: a poisoned goblin loses life every turn and dies of it; the life bond hurts who hits me', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $known = json_encode(['POISON_BOLT' => 100, 'LIFEBOND' => 100]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.circle", 15, "$.mana", 500, "$.maxMana", 500, "$.life", 999,
        "$.maxLife", 999, "$.dead", false, "$.curses", JSON_ARRAY(), "$.skills", JSON_ARRAY_APPEND(JSON_EXTRACT(character_data, "$.skills"), "$", CAST(? AS UNSIGNED)),
        "$.spellsKnown", JSON_MERGE_PATCH(JSON_EXTRACT(character_data, "$.spellsKnown"), CAST(? AS JSON))) WHERE token = ?',
        [Skills::id('HEXEREI'), $known, $a['token']]);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 12', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $dir = freeDir($s, $l);
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 30, 2, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/']);
    $mon = fn() => q('SELECT hp, poison FROM monsters WHERE game_id = ? AND x = ? AND y = ? AND depth = ?', [$gameId, $x, $y, $p['depth']])->fetch();
    $turn = fn() => q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    for ($i = 0; $i < 20 && !(int)($mon()['poison'] ?? 0); $i++) {
        $turn();
        GameService::cast($a['token'], 'POISON_BOLT', $x, $y);
    }
    ok((int)$mon()['hp'] < 30, 'the poison did not hurt at the end of the turn: ' . json_encode($mon()));
    q('UPDATE monsters SET hp = 3, poison = GREATEST(poison, 10) WHERE game_id = ? AND x = ? AND y = ?', [$gameId, $x, $y]);
    for ($i = 0; $i < 40 && $mon(); $i++) {
        $turn();
        q('UPDATE monsters SET status = 2 WHERE game_id = ? AND x = ? AND y = ?', [$gameId, $x, $y]);
        GameService::skip($a['token']);
    }
    ok(!$mon(), 'the goblin did not die of poison');

    for ($i = 0; $i < 20 && !str_contains(json_encode(me(st($a['token']))['character']['enchantments']), 'LIFEBOND'); $i++) {
        $turn();
        GameService::cast($a['token'], 'LIFEBOND', null, null);
    }
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 999, 1, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/']);
    for ($i = 0; $i < 30 && (int)$mon()['hp'] === 999; $i++) {
        $turn();
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 999) WHERE token = ?', [$a['token']]);
        // the bond does not last forever: bind again once it is gone
        if (!str_contains(json_encode(me(st($a['token']))['character']['enchantments']), 'LIFEBOND')) {
            GameService::cast($a['token'], 'LIFEBOND', null, null);
        } else {
            GameService::skip($a['token']);
        }
    }
    ok((int)$mon()['hp'] < 999, 'the life bond did not strike back: ' . json_encode([$mon(), me(st($a['token']))['character']['enchantments'] ?? null, me(st($a['token']))['character']['mana'] ?? null]));
    q('DELETE FROM monsters WHERE game_id = ? AND x = ? AND y = ? AND depth = ?', [$gameId, $x, $y, $p['depth']]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 99, "$.maxLife", 99, "$.enchantments", JSON_ARRAY()) WHERE token = ?', [$a['token']]);
});

check('scrolls: read for their spell, learned with scroll lore', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $myTurn = fn() => q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $scroll = function (string $key) {
        $item = Items::spawn(Items::id('SCHRIFTROLLE'));
        $item['status'] = Magic::spell($key)['id'];
        return $item;
    };
    $c = me($s)['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 999;
    $c['curses'] = [];
    $c['enchantments'] = [];
    $c['inventory'] = [];
    $c['scrolls'] = [];
    $c['learned'] = [];
    $c['circle'] = 3;
    $c['mana'] = 0;
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('ILLITERATE'), Skills::id('NO_MAGIC_ITEMS')]));
    $c['skills'][] = Skills::id('SCROLLORE');
    Inventory::add($c, $scroll('EARTHEN_STRENGTH'));
    Inventory::add($c, $scroll('SPARK'));
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);

    $s = st($a['token']);
    $use = (array)me($s)['scrollUse'];
    ok(isset($use[0], $use[1]) && $use[1]['target'] === 'tile' && $use[1]['learn'] === true, 'scroll use: ' . json_encode($use));

    $myTurn();
    GameService::readScroll($a['token'], 0, null, null);
    $c = me(st($a['token']))['character'];
    ok(count($c['inventory']) === 1, 'scroll not used up');
    ok(in_array('EARTHEN_STRENGTH', array_column($c['enchantments'], 'spell'), true), 'no enchantment from the scroll');
    ok(in_array(Magic::spell('EARTHEN_STRENGTH')['id'], $c['scrolls'], true), 'scroll kind not known');
    ok($c['mana'] === 0, 'mana spent');

    $myTurn();
    GameService::learnScroll($a['token'], 0);
    $s2 = st($a['token']);
    $c = me($s2)['character'];
    ok(!$c['inventory'] && ($c['learned']['SPARK'] ?? null) === 'SCROLL', 'spark not learned: ' . json_encode($c['learned'] ?? null));
    ok(isset(me($s2)['spellbook']['SPARK']), 'learned spark not in the spell book');
    ok($s2['turnPlayer'] === $s2['me'], 'learning ended the turn');
});

check('ranged combat: an aimed arrow kills a goblin, uses an arrow and ends the turn', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 999;
    $c['curses'] = [];
    $c['enchantments'] = [];
    $c['inventory'] = [];
    foreach (['BOGEN', 'PFEIL4'] as $key) {                // aiming arrows never miss
        $item = Items::spawn(Items::id($key));
        $item['equipped'] = true;
        $c['inventory'][] = $item;
    }
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    $s = st($a['token']);
    ok(me($s)['ranged']['ready'] === true, 'ranged: ' . json_encode(me($s)['ranged'] ?? null));

    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 1, 0, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/']);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $last = (int)(end($s['events'])['id'] ?? 0);
    GameService::shoot($a['token'], $x, $y);
    ok(!q('SELECT 1 FROM monsters WHERE game_id = ? AND x = ? AND y = ? AND depth = ?', [$gameId, $x, $y, $p['depth']])->fetchColumn(), 'goblin alive');
    $after = GameService::state($a['token'], 0, 0, -1, $last);
    $args = implode(' ', array_map(fn($e) => (string)$e['arg'], $after['events']));
    ok(str_contains($args, '"shot"'), 'no arrow flies: ' . $args);
    $me = me($after);
    ok($me['character']['inventory'][1]['amount'] === 9, 'arrows: ' . $me['character']['inventory'][1]['amount']);
    ok($me['face'] === [1 => 0, 2 => 1, 3 => 2, 4 => 3][$dir], 'not turned to the target');
    ok($after['turnPlayer'] !== $after['me'] || count($after['players']) === 1, 'shooting did not end the turn');

    // without arrows: only the message, the turn stays
    $c = $me['character'];
    array_pop($c['inventory']);
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::shoot($a['token'], null, null);
    ok(st($a['token'])['turnPlayer'] === $s['me'], 'shooting without arrows ended the turn');
});

check('rivers: a lurker rises from the water; who cannot swim loses life and the turn, the water quenches thirst', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    $l->setTile($x, $y, F('WATER'), F('WATERMONSTER'), Monsters::number('monsters/giantgoldfish/'), Monsters::STATUS_ASLEEP);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 99;
    $c['thirst'] = 500;
    $c['enchantments'] = [];
    $c['curses'] = [];
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('SCHWIMMEN'), Skills::id('VAMPIRISM')]));
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);

    ok(serverLevel($levelId)->getFg($x, $y) === F('WATERMONSTER'), 'lurker not stored');
    ok($s['level']['id'] && !str_contains(base64_decode(st($a['token'])['level']['fg']), chr(F('WATERMONSTER'))), 'the browser sees the lurker');
    GameService::move($a['token'], $dir);
    $fish = q('SELECT kind, status FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetch();
    ok($fish && $fish['kind'] === 'monsters/giantgoldfish/' && (int)$fish['status'] === Monsters::STATUS_ASLEEP, 'no fish: ' . json_encode($fish));
    ok(serverLevel($levelId)->getFg($x, $y) === 0, 'lurker tile stays');
    $s2 = st($a['token']);
    ok(me($s2)['x'] === $p['x'] && $s2['turnPlayer'] === $s2['me'], 'the rising cost the turn or moved Alice');

    // the fish gone: Alice steps into the water
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    GameService::move($a['token'], $dir);
    $s3 = st($a['token']);
    $me = me($s3);
    ok($me['x'] === $x && $me['y'] === $y && $me['inWater'], 'not in the water');
    // drowning 1; the end of the turn follows (thirst grows by 1 again)
    $drown = array_filter($s3['events'], fn($e) => str_contains((string)$e['arg'], 'MESSAGE_ROD_Drown'));
    ok($drown && $me['character']['life'] < 99 && $me['character']['thirst'] <= 1, 'life ' . $me['character']['life'] . ', thirst ' . $me['character']['thirst']);
    ok($s3['turnPlayer'] !== $s3['me'] || count($s3['players']) === 1, 'drowning did not end the turn');

    // back on land; lava burns
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $back = [1 => 3, 2 => 4, 3 => 1, 4 => 2][$dir];
    GameService::move($a['token'], $back);
    ok(!me(st($a['token']))['inWater'], 'still in the water on land');
    $l = serverLevel($levelId);
    $l->setTile($x, $y, F('LAVA'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.speed", 5) WHERE token = ?', [$a['token']]);
    $life = me(st($a['token']))['character']['life'];
    GameService::move($a['token'], $dir);
    ok(me(st($a['token']))['character']['life'] < $life, 'lava did not burn');
    $l = serverLevel($levelId);
    $l->setTile($x, $y, $l->floorType);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
});

check('bones: a bone lurker rises and takes the turn, not under the song of death; a chest under water', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    $setup = function (array $enchantments) use ($a, $s, $gameId, $p, $levelId, $x, $y) {
        q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
        q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
        $l = serverLevel($levelId);
        $l->setTile($x, $y, $l->floorType, F('BONES3'), Monsters::number('monsters/skeleton/'));
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['life'] = $c['maxLife'] = 99;
        $c['speed'] = 5;
        $c['enchantments'] = $enchantments;
        $c['curses'] = [];
        q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    };

    $setup([['spell' => 'SONG_OF_DEATH', 'power' => 5, 'duration' => 10]]);
    GameService::move($a['token'], $dir);
    $me = me(st($a['token']));
    ok($me['x'] === $x && $me['y'] === $y, 'the song of death did not let Alice walk over the bones');
    ok(!q('SELECT 1 FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetchColumn(), 'rose under the song');

    $setup([]);
    GameService::move($a['token'], $dir);
    $s2 = st($a['token']);
    $kind = q('SELECT kind FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetchColumn();
    ok($kind === 'monsters/skeleton/', 'no skeleton: ' . var_export($kind, true));
    ok(me($s2)['x'] === $p['x'] && me($s2)['y'] === $p['y'], 'Alice walked onto the risen skeleton');
    ok(serverLevel($levelId)->getFg($x, $y) === 0, 'bones still there');
    ok($s2['turnPlayer'] !== $s2['me'] || count($s2['players']) === 1, 'the rising did not end the turn');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);

    // a chest under water: opened by activating, the water stays
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], F('WATER_CHEST'), 0, Items::id('APFEL'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $c = me(st($a['token']))['character'];
    $c['inventory'] = [];
    $c['curses'] = [];
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::activate($a['token']);
    $c = me(st($a['token']))['character'];
    ok(count($c['inventory']) === 1 && $c['inventory'][0]['id'] === Items::id('APFEL'), 'nothing from the chest: ' . json_encode($c['inventory']));
    ok(serverLevel($levelId)->getBg($p['x'], $p['y']) === F('WATER'), 'the chest did not turn into water');
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
});

check('quick bar: a spell on a slot, on one slot only, the same again empties it, no turn', function () use (&$a) {
    $s = st($a['token']);
    GameService::setQuickbar($a['token'], 1, 'MOONLIGHT');
    GameService::setQuickbar($a['token'], 3, 'MOONLIGHT');
    $bar = me(st($a['token']))['character']['quickbar'];
    ok($bar[0] === null && $bar[2] === 'MOONLIGHT' && count($bar) === 10, 'moved: ' . json_encode($bar));
    GameService::setQuickbar($a['token'], 3, 'MOONLIGHT');
    ok(me(st($a['token']))['character']['quickbar'][2] === null, 'not emptied');
    expectError(fn() => GameService::setQuickbar($a['token'], 11, 'MOONLIGHT'), 'Feld');
    expectError(fn() => GameService::setQuickbar($a['token'], 1, 'NO_SUCH_SPELL'), 'Zauber');
    ok(st($a['token'])['turnPlayer'] === $s['turnPlayer'], 'the turn changed');
});

check('save games: a slot keeps the whole game, loading puts it back for everyone, the dead live again', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $before = me($s);
    $monsters = (int)q('SELECT COUNT(*) FROM monsters WHERE game_id = ?', [$gameId])->fetchColumn();
    GameService::saveGame($a['token'], 2, 'Vor dem Drachen+#');
    $list = GameService::saves($a['token']);
    ok($list['slots'] === 10 && count($list['saves']) === 1 && $list['saves'][0]['name'] === 'Vor dem Drachen', 'list: ' . json_encode($list));
    ok($list['saves'][0]['valid'] && $list['saves'][0]['depth'] === $before['depth'], 'entry');
    ok(st($a['token'])['turnPlayer'] === $s['turnPlayer'], 'saving changed the turn');

    // things change: Alice dies somewhere else with more gold, the monsters are gone, a deeper level exists
    $c = $before['character'];
    $c['dead'] = true;
    $c['life'] = 0;
    q('UPDATE players SET gold = gold + 500, x = IF(x > 1, x - 1, x + 1), character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    q('INSERT INTO floor_items (game_id, depth, x, y, item) VALUES (?, 77, 1, 1, ?)', [$gameId, '{"id":1,"amount":1}']);
    $oldLevel = (int)q('SELECT id FROM levels WHERE game_id = ? AND depth = ?', [$gameId, $before['depth']])->fetchColumn();
    ok(me(st($a['token']))['dead'], 'not dead');
    q('INSERT INTO events (game_id, player_id, msg) VALUES (?, NULL, ?)', [$gameId, 'thrown away']);

    GameService::loadGame($a['token'], 2);
    // a new log: nothing of the time thrown away, also after reloading the page
    ok(!in_array('thrown away', array_column(st($a['token'])['events'], 'msg'), true), 'the log of the time thrown away');
    $s2 = st($a['token']);
    $after = me($s2);
    ok(!$after['dead'] && $after['gold'] === $before['gold'] && $after['x'] === $before['x'] && $after['y'] === $before['y'], 'not restored: ' . json_encode([$after['gold'], $after['x']]));
    ok((int)q('SELECT COUNT(*) FROM monsters WHERE game_id = ?', [$gameId])->fetchColumn() === $monsters, 'monsters not back');
    ok(!q('SELECT 1 FROM floor_items WHERE game_id = ? AND depth = 77', [$gameId])->fetchColumn(), 'later item still there');
    ok($s2['level'] !== null && $s2['level']['id'] !== $oldLevel, 'the level is not sent again');
    ok(str_starts_with(end($s2['events'])['msg'], 'MESSAGE_0299'), 'no message: ' . end($s2['events'])['msg']);

    expectError(fn() => GameService::loadGame($a['token'], 3), 'Leer');
    expectError(fn() => GameService::saveGame($a['token'], 11, 'x'), 'Speicherplatz');
    q('UPDATE saves SET format = 0 WHERE game_id = ? AND slot = 2', [$gameId]);
    expectError(fn() => GameService::loadGame($a['token'], 2), 'älteren');

    $code = q('SELECT code FROM games WHERE id = ?', [$gameId])->fetchColumn();
    $games = GameService::myGames([$code => $a['token'], 'ZZZZZZ' => str_repeat('0', 32), $code . 'X' => 'bad']);
    ok(count($games) === 1 && $games[0]['code'] === $code && $games[0]['saves'] === 1, 'my games: ' . json_encode($games));
});

check('friends: walked past (they take my tile), they fight the others, a charm with a duration wears off', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
        [$gameId, $p['depth'], $p['x'] - 4, $p['x'] + 4, $p['y'] - 4, $p['y'] + 4]);
    foreach ([[$p['x'], $p['y']], [$x, $y]] as [$tx, $ty]) $l->setTile($tx, $ty, $l->floorType);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 99;
    $c['speed'] = 5;
    $c['curses'] = [];
    $c['enchantments'] = [];
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, duration) VALUES (?, ?, ?, ?, ?, 99, ?, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/', Monsters::STATUS_FRIEND]);

    GameService::move($a['token'], $dir);
    $s2 = st($a['token']);
    ok(me($s2)['x'] === $x && me($s2)['y'] === $y, 'Alice did not walk past');
    $friend = q('SELECT * FROM monsters WHERE game_id = ? AND depth = ? AND kind = ? AND status = ?',
        [$gameId, $p['depth'], 'monsters/goblin/', Monsters::STATUS_FRIEND])->fetch();
    ok($friend && (int)$friend['x'] === $p['x'] && (int)$friend['y'] === $p['y'], 'the friend did not take her tile');
    ok(in_array('MESSAGE_0457', array_column($s2['events'], 'msg'), true), 'no message');
    ok(me($s2)['life'] === 99, 'the friend hurt Alice');

    // an enemy next to the friend (not next to Alice): the friend hits it now and then; a friend for
    // two turns turns back
    $enemy = null;
    for ($n = 1; $n <= 4 && !$enemy; $n++) {
        $ex = $p['x'] + NEIGHBOUR[$n][0];
        $ey = $p['y'] + NEIGHBOUR[$n][1];
        if (($ex === $x && $ey === $y) || abs($ex - $x) + abs($ey - $y) === 1 || $l->isImpassable($ex, $ey)) continue;
        $enemy = [$ex, $ey];
    }
    if ($enemy) {
        q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, ?, ?, ?, ?, 999, ?)',
            [$gameId, $p['depth'], $enemy[0], $enemy[1], 'monsters-extended/pig/', Monsters::STATUS_ASLEEP]);
    }
    $far = [$x + NEIGHBOUR[$dir][0], $y + NEIGHBOUR[$dir][1]];
    $l = serverLevel($levelId);
    $l->setTile($far[0], $far[1], $l->floorType);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $far[0], $far[1]]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, duration) VALUES (?, ?, ?, ?, ?, 99, ?, 2)',
        [$gameId, $p['depth'], $far[0], $far[1], 'monsters-extended/goat/', Monsters::STATUS_FRIEND]);
    $hp = 999;
    for ($turn = 0; $turn < 80; $turn++) {
        $c = me(st($a['token']))['character'];
        $c['life'] = 99;
        $c['hunger'] = $c['thirst'] = 0;
        q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        GameService::skip($a['token']);
        if ($turn === 2) {
            $goat = q('SELECT status FROM monsters WHERE game_id = ? AND depth = ? AND kind = ? AND x = ? AND y = ?',
                [$gameId, $p['depth'], 'monsters-extended/goat/', $far[0], $far[1]])->fetchColumn();
            ok($goat !== false && (int)$goat === Monsters::STATUS_NORMAL, 'the goat is still a friend: ' . var_export($goat, true));
            q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $far[0], $far[1]]);
        }
        if (!$enemy) continue;
        $hp = (int)q('SELECT hp FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $enemy[0], $enemy[1]])->fetchColumn();
        if ($hp < 999 && $turn > 2) break;
    }
    ok(!$enemy || $hp < 999, 'the friend never hit the pig');
    ok((int)q('SELECT status FROM monsters WHERE id = ?', [$friend['id']])->fetchColumn() === Monsters::STATUS_FRIEND, 'the charm wore off');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
        [$gameId, $p['depth'], $p['x'] - 4, $p['x'] + 4, $p['y'] - 4, $p['y'] + 4]);
});

check('shapes: a wolf meets a dark wolf and they become friends; the shape is sent to every browser', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
        [$gameId, $p['depth'], $p['x'] - 2, $p['x'] + 2, $p['y'] - 2, $p['y'] + 2]);
    foreach ([[$p['x'], $p['y']], [$x, $y]] as [$tx, $ty]) $l->setTile($tx, $ty, $l->floorType);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 30;
    $c['speed'] = 5;
    $c['curses'] = [];
    $c['enchantments'] = [['spell' => 'WOLFSHAPE', 'power' => 1, 'duration' => 20, 'source' => 0]];
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, ?, ?, ?, ?, 20, ?)',
        [$gameId, $p['depth'], $x, $y, 'monsters/darkwolf/', Monsters::STATUS_ALERT]);
    ok(me(st($a['token']))['shape'] === 2, 'not drawn as a wolf');

    GameService::move($a['token'], $dir);
    $s2 = st($a['token']);
    ok(me($s2)['x'] === $x && me($s2)['y'] === $y, 'Alice did not walk past the wolf');
    $wolf = q('SELECT * FROM monsters WHERE game_id = ? AND depth = ? AND kind = ?', [$gameId, $p['depth'], 'monsters/darkwolf/'])->fetch();
    ok($wolf && (int)$wolf['status'] === Monsters::STATUS_FRIEND && (int)$wolf['duration'] === 0, 'the wolf is no friend');
    ok((int)$wolf['x'] === $p['x'] && (int)$wolf['y'] === $p['y'], 'the wolf did not take her tile');
    q('DELETE FROM monsters WHERE id = ?', [$wolf['id']]);
    $c = me($s2)['character'];
    $c['enchantments'] = [];
    unset($c['shapeSight'], $c['maxLifeNow']);
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
});

check('sneaking: on and off without a turn; past a sleeping goblin onto its tile; noticed by a strong one', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    $setup = function (string $kind, int $status) use ($a, $s, $gameId, $p, $levelId, $x, $y) {
        q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
            [$gameId, $p['depth'], $p['x'] - 2, $p['x'] + 2, $p['y'] - 2, $p['y'] + 2]);
        $l = serverLevel($levelId);
        foreach ([[$p['x'], $p['y']], [$x, $y]] as [$tx, $ty]) $l->setTile($tx, $ty, $l->floorType);
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
        q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['life'] = $c['maxLife'] = 30;
        $c['speed'] = 5;
        $c['curses'] = [];
        $c['enchantments'] = [];
        $c['dexterity'] = 6;
        $c['skills'] = array_values(array_unique([...$c['skills'], Skills::id('SCHLEICHEN')]));
        foreach ($c['inventory'] as &$i) if (in_array(Items::get($i['id'])['type'], ['HELMET', 'GLOVE', 'BOOTS', 'ARMOR', 'SHIELD', 'MASK'], true)) $i['equipped'] = false;
        unset($i);
        q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, ?, ?, ?, ?, 99, ?)',
            [$gameId, $p['depth'], $x, $y, $kind, $status]);
    };

    $setup('monsters/goblin/', Monsters::STATUS_ASLEEP);
    $turn = st($a['token'])['turnPlayer'];
    GameService::sneak($a['token']);
    $s2 = st($a['token']);
    ok(!empty(me($s2)['character']['sneaking']) && $s2['turnPlayer'] === $turn, 'not sneaking, or the turn passed');
    ok(me($s2)['combat']['sneak'] >= 85, 'sneak ' . me($s2)['combat']['sneak']);
    GameService::move($a['token'], $dir);
    $s2 = st($a['token']);
    ok(me($s2)['x'] === $x && me($s2)['y'] === $y, 'Alice did not sneak onto the goblin\'s tile');
    ok(in_array('MESSAGE_0001', array_column($s2['events'], 'msg'), true), 'no message');
    $gob = q('SELECT status, hp FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetch();
    ok($gob && (int)$gob['status'] === Monsters::STATUS_ASLEEP && (int)$gob['hp'] === 99, 'the goblin woke or was hurt');

    // a level 200 toad notices her: it becomes alert, the turn is over, she stays where she is
    $setup('monsters/toad/', Monsters::STATUS_NORMAL);
    $c = me(st($a['token']))['character'];
    $c['sneaking'] = true;
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    GameService::move($a['token'], $dir);
    $s2 = st($a['token']);
    ok(me($s2)['x'] === $p['x'] && me($s2)['y'] === $p['y'], 'Alice moved');
    ok(in_array('MESSAGE_0002', array_column($s2['events'], 'msg'), true), 'not noticed');
    ok((int)q('SELECT status FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetchColumn()
        === Monsters::STATUS_ALERT, 'the toad is not alert');

    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    GameService::sneak($a['token']);
    ok(empty(me(st($a['token']))['character']['sneaking']), 'still sneaking');
});

check('skills: mystic attack, a bribe (price first, then paid), pick pockets once', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    $setup = function (array $skills, string $kind, int $status, int $hp = 99) use ($a, $s, $gameId, $p, $levelId, $x, $y) {
        q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
            [$gameId, $p['depth'], $p['x'] - 2, $p['x'] + 2, $p['y'] - 2, $p['y'] + 2]);
        $l = serverLevel($levelId);
        foreach ([[$p['x'], $p['y']], [$x, $y]] as [$tx, $ty]) $l->setTile($tx, $ty, $l->floorType);
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['life'] = $c['maxLife'] = 30;
        $c['speed'] = 5;
        $c['curses'] = [];
        $c['enchantments'] = [];
        $c['sneaking'] = false;
        $c['dexterity'] = 10;
        $c['luck'] = 5;
        $c['inventory'] = [];
        $c['skills'] = array_values(array_unique([...$c['skills'], ...array_map(fn($k) => Skills::id($k), $skills)]));
        q('UPDATE players SET x = ?, y = ?, gold = 1000, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [$gameId, $p['depth'], $x, $y, $kind, $hp, $status]);
    };
    $mon = fn() => q('SELECT * FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetch();

    $setup([], 'monsters/goblin/', Monsters::STATUS_NORMAL, 500);
    expectError(fn() => GameService::skill($a['token'], 'MYSTISCHE_ATTACKE', $x, $y), 'Fertigkeit');
    $setup(['MYSTISCHE_ATTACKE'], 'monsters/goblin/', Monsters::STATUS_NORMAL, 500);
    GameService::skill($a['token'], 'MYSTISCHE_ATTACKE', $x, $y);
    ok((int)$mon()['hp'] < 500, 'the goblin was not hurt');
    $s2 = st($a['token']);                                          // the goblin may hit back after the turn
    ok(me($s2)['character']['life'] <= 29, 'no life paid');
    ok(count(array_filter($s2['events'], fn($e) => str_contains($e['msg'], 'MESSAGE_DAMAGE_SUFFERED') && str_contains((string)$e['arg'], 'SKILL_Mystic_Attack_name'))) === 1, 'no damage message');

    // a bribe: the goblin (level 1) costs 3 gold, 2 with haggling
    $setup(['DIPLOMACY'], 'monsters/goblin/', Monsters::STATUS_ALERT);
    $r = GameService::skill($a['token'], 'DIPLOMACY', $x, $y);
    $def = Monsters::get('monsters/goblin/');
    ok($r['cost'] === 3 * $def['minlevel'] && (int)$mon()['status'] === Monsters::STATUS_ALERT, 'price: ' . json_encode($r));
    ok(me(st($a['token']))['gold'] === 1000, 'paid without confirming');
    GameService::skill($a['token'], 'DIPLOMACY', $x, $y, true);
    ok((int)$mon()['status'] === Monsters::STATUS_FRIEND && me(st($a['token']))['gold'] === 1000 - $r['cost'], 'not bribed');

    // pick pockets: a sleeping goblin (dexterity 10 x 8 + luck x 6 + 30 -> 90 %)
    $setup(['PICK_POCKETS'], 'monsters/goblin/', Monsters::STATUS_ASLEEP);
    for ($n = 0; $n < 20 && !((int)$mon()['flags'] & Monsters::FLAG_PICKPOCKET); $n++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE monsters SET status = ? WHERE id = ?', [Monsters::STATUS_ASLEEP, $mon()['id']]);
        GameService::skill($a['token'], 'PICK_POCKETS', $x, $y);
    }
    ok(((int)$mon()['flags'] & Monsters::FLAG_PICKPOCKET) && count(me(st($a['token']))['character']['inventory']) === 1, 'nothing stolen');
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::skill($a['token'], 'PICK_POCKETS', $x, $y);
    ok(in_array('MESSAGE_0197', array_column(st($a['token'])['events'], 'msg'), true), 'stolen twice');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
});

check('whirlwind attack hits all monsters around; fighting styles need the skill and the weapon', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
        [$gameId, $p['depth'], $p['x'] - 2, $p['x'] + 2, $p['y'] - 2, $p['y'] + 2]);
    // a goblin in front and one on a free diagonal
    $spots = [[$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]]];
    for ($n = 5; $n <= 8; $n++) {
        $dx = $p['x'] + NEIGHBOUR[$n][0];
        $dy = $p['y'] + NEIGHBOUR[$n][1];
        if ($l->inBounds($dx, $dy) && $dx > 0 && $dy > 0 && $dx < $l->size && $dy < $l->size) {
            $spots[] = [$dx, $dy];
            break;
        }
    }
    foreach ($spots as [$tx, $ty]) $l->setTile($tx, $ty, $l->floorType);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    foreach ($spots as [$tx, $ty]) {
        q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, ?, ?, ?, ?, 999, ?)',
            [$gameId, $p['depth'], $tx, $ty, 'monsters/goblin/', Monsters::STATUS_NORMAL]);
    }
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 999;
    $c['speed'] = 5;
    $c['curses'] = [];
    $c['enchantments'] = [];
    $c['sneaking'] = false;
    $c['attack'] = 20;
    $c['strength'] = 10;                                            // no blow of 0 damage
    $c['enchantments'] = [['spell' => 'TRUE_STRIKE', 'power' => 1, 'duration' => 99, 'source' => 0]];   // no 1 % miss
    $c['skills'] = array_values(array_unique([...$c['skills'], Skills::id('RUNDSCHLAG'), Skills::id('KAMPFTECHNIKEN')]));
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);

    GameService::move($a['token'], $dir);
    // each goblin hurt or dead (a critical blow kills at once)
    foreach ($spots as [$tx, $ty]) {
        $hp = q('SELECT hp FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $tx, $ty])->fetchColumn();
        ok($hp === false || (int)$hp < 999, "the goblin at $tx,$ty was not hit");
    }

    expectError(fn() => GameService::setStyle($a['token'], 'RECKLESS_ATTACK'), 'Kampftechnik');
    GameService::setStyle($a['token'], 'DEFENSIVE');
    ok(me(st($a['token']))['combat']['style'] === 'DEFENSIVE', 'style not set');
    GameService::setStyle($a['token'], 'NORMAL');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
        [$gameId, $p['depth'], $p['x'] - 2, $p['x'] + 2, $p['y'] - 2, $p['y'] + 2]);
});

check('spell weaving: set without a turn, only with the skill; back to 1 at the end of the turn if so chosen', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $c = me($s)['character'];
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('ZAUBERWEBEN')]));
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 99;
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    expectError(fn() => GameService::setWeaving($a['token'], 3, null), 'Zauberweben');
    $c['skills'][] = Skills::id('ZAUBERWEBEN');
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    $turn = st($a['token'])['turnPlayer'];
    GameService::setWeaving($a['token'], 12, 'TURN');
    $c = me(st($a['token']))['character'];
    ok($c['spellweaving'] === 9 && $c['weaveReset'] === 'TURN' && st($a['token'])['turnPlayer'] === $turn, 'not set: ' . json_encode([$c['spellweaving'], $c['weaveReset']]));
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::skip($a['token']);
    ok(me(st($a['token']))['character']['spellweaving'] === 1, 'not reset at the end of the turn');
    GameService::setWeaving($a['token'], null, 'OFF');
});

check('crafting: alchemy (brew, mix), thaumaturgy, arcane writings, fletching with a gem', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $setup = function (array $items, array $skills) use ($a, $s, $gameId) {
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['life'] = $c['maxLife'] = 99;
        $c['speed'] = 5;
        $c['curses'] = [];
        $c['mana'] = $c['maxMana'] = 200;
        $c['inventory'] = array_map(fn($k) => Items::spawn(Items::id($k)), $items);
        $c['skills'] = array_values(array_unique([...$c['skills'], ...array_map(fn($k) => Skills::id($k), $skills)]));
        $c['spellsKnown']['MOONLIGHT'] = 100;
        q('UPDATE players SET gold = 1000, character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    };
    $inv = fn() => array_map(fn($i) => Items::get($i['id']), me(st($a['token']))['character']['inventory']);
    $mushroom = array_values(array_filter(Items::$data['items'], fn($i) => $i['type'] === 'MUSHROOM'))[0]['key'];
    $gem = 'EDELSTEIN_ROT';

    $setup([$mushroom], ['ALCHEMIE']);
    GameService::craft($a['token'], 'ALCHEMIE', 0, null, null);
    ok(array_column($inv(), 'type') === ['POTION'], 'no potion brewed: ' . json_encode(array_column($inv(), 'key')));

    // mixing: the table position (A + B) mod (n - 2), skipping both
    $effects = Items::effects((int)q('SELECT seed FROM games WHERE id = ?', [$gameId])->fetchColumn());
    $list = Items::potionList();
    [$pa, $pb] = [null, null];
    foreach ($list as $x) foreach ($list as $y) {
        if ($pa === null && $x !== $y && ($effects[$x] ?? null) !== ($effects[$y] ?? null)) {
            $rest = array_values(array_filter($list, fn($id) => $id !== $x && $id !== $y));
            $r = $rest[($x + $y) % (count($list) - 2)];
            if (!in_array($effects[$r] ?? null, ['HEROISM', 'DIVINITY'], true)) [$pa, $pb, $want] = [$x, $y, $r];
        }
    }
    $setup([Items::get($pa)['key'], Items::get($pb)['key']], ['ALCHEMIE']);
    GameService::craft($a['token'], 'ALCHEMIE', 0, 1, null);
    $got = array_column(me(st($a['token']))['character']['inventory'], 'id');
    ok($got === [$want], 'mixed ' . json_encode($got) . ' expected ' . $want);

    $setup([$gem], ['THAUMATURGIE']);
    GameService::craft($a['token'], 'THAUMATURGIE', 0, null, null);
    ok(count($inv()) === 1 && $inv()[0]['type'] === 'BASTON', 'no wand: ' . json_encode(array_column($inv(), 'type')));

    $setup([], ['ARCANE_WRITINGS']);
    for ($n = 0; $n < 20 && !$inv(); $n++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        GameService::craft($a['token'], 'ARCANE_WRITINGS', null, null, 'MOONLIGHT');
    }
    $scroll = me(st($a['token']))['character']['inventory'][0] ?? null;
    ok($scroll && Items::scrollKey($scroll) === 'MOONLIGHT' && ($scroll['power'] & 256), 'no scroll: ' . json_encode($scroll));
    ok(me(st($a['token']))['gold'] <= 1000 - 15, 'no gold paid');

    $setup(['PFEIL', $gem], ['PFEILMACHER']);
    GameService::craft($a['token'], 'PFEILMACHER', 0, 1, null);
    $arrows = me(st($a['token']))['character']['inventory'];
    ok(count($arrows) === 1 && ($arrows[0]['enchantments'] & Ranged::FIRE) && ($arrows[0]['enchantments'] & Ranged::MAGIC), 'arrows: ' . json_encode($arrows));
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    expectError(fn() => GameService::craft($a['token'], 'SCHMIEDEKUNST', 0, null, null), 'Fertigkeit');
});

check('an exploding weapon: the blow sets the tiles around the monster on fire', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    // a second goblin next to the first one (not next to Alice)
    $second = null;
    for ($n = 1; $n <= 8 && !$second; $n++) {
        [$sx, $sy] = [$x + NEIGHBOUR[$n][0], $y + NEIGHBOUR[$n][1]];
        if (($sx === $p['x'] && $sy === $p['y']) || $sx < 1 || $sy < 1 || $sx >= $l->size || $sy >= $l->size) continue;
        $second = [$sx, $sy];
    }
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
        [$gameId, $p['depth'], $p['x'] - 3, $p['x'] + 3, $p['y'] - 3, $p['y'] + 3]);
    foreach ([[$x, $y], $second] as [$tx, $ty]) {
        $l->setTile($tx, $ty, $l->floorType);
        q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, ?, ?, ?, ?, 999, ?)',
            [$gameId, $p['depth'], $tx, $ty, 'monsters/goblin/', Monsters::STATUS_NORMAL]);
    }
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 999;
    $c['speed'] = 5;
    $c['curses'] = [];
    $c['enchantments'] = [];
    $c['sneaking'] = false;
    $c['attack'] = 20;
    $c['strength'] = 15;
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('RUNDSCHLAG')]));
    $c['inventory'] = [['equipped' => true, 'enchantments' => (1 << 13) | (1 << 10)] + Items::spawn(Items::id('LONGSWORD'))];
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);

    GameService::move($a['token'], $dir);
    $hp = q('SELECT hp FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $second[0], $second[1]])->fetchColumn();
    ok($hp === false || (int)$hp < 999, 'the second goblin was not burnt: ' . var_export($hp, true));
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
        [$gameId, $p['depth'], $p['x'] - 3, $p['x'] + 3, $p['y'] - 3, $p['y'] + 3]);
});

check('repair: crafting mends a worn sword for gold (one turn); the anvil mends everything', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $sword = Items::spawn(Items::id('LONGSWORD'));
    $max = $sword['durability'];
    $sword['durability'] = intdiv($max, 4);
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 99;
    $c['speed'] = 5;
    $c['inventory'] = [$sword];
    $c['skills'] = array_values(array_unique([...$c['skills'], Skills::id('SCHMIEDEKUNST')]));
    q('UPDATE players SET gold = 1000, character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $cost = (array)me(st($a['token']))['combat']['repair'];
    ok(isset($cost[0]) && $cost[0] >= 1, 'no repair price: ' . json_encode($cost));
    GameService::repair($a['token'], 0);
    $me = me(st($a['token']));
    ok($me['character']['inventory'][0]['durability'] === $max && $me['gold'] === 1000 - $cost[0], 'not repaired');
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    expectError(fn() => GameService::repair($a['token'], 0), 'reparieren');

    // the anvil
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType, F('AMBOSS'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $c = me(st($a['token']))['character'];
    $c['inventory'][0]['durability'] = 1;
    q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::activate($a['token']);
    ok(me(st($a['token']))['character']['inventory'][0]['durability'] === $max, 'the anvil did not repair');

    // the well: drink your fill, every waterskin full again, the turn is over
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType, F('POND'));
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    $c = me(st($a['token']))['character'];
    $c['thirst'] = 150;
    $skin = Inventory::add($c, ['status' => 0] + Items::spawn(Items::id('WASSERSCHLAUCH')));   // empty
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::activate($a['token']);
    $after = st($a['token']);
    $c = me($after)['character'];
    ok(($c['thirst'] ?? 0) <= 1, 'still thirsty at the well (1: the turn that followed): ' . ($c['thirst'] ?? 0));
    ok($c['inventory'][$skin]['status'] === Items::get(Items::id('WASSERSCHLAUCH'))['a1'], 'waterskin not filled: ' . json_encode($c['inventory'][$skin]));
    ok($after['turnPlayer'] !== $after['me'] || count($after['players']) === 1, 'the well did not end the turn');
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
});

check('fumbles: a hopeless fighter fumbles instead of hitting and loses the turn; weapon masters never fumble', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    $setup = function (array $inventory, array $skills) use ($a, $s, $gameId, $p, $x, $y) {
        q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
            [$gameId, $p['depth'], $p['x'] - 2, $p['x'] + 2, $p['y'] - 2, $p['y'] + 2]);
        q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, ?, ?, ?, ?, 999, ?)',
            [$gameId, $p['depth'], $x, $y, 'monsters/goblin/', Monsters::STATUS_ASLEEP]);
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['life'] = $c['maxLife'] = 999;
        $c['speed'] = 5;
        $c['curses'] = [];
        $c['enchantments'] = [];
        $c['sneaking'] = false;
        $c['attack'] = 0;                                          // PlayerGetAttack is at least 1: 5 % - 0.25 %
        $c['inventory'] = $inventory;
        $c['skills'] = array_values(array_diff($c['skills'], array_map(fn($k) => Skills::id($k),
            ['WAFFENLOSER_KAMPF', 'WEAPONS_GRANDMASTERY', 'SCHWERTKAMPF', 'RUNDSCHLAG'])));
        $c['skills'] = array_values(array_unique([...$c['skills'], ...array_map(fn($k) => Skills::id($k), $skills)]));
        q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    };
    // (about one blow in 20 of a fighter with attack 1 and no luck: try until it happens)
    for ($try = 0; $try < 150; $try++) {
        $setup([], []);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.luck", 0) WHERE token = ?', [$a['token']]);
        $before = (int)q('SELECT MAX(id) FROM events WHERE game_id = ?', [$gameId])->fetchColumn();
        GameService::move($a['token'], $dir);
        $msgs = q('SELECT msg FROM events WHERE game_id = ? AND id > ?', [$gameId, $before])->fetchAll(PDO::FETCH_COLUMN);
        if (array_intersect(['MESSAGE_0843', 'MESSAGE_0844', 'MESSAGE_0845'], $msgs)) break;
    }
    ok(count(array_intersect(['MESSAGE_0843', 'MESSAGE_0844', 'MESSAGE_0845'], $msgs)) > 0, 'no fumble in 150 blows: ' . json_encode(array_slice($msgs, -4)));
    ok((int)q('SELECT hp FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetchColumn() === 999,
        'the goblin was hit');

    // a sword master with a sword never fumbles: the blow lands (or misses)
    $setup([['equipped' => true] + Items::spawn(Items::id('LONGSWORD'))], ['SCHWERTKAMPF']);
    $before = (int)q('SELECT MAX(id) FROM events WHERE game_id = ?', [$gameId])->fetchColumn();
    GameService::move($a['token'], $dir);
    $new = q('SELECT msg FROM events WHERE game_id = ? AND id > ?', [$gameId, $before])->fetchAll(PDO::FETCH_COLUMN);
    ok(!array_filter($new, fn($m) => str_starts_with($m, 'MESSAGE_084')), 'a sword master fumbled: ' . json_encode($new));
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
});

check('teachers: a strength trainer for gold, once per player; fast learners get two points', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $place = function () use ($p, $levelId, $gameId) {
        $l = serverLevel($levelId);
        $l->setTile($p['x'], $p['y'], $l->floorType, F('TRAINER4'), 0, 0);
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
        q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $p['x'], $p['y']]);
    };
    $setup = function (array $skills) use ($a, $s, $gameId, $p) {
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['strength'] = 5;
        $c['strengthLimit'] = 15;
        $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('FAST_LEARNER'), Skills::id('FEILSCHEN'), Skills::id('AUSGESTOSSEN')]));
        $c['skills'] = array_values(array_unique([...$c['skills'], ...array_map(fn($k) => Skills::id($k), $skills)]));
        $c['curses'] = [];
        q('UPDATE players SET x = ?, y = ?, gold = 1000, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    };
    $place();
    $setup([]);
    $tr = st($a['token'])['trainer'];
    ok($tr && $tr['which'] === 4 && $tr['cost'] === 150 && $tr['value'] === 5 && !$tr['done'], 'offer: ' . json_encode($tr));
    GameService::train($a['token']);
    $me = me(st($a['token']));
    ok($me['character']['strength'] === 6 && $me['gold'] === 850, 'not trained: ' . json_encode([$me['character']['strength'], $me['gold']]));
    ok(st($a['token'])['trainer']['done'], 'not marked as done');
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::train($a['token']);
    ok(me(st($a['token']))['character']['strength'] === 6, 'trained twice');

    $place();
    $setup(['FAST_LEARNER']);
    GameService::train($a['token']);
    ok(me(st($a['token']))['character']['strength'] === 7, 'fast learner: ' . me(st($a['token']))['character']['strength']);
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
});

check('creatures: a skeleton from bones takes the turn after its summoner, is steered by her, sets itself free; dies with her', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
        [$gameId, $p['depth'], $p['x'] - 2, $p['x'] + 2, $p['y'] - 2, $p['y'] + 2]);
    $summon = function () use ($a, $s, $gameId, $p, $levelId, $x, $y) {
        $l = serverLevel($levelId);
        $l->setTile($x, $y, $l->floorType, F('SKELETON'));
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
        q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
        for ($n = 0; $n < 30; $n++) {
            $c = me(st($a['token']))['character'];
            $c['dead'] = false;
            $c['life'] = $c['maxLife'] = 99;
            $c['mana'] = $c['maxMana'] = 99;
            $c['speed'] = 5;
            $c['curses'] = [];
            $c['learned']['SUMMON_SKELETT'] = 'FREE';
            $c['spellsKnown']['SUMMON_SKELETT'] = 100;
            q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
            q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
            GameService::cast($a['token'], 'SUMMON_SKELETT', $x, $y);
            if (q('SELECT 1 FROM players WHERE owner_id = ? AND creature = ?', [$s['me'], 'SKELETON'])->fetchColumn()
                && serverLevel($levelId)->getFg($x, $y) !== F('SKELETON')) return;
        }
        throw new RuntimeException('never summoned');
    };
    $summon();
    $row = q('SELECT * FROM players WHERE owner_id = ?', [$s['me']])->fetch();
    $alice = q('SELECT seat FROM players WHERE id = ?', [$s['me']])->fetchColumn();
    ok((int)$row['seat'] === (int)$alice + 1 && (int)$row['x'] === $x && (int)$row['y'] === $y, 'creature row: ' . json_encode($row));
    ok(serverLevel($levelId)->getFg($x, $y) === 0, 'the bones are still there');
    $s2 = st($a['token']);
    ok($s2['turnPlayer'] === (int)$row['id'], 'the skeleton is not next');
    ok($s2['me'] === (int)$row['id'] && !empty(me($s2)['character']['creature']), 'Alice does not steer the skeleton');
    ok(me($s2)['shape'] === 6, 'not drawn as a skeleton');

    // the skeleton walks over Alice: no figure blocks a creature
    $al = q('SELECT x, y FROM players WHERE id = ?', [$s['me']])->fetch();
    $dir = array_search([(int)$al['x'] - $x, (int)$al['y'] - $y], [1 => [0, -1], 2 => [1, 0], 3 => [0, 1], 4 => [-1, 0]], true);
    if ($dir) {
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.speed", 5) WHERE id = ?', [$row['id']]);
        GameService::move($a['token'], $dir);
        $sk = q('SELECT x, y FROM players WHERE id = ?', [$row['id']])->fetch();
        ok([(int)$sk['x'], (int)$sk['y']] === [(int)$al['x'], (int)$al['y']], 'the skeleton did not walk onto Alice: ' . json_encode($sk));
        // and Alice over her skeleton
        q('UPDATE players SET x = ?, y = ? WHERE id = ?', [$x, $y, $row['id']]);
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.speed", 5) WHERE id = ?', [$s['me']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        GameService::move($a['token'], [1 => 3, 2 => 4, 3 => 1, 4 => 2][$dir]);
        $al2 = q('SELECT x, y FROM players WHERE id = ?', [$s['me']])->fetch();
        ok([(int)$al2['x'], (int)$al2['y']] === [$x, $y], 'Alice did not walk onto her skeleton: ' . json_encode($al2));
        q('UPDATE players SET x = ?, y = ? WHERE id = ?', [$al['x'], $al['y'], $s['me']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$row['id'], $gameId]);
    }

    // the skeleton sets itself free: its turn is over, it is dead
    GameService::skill($a['token'], 'DISMISS', null, null);
    $c = json_decode(q('SELECT character_data FROM players WHERE id = ?', [$row['id']])->fetchColumn(), true);
    ok(!empty($c['dead']), 'still alive');
    ok(st($a['token'])['me'] === $s['me'], 'Alice steers herself again');
    $sk = array_values(array_filter(st($a['token'])['players'], fn($p) => $p['id'] === (int)$row['id']))[0];
    ok($sk['dead'] && $sk['freed'], 'set free is not told apart from died');

    // summoned again, it dies in its turn: no "Du bist tot!", but its name; it was not set free
    $summon();
    q('UPDATE players SET character_data = JSON_SET(character_data, "$.life", 0) WHERE id = ?', [$row['id']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$row['id'], $gameId]);
    $last = (int)q('SELECT MAX(id) FROM events')->fetchColumn();
    try { GameService::skip($a['token']); } catch (GameError $e) { /* dead: the turn is gone */ }
    $msgs = array_column(GameService::state($a['token'], 0, 0, -1, $last)['events'], 'msg');
    ok(in_array('CREATURE_Skeleton_name+ ist gestorben!', $msgs, true) && !in_array('MESSAGE_0083', $msgs, true), 'death message: ' . json_encode($msgs));
    $sk = array_values(array_filter(st($a['token'])['players'], fn($p) => $p['id'] === (int)$row['id']))[0];
    ok($sk['dead'] && !$sk['freed'], 'died, but counted as set free');

    // summoned again (the same row), it dies when Alice dies
    $summon();
    ok((int)q('SELECT COUNT(*) FROM players WHERE owner_id = ?', [$s['me']])->fetchColumn() === 1, 'two creatures');
    $c = json_decode(q('SELECT character_data FROM players WHERE id = ?', [$row['id']])->fetchColumn(), true);
    ok(empty($c['dead']), 'not summoned again');
    $ref = new ReflectionMethod(GameService::class, 'killCreatures');
    $ref->invoke(null, $s['me']);
    $c = json_decode(q('SELECT character_data FROM players WHERE id = ?', [$row['id']])->fetchColumn(), true);
    ok(!empty($c['dead']), 'the creature outlived Alice');
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
});

check('companions: hired from a teacher tile for gold; the doppelganger copies its owner; enchant creature', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType, F('TRAINER2'), -1, 0);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $p['x'], $p['y']]);
    $c = me(st($a['token']))['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 40;
    $c['curses'] = [];
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('FEILSCHEN'), Skills::id('AUSGESTOSSEN')]));
    $c['enchantments'] = [['spell' => 'ENHANCE_CREATURE_3', 'power' => 3, 'duration' => 50, 'source' => 0]];
    q('UPDATE players SET x = ?, y = ?, gold = 1000, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $offer = st($a['token'])['trainer'];
    ok($offer && $offer['hire'] === 'CREATURE_Mercenary_name' && $offer['cost'] === 20, 'offer: ' . json_encode($offer));
    GameService::hire($a['token']);
    $row = q('SELECT * FROM players WHERE owner_id = ?', [$s['me']])->fetch();
    ok($row && $row['creature'] === 'COMPANION2' && (int)$row['appearance'] === 15, 'no companion: ' . json_encode($row));
    ok((int)q('SELECT gold FROM players WHERE id = ?', [$s['me']])->fetchColumn() === 980, 'not paid');
    ok(serverLevel($levelId)->getFg($p['x'], $p['y']) === 0, 'tile not cleared');
    ok(!((int)$row['x'] === $p['x'] && (int)$row['y'] === $p['y']), 'on Alice\'s tile');

    // his turn: the owner's enchant creature 3 adds 3 to attack and damage, 2 steps
    $s2 = st($a['token']);
    ok($s2['me'] === (int)$row['id'], 'not his turn');
    $cc = me($s2)['character'];
    ok(($cc['enhance'] ?? 0) === 3, 'enhance: ' . json_encode($cc['enhance'] ?? null));

    // the doppelganger: Alice's looks and life
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $me = (new ReflectionMethod(GameService::class, 'player'))->invoke(null, $a['token'], false, false);
    (new ReflectionMethod(GameService::class, 'summonCreature'))->invoke(null, $me, $gameId, 'DOPPELGANGER', (int)$row['x'], (int)$row['y'], 5);
    $row = q('SELECT * FROM players WHERE owner_id = ?', [$s['me']])->fetch();
    $dc = json_decode($row['character_data'], true);
    ok($row['creature'] === 'DOPPELGANGER' && (int)$row['appearance'] === $p['appearance'] && $dc['maxLife'] === 40, 'doppelganger: ' . json_encode([$row['appearance'], $dc['maxLife']]));
    ok(Character::shapeRow($dc) === null, 'drawn as a monster');
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    (new ReflectionMethod(GameService::class, 'killCreatures'))->invoke(null, $s['me']);
});

check('the staff: its room on the level it is due, piece 1 found there, a boss leaves his piece, nine win the game', function () {
    $g = GameService::create('Stabsucher');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    q('UPDATE games SET staff = ? WHERE id = ?', [json_encode(['number' => 0, 'next' => 6, 'found' => [], 'won' => false]), $gameId]);
    $load = new ReflectionMethod(GameService::class, 'loadLevel');
    for ($depth = 4; $depth <= 9; $depth++) {
        $level = $load->invoke(null, $gameId, $depth);
        $staff = json_decode(q('SELECT staff FROM games WHERE id = ?', [$gameId])->fetchColumn(), true);
        if ($staff['number'] === 1) break;
    }
    ok($staff['number'] === 1 && $depth >= 6, 'no staff room: ' . json_encode($staff));
    $room = array_values(array_filter($level->rooms, fn($r) => $r['type'] === 'staff_piece'))[0] ?? null;
    ok($room !== null, 'the staff piece room is missing');
    ok($staff['next'] >= 20 && $staff['next'] <= 29, 'next piece on level ' . $staff['next']);

    // exploring the room: piece 1 lies there
    Rooms::explore($level, $room, $depth);
    $at = null;
    for ($i = 0; $i < count($level->fg); $i++) if ($level->fg[$i] === F('STAFFPIECE')) $at = $i;
    ok($at !== null && $level->stat1[$at] === 1, 'piece 1 not in the room');

    // picking it up (on level 1 for the test): found for the party
    $s = st($g['token']);
    $p = me($s);
    $l1 = serverLevel($s['level']['id']);
    $l1->setTile($p['x'], $p['y'], $l1->floorType, F('STAFFPIECE'), 1);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l1->packTiles(), $s['level']['id']]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = 1 AND x = ? AND y = ?', [$gameId, $p['x'], $p['y']]);
    GameService::activate($g['token']);
    ok(st($g['token'])['staff']['found'] === [1], 'not found: ' . json_encode(st($g['token'])['staff']));

    // a boss room's trigger places its piece when the boss dies
    $lv = new Level(20, 30);
    $lv->triggers = [['x' => 5, 'y' => 5, 'tx' => 6, 'ty' => 6, 'signal' => Rooms::SIGNAL_MONSTER_DIES, 'action' => Rooms::ACTION_PLACE_STAFF_PIECE + 4, 'once' => 1]];
    $what = Rooms::resolve($lv, Rooms::SIGNAL_MONSTER_DIES, 5, 5);
    ok($lv->getFg(6, 6) === F('STAFFPIECE') && $lv->getStat1(6, 6) === 4 && $what, 'the boss left no piece');

    expectError(fn() => GameService::assemble($g['token']), 'fehlen');
    q('UPDATE games SET staff = ? WHERE id = ?', [json_encode(['number' => 9, 'next' => 99, 'found' => range(1, 9), 'won' => false]), $gameId]);
    GameService::assemble($g['token']);
    ok(st($g['token'])['staff']['won'] === true, 'not won');
});

check('special levels: the spider lair teleporter leads down into a spider lair (picture on arrival); teleporters send to their partner', function () {
    $g = GameService::create('Spinnenjäger');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    $s = st($g['token']);
    $l1 = serverLevel($s['level']['id']);
    $l1->setTile($l1->exit['x'], $l1->exit['y'], $l1->floorType, LevelTypes::exitTile(LevelTypes::SPIDERLAIR), LevelTypes::SPIDERLAIR);
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l1->packTiles(), $s['level']['id']]);
    q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$l1->exit['x'], $l1->exit['y'], $g['token']]);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1', [$gameId]);
    $last = (int)(end($s['events'])['id'] ?? 0);
    GameService::activate($g['token']);
    $s = GameService::state($g['token'], 0, 0, -1, $last);
    ok(me($s)['depth'] === 2, 'not down: ' . me($s)['depth']);
    $l2 = serverLevel($s['level']['id']);
    ok($l2->type === LevelTypes::SPIDERLAIR && [$l2->floorType, $l2->wallType] === [F('CAVE2_EMPTY'), F('CAVE2_WALL')], 'not a spider lair: ' . $l2->type);
    $arrive = array_values(array_filter($s['events'], fn($e) => str_starts_with($e['msg'], 'MESSAGE_0295')));
    ok($arrive && str_contains((string)$arrive[0]['arg'], 'fsi11'), 'no arrival picture: ' . json_encode(array_column($s['events'], 'msg')));
    $kinds = q('SELECT DISTINCT kind FROM monsters WHERE game_id = ? AND depth = 2', [$gameId])->fetchAll(PDO::FETCH_COLUMN);
    ok(in_array('monsters/spiderqueen/', $kinds, true), 'no spider queen: ' . json_encode($kinds));

    // a teleporter next to the player, its partner at the entrance's far side
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 2', [$gameId]);
    $p = me($s);
    $d = freeDir($s, $l2);
    [$tx, $ty] = [$p['x'] + NEIGHBOUR[$d][0], $p['y'] + NEIGHBOUR[$d][1]];
    $far = null;
    for ($i = count($l2->fg) - 1; $i >= 0 && !$far; $i--) {
        [$fx, $fy] = [$i % $l2->size, intdiv($i, $l2->size)];
        if (abs($fx - $p['x']) + abs($fy - $p['y']) > 10 && !$l2->isImpassable($fx, $fy) && !$l2->fg[$i]) $far = [$fx, $fy];
    }
    $l2->setTile($tx, $ty, $l2->floorType, F('TELEPORTER'), $far[0], $far[1]);
    $l2->setTile($far[0], $far[1], $l2->floorType, F('TELEPORTER'), $tx, $ty);
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l2->packTiles(), $s['level']['id']]);
    $c = $p['character'];
    $c['levelUps'] = 0;                                  // the level up of the first arrival
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $g['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $last = (int)(end($s['events'])['id'] ?? 0);
    GameService::move($g['token'], $d);
    $p = me(st($g['token']));
    ok(abs($p['x'] - $far[0]) + abs($p['y'] - $far[1]) <= 1 && !($p['x'] === $tx && $p['y'] === $ty), "not teleported: {$p['x']},{$p['y']} (partner {$far[0]},{$far[1]})");
    // the stars glimmer on the old porter (the view stays there meanwhile), then where I came out
    $args = array_values(array_filter(array_map(fn($e) => json_decode($e['arg'] ?? '', true),
        GameService::state($g['token'], 0, 0, -1, $last)['events']), fn($a) => isset($a['anim'])));
    ok(count($args) === 2 && $args[0]['anim'] === [$tx, $ty, $p['depth'], 'stars'] && !empty($args[0]['hold'])
        && $args[1]['anim'] === [$p['x'], $p['y'], $p['depth'], 'stars'], 'teleporter stars: ' . json_encode($args));
});

check('teleporter: a creature on the partner is shared, a monster there pushes aside; a vampire at a trickle stays thirsty without an error', function () {
    $g = GameService::create('Porterin');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    $s = st($g['token']);
    $l = serverLevel($s['level']['id']);
    $p = me($s);
    [$cx, $cy] = [max(4, min($l->size - 5, $p['x'])), max(4, min($l->size - 5, $p['y']))];
    for ($dx = -3; $dx <= 3; $dx++) for ($dy = -3; $dy <= 3; $dy++) $l->setTile($cx + $dx, $cy + $dy, $l->floorType);
    [$tx, $ty, $fx, $fy] = [$cx + 1, $cy, $cx - 2, $cy + 3];
    $l->setTile($tx, $ty, $l->floorType, F('TELEPORTER'), $fx, $fy);
    $l->setTile($fx, $fy, $l->floorType, F('TELEPORTER'), $tx, $ty);
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
    q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    q('DELETE FROM floor_items WHERE game_id = ?', [$gameId]);
    $c = $p['character'];
    $c['levelUps'] = 0;
    $c['speed'] = 5;
    q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$cx, $cy, json_encode($c), $g['token']]);
    // my creature waits on the partner (CREATE TABLE players: owner_id, creature)
    q("INSERT INTO players (game_id, owner_id, creature, token, name, seat, depth, x, y, face, appearance, character_data)
       VALUES (?, ?, 'SKELETON', ?, 'Knochen', 9, 1, ?, ?, 0, 0, ?)", [$gameId, $s['me'], bin2hex(random_bytes(16)), $fx, $fy,
        json_encode($c + ['creature' => 'SKELETON'])]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::move($g['token'], 2);
    $me = me(st($g['token']));
    ok([$me['x'], $me['y']] === [$fx, $fy], "not on the partner with my creature there: {$me['x']},{$me['y']}");

    // a monster on the partner: next to it
    q('DELETE FROM players WHERE owner_id = ?', [$s['me']]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, duration, skilldrop) VALUES (?, 1, ?, ?, ?, 2, 0, 0, 0)',
        [$gameId, $tx, $ty, 'monsters/goblin/']);
    q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$fx, $fy - 1, $g['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::move($g['token'], 3);
    $me = me(st($g['token']));
    ok(abs($me['x'] - $tx) + abs($me['y'] - $ty) === 1, "not next to the monster on the partner: {$me['x']},{$me['y']}");

    // special_field.pbi #FIELD_TRICKLE: a vampire does not drink, nothing happens, the turn goes on
    q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    $l = serverLevel($s['level']['id']);
    $l->setTile($cx, $cy, $l->floorType, F('TRICKLE'));
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $s['level']['id']]);
    $c = me(st($g['token']))['character'];
    $c['skills'][] = Skills::id('VAMPIRISM');
    $c['thirst'] = 30;
    $c['speed'] = 5;
    q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$cx, $cy, json_encode($c), $g['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $turn = (int)q('SELECT turn FROM games WHERE id = ?', [$gameId])->fetchColumn();
    GameService::activate($g['token']);
    $s2 = st($g['token']);
    ok(me($s2)['character']['thirst'] === 30 && serverLevel($s['level']['id'])->getFg($cx, $cy) === F('TRICKLE'), 'the vampire drank');
    ok((int)q('SELECT turn FROM games WHERE id = ?', [$gameId])->fetchColumn() === $turn && $s2['turnPlayer'] === $s['me'], 'the turn ended');
});

check('hunger, thirst and poison show their damage over the character like a blow, in their colour (DisplayDamage)', function () {
    $g = GameService::create('Hungrig');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    $s = st($g['token']);
    q('DELETE FROM monsters WHERE game_id = ?', [$gameId]);
    $c = me($s)['character'];
    [$c['hunger'], $c['thirst'], $c['poison'], $c['life']] = [400, 10, 30, 99];
    $c['levelUps'] = 0;
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $g['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $last = (int)(end($s['events'])['id'] ?? 0);
    GameService::skip($g['token']);
    $p = me(st($g['token']));
    $at = [];
    foreach (GameService::state($g['token'], 0, 0, -1, $last)['events'] as $e) {
        $a = json_decode($e['arg'] ?? '', true);
        if (isset($a['at'])) $at[] = $a['at'];
        ok(!isset($a['self']), 'the marker reached the browser');
    }
    $types = array_column($at, 4);
    ok(in_array('TRUE', $types, true) && in_array('POISON', $types, true), 'splashes: ' . json_encode($at));
    foreach ($at as $a) ok([$a[0], $a[1], $a[2]] === [$p['x'], $p['y'], $p['depth']] && $a[3] > 0, 'splash not on me: ' . json_encode($a));
});

check('outdoors: down into the desert - daylight (seen afar, vampires weakened), a campfire burns', function () {
    $g = GameService::create('Wüstenfuchs');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    $s = st($g['token']);
    $l1 = serverLevel($s['level']['id']);
    $l1->setTile($l1->exit['x'], $l1->exit['y'], $l1->floorType, LevelTypes::exitTile(LevelTypes::DESERT), LevelTypes::DESERT);
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l1->packTiles(), $s['level']['id']]);
    q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$l1->exit['x'], $l1->exit['y'], $g['token']]);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1', [$gameId]);
    GameService::activate($g['token']);
    $s = st($g['token']);
    $me = me($s);
    ok($me['depth'] === 2 && $s['level']['type'] === LevelTypes::DESERT && $s['level']['outdoor'] === true && $s['level']['music'] === 'anglozulu', 'not in the desert');
    $c = $me['character'];
    ok(!empty($c['outdoor']), 'no daylight');
    ok(Ranged::canSee($c, 6, 6) && Character::vision($c) > 200, 'daylight does not show the far corner');
    $vampire = $c;
    $vampire['attack'] = 8;                               // (above the least attack of 1 also in daylight)
    $vampire['skills'][] = Skills::id('VAMPIRISM');
    $night = $vampire;
    unset($night['outdoor']);
    ok(Character::luck($vampire) === Character::luck($night) - 5 && Character::perception($vampire) === Character::perception($night) - 5
        && GameService::maxSpeed($vampire) === GameService::maxSpeed($night) - 5 && Combat::meleeAttack($vampire) < Combat::meleeAttack($night), 'the vampire is not weakened');
    ok(Character::luck($c) === Character::luck(array_diff_key($c, ['outdoor' => 1])), 'others are weakened');

    // a campfire next to me: 1 fire damage on entering and 1 at the end of the turn (harmful_tile both times)
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 2', [$gameId]);
    $l2 = serverLevel($s['level']['id']);
    $d = freeDir($s, $l2);
    $l2->setTile($me['x'] + NEIGHBOUR[$d][0], $me['y'] + NEIGHBOUR[$d][1], $l2->floorType, F('CAMPFIRE'));
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l2->packTiles(), $s['level']['id']]);
    $c['levelUps'] = 0;
    $c['life'] = $c['maxLife'] = 20;
    $c['resistFire'] = 0;
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $g['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $turn = (int)$s['turn'];
    GameService::move($g['token'], $d);
    $s = st($g['token']);
    ok(me($s)['character']['life'] === 18 && (int)$s['turn'] > $turn, 'the campfire: ' . me($s)['character']['life'] . ' turn ' . $s['turn']);

    // back up the stairs: no daylight any more
    $up = serverLevel($s['level']['id']);
    q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$up->entrance['x'], $up->entrance['y'], $g['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::activate($g['token']);
    $me = me(st($g['token']));
    ok($me['depth'] === 1 && empty($me['character']['outdoor']), 'still daylight upstairs');
});

check('room things: the genie grants wishes (or turns them), the wounded hero, the helpful wizard, the altar of the gods', function () {
    $g = GameService::create('Wunschkind');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    $s = st($g['token']);
    $p = me($s);
    $levelId = $s['level']['id'];
    // stand on a tile with this foreground, with these character values; then choose
    $on = function (string $tile, int $stat1, array $set) use ($g, $gameId, $s, $p, $levelId): array {
        $l = serverLevel($levelId);
        $l->setTile($p['x'], $p['y'], $l->floorType, F($tile), $stat1);
        q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $levelId]);
        $c = me(st($g['token']))['character'];
        $c = array_merge($c, ['dead' => false, 'levelUps' => 0, 'life' => 30, 'maxLife' => 30], $set);
        q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $g['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        return st($g['token']);
    };
    $choose = function (int $option) use ($g): array {
        GameService::choose($g['token'], $option);
        return st($g['token']);
    };
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1', [$gameId]);

    // the lamp: the dialog with eight wishes; lucky: full life and mana, the curse gone; the pedestal is empty then
    $st = $on('PEDESTAL_MAGIC_LAMP', 0, ['luck' => 15, 'life' => 3, 'mana' => 0, 'curses' => [['curse' => 'DES_SETH', 'duration' => 50]]]);
    ok(($st['choice']['kind'] ?? null) === 'lamp' && count($st['choice']['options']) === 8, 'no wishes: ' . json_encode($st['choice']));
    $st = $choose(0);
    $c = me($st)['character'];
    ok($c['life'] === Character::maxLife($c) && $c['mana'] === Character::maxMana($c) && !Curses::has($c, 'DES_SETH'), 'the wish for life failed');
    ok(serverLevel($levelId)->getFg($p['x'], $p['y']) === F('PEDESTAL_EMPTY') && $st['choice'] === null, 'the lamp is still there');
    expectError(fn() => GameService::choose($g['token'], 0), 'niemand');
    // unlucky: the wish for experience fills the room with monsters; for immortality: stone
    $on('PEDESTAL_MAGIC_LAMP', 0, ['luck' => -12]);
    $choose(2);
    $n = (int)q('SELECT COUNT(*) FROM monsters WHERE game_id = ? AND depth = 1 AND ABS(x - ?) <= 3 AND ABS(y - ?) <= 4', [$gameId, $p['x'], $p['y']])->fetchColumn();
    ok($n > 0, 'no monsters around');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1', [$gameId]);
    // lucky: all enemies dead; the genie freed leaves his lamp
    $on('PEDESTAL_MAGIC_LAMP', 0, ['luck' => 15]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, 1, 1, 1, ?, 5, 0, 0)', [$gameId, 'monsters/goblin/']);
    $choose(4);
    // (a new one may turn up at the end of the turn: only the goblin counts)
    ok(!q('SELECT 1 FROM monsters WHERE game_id = ? AND depth = 1 AND x = 1 AND y = 1', [$gameId])->fetchColumn(), 'monsters left');
    $on('PEDESTAL_MAGIC_LAMP', 0, ['luck' => 15]);
    $st = $choose(6);
    ok(in_array(Items::id('WUNDERLAMPE'), array_column(array_filter($st['items'], fn($i) => $i['x'] === $p['x'] && $i['y'] === $p['y']), 'id'), true), 'no lamp to keep');
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = 1 AND x = ? AND y = ?', [$gameId, $p['x'], $p['y']]);
    // unlucky: the way down becomes trapdoors around; freeing the genie walls me in with an angry djinn
    $before = serverLevel($levelId);
    $on('PEDESTAL_MAGIC_LAMP', 0, ['luck' => -12]);
    $choose(3);
    ok(count(array_keys(serverLevel($levelId)->fg, F('TRAPDOOR2'), true)) > 0, 'no trapdoors');   // (few open tiles in a corner)
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$before->packTiles(), $levelId]);
    $on('PEDESTAL_MAGIC_LAMP', 0, ['luck' => -12]);
    $choose(6);
    $l = serverLevel($levelId);
    $djinn = q('SELECT x, y, status FROM monsters WHERE game_id = ? AND depth = 1 AND kind = ?', [$gameId, 'monsters/djinn/'])->fetch();
    ok($p['y'] - 1 < 0 || $l->getBg($p['x'], $p['y'] - 1) === F('WALL3'), 'no walls');
    ok(!$l->inBounds($p['x'], $p['y'] + 2) || ($djinn && (int)$djinn['status'] === Monsters::STATUS_ALERT), 'no djinn');   // (none below the edge)
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$before->packTiles(), $levelId]);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1', [$gameId]);

    // the wounded hero: five herbs save him, he gives a treasure and stays as a friend
    $st = $on('WOUNDED_HERO1', 0, ['inventory' => [Items::spawn(Items::id('KRAEUTER'), 6)]]);
    ok(($st['choice']['kind'] ?? null) === 'hero', 'no hero');
    $st = $choose(2);
    $inv = me($st)['character']['inventory'];
    // (a reward of herbs lands on the one herb left)
    ok($inv[0]['id'] === Items::id('KRAEUTER') && (($inv[0]['amount'] === 1 && count($inv) === 2) || ($inv[0]['amount'] > 1 && count($inv) === 1)),
        'herbs or reward: ' . json_encode($inv));
    ok(serverLevel($levelId)->getFg($p['x'], $p['y']) === F('WOUNDED_HERO2'), 'the hero is still wounded');
    // without a healing potion: nothing
    $on('WOUNDED_HERO1', 0, ['inventory' => []]);
    $choose(0);
    ok(serverLevel($levelId)->getFg($p['x'], $p['y']) === F('WOUNDED_HERO1'), 'saved without a potion');

    // the helpful wizard (the mana teacher with stat1 2): not a teacher; destroys all traps and vanishes
    $l = serverLevel($levelId);
    $l->setTile($l->exit['x'], $l->exit['y'] - 1 >= 1 ? $l->exit['y'] - 1 : 1, $l->floorType, F('TRAPDOOR2'), 50);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    $st = $on('TRAINER8', 2, []);
    ok(($st['choice']['kind'] ?? null) === 'wizard' && $st['trainer'] === null, 'the wizard is a teacher');
    $choose(1);
    $l = serverLevel($levelId);
    ok(!in_array(F('TRAPDOOR2'), $l->fg, true) && $l->getFg($p['x'], $p['y']) === 0, 'traps left or the wizard stayed');

    // the altar of the gods: the godless are not heard; a gift worth enough brings a level up
    $on('ALTAR2', 1, ['inventory' => [Items::spawn(Items::id('WUNDERLAMPE'))]]);
    $st = $choose(0);
    ok(count(me($st)['character']['inventory']) === 1, 'the godless sacrificed');
    $st = $on('ALTAR2', 1, ['inventory' => [Items::spawn(Items::id('WUNDERLAMPE'))], 'skills' => [Skills::id('GOTT_DES_KRIEGES')]]);
    ok($st['choice']['items'] === true && $st['choice']['min'] === 7, 'altar dialog: ' . json_encode($st['choice']));
    $st = $choose(0);
    ok(me($st)['character']['inventory'] === [] && me($st)['character']['levelUps'] === 1 && serverLevel($levelId)->stat1[serverLevel($levelId)->idx($p['x'], $p['y'])] === 0, 'no level up');
});

check('room things: a fruit tree, a library searched when entered (once), a headstone, an ale keg', function () {
    $g = GameService::create('Sammler');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1', [$gameId]);
    $s = st($g['token']);
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $d = freeDir($s, $l);
    [$nx, $ny] = [$p['x'] + NEIGHBOUR[$d][0], $p['y'] + NEIGHBOUR[$d][1]];
    $reset = function (array $set) use ($g, $gameId, $s, $p) {
        $c = array_merge(me(st($g['token']))['character'], ['levelUps' => 0, 'inventory' => [], 'thirst' => 50], $set);
        q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $g['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    };
    $tile = function (int $x, int $y, int $bg, int $fg, int $s1 = 0) use ($levelId) {
        $l = serverLevel($levelId);
        $l->setTile($x, $y, $bg, $fg, $s1);
        q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $levelId]);
    };
    // a fruit tree with all the luck: an apple, once
    $tile($p['x'], $p['y'], $l->floorType, F('TREE3'));
    $reset(['luck' => 20]);
    GameService::activate($g['token']);
    ok(array_column(me(st($g['token']))['character']['inventory'], 'id') === [Items::id('APFEL')], 'no apple');
    $reset(['luck' => 20]);
    GameService::activate($g['token']);
    ok(me(st($g['token']))['character']['inventory'] === [], 'a second apple');
    // a bookcase next to me: stepping on it searches it (a scroll with all the luck), then never again
    $tile($p['x'], $p['y'], $l->floorType, 0);
    $tile($nx, $ny, F('BOOKS2'), 0);
    $reset(['luck' => 20]);
    GameService::move($g['token'], $d);
    ok(array_column(me(st($g['token']))['character']['inventory'], 'id') === [Items::id('SCHRIFTROLLE')], 'no scroll');
    $reset(['luck' => 20]);
    GameService::move($g['token'], $d);
    ok(me(st($g['token']))['character']['inventory'] === [], 'searched twice');
    // a headstone: searched once (stat1 1 -> 0)
    $tile($nx, $ny, $l->floorType, F('HEADSTONE'), 1);
    $reset([]);
    GameService::move($g['token'], $d);
    $l2 = serverLevel($levelId);
    ok($l2->stat1[$l2->idx($nx, $ny)] === 0, 'the headstone was not searched');
    // an ale keg: a drink, then it is empty (its stat1 is 0 in the tavern)
    $tile($p['x'], $p['y'], $l->floorType, F('ALE_KEG'));
    $reset([]);
    GameService::activate($g['token']);
    $c = me(st($g['token']))['character'];
    ok($c['thirst'] < 50 && serverLevel($levelId)->getFg($p['x'], $p['y']) === 0, 'the keg: thirst ' . $c['thirst']);
});

check('new monsters after a turn are of the level\'s kind (GenerateSpecialMonster): spiders in the spider lair', function () {
    $g = GameService::create('Nachschub');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1', [$gameId]);
    $s = st($g['token']);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $l->type = LevelTypes::SPIDERLAIR;
    $l->mods = [LevelMods::MONSTERS];                 // + 10 % a turn
    q('UPDATE levels SET meta = ? WHERE id = ?', [$l->packMeta(), $levelId]);
    for ($n = 0; $n < 80 && !q('SELECT COUNT(*) FROM monsters WHERE game_id = ? AND depth = 1', [$gameId])->fetchColumn(); $n++) {
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.levelUps", 0, "$.life", 99, "$.maxLife", 99) WHERE token = ?', [$g['token']]);
        GameService::skip($g['token']);
    }
    $kinds = q('SELECT kind FROM monsters WHERE game_id = ? AND depth = 1', [$gameId])->fetchAll(PDO::FETCH_COLUMN);
    ok($kinds !== [], 'nothing spawned in 80 turns');
    $lair = ['giantspider', 'jumpingspider', 'tarantula', 'giantbirdspider', 'giantcrossspider'];   // GenerateSpecialMonster
    foreach ($kinds as $k) ok(in_array(basename($k), $lair, true), "not from the spider lair: $k");
    ok(LevelTypes::hasOwnMonsters(LevelTypes::ARCHIPEL) && Monsters::hasType(LevelTypes::monster(LevelTypes::ARCHIPEL, 20), 'WATER'), 'archipelago');
    ok(!LevelTypes::hasOwnMonsters(LevelTypes::LABYRINTH), 'the labyrinth has monsters of its own');
});

check('portcullis: lifted by the strong (turn over, no step), not with paws; drops behind who walks through', function () {
    $g = GameService::create('Gatter');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1', [$gameId]);
    $s = st($g['token']);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free direction');
    $p = me($s);
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    $setGate = function (string $gate) use ($levelId, $x, $y) {
        $l = serverLevel($levelId);
        $l->fg[$l->idx($x, $y)] = F($gate);
        q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    };
    $turn = function (array $set) use ($g, $gameId, $s) {
        q('UPDATE players SET character_data = JSON_SET(character_data, "$.levelUps", 0, "$.speed", 10, "$.skills", CAST(? AS JSON), "$.strength", ?) WHERE token = ?',
            [json_encode($set['skills']), $set['strength'], $g['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    };
    $skills = me($s)['character']['skills'];

    // with paws: "needs human hands"
    $setGate('PORTCULIS2');
    $turn(['skills' => array_merge($skills, [Skills::id('PAWS')]), 'strength' => 50]);
    GameService::move($g['token'], $dir);
    $after = GameService::state($g['token'], 0, 0, -1, 0);
    ok(serverLevel($levelId)->getFg($x, $y) === F('PORTCULIS2') && in_array('MESSAGE_0799', array_column($after['events'], 'msg'), true), 'paws lifted it');

    // the strong lift it: the turn is over, the player has not moved
    $turn(['skills' => $skills, 'strength' => 50]);
    GameService::move($g['token'], $dir);
    $me = me(st($g['token']));
    ok(serverLevel($levelId)->getFg($x, $y) === F('PORTCULIS1'), 'not lifted');
    ok([$me['x'], $me['y']] === [$p['x'], $p['y']], 'walked onto it');
    ok(st($g['token'])['turnPlayer'] === $s['me'], 'a single player always has the turn back');

    // through: it drops behind (on) the one who walked in
    $turn(['skills' => $skills, 'strength' => 50]);
    GameService::move($g['token'], $dir);
    $me = me(st($g['token']));
    ok([$me['x'], $me['y']] === [$x, $y] && serverLevel($levelId)->getFg($x, $y) === F('PORTCULIS2'), 'did not drop');
});

check('level modifiers: told on arrival; magical darkness, mana drain, no teleporting; a pit on a level of secret doors', function () {
    $g = GameService::create('Modifikator');
    GameService::createCharacter($g['token'], 2, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 1', [$gameId]);
    $s = st($g['token']);
    $l1 = serverLevel($s['level']['id']);
    q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$l1->exit['x'], $l1->exit['y'], $g['token']]);
    $last = (int)(end($s['events'])['id'] ?? 0);
    LevelMods::$force = [LevelMods::MAGICAL_DARKNESS, LevelMods::MANA_DRAIN, LevelMods::NO_TELEPORT];
    try {
        GameService::activate($g['token']);
    } finally {
        LevelMods::$force = null;
    }
    $s = GameService::state($g['token'], 0, 0, -1, $last);
    $me = me($s);
    ok($me['depth'] === 2 && $s['level']['mods'] === [1, 12, 14], 'mods not sent: ' . json_encode($s['level']['mods'] ?? null));
    $told = array_values(array_filter($s['events'], fn($e) => str_starts_with($e['msg'], 'MESSAGE_0377') || str_starts_with($e['msg'], 'MESSAGE_0809')));
    ok(count($told) === 2 && str_contains((string)$told[0]['arg'], 'fsi1'), 'not told: ' . json_encode(array_column($s['events'], 'msg')));
    $c = $me['character'];
    $light = $c;
    unset($light['darkness']);
    ok(!empty($c['darkness']) && (Character::vision($c) === max(20, intdiv(Character::vision($light), 2))), 'not darker');

    // mana drain: one point at the end of the turn; teleporting does nothing
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 2', [$gameId]);
    $c = array_merge($c, ['levelUps' => 0, 'mana' => 20, 'maxMana' => 20, 'circle' => 15, 'life' => 50, 'maxLife' => 50]);
    $c['spellsKnown']['TELEPORT'] = 100;
    $c['skills'][] = Skills::id('TIME_MAGIC');
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $g['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    $last = (int)(end($s['events'])['id'] ?? 0);
    GameService::cast($g['token'], 'TELEPORT', $me['x'] + 2, $me['y']);
    $s = GameService::state($g['token'], 0, 0, -1, $last);
    ok(me($s)['x'] === $me['x'] && me($s)['y'] === $me['y'] && str_contains(implode('|', array_column($s['events'], 'msg')), 'MESSAGE_0815'), 'teleported');
    GameService::skip($g['token']);
    ok(me(st($g['token']))['character']['mana'] === 19, 'mana: ' . me(st($g['token']))['character']['mana']);

    // a level of secret doors: the pit sends back to the entrance
    $l2 = serverLevel($s['level']['id']);
    $l2->mods = [LevelMods::SECRET_DOORS];
    $d = freeDir($s, $l2);
    [$tx, $ty] = [$me['x'] + NEIGHBOUR[$d][0], $me['y'] + NEIGHBOUR[$d][1]];
    $l2->setTile($tx, $ty, $l2->floorType, F('TRAPDOOR2'), 99, 99);
    q('UPDATE levels SET tiles = ?, meta = ?, version = version + 1 WHERE id = ?', [$l2->packTiles(), $l2->packMeta(), $s['level']['id']]);
    q('UPDATE players SET x = ?, y = ?, character_data = JSON_SET(character_data, "$.life", 99, "$.maxLife", 99) WHERE token = ?', [$me['x'], $me['y'], $g['token']]);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::move($g['token'], $d);
    $me2 = me(st($g['token']));
    ok($me2['depth'] === 2 && $me2['x'] === $l2->entrance['x'] && $me2['y'] === $l2->entrance['y'], 'not back at the entrance: ' . json_encode([$me2['depth'], $me2['x'], $me2['y']]));
});

check('giants: the great dragon covers 4x4 tiles; a blow at any part hits it; body hits do less', function () {
    $g = GameService::create('Drachentöter');
    GameService::createCharacter($g['token'], 4, []);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$g['token']])->fetchColumn();
    $load = new ReflectionMethod(GameService::class, 'loadLevel');
    $level = $load->invoke(null, $gameId, 12);                  // big enough
    [$mx, $my] = [3, 3];
    for ($x = $mx - 1; $x <= $mx + 5; $x++) for ($y = $my - 1; $y <= $my + 4; $y++) $level->setTile($x, $y, $level->floorType);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$level->packTiles(), $level->id]);
    q('DELETE FROM monsters WHERE game_id = ? AND depth = 12', [$gameId]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = 12', [$gameId]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, 12, ?, ?, ?, 9999, ?)',
        [$gameId, $mx, $my, 'monsters-bosses/greatdragon/', Monsters::STATUS_NORMAL]);
    $id = (int)db()->lastInsertId();

    $at = new ReflectionMethod(GameService::class, 'monsterAt');
    ok((int)$at->invoke(null, $gameId, 12, $mx + 3, $my + 3)['id'] === $id, 'not found on its far corner');
    ok($at->invoke(null, $gameId, 12, $mx + 4, $my) === null, 'found beside it');
    $monsters = (new ReflectionMethod(GameService::class, 'loadMonsters'))->invoke(null, $gameId, 12);
    ok(count($monsters) === 16 && $monsters[($mx + 2) . ',' . ($my + 1)]['id'] === $id, 'not 16 tiles: ' . count($monsters));

    // body hits do less: the same 40 damage on the main tile and two body tiles
    $me = ['id' => 0, 'name' => 'Hero', 'x' => 0, 'y' => 0, 'depth' => 12, 'character' => Character::build([])];
    $out = ['events' => [], 'hits' => []];
    $hp = $monsters["$mx,$my"]['hp'];
    Magic::damageTile($me, $level, $monsters, $mx + 1, $my, 40, 'TRUE', false, $out);
    Magic::damageTile($me, $level, $monsters, $mx + 2, $my, 40, 'TRUE', false, $out);
    ok($monsters["$mx,$my"]['hp'] === $hp - 40 - 20, 'body hits: ' . ($hp - $monsters["$mx,$my"]['hp']));

    // walking into its right side attacks it
    $c = me(st($g['token']))['character'];
    $c['attack'] = 20;
    $c['strength'] = 10;
    $c['life'] = $c['maxLife'] = 999;
    $c['speed'] = 5;
    $c['enchantments'] = [['spell' => 'TRUE_STRIKE', 'power' => 1, 'duration' => 99, 'source' => 0]];
    q('UPDATE players SET depth = 12, x = ?, y = ?, character_data = ? WHERE token = ?', [$mx + 4, $my + 1, json_encode($c), $g['token']]);
    GameService::move($g['token'], 4);
    $after = (int)q('SELECT hp FROM monsters WHERE id = ?', [$id])->fetchColumn();
    ok($after < 9999, 'the dragon was not hit');
    $me2 = me(st($g['token']));
    ok($me2['x'] === $mx + 4, 'walked into the dragon');
});

check('wands and tools: pickaxe, shovel, fishing rod, wand, cauldron, calligraphy set, rope', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $x = $p['x'] > 1 ? $p['x'] - 1 : $p['x'] + 1;      // the tile next to me
    $y = $p['y'];
    $depth = (int)$p['depth'];
    $events = function () use ($gameId): array {
        static $seen = 0;
        $new = q('SELECT id, msg FROM events WHERE game_id = ? AND id > ? ORDER BY id', [$gameId, $seen])->fetchAll();
        if ($new) $seen = (int)end($new)['id'];
        return array_column($new, 'msg');
    };
    $events();
    $setup = function (array $inventory, array $skills = []) use ($a, $s, $gameId, $p) {
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['life'] = 50;
        $c['maxLife'] = 99;
        $c['speed'] = 5;
        $c['luck'] = 99;
        $c['inventory'] = $inventory;
        $c['skills'] = array_values(array_unique([...$c['skills'], ...array_map(fn($k) => Skills::id($k), $skills)]));
        q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    };
    $tile = function (int $bg, int $fg = 0, int $a1 = 0) use ($levelId, $x, $y, $gameId, $depth) {
        $l = serverLevel($levelId);
        $l->setTile($x, $y, $bg, $fg, $a1);
        q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $levelId]);
        q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $depth, $x, $y]);
        q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $depth, $x, $y]);
    };
    $floor = serverLevel($levelId)->floorType;

    // pickaxe: the boulder is gone, it leaves stones (or steel balls, an emerald); the pickaxe wears
    $setup([Items::spawn(Items::id('SPITZHACKE'))]);
    $tile($floor, F('ROCK'));
    $use = (array)me(st($a['token']))['itemUse'];
    ok(($use[0]['target'] ?? null) === 'tool', 'the pickaxe needs no target: ' . json_encode($use));
    GameService::useItem($a['token'], 0, $x, $y);
    ok(serverLevel($levelId)->getFg($x, $y) === 0, 'the boulder is still there');
    ok((bool)q('SELECT 1 FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $depth, $x, $y])->fetchColumn(), 'no stones');
    $dur = me(st($a['token']))['character']['inventory'][0]['durability'];
    ok($dur >= 90 && $dur <= 99, 'the pickaxe did not wear: ' . $dur);
    // not on an empty tile, and not with paws
    $setup([Items::spawn(Items::id('SPITZHACKE'))]);
    $events();
    GameService::useItem($a['token'], 0, $x, $y);
    ok(in_array('MESSAGE_0233', $events(), true), 'the pickaxe worked on an empty tile');
    $setup([Items::spawn(Items::id('SPITZHACKE'))], ['SPELUNKER']);
    $tile($floor, F('ROCK'));
    GameService::useItem($a['token'], 0, $x, $y);
    ok(me(st($a['token']))['character']['inventory'][0]['durability'] === 100, 'a spelunker wore the pickaxe');

    // shovel: a found treasure is dug up, the chest appears; nothing elsewhere
    $setup([Items::spawn(Items::id('SCHAUFEL'))]);
    $tile($floor, F('HIDDEN_TREASURE2'), F('CHEST'));
    GameService::useItem($a['token'], 0, $x, $y);
    ok(serverLevel($levelId)->getFg($x, $y) === F('CHEST'), 'nothing dug up');
    ok(in_array('MESSAGE_0248', $events(), true), 'no dig message');
    // stepping on a found treasure does not dig it up any more (no interaction in the original)
    $tile($floor, F('HIDDEN_TREASURE2'), F('CHEST'));

    // fishing rod: once per water tile; with a lot of luck a catch every time
    $setup([Items::spawn(Items::id('ANGEL'))]);
    $tile(F('WATER'));
    GameService::useItem($a['token'], 0, $x, $y);
    $inv = me(st($a['token']))['character']['inventory'];
    ok(count($inv) === 2 && in_array(Items::get($inv[1]['id'])['key'], ['FISCH', 'STIEFEL1'], true), 'nothing caught: ' . json_encode($inv));
    ok(in_array('MESSAGE_0496', $events(), true), 'no catch message');
    $setup([Items::spawn(Items::id('ANGEL'))]);
    GameService::useItem($a['token'], 0, $x, $y);
    ok(in_array('MESSAGE_0494', $events(), true) && count(me(st($a['token']))['character']['inventory']) === 1, 'fished twice');
    $tile($floor);
    $setup([Items::spawn(Items::id('ANGEL'))]);
    GameService::useItem($a['token'], 0, $x, $y);
    ok(in_array('MESSAGE_0497', $events(), true), 'fished on dry land');

    // a wand of healing: the spell without mana; it may break (20 / 10 / 5 % by power)
    $wand = ['power' => 3] + Items::spawn(Items::id('ZAUBERSTAB_WEISS'));
    $setup([$wand]);
    $use = (array)me(st($a['token']))['itemUse'];
    ok(($use[0]['ready'] ?? false) === true, 'the wand of healing cannot be used: ' . json_encode($use));
    $mana = me(st($a['token']))['character']['mana'];
    GameService::useItem($a['token'], 0);
    $c = me(st($a['token']))['character'];
    ok($c['life'] > 50, 'the wand did not heal');
    ok($c['mana'] === $mana, 'the wand cost mana');
    ok(count($c['inventory']) === 1 || in_array('MESSAGE_0034', $events(), true), 'the wand vanished without breaking');
    // no magic items
    $setup([$wand], ['NO_MAGIC_ITEMS']);
    $events();
    GameService::useItem($a['token'], 0);
    ok(in_array('MESSAGE_0801', $events(), true) && me(st($a['token']))['character']['life'] === 50, 'a wand without magic items');
    $c = me(st($a['token']))['character'];
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('NO_MAGIC_ITEMS'), Skills::id('SPELUNKER')]));
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);

    // the cauldron: one potion per level, no turn
    $setup([Items::spawn(Items::id('KESSEL'))]);
    GameService::useItem($a['token'], 0);
    $inv = me(st($a['token']))['character']['inventory'];
    ok(count($inv) === 2 && Items::get($inv[1]['id'])['type'] === 'POTION', 'no potion from the cauldron');
    ok((int)q('SELECT turn_player FROM games WHERE id = ?', [$gameId])->fetchColumn() === $s['me'], 'the cauldron cost a turn');
    ok(((array)me(st($a['token']))['itemUse'])[0]['charges'] === 0, 'the cauldron still has a charge');
    GameService::useItem($a['token'], 0);
    ok(count(me(st($a['token']))['character']['inventory']) === 2 && in_array('MESSAGE_0049', $events(), true), 'two potions on one level');

    // the calligraphy set: a scroll copied, one charge less
    $scroll = Items::spawn(Items::id('SCHRIFTROLLE'));
    $setup([Items::spawn(Items::id('KALLIGRAFIE_SET')), $scroll]);
    GameService::useItem($a['token'], 0, null, null, 1);
    $inv = me(st($a['token']))['character']['inventory'];
    ok($inv[1]['amount'] === 2 && $inv[0]['status'] === 2, 'no copy: ' . json_encode($inv));
    GameService::useItem($a['token'], 0, null, null, 0);
    ok(in_array('MESSAGE_0876', $events(), true), 'copied the calligraphy set');

    // the rope: only on a shaft
    $setup([Items::spawn(Items::id('SEIL'))]);
    GameService::useItem($a['token'], 0);
    ok(in_array('MESSAGE_1097', $events(), true) && me(st($a['token']))['depth'] === $depth, 'climbed down without a shaft');
    $tile($floor);
});

check('mine shafts: down with a rope (used up; the magic rope stays), with climbing, with feather fall', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $depth = (int)$p['depth'];
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType, F('SHAFT'));
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $levelId]);
    $down = function (array $inventory, array $skills, callable $act) use ($a, $s, $gameId, $p, $depth): array {
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['life'] = $c['maxLife'] = 99;
        $c['mana'] = $c['maxMana'] = 50;
        $c['speed'] = 5;
        $c['inventory'] = $inventory;
        $c['skills'] = array_values(array_unique([...$c['skills'], ...array_map(fn($k) => Skills::id($k), $skills)]));
        $c['learned']['FEATHERFALL'] = 'SCROLL';
        $c['levelUps'] = 0;                                  // the level up of the first arrival below
        q('UPDATE players SET depth = ?, x = ?, y = ?, character_data = ? WHERE token = ?', [$depth, $p['x'], $p['y'], json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        $act();
        return me(st($a['token']));
    };
    $me = $down([Items::spawn(Items::id('SEIL'))], [], fn() => GameService::useItem($a['token'], 0));
    $ropes = fn(array $me, string $key) => count(array_filter($me['character']['inventory'], fn($i) => $i['id'] === Items::id($key)));
    ok($me['depth'] === $depth + 1 && $ropes($me, 'SEIL') === 0, 'the rope: ' . $me['depth'] . ' ' . json_encode($me['character']['inventory']));
    $me = $down([Items::spawn(Items::id('SEIL_MAGISCH'))], [], fn() => GameService::useItem($a['token'], 0));
    ok($me['depth'] === $depth + 1 && $ropes($me, 'SEIL_MAGISCH') === 1, 'the magic rope');
    $me = $down([], ['KLETTERN'], fn() => GameService::skill($a['token'], 'KLETTERN', null, null));
    ok($me['depth'] === $depth + 1, 'climbing');
    $ok = false;
    for ($try = 0; $try < 10 && !$ok; $try++) {
        $me = $down([], [], fn() => GameService::cast($a['token'], 'FEATHERFALL', null, null));
        $ok = $me['depth'] === $depth + 1;
    }
    ok($ok, 'feather fall did not lead down');
    $c = me(st($a['token']))['character'];
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('KLETTERN')]));
    q('UPDATE players SET depth = ?, x = ?, y = ?, character_data = ? WHERE token = ?', [$depth, $p['x'], $p['y'], json_encode($c), $a['token']]);
    $l = serverLevel($levelId);
    $l->setTile($p['x'], $p['y'], $l->floorType);
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $levelId]);
});

check('throwing: a dagger thrown at a goblin leaves the backpack and lies there afterwards', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 999;
    $c['levelUps'] = 0;
    $c['speed'] = 5;
    $c['inventory'] = [Items::spawn(Items::id('DAGGER')), ['equipped' => true] + Items::spawn(Items::id('LAMPE1'))];
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    $s = st($a['token']);
    ok(me($s)['throwable'] === [0], 'throwable: ' . json_encode(me($s)['throwable'] ?? null));
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $x = $p['x'] + NEIGHBOUR[$dir][0];
    $y = $p['y'] + NEIGHBOUR[$dir][1];
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    q('DELETE FROM floor_items WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, skilldrop) VALUES (?, ?, ?, ?, ?, 9999, 0, 0)',
        [$gameId, $p['depth'], $x, $y, 'monsters/goblin/']);
    q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
    GameService::throwItem($a['token'], 0, $x, $y);
    $me = me(st($a['token']));
    ok(count($me['character']['inventory']) === 1, 'the dagger is still in the backpack');
    $lying = q('SELECT x, y, item FROM floor_items WHERE game_id = ? AND depth = ? AND ABS(x - ?) + ABS(y - ?) <= 1', [$gameId, $p['depth'], $x, $y])->fetchAll();
    ok((bool)array_filter($lying, fn($r) => json_decode($r['item'], true)['id'] === Items::id('DAGGER')), 'no dagger on the floor');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y]);
});

check('score and high scores: points for levels, kills, traps; dying puts the character on the list, a better run replaces it', function () use (&$a) {
    // ScoreEvent and PlayerGetHighScore
    $c = ['score' => []];
    Score::event($c, 'NEW_LEVEL');
    Score::event($c, 'NEW_LEVEL');
    for ($i = 0; $i < 30; $i++) Score::event($c, 'MONSTER_KILL');
    Score::event($c, 'ROOM_EXPLORED');
    ok($c['score']['level'] == 20 && abs($c['score']['combat'] - 6) < 0.001 && $c['stats']['monstersKilled'] === 30 && $c['stats']['levelsExplored'] === 2, json_encode($c));
    $b = Score::breakdown($c, 5000, 2);
    ok($b === ['level' => 20, 'gold' => 20, 'combat' => 6, 'adventure' => 1, 'staff' => 200, 'total' => 247], json_encode($b));

    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    ok(($p['character']['points']['level'] ?? 0) >= 10, 'no level points: ' . json_encode($p['character']['points'] ?? null));
    q('DELETE FROM highscores');
    $die = function (array $score, int $gold) use ($a) {
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['life'] = 0;
        $c['score'] = $score;
        $c['started'] = '2026-12-01 10:00:00';
        $c['enchantments'] = [];
        $c['inventory'] = array_values(array_filter($c['inventory'], fn($i) => Items::get($i['id'])['key'] !== 'HERZ1'));
        q('UPDATE players SET gold = ?, character_data = ? WHERE token = ?', [$gold, json_encode($c), $a['token']]);
        $m = new ReflectionMethod(GameService::class, 'player');
        $me = $m->invoke(null, $a['token'], false, false);
        $check = new ReflectionMethod(GameService::class, 'checkDeath');
        $check->invokeArgs(null, [&$me, (int)$me['game_id']]);
        ok(!empty($me['character']['dead']), 'did not die');
    };
    $die(['level' => 30, 'combat' => 12.4, 'adventure' => 3], 1000);
    $list = GameService::highscores();
    ok(count($list) === 1 && $list[0]['score'] === 30 + 20 + 12 + 3 && $list[0]['name'] === 'Alice', json_encode($list));
    // the same run again with fewer points: the entry stays; with more it is replaced
    $die(['level' => 10], 0);
    ok(GameService::highscores()[0]['score'] === 65, 'a worse score replaced the entry');
    $die(['level' => 40, 'combat' => 50], 0);
    $list = GameService::highscores();
    ok(count($list) === 1 && $list[0]['score'] === 80, 'not replaced: ' . json_encode($list));
    $party = $list[0]['party'];
    ok(GameService::highscores($party)[0]['score'] === 80 && GameService::highscores($party + 1) === [], 'by the number of players');

    // back to life for the tests after this one
    $c = me(st($a['token']))['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'];
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
});

check('high scores: slain by a monster blow, the character goes onto the list (once)', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $l = serverLevel($s['level']['id']);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $p['depth']]);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, ?, ?, ?, ?, 99, ?)',
        [$gameId, $p['depth'], $p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1], 'monsters/goblin/', Monsters::STATUS_NORMAL]);
    q('DELETE FROM highscores');
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = 1;
    $c['enchantments'] = [];
    $c['curses'] = [];
    Curses::add($c, 'DER_ATHENE', 99);                      // hit 90 % of the time
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('DODGE'), Skills::id('TOUGHNESS')]));
    $c['inventory'] = [];
    $c['score'] = ['level' => 10];
    $c['started'] = '2026-12-10 08:00:00';
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    for ($i = 0; $i < 30 && empty(me(st($a['token']))['character']['dead']); $i++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        $c = me(st($a['token']))['character'];
        $c['life'] = 1;
        q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
        GameService::skip($a['token']);
    }
    ok(!empty(me(st($a['token']))['character']['dead']), 'the goblin did not kill Alice');
    $list = GameService::highscores();
    ok(count($list) === 1 && $list[0]['name'] === 'Alice', 'not on the list: ' . json_encode($list));
    q('DELETE FROM monsters WHERE game_id = ? AND depth = ?', [$gameId, $p['depth']]);
    $c = me(st($a['token']))['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'];
    $c['curses'] = [];
    unset($c['mourned']);
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
});

check('secret doors: found after a step next to them (perception x 10 - depth), not by the unobservant; points', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    $tx = $p['x'] + NEIGHBOUR[$dir][0];
    $ty = $p['y'] + NEIGHBOUR[$dir][1];
    $door = null;
    for ($k = 1; $k <= 4 && !$door; $k++) {
        [$dx, $dy] = [$tx + NEIGHBOUR[$k][0], $ty + NEIGHBOUR[$k][1]];
        if (($dx !== $p['x'] || $dy !== $p['y']) && $l->inBounds($dx, $dy)) $door = [$dx, $dy];
    }
    $try = function (array $skills) use ($a, $s, $gameId, $p, $levelId, $door) {
        $l = serverLevel($levelId);
        $l->setTile($door[0], $door[1], $l->floorType, F('SECRET_DOOR'), 0);
        q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $levelId]);
        $c = me(st($a['token']))['character'];
        $c['dead'] = false;
        $c['life'] = max(1, $c['life']);
        $c['speed'] = 5;
        $c['perception'] = 9;
        $c['score'] = ['level' => 10];
        $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('UNAUFMERKSAM')]));
        foreach ($skills as $k) $c['skills'][] = Skills::id($k);
        q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        GameService::move($a['token'], freeDir(st($a['token']), $l));
        return serverLevel($levelId)->getFg($door[0], $door[1]);
    };
    ok(me(st($a['token']))['combat']['findDoor'] >= 0, 'no find chance in the state');
    ok($try([]) === F('DOOR1'), 'the secret door was not found');
    ok((me(st($a['token']))['character']['score']['adventure'] ?? 0) > 0, 'no points for the door');
    ok($try(['UNAUFMERKSAM']) === F('SECRET_DOOR'), 'the unobservant found it');
    $l = serverLevel($levelId);
    $l->setTile($door[0], $door[1], $l->floorType);
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $levelId]);
    $c = me(st($a['token']))['character'];
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('UNAUFMERKSAM')]));
    q('UPDATE players SET x = ?, y = ?, character_data = ? WHERE token = ?', [$p['x'], $p['y'], json_encode($c), $a['token']]);
});

check('monster traits: an exploding lizard burns who stands around it when it dies; blobs multiply', function () use (&$a) {
    $s = st($a['token']);
    $gameId = (int)q('SELECT game_id FROM players WHERE token = ?', [$a['token']])->fetchColumn();
    $p = me($s);
    $levelId = $s['level']['id'];
    $l = serverLevel($levelId);
    $dir = freeDir($s, $l);
    ok($dir > 0, 'no free tile next to Alice');
    [$x, $y] = [$p['x'] + NEIGHBOUR[$dir][0], $p['y'] + NEIGHBOUR[$dir][1]];
    $second = null;                                   // next to the lizard, not next to Alice
    for ($n = 1; $n <= 8 && !$second; $n++) {
        [$sx, $sy] = [$x + NEIGHBOUR[$n][0], $y + NEIGHBOUR[$n][1]];
        if (abs($sx - $p['x']) + abs($sy - $p['y']) < 2 || !$l->inBounds($sx, $sy)) continue;
        $second = [$sx, $sy];
    }
    $clear = fn() => q('DELETE FROM monsters WHERE game_id = ? AND depth = ? AND x BETWEEN ? AND ? AND y BETWEEN ? AND ?',
        [$gameId, $p['depth'], $p['x'] - 4, $p['x'] + 4, $p['y'] - 4, $p['y'] + 4]);
    $clear();
    foreach ([[$x, $y, 'monsters/magmalizard/', 1], [$second[0], $second[1], 'monsters/goblin/', 999]] as [$tx, $ty, $kind, $hp]) {
        $l->setTile($tx, $ty, $l->floorType);
        q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [$gameId, $p['depth'], $tx, $ty, $kind, $hp, Monsters::STATUS_NORMAL]);
    }
    q('UPDATE levels SET tiles = ?, version = version + 1 WHERE id = ?', [$l->packTiles(), $levelId]);
    $c = $p['character'];
    $c['dead'] = false;
    $c['life'] = $c['maxLife'] = 999;
    $c['speed'] = 5;
    $c['curses'] = [];
    $c['enchantments'] = [];
    $c['sneaking'] = false;
    $c['attack'] = 30;
    $c['resistFire'] = 0;
    $c['skills'] = array_values(array_diff($c['skills'], [Skills::id('RUNDSCHLAG'), Skills::id('TOUGHNESS')]));
    $c['inventory'] = [['equipped' => true] + Items::spawn(Items::id('LONGSWORD'))];
    q('UPDATE players SET character_data = ? WHERE token = ?', [json_encode($c), $a['token']]);
    $seen = (int)q('SELECT MAX(id) FROM events WHERE game_id = ?', [$gameId])->fetchColumn();
    for ($i = 0; $i < 40 && q('SELECT 1 FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $x, $y])->fetchColumn(); $i++) {
        q('UPDATE games SET turn_player = ? WHERE id = ?', [$s['me'], $gameId]);
        q('UPDATE players SET x = ?, y = ? WHERE token = ?', [$p['x'], $p['y'], $a['token']]);
        GameService::move($a['token'], $dir);
    }
    $msgs = q('SELECT msg FROM events WHERE game_id = ? AND id > ?', [$gameId, $seen])->fetchAll(PDO::FETCH_COLUMN);
    ok(in_array('MESSAGE_ROD_Explosion', $msgs, true), 'no explosion: ' . json_encode(array_slice($msgs, -6)));
    ok(count(array_filter($msgs, fn($m) => str_starts_with($m, 'MESSAGE_DAMAGE_SUFFERED'))) >= 1, 'Alice was not burnt');
    $hp = q('SELECT hp FROM monsters WHERE game_id = ? AND depth = ? AND x = ? AND y = ?', [$gameId, $p['depth'], $second[0], $second[1]])->fetchColumn();
    ok($hp === false || (int)$hp < 999, 'the goblin was not burnt');
    $clear();

    // a blob next to Alice splits sooner or later, onto a free neighbour, without loot
    $l = serverLevel($levelId);
    q('INSERT INTO monsters (game_id, depth, x, y, kind, hp, status, fear) VALUES (?, ?, ?, ?, ?, 20, 0, 0)', [$gameId, $p['depth'], $x, $y, 'monsters/blob/']);
    $dup = new ReflectionMethod(GameService::class, 'duplicate');
    $count = fn() => (int)q('SELECT COUNT(*) FROM monsters WHERE game_id = ? AND depth = ? AND kind = ?', [$gameId, $p['depth'], 'monsters/blob/'])->fetchColumn();
    $start = $count();
    $me = ['x' => $p['x'], 'y' => $p['y']];
    for ($i = 0; $i < 300 && $count() === $start; $i++) $dup->invoke(null, $gameId, (int)$p['depth'], $l, $me);
    ok($count() === $start + 1, 'no clone');
    $clone = q('SELECT * FROM monsters WHERE game_id = ? AND depth = ? AND kind = ? ORDER BY id DESC LIMIT 1', [$gameId, $p['depth'], 'monsters/blob/'])->fetch();
    ok(abs($clone['x'] - $x) + abs($clone['y'] - $y) === 1 && (int)$clone['skilldrop'] === Monsters::LATE_SPAWN, json_encode($clone));
    ok(!((int)$clone['x'] === $p['x'] && (int)$clone['y'] === $p['y']), 'on Alice');
    // afraid: no clones
    q('UPDATE monsters SET fear = 5 WHERE game_id = ? AND kind = ?', [$gameId, 'monsters/blob/']);
    $n = $count();
    for ($i = 0; $i < 200; $i++) $dup->invoke(null, $gameId, (int)$p['depth'], $l, $me);
    ok($count() === $n, 'a frightened blob split');
    q('DELETE FROM monsters WHERE game_id = ? AND kind = ?', [$gameId, 'monsters/blob/']);
});

exit($fail ? 1 : 0);
