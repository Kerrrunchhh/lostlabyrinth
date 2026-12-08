<?php
// Run: php web/server/tests/combat_test.php   (no database needed)

require_once __DIR__ . '/../lib/combat.php';
require_once __DIR__ . '/../lib/labyrinth.php';

$fail = 0;
function check(string $name, callable $fn): void
{
    global $fail;
    try {
        $fn();
        echo "PASS $name\n";
    } catch (Throwable $e) {
        $fail++;
        echo "FAIL $name: {$e->getMessage()}\n";
    }
}
function ok(bool $c, string $msg): void
{
    if (!$c) throw new RuntimeException($msg);
}
$S = fn(string ...$keys): array => array_map(fn($k) => Skills::id($k), $keys);
$goblin = fn(int $status = Monsters::STATUS_NORMAL): array =>
    ['kind' => 'monsters/goblin/', 'x' => 5, 'y' => 5, 'hp' => 2, 'status' => $status, 'skilldrop' => 0];

check('monster data: goblin as in monsterdata.txt', function () {
    $g = Monsters::get('monsters/goblin/');
    ok($g['life'] === 2 && $g['attack'] === 2 && $g['damage'] === 2 && $g['defense'] === 1 && $g['armor'] === 0, json_encode($g));
    ok($g['type'] === 'HUMAN' && $g['subtype'] === 'GOBLINOID', 'type');
    ok(count(Monsters::$land) > 200, 'land monsters: ' . count(Monsters::$land));
});

check('random monsters respect the dungeon level', function () {
    rng_seed(7);
    for ($i = 0; $i < 500; $i++) {
        $d = rnd(20, 1);
        $m = Monsters::random($d);
        ok($m !== null && $m['minlevel'] <= $d, "depth $d got {$m['hash']}");
        ok(!Monsters::hasType($m, 'WATER') && !Monsters::hasTrait($m, 'NO_SPAWN'), $m['hash']);
    }
});

check('starting weapons', function () use ($S) {
    $weapon = fn(array $skills) => array_column(Inventory::weapons(Character::build($skills)), 'name');
    ok($weapon([]) === ['ITEM_Dagger'], 'dagger by default');
    ok($weapon($S('ARM')) === [], 'poverty: no dagger');
    ok($weapon($S('WAFFENLOSER_KAMPF')) === [], 'martial arts: dagger stays in the pack');
    ok($weapon($S('SCHWERTKAMPF')) === ['ITEM_Longsword'], 'swordfighting: ' . json_encode($weapon($S('SCHWERTKAMPF'))));
    ok($weapon($S('VETERAN')) === ['ITEM_Morning_Star_(1H)'], 'veteran');
});

check('attack, damage and critical values (attributes.pbi)', function () use ($S) {
    $c = Character::build([]);                       // attack 1, str 1, dex 1, luck 1, dagger
    ok(Combat::meleeAttack($c) === 50, 'attack ' . Combat::meleeAttack($c));
    ok(Combat::damageRange($c) === [2, 5], 'damage ' . json_encode(Combat::damageRange($c)));
    ok(Combat::criticalChance($c) === 7, 'crit');   // 5 + 1 + 1
    ok(Combat::dodge($c, true) === 10, 'dodge');

    $sword = Character::build($S('SCHWERTKAMPF', 'STRENGTH')); // str 4, longsword (+1 att, 4 dmg), +2 skill bonus
    ok(Combat::meleeAttack($sword) === 60, 'sword attack');
    ok(Combat::damageRange($sword) === [10, 16], 'sword damage ' . json_encode(Combat::damageRange($sword)));

    $fist = Character::build($S('ARM'));             // no weapon: halved
    ok(Combat::damageRange($fist) === [0, 2], 'fist ' . json_encode(Combat::damageRange($fist)));
});

check('player vs goblin: hits, misses, kills, lore', function () {
    rng_seed(42);
    $hits = $kills = $misses = 0;
    for ($i = 0; $i < 2000; $i++) {
        $c = Character::build([]);
        $c['misses'] = 0;
        $mon = ['kind' => 'monsters/goblin/', 'x' => 5, 'y' => 5, 'hp' => 2, 'status' => 0, 'skilldrop' => 0];
        $r = Combat::playerAttack($c, 'Alice', $mon, 1);
        if ($c['misses'] === 1) { $misses++; ok($mon['hp'] === 2 && !$r['killed'], 'miss must not hurt'); continue; }
        $hits++;
        if ($r['killed']) $kills++;
        else ok($mon['status'] === Monsters::STATUS_ALERT, 'hit monster becomes alert');
    }
    // attack 50 - defense 10 = 40 %: roll 1..100 < 40 -> 39 %
    ok(abs($hits / 2000 - 0.39) < 0.04, "hit rate " . $hits / 2000);
    ok($kills > $hits * 0.5, "kills $kills of $hits hits");
    $c = Character::build([]);
    ok($c['lore']['GOBLINOID'] === 0, 'lore starts at 0');
});

check('sleeping monsters have no defence and do not attack', function () {
    rng_seed(3);
    $c = Character::build([]);
    for ($i = 0; $i < 50; $i++) ok(Combat::monsterAttack($c, 'Alice', [
        'kind' => 'monsters/goblin/', 'status' => Monsters::STATUS_ASLEEP,
    ]) === [], 'asleep attacked');
    ok($c['life'] === $c['maxLife'], 'life');
});

check('monster attacks hurt and kill', function () {
    rng_seed(5);
    $c = Character::build([]);
    $msgs = [];
    for ($i = 0; $i < 200 && !$c['dead']; $i++) {
        foreach (Combat::monsterAttack($c, 'Alice', ['kind' => 'monsters/goblin/', 'status' => 0]) as $e) $msgs[$e[0]] = true;
    }
    ok($c['dead'] && $c['life'] === 0, 'not dead after 200 goblin attacks');
    ok(isset($msgs['MESSAGE_0083']) && isset($msgs['MESSAGE_0291']), 'messages ' . implode(',', array_keys($msgs)));
});

check('invulnerable monsters need a ghost hunter', function () use ($S) {
    $ghost = null;
    foreach (Monsters::$byHash as $m) if (Monsters::hasTrait($m, 'INVULNERABLE')) { $ghost = $m; break; }
    $mon = ['kind' => $ghost['hash'], 'x' => 1, 'y' => 1, 'hp' => $ghost['life'], 'status' => 0, 'skilldrop' => 0];
    $c = Character::build([]);
    $r = Combat::playerAttack($c, 'Alice', $mon, 1);
    ok($r['events'][0][0] === 'MESSAGE_0736' && $mon['hp'] === $ghost['life'], 'hurt without ghost hunter');
});

check('labyrinth gets monsters, away from the entrance, on free tiles', function () {
    for ($d = 1; $d <= 30; $d += 3) {
        $level = generate_labyrinth($d, 1000 + $d);
        ok(count($level->monsters) >= intdiv($level->size ** 2, 12) / 2, "depth $d: only " . count($level->monsters));
        $seen = [];
        foreach ($level->monsters as $m) {
            ok(!$level->isImpassable($m['x'], $m['y']), 'monster in wall');
            ok(abs($m['x'] - $level->entrance['x']) + abs($m['y'] - $level->entrance['y']) > 4, 'too close to entrance');
            ok(!isset($seen[$m['x'] . ',' . $m['y']]), 'two monsters on one tile');
            $seen[$m['x'] . ',' . $m['y']] = true;
            ok(Monsters::get($m['kind'])['minlevel'] <= $d, 'too strong');
        }
    }
});

exit($fail ? 1 : 0);
