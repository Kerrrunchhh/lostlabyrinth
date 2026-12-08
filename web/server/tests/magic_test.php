<?php
// Run: php web/server/tests/magic_test.php   (no database needed)

require_once __DIR__ . '/../lib/labyrinth.php';
require_once __DIR__ . '/../lib/character.php';
require_once __DIR__ . '/../lib/magic.php';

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

/** A character standing at (5, 5) on an open 12x12 level */
function mage(array $skills): array
{
    $c = Character::build($skills);
    $c['spellsKnown'] = Magic::initialKnown($c);
    return ['name' => 'Merlin', 'x' => 5, 'y' => 5, 'depth' => 1, 'character' => $c];
}
function room(): Level
{
    $level = new Level(12, 1);
    for ($x = 0; $x <= 12; $x++) for ($y = 0; $y <= 12; $y++) {
        $level->setTile($x, $y, $x === 0 || $y === 0 || $x === 12 || $y === 12 ? F('WALL') : F('EMPTY'));
    }
    return $level;
}
$goblin = fn(int $x, int $y, int $hp = 50): array =>
    ['id' => 1, 'kind' => 'monsters/goblin/', 'x' => $x, 'y' => $y, 'hp' => $hp, 'status' => Monsters::STATUS_NORMAL, 'skilldrop' => 0];

check('spell data: 247 spells, the basic school as in init_spells.pbi', function () {
    ok(count(Magic::all()) === 247, 'count ' . count(Magic::all()));
    $m = Magic::spell('MOONLIGHT');
    ok($m['school'] === 'BASIC' && $m['level'] === 1 && $m['cost'] === 1 && $m['duration'] === 5 && $m['light'] === 1, json_encode($m));
    ok(Magic::spell('HEAL')['maxCast'] === 3, 'heal 3 times per level');
});

check('who can cast what: circle and schools', function () use ($S) {
    $c = mage([])['character'];                       // circle 1, basic magic only
    ok(Magic::canCast($c, 'MOONLIGHT') && !Magic::canCast($c, 'HEAL'), 'circle 1');
    ok(!Magic::canCast($c, 'SPARK'), 'no fire magic');
    $c['circle'] = 3;
    ok(Magic::canCast($c, 'HEAL'), 'circle 3');
    $e = mage($S('ELEMENTARMAGIE'))['character'];
    ok(Magic::canCast($e, 'SPARK') && Magic::canCast($e, 'HELPFUL_WINDS') && !Magic::canCast($e, 'STARLIGHT'), 'elementary magic');
    $n = mage($S('KEINE_BASISMAGIE', 'FEUERMAGIE'))['character'];
    ok(!Magic::canCast($n, 'MOONLIGHT') && Magic::canCast($n, 'SPARK'), 'no basic magic');
});

check('cast chance: 50 % to start, sorcery, native magic', function () use ($S) {
    $c = mage([])['character'];
    ok(Magic::castChance($c, 'MOONLIGHT') === 50, 'base ' . Magic::castChance($c, 'MOONLIGHT'));
    ok(Magic::castChance(mage($S('SORCERY'))['character'], 'MOONLIGHT') === 99, 'sorcery');
    ok(Magic::castChance(mage($S('NATIVE_MAGIE'))['character'], 'MOONLIGHT') === 75, 'native magic');
    ok(Magic::castChance($c, 'HEAL') === 0, 'not castable');
});

check('cost, spell power and soft limit', function () use ($S) {
    $c = mage($S('ALTE_MAGIE'))['character'];
    ok(Magic::cost($c, 'MOONLIGHT') === 1 && Magic::cost($c, 'SHIELD') === 3, 'elder magic -1 but not below 1');
    ok(Magic::softLimit(15, 1, 15) === 15 && Magic::softLimit(16, 1, 15) === 16 && Magic::softLimit(20, 1, 15) === 19, 'soft limit '
        . Magic::softLimit(16, 1, 15) . ' ' . Magic::softLimit(20, 1, 15));
    $p = mage([])['character'];
    ok(Magic::power($p) === $p['power'], 'power');
    ok(Magic::power(mage($S('ARKANE_GABE'))['character'], 'SHIELD') === mage($S('ARKANE_GABE'))['character']['power'] + 4, 'arcane power + circle');
});

check('casting trains the spell, costs mana and ends the turn', function () {
    rng_seed(1);
    $me = mage([]);
    $mons = [];
    $level = room();
    $mana = $me['character']['mana'];
    $r = Magic::cast($me, 'MOONLIGHT', null, $level, $mons, []);
    ok($r['cast'] && $r['endsTurn'], 'cast');
    ok($me['character']['mana'] === $mana - 1, 'mana');
    ok($me['character']['spellsKnown']['MOONLIGHT'] === 55, 'training +5: ' . $me['character']['spellsKnown']['MOONLIGHT']);
});

check('moonlight lights up; a second light spell replaces it; durations run out', function () {
    $me = mage([]);
    $me['character']['spellsKnown']['MOONLIGHT'] = 100;
    $me['character']['spellsKnown']['STARLIGHT'] = 100;
    $mons = [];
    $level = room();
    for ($seed = 1; ; $seed++) {                       // find a roll without botch or special success
        rng_seed($seed);
        $copy = $me;
        $r = Magic::cast($copy, 'MOONLIGHT', null, $level, $mons, []);
        if (count($r['events']) === 1) break;
    }
    $me = $copy;
    $e = $me['character']['enchantments'];
    ok(count($e) === 1 && $e[0]['spell'] === 'MOONLIGHT' && $e[0]['power'] === 3 && $e[0]['duration'] === 5 * Magic::power($me['character']), json_encode($e));
    ok(Magic::light($me['character']) === 3, 'light 3');
    $before = Character::vision($me['character']);
    $me['character']['enchantments'] = [];
    ok(Character::vision($me['character']) < $before, 'vision grows with the light');

    Magic::addEnchantment($me['character'], 'MOONLIGHT', 3, 2);
    Magic::addEnchantment($me['character'], 'STARLIGHT', 4, 2);
    ok(count($me['character']['enchantments']) === 1 && Magic::light($me['character']) === 4, 'only one light');
    Magic::tick($me['character']);
    ok(count($me['character']['enchantments']) === 1, 'still on');
    Magic::tick($me['character']);
    ok(count($me['character']['enchantments']) === 0, 'ran out');
});

check('shield takes physical damage first', function () {
    $c = mage([])['character'];
    Magic::addEnchantment($c, 'SHIELD', 5, 10);
    ok(Magic::shieldAbsorb($c, 3) === 0 && Magic::enchantment($c, 'SHIELD') === 2, 'absorbed 3');
    ok(Magic::shieldAbsorb($c, 6) === 4 && !Magic::enchantment($c, 'SHIELD'), 'broke');
    $c['life'] = 10;
    Magic::addEnchantment($c, 'SHIELD', 50, 10);
    Combat::damagePlayer($c, 8, 'NORMAL');
    ok($c['life'] === 10, 'no damage through the shield');
    Combat::damagePlayer($c, 8, 'FIRE');
    ok($c['life'] < 10, 'fire goes through');
});

check('heal only up to the maximum, three times per level', function () {
    $me = mage([]);
    $c = &$me['character'];
    $c['circle'] = 3;
    $c['spellsKnown']['HEAL'] = 100;
    $c['mana'] = 50;
    $c['maxMana'] = 50;
    $c['life'] = 1;
    $mons = [];
    $level = room();
    rng_seed(3);
    for ($i = 0; $i < 3; $i++) Magic::cast($me, 'HEAL', null, $level, $mons, []);
    ok($c['life'] > 1 && $c['life'] <= $c['maxLife'], 'healed ' . $c['life']);
    ok(($c['castCount']['HEAL:1'] ?? 0) >= 1, 'counted');
    $c['castCount']['HEAL:1'] = 3;
    $r = Magic::cast($me, 'HEAL', null, $level, $mons, []);
    ok(!$r['cast'] && !$r['endsTurn'] && $r['events'][0][0] === 'MESSAGE_0049', 'limit: ' . json_encode($r['events']));
    $me['depth'] = 2;
    ok(!Magic::castLimitReached($c, 'HEAL', 2), 'next level again');
});

check('not enough mana: nothing happens', function () {
    $me = mage([]);
    $me['character']['mana'] = 0;
    $mons = [];
    $level = room();
    $r = Magic::cast($me, 'MOONLIGHT', null, $level, $mons, []);
    ok(!$r['cast'] && !$r['endsTurn'] && $r['events'][0][0] === 'MESSAGE_0194', json_encode($r));
});

check('spark: fire damage in a straight line, blocked by walls', function () use ($S, $goblin) {
    $me = mage($S('FEUERMAGIE'));
    $me['character']['spellsKnown']['SPARK'] = 100;
    $me['character']['mana'] = 50;
    $level = room();
    $mons = ['8,5' => $goblin(8, 5)];
    $hit = false;
    for ($i = 0; $i < 10 && !$hit; $i++) {
        $r = Magic::cast($me, 'SPARK', [8, 5], $level, $mons, []);
        ok($r['cast'], 'cast');
        foreach ($r['hits'] as [$k, $h]) if ($h['hit']) $hit = true;
    }
    ok($hit && $mons['8,5']['hp'] < 50, 'goblin burnt: ' . $mons['8,5']['hp']);

    $r = Magic::cast($me, 'SPARK', [8, 6], $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0233', 'diagonal');
    $level->setTile(7, 5, F('WALL'));
    $r = Magic::cast($me, 'SPARK', [8, 5], $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0233', 'wall between');
    $r = Magic::cast($me, 'SPARK', [5, 11], $level, $mons, []);
    ok(!$r['cast'], 'too far');
});

check('monster damage: resistances, fliers, invulnerable', function () {
    $c = mage([])['character'];
    $ghost = null;
    foreach (Monsters::$byHash as $m) if ($m['resist']['fire'] >= 100 && $m['size'] === [1, 1]) { $ghost = $m; break; }
    $mon = ['kind' => $ghost['hash'], 'x' => 1, 'y' => 1, 'hp' => 10, 'status' => 0, 'skilldrop' => 0];
    $r = Combat::damageMonster($c, 'M', $mon, 5, 'FIRE', 1);
    ok($mon['hp'] === 10 && $r['events'][0][0] === 'MESSAGE_0265', 'fire immune: ' . json_encode($r['events']));

    $mon = ['kind' => 'monsters/goblin/', 'x' => 1, 'y' => 1, 'hp' => 10, 'status' => 0, 'skilldrop' => 0];
    $r = Combat::damageMonster($c, 'M', $mon, 4, 'FLY', 1);
    ok(!$r['hit'] && $mon['hp'] === 10, 'wind only hurts fliers');
    $r = Combat::damageMonster($c, 'M', $mon, 4, 'TRUE', 1);
    ok($mon['hp'] === 6 && $mon['status'] === Monsters::STATUS_ALERT, 'true damage');
    $r = Combat::damageMonster($c, 'M', $mon, 9, 'MAGIC', 1);
    ok($r['killed'], 'killed');
});

check('area spell hits every monster around, not the far ones', function () use ($S, $goblin) {
    $me = mage($S('FEUERMAGIE'));
    $c = &$me['character'];
    $c['circle'] = 12;
    $c['power'] = 5;
    $c['spellsKnown']['SEA_OF_FLAMES'] = 100;
    $c['mana'] = 50;
    $level = new Level(20, 1);
    for ($x = 0; $x <= 20; $x++) for ($y = 0; $y <= 20; $y++) $level->setTile($x, $y, F('EMPTY'));
    $mons = ['3,3' => $goblin(3, 3), '9,9' => $goblin(9, 9), '11,5' => $goblin(11, 5)];
    rng_seed(5);
    do { $r = Magic::cast($me, 'SEA_OF_FLAMES', null, $level, $mons, []); } while (!$r['hits']);
    $hit = array_column($r['hits'], 0);
    sort($hit);
    ok($hit === ['3,3', '9,9'], 'hits ' . json_encode($hit));
});

check('show traps finds the traps around, destroy trap removes a found one', function () use ($S) {
    $me = mage([]);
    $c = &$me['character'];
    $c['circle'] = 7;
    $c['mana'] = 50;
    $c['spellsKnown']['SHOW_TRAPS'] = 100;
    $c['spellsKnown']['DESTROY_TRAP'] = 100;
    $level = room();
    $level->setTile(7, 5, F('EMPTY'), F('SPEARTRAP2'), 10, 20);
    $level->setTile(5, 9, F('EMPTY'), F('SPEARTRAP2'), 10, 90);       // too well hidden for the spell
    $mons = [];
    do { $r = Magic::cast($me, 'SHOW_TRAPS', null, $level, $mons, []); } while (count($r['events']) !== 1);
    ok($level->getStat2(7, 5) === -1 && $level->getStat2(5, 9) === 90, 'found');
    do { $r = Magic::cast($me, 'DESTROY_TRAP', [7, 5], $level, $mons, []); } while ($level->getFg(7, 5));
    ok($level->getFg(7, 5) === 0, 'gone');
});

check('potion of shield: an enchantment with the potion power', function () {
    $c = mage([])['character'];
    ok(Magic::itemSpell($c, 'SHIELD', 20), 'known');
    $e = $c['enchantments'][0];
    ok($e['source'] === -1 && $e['power'] >= 40 && $e['duration'] === 100, json_encode($e));
    ok(!Magic::itemSpell($c, 'HASTE', 20), 'not yet');
});

echo $fail ? "\n$fail FAILED\n" : "\nall passed\n";
exit($fail ? 1 : 0);
