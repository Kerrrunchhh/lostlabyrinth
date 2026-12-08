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
function serverLevel(int $levelId): Level
{
    $row = q('SELECT * FROM levels WHERE id = ?', [$levelId])->fetch();
    $l = new Level((int)$row['size'], (int)$row['depth'], (int)$row['floor_type'], (int)$row['wall_type']);
    $l->unpackTiles($row['tiles']);
    $l->entrance = ['x' => (int)$row['entrance_x'], 'y' => (int)$row['entrance_y']];
    $l->exit = ['x' => (int)$row['exit_x'], 'y' => (int)$row['exit_y']];
    return $l;
}

$a = $b = null;

check('create + join', function () use (&$a, &$b) {
    $a = GameService::create('Alice');
    ok(strlen($a['code']) === 6 && strlen($a['token']) === 32, 'bad code/token');
    $b = GameService::join(strtolower($a['code']), 'Bob');
    ok($b['code'] === $a['code'], 'joined other game');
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
    expectError(fn() => GameService::createCharacter($a['token'], 4, []), 'existiert schon');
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

check('turn order: Bob cannot move first, Alice then Bob', function () use (&$a, &$b) {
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
    GameService::move($a['token'], $dir);
    $s2 = st($a['token']);
    ok(me($s2)['x'] !== me($s)['x'] || me($s2)['y'] !== me($s)['y'], 'Alice did not move');
    ok($s2['turnPlayer'] !== $s2['me'], 'turn did not pass to Bob');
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
        if ($l->inBounds($x, $y) && !($alice['x'] === $x && $alice['y'] === $y)) break;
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

    // unlock it: bumping opens it and ends the turn
    $l->setTile($x, $y, $l->floorType, F('DOOR2'), 2);
    q('UPDATE levels SET tiles = ? WHERE id = ?', [$l->packTiles(), $levelId]);
    GameService::move($b['token'], $dir);
    ok(serverLevel($levelId)->getFg($x, $y) === F('OPEN_DOOR'), 'door not opened in DB');
    ok(st($b['token'])['turnPlayer'] !== me(st($b['token']))['id'], 'opening did not end the turn');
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
    ok(in_array('MESSAGE_hit', $msgs, true) || in_array('MESSAGE_0016+ (+MESSAGE_0615+#+%)', $msgs, true), 'no hit/miss message: ' . implode(' | ', $msgs));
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

    // new character: back on level 1 at the entrance, alive, no gold
    GameService::createCharacter($a['token'], 11, []);
    $me = me(st($a['token']));
    ok(!$me['dead'] && $me['depth'] === 1 && $me['gold'] === 0 && $me['life'] === 12, 'new character wrong: ' . json_encode($me));
});

exit($fail ? 1 : 0);
