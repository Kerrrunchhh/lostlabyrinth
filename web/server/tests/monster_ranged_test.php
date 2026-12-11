<?php
// Run: php web/server/tests/monster_ranged_test.php   (no database needed)

require_once __DIR__ . '/../lib/labyrinth.php';
require_once __DIR__ . '/../lib/monster_ranged.php';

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

/** A hero at (6, 6) on an open 14x14 level; plenty of life so nothing dies by accident */
function hero(): array
{
    $c = Character::build([]);
    $c['life'] = $c['maxLife'] = 500;
    $c['enchantments'] = [];
    return ['id' => 1, 'name' => 'Hero', 'x' => 6, 'y' => 6, 'depth' => 1, 'character' => $c];
}
function hall(): Level
{
    $level = new Level(14, 1);
    for ($x = 0; $x <= 14; $x++) for ($y = 0; $y <= 14; $y++) {
        $level->setTile($x, $y, $x === 0 || $y === 0 || $x === 14 || $y === 14 ? F('WALL') : F('EMPTY'));
    }
    $level->entrance = ['x' => 1, 'y' => 1];
    return $level;
}
function mon(string $kind, int $x, int $y, ?int $hp = null): array
{
    return ['id' => $x * 100 + $y, 'kind' => $kind, 'x' => $x, 'y' => $y, 'hp' => $hp ?? Monsters::get($kind)['life'],
            'status' => Monsters::STATUS_NORMAL, 'skilldrop' => 0, 'duration' => 0, 'fear' => 0];
}
$label = fn(array $item) => Items::get($item['id'])['key'];
$msgs = fn(array $events) => array_column($events, 0);

check('who shoots: in a straight line, within range, not behind walls, not asleep or afraid', function () {
    $level = hall();
    $me = hero();
    $mons = ['10,6' => mon('monsters/efreet/', 10, 6), '6,12' => mon('monsters/brigand/', 6, 12),
             '9,9' => mon('monsters/efreet/', 9, 9), '6,3' => mon('monsters/darkwolf/', 6, 3), '6,2' => mon('monsters/darkwolf/', 6, 2)];
    $q = MonsterRanged::attackers($me, $level, $mons);
    ok(in_array('10,6', $q, true) && in_array('6,3', $q, true), 'in reach: ' . json_encode($q));
    ok(!in_array('6,12', $q, true), 'brigand range 5, 6 tiles away');
    ok(!in_array('9,9', $q, true), 'diagonal');
    ok(!in_array('6,2', $q, true), 'wolf range 3, 4 tiles away');
    $level->setTile(8, 6, F('WALL'));
    $mons['6,3']['status'] = Monsters::STATUS_ASLEEP;
    $q = MonsterRanged::attackers($me, $level, $mons);
    ok(!in_array('10,6', $q, true) && !in_array('6,3', $q, true), 'wall and sleep: ' . json_encode($q));
});

check('fire breath burns, fire resistance helps, dodging avoids it', function () use ($label, $msgs) {
    rng_seed(1);
    $level = hall();
    $me = hero();
    $mons = ['10,6' => mon('monsters/efreet/', 10, 6)];
    $e = MonsterRanged::attack($me, '10,6', $level, $mons, $label);
    ok($msgs($e)[0] === 'MESSAGE_0313' && $me['character']['life'] < 500, json_encode($e));
    ok(str_contains($e[0][1], '"shot"'), 'a projectile flies');
    $me['character']['resistFire'] = 100;
    $life = $me['character']['life'];
    MonsterRanged::attack($me, '10,6', $level, $mons, $label);
    ok($me['character']['life'] === $life, 'immune to fire');
});

check('arrows: ward against missiles stops them', function () use ($label, $msgs) {
    rng_seed(2);
    $level = hall();
    $me = hero();
    $mons = ['6,10' => mon('monsters/brigand/', 6, 10)];
    $hit = false;
    for ($i = 0; $i < 20 && !$hit; $i++) {
        MonsterRanged::attack($me, '6,10', $level, $mons, $label);
        $hit = $me['character']['life'] < 500;
    }
    ok($hit, 'the brigand never hit in 20 shots');
    Magic::itemSpell($me['character'], 'WARD_AGAINST_MISSILES', 5);
    $e = MonsterRanged::attack($me, '6,10', $level, $mons, $label);
    ok(in_array('MESSAGE_0025', $msgs($e), true), json_encode($e));
});

check('charge: the monster runs up and strikes, unless something is in the way', function () use ($label) {
    rng_seed(3);
    $level = hall();
    $me = hero();
    $mons = ['6,3' => mon('monsters/darkwolf/', 6, 3)];
    MonsterRanged::attack($me, '6,3', $level, $mons, $label);
    ok(isset($mons['6,5']) && !isset($mons['6,3']), 'moved next to the hero: ' . json_encode(array_keys($mons)));
    $mons = ['6,3' => mon('monsters/darkwolf/', 6, 3), '6,4' => mon('monsters/efreet/', 6, 4)];
    ok(MonsterRanged::attack($me, '6,3', $level, $mons, $label) === [] && isset($mons['6,3']), 'blocked');
});

check('petrifying gaze kills, unless luck or the protection saves', function () use ($label, $msgs) {
    rng_seed(4);
    $level = hall();
    $me = hero();
    $me['character']['luck'] = 0;
    $mons = ['10,6' => mon('monsters-extended/basilisk/', 10, 6)];
    $e = MonsterRanged::attack($me, '10,6', $level, $mons, $label);
    ok(!empty($me['character']['dead']) && in_array('MESSAGE_0318', $msgs($e), true), json_encode($e));
    ok(($me['character']['petrified'] ?? 0) >= 1, 'a statue keeps the life it had (for stone to flesh)');
    $me = hero();
    ok(Magic::itemSpell($me['character'], 'PROTECTION_PETRIFY', 1), 'protection from petrification');
    $e = MonsterRanged::attack($me, '10,6', $level, $mons, $label);
    ok(empty($me['character']['dead']) && $msgs($e) === ['MESSAGE_0266'], json_encode($e));
});

check('drain life heals the monster; healing heals a hurt friend', function () use ($label) {
    rng_seed(5);
    $level = hall();
    $me = hero();
    $life = Monsters::get('monsters/bloodshadow/')['life'];
    $mons = ['9,6' => mon('monsters/bloodshadow/', 9, 6, 1)];
    MonsterRanged::attack($me, '9,6', $level, $mons, $label);
    ok($mons['9,6']['hp'] === 1 + (500 - $me['character']['life']) && $me['character']['life'] < 500, 'drained ' . $mons['9,6']['hp']);

    $mons = ['6,10' => mon('monsters-extended/evilpriest/', 6, 10), '6,8' => mon('monsters/brigand/', 6, 8, 1)];
    MonsterRanged::attack($me, '6,10', $level, $mons, $label);
    ok($mons['6,8']['hp'] === 1, 'only along its row (sic)');
    $mons = ['10,6' => mon('monsters-extended/evilpriest/', 10, 6), '8,6' => mon('monsters/brigand/', 8, 6, 1)];
    MonsterRanged::attack($me, '10,6', $level, $mons, $label);
    ok($mons['8,6']['hp'] > 1, 'the brigand was healed');
});

check('conjurer: teleport, dispel or a summoned monster', function () use ($label) {
    rng_seed(6);
    $level = hall();
    $seen = [];
    for ($i = 0; $i < 40 && count($seen) < 3; $i++) {
        $me = hero();
        $me['character']['enchantments'] = [['spell' => 'SHIELD', 'power' => 5, 'duration' => 10, 'source' => 0]];
        $mons = ['10,6' => mon('monsters-extended/conjurer/', 10, 6)];
        MonsterRanged::attack($me, '10,6', $level, $mons, $label);
        if (!empty($me['teleported'])) $seen['teleport'] = $me['x'] === 1 && $me['y'] === 1;
        if (!$me['character']['enchantments']) $seen['dispel'] = true;
        if (count($mons) === 2) $seen['summon'] = !isset(array_values(array_filter($mons, fn($m) => $m['x'] !== 10))[0]['id']);
    }
    ok(($seen['teleport'] ?? false) && ($seen['dispel'] ?? false) && ($seen['summon'] ?? false), json_encode($seen));
});

check('theft takes an item from the backpack', function () use ($label, $msgs) {
    rng_seed(7);
    $level = hall();
    $stolen = false;
    for ($i = 0; $i < 60 && !$stolen; $i++) {
        $me = hero();
        $me['character']['perception'] = 0;
        $me['character']['inventory'] = [Items::spawn(Items::id('APFEL'))];
        $mons = ['6,9' => mon('monsters-extended/greatkobold/', 6, 9)];
        $e = MonsterRanged::attack($me, '6,9', $level, $mons, $label);
        $stolen = in_array('MESSAGE_0871+#', $msgs($e), true);
        if ($stolen) ok(!$me['character']['inventory'], 'apple gone');
    }
    ok($stolen, 'never stolen');
});

echo $fail ? "\n$fail FAILED\n" : "\nall passed\n";
exit($fail ? 1 : 0);
