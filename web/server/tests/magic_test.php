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
    ok(Magic::itemSpell($c, 'HASTE', 20) && !Magic::itemSpell($c, 'TIMESTOP', 20), 'haste yes, time stop not yet');
});

/** A mage of the given schools, circle 15, plenty of mana, every spell mastered; casts until it works */
function master(array $schools): array
{
    $me = mage(array_map(fn($k) => Skills::id($k), $schools));
    $me['character']['circle'] = 15;
    $me['character']['mana'] = $me['character']['maxMana'] = 500;
    foreach (Magic::all() as $k => $s) $me['character']['spellsKnown'][$k] = 100;
    return $me;
}
function castUntil(array &$me, string $key, ?array $target, Level $level, array &$mons, callable $done, ?int $reagent = null): array
{
    for ($i = 0; $i < 30; $i++) {
        $r = Magic::cast($me, $key, $target, $level, $mons, [], $reagent);
        if ($done($me['character'], $mons)) return $r;
    }
    throw new RuntimeException("$key never worked");
}

check('spell pictures: bolts fly as their projectile, heal and drain play animations', function () use ($goblin) {
    rng_seed(5);
    $me = master(['FEUERMAGIE', 'SCHWARZE_MAGIE', 'STERNENMAGIE', 'LUFTMAGIE']);
    $level = room();
    $args = fn(array $r) => array_map(fn($e) => json_decode($e[1] ?? '{}', true) ?: [], $r['events']);
    $find = function (array $r, string $field) use ($args) {
        foreach ($args($r) as $a) if (isset($a[$field])) return $a[$field];
        return null;
    };
    $mons = ['8,5' => $goblin(8, 5, 500)];
    $r = castUntil($me, 'FIREBOLT', [8, 5], $level, $mons, fn($c, $m) => $m['8,5']['hp'] < 500);
    $bolt = $find($r, 'bolt');
    ok($bolt && array_slice($bolt, 6) === [1, 6], 'firebolt: projektile.png col 1, row 6: ' . json_encode($bolt));
    $mons = ['8,5' => $goblin(8, 5, 500)];
    $r = castUntil($me, 'DRAIN_LIFE', [8, 5], $level, $mons, fn($c, $m) => $m['8,5']['hp'] < 500);
    ok($find($r, 'anim') === [8, 5, 1, 'drain'] && !$find($r, 'bolt'), 'drain: the vortex on the target: ' . json_encode($args($r)));
    $me['character']['life'] = 1;
    $r = castUntil($me, 'HEAL', null, $level, $mons, fn($c) => $c['life'] > 1);
    $anim = $find($r, 'anim');
    ok($anim && $anim[3] === 'heal' && $anim[0] === 5, 'heal: the rings on me: ' . json_encode($args($r)));
    $me['character']['life'] = 1;
    $me['character']['learned']['EASE_PAIN'] = 1;
    $r = castUntil($me, 'EASE_PAIN', null, $level, $mons, fn($c) => $c['life'] > 1);
    ok(($find($r, 'anim')[3] ?? '') === 'heal', 'ease pain: the rings too: ' . json_encode($args($r)));
});

check('protection and strengthening spells raise resistances and attributes', function () {
    rng_seed(3);
    $me = master(['FEUERMAGIE', 'ERDMAGIE', 'STERNENMAGIE']);
    $mons = [];
    $level = room();
    castUntil($me, 'FIRESHIELD', null, $level, $mons, fn($c) => Magic::enchantment($c, 'FIRESHIELD') > 0);
    ok(Character::resist($me['character'], 'FIRE') >= 25, 'fire resistance ' . Character::resist($me['character'], 'FIRE'));
    $strength = $me['character']['strength'];
    castUntil($me, 'EARTHEN_STRENGTH', null, $level, $mons, fn($c) => Magic::enchantment($c, 'EARTHEN_STRENGTH') > 0);
    ok(Character::strength($me['character']) > $strength, 'stronger');
    $c = mage([])['character'];
    ok(Magic::itemSpell($c, 'LUCK_SPELL', 8) && Character::luck($c) === $c['luck'] + 5, 'potion of luck: 3 + 8/4');
});

check('white protection pays damage with mana, keeping the rounding', function () {
    $c = mage([])['character'];
    Magic::itemSpell($c, 'WHITE_PROTECTION', 5);
    $c['enchantments'][0]['power'] = 0;
    $c['mana'] = 10;
    $life = $c['life'];
    Combat::damagePlayer($c, 7, 'FIRE');
    ok($c['life'] === $life && $c['mana'] === 7 && $c['enchantments'][0]['power'] === 1, json_encode([$c['life'], $c['mana'], $c['enchantments'][0]]));
    Combat::damagePlayer($c, 1, 'FIRE');                  // the rounding adds up to one more mana
    ok($c['mana'] === 6 && $c['enchantments'][0]['power'] === 0, 'rounding: ' . $c['mana']);
    Combat::damagePlayer($c, 5, 'TRUE');
    ok($c['life'] === $life - 5 && $c['mana'] === 6, 'true damage gets through');
    $c['mana'] = 1;
    Combat::damagePlayer($c, 5, 'FIRE');
    ok($c['life'] === $life - 8 && $c['mana'] === 0, 'mana runs out: ' . $c['life']);
});

check('cure poison, true healing, refresh', function () {
    rng_seed(4);
    $me = master(['WEISSE_MAGIE', 'WASSERMAGIE']);
    $mons = [];
    $level = room();
    $me['character']['poison'] = 30;
    castUntil($me, 'CURE_POISON', null, $level, $mons, fn($c) => $c['poison'] === 0);
    $me['character']['life'] = 1;
    castUntil($me, 'TRUE_HEALING', null, $level, $mons, fn($c) => $c['life'] === $c['maxLife']);
    $me['character']['thirst'] = 100;
    castUntil($me, 'REFRESH', null, $level, $mons, fn($c) => $c['thirst'] === 40);
});

check('fireball burns the target and the 8 tiles around it', function () use ($goblin) {
    rng_seed(5);
    $me = master(['FEUERMAGIE']);
    $level = room();
    $mons = ['9,5' => $goblin(9, 5, 500), '10,6' => $goblin(10, 6, 500), '11,5' => $goblin(11, 5, 500)];
    castUntil($me, 'FIREBALL', [9, 5], $level, $mons, fn($c, $m) => $m['9,5']['hp'] < 500);
    ok($mons['10,6']['hp'] < 500 && $mons['11,5']['hp'] === 500, json_encode(array_column($mons, 'hp')));
});

check('inferno: a fireball in every open direction, exploding at the first monster', function () use ($goblin) {
    rng_seed(6);
    $me = master(['FEUERMAGIE']);
    $level = room();
    $mons = ['5,2' => $goblin(5, 2, 500), '9,5' => $goblin(9, 5, 500), '8,8' => $goblin(8, 8, 500)];
    castUntil($me, 'INFERNO', null, $level, $mons, fn($c, $m) => $m['5,2']['hp'] < 500);
    ok($mons['9,5']['hp'] < 500 && $mons['8,8']['hp'] === 500, json_encode(array_column($mons, 'hp')));
});

check('meteor: any tile in reach, no straight line needed', function () use ($goblin) {
    rng_seed(7);
    $me = master(['STERNENMAGIE']);
    $level = room();
    $mons = ['8,8' => $goblin(8, 8, 500)];
    castUntil($me, 'METEOR', [8, 8], $level, $mons, fn($c, $m) => $m['8,8']['hp'] < 500);
    $r = Magic::cast($me, 'METEOR', [11, 11], $level, $mons, []);
    ok(!$r['cast'], 'too far');
});

check('drain life heals the caster, not on undead', function () use ($goblin) {
    rng_seed(8);
    $me = master(['SCHWARZE_MAGIE', 'STERNENMAGIE']);
    $level = room();
    $mons = ['8,5' => $goblin(8, 5, 500), '5,8' => ['kind' => 'monsters/ancientvampire/', 'x' => 5, 'y' => 8, 'hp' => 500] + $goblin(5, 8, 500)];
    $me['character']['life'] = 1;
    castUntil($me, 'DRAIN_LIFE', [8, 5], $level, $mons, fn($c, $m) => $m['8,5']['hp'] < 500);
    ok($me['character']['life'] === 1 + 500 - $mons['8,5']['hp'], 'healed by the damage');
    for ($i = 0; $i < 5; $i++) Magic::cast($me, 'DRAIN_LIFE', [5, 8], $level, $mons, []);
    ok($mons['5,8']['hp'] === 500, 'the vampire has no life');
    $r = Magic::cast($me, 'COSMIC_BLAST', [5, 2], $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_1049', 'cosmic blast needs a monster');
});

check('dehydration dries water up, treasure stays', function () {
    rng_seed(9);
    $me = master(['WASSERMAGIE']);
    $level = room();
    $mons = [];
    $level->setTile(8, 5, F('WATER_CHEST'), 0, 7);
    castUntil($me, 'DEHYDRATION', [8, 5], $level, $mons, fn() => $level->bg[$level->idx(8, 5)] !== F('WATER_CHEST'));
    $i = $level->idx(8, 5);
    ok($level->bg[$i] === $level->floorType && $level->fg[$i] === F('CHEST') && $level->stat1[$i] === 7, 'a chest on land');
});

check('banish undead: an undead is gone, a goblin is the wrong target', function () use ($goblin) {
    rng_seed(10);
    $me = master(['WEISSE_MAGIE']);
    $level = room();
    $mons = ['8,5' => ['kind' => 'monsters/skeleton/'] + $goblin(8, 5), '5,8' => $goblin(5, 8)];
    castUntil($me, 'BANISH_UNDEAD', [8, 5], $level, $mons, fn($c, $m) => !empty($m['8,5']['dead']));
    $r = castUntil($me, 'BANISH_UNDEAD', [5, 8], $level, $mons, fn() => true);
    for ($i = 0; $i < 10 && !in_array('MESSAGE_0190', array_column($r['events'], 0), true); $i++) {
        $r = Magic::cast($me, 'BANISH_UNDEAD', [5, 8], $level, $mons, []);
    }
    ok(in_array('MESSAGE_0190', array_column($r['events'], 0), true), 'no undead there');
    ok(empty($mons['5,8']['dead']), 'goblin not banished');
});

check('sleep, blindness and fear keep monsters from hurting', function () use ($goblin) {
    rng_seed(11);
    $me = master(['ILLUSIONSMAGIE', 'SCHWARZE_MAGIE']);
    $level = room();
    $mons = ['8,5' => $goblin(8, 5), '5,8' => $goblin(5, 8), '2,5' => $goblin(2, 5)];
    castUntil($me, 'SLEEP', [8, 5], $level, $mons, fn($c, $m) => $m['8,5']['status'] === Monsters::STATUS_ASLEEP);
    castUntil($me, 'BLIND', [5, 8], $level, $mons, fn($c, $m) => $m['5,8']['status'] === Monsters::STATUS_BLIND);
    ok($mons['5,8']['duration'] > 0 && $mons['5,8']['duration'] <= 100, 'blind for a while');
    castUntil($me, 'FEAR', [2, 5], $level, $mons, fn($c, $m) => ($m['2,5']['fear'] ?? 0) > 2);
    $c = $me['character'];
    ok(Combat::monsterAttack($c, 'Merlin', $mons['8,5']) === [] && Combat::monsterAttack($c, 'Merlin', $mons['2,5']) === [], 'no attacks');
});

check('dead man\'s gold, portal, banish fire, magic apple', function () {
    rng_seed(12);
    $me = master(['SCHWARZE_MAGIE', 'ERDMAGIE', 'WASSERMAGIE', 'DRUIDENMAGIE']);
    $level = room();
    $mons = [];
    $level->setTile(8, 5, F('EMPTY'), F('SKELETON'));
    $r = castUntil($me, 'DEAD_MANS_GOLD', [8, 5], $level, $mons, fn() => $level->fg[$level->idx(8, 5)] === F('GOLD'));
    ok(str_contains(json_encode($r['events']), '"anim\\":[8,5,1,\\"skull\\"]'), 'dead man\'s gold: the skull: ' . json_encode($r['events']));
    $r = Magic::cast($me, 'DEAD_MANS_GOLD', [5, 8], $level, $mons, []);
    ok(!$r['cast'], 'no bones');

    $level->setTile(5, 3, F('WALL'));
    castUntil($me, 'PORTAL', [5, 3], $level, $mons, fn() => !$level->isImpassable(5, 3));
    $r = Magic::cast($me, 'PORTAL', [5, 0], $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0334', 'outer wall');

    $level->setTile(6, 6, F('EMPTY'), F('FIRE1'));
    castUntil($me, 'BANISH_FIRE', null, $level, $mons, fn() => $level->fg[$level->idx(6, 6)] === 0);

    castUntil($me, 'MAGIC_APPLE', null, $level, $mons, fn($c) => in_array(Items::id('APFEL_GRUEN'), array_column($c['inventory'] ?? [], 'id'), true));
});

check('chaos casts a first-circle spell for free; enchantments help in combat', function () use ($goblin) {
    rng_seed(13);
    $me = master(['HOHE_MAGIE']);
    $level = room();
    $mons = ['8,5' => $goblin(8, 5, 500)];
    $r = castUntil($me, 'CHAOS', null, $level, $mons, fn() => true);
    ok(count($r['events']) >= 1, 'something happened');
    ok(Magic::power($me['character'], 'MOONLIGHT') === Magic::power($me['character']), 'power back to normal');

    $c = mage([])['character'];
    $crit = Combat::criticalChance($c);
    $find = Traps::findSkill($c, 1);
    Magic::itemSpell($c, '1000_BLADES', 2);
    Magic::itemSpell($c, 'TRAP_ALERT', 4);
    ok(Combat::criticalChance($c) === min(30, $crit + 8), 'a thousand blades');
    ok(Traps::findSkill($c, 1) > $find, 'trap alert');
});

check('bard songs: always succeed, cost nothing, replace each other, act on combat, vision and damage', function () use ($S) {
    rng_seed(14);
    $me = mage($S('ZAUBERLIEDER'));
    $c = &$me['character'];
    $c['circle'] = 15;
    $c['mana'] = 0;
    ok(Magic::castChance($c, 'SONG_OF_BATTLES') === 100 && Magic::cost($c, 'SONG_OF_BATTLES') === 0, 'free and sure');
    ok(Magic::implemented('HYMN_OF_DEATH') && Magic::targetKind('HYMN_OF_DEATH') === null, 'no target');
    $level = room();
    $mons = [];
    [$attack, $range, $vision] = [Combat::meleeAttack($c), Combat::damageRange($c), Character::vision($c)];
    $r = Magic::cast($me, 'SONG_OF_BATTLES', null, $level, $mons, []);
    ok($r['cast'] && $r['endsTurn'] && Magic::song($c) === 'SONG_OF_BATTLES', 'plays');
    ok(Combat::meleeAttack($c) > $attack, 'attack');
    ok(Combat::damageRange($c) === [$range[0] + 1, $range[1] + 1], 'damage');
    Magic::tick($c);
    ok(Magic::song($c) === 'SONG_OF_BATTLES', 'endless');

    Magic::cast($me, 'SONG_OF_HOPE', null, $level, $mons, []);
    ok(Magic::song($c) === 'SONG_OF_HOPE' && count($c['enchantments']) === 1, 'the new song replaces the old one');
    ok(Character::vision($c) === $vision + 24, 'hope: one more point of area');

    Magic::cast($me, 'SONG_OF_TRAVELS', null, $level, $mons, []);
    ok(Magic::enchantment($c, 'SONG_OF_TRAVELS') === 2, 'travels: two steps');
    Magic::cast($me, 'GHOSTDANCE', null, $level, $mons, []);
    ok(Magic::seesInvisible($c), 'ghost dance sees the invisible');

    $c['life'] = 100;
    Magic::cast($me, 'SONG_OF_PROTECTION', null, $level, $mons, []);
    ok(Combat::damagePlayer($c, 5, 'FIRE') === 2 && Combat::damagePlayer($c, 2, 'TRUE') === 0, 'protection: 3 less');

    $v = mage($S('ZAUBERLIEDER', 'VAMPIRISM'));
    $v['character']['circle'] = 15;
    $r = Magic::cast($v, 'SONG_OF_LIFE', null, $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0127', 'no song of life for vampires');
});

check('warlock: conjured weapons, shield and armour are equipped and vanish; precision, concentration, true strike', function () use ($goblin) {
    rng_seed(15);
    $me = master(['WARLOCK', 'TIME_MAGIC']);
    $c = &$me['character'];
    $level = room();
    $mons = [];
    castUntil($me, 'ELDRITCH_SWORD', null, $level, $mons, fn($c) => Inventory::equipped($c, 'WEAPON') !== []);
    $sword = Inventory::equipped($c, 'WEAPON')[0];
    ok(Items::get($sword['id'])['key'] === 'ELDRITCH_SWORD' && $sword['duration'] >= 10, json_encode($sword));
    castUntil($me, 'ELDRITCH_SHIELD', null, $level, $mons, fn($c) => Inventory::equipped($c, 'SHIELD') !== []);
    castUntil($me, 'MAGICAL_ARMOR', null, $level, $mons, fn($c) => Inventory::equipped($c, 'ARMOR') !== []);
    ok(Inventory::armour($c)[1] >= 10, 'shield and armour protect');
    castUntil($me, 'MAGIC_ARROWS', null, $level, $mons, fn($c) => count(array_filter($c['inventory'], fn($i) => Items::get($i['id'])['key'] === 'KOECHER')) > 0);
    $conjured = fn($c) => count(array_filter($c['inventory'], fn($i) => ($i['duration'] ?? 0) > 0));
    ok($conjured($c) === 4, 'four conjured items');
    $before = count($c['inventory']);
    for ($i = 0; $i < 2000 && $conjured($c); $i++) Inventory::endTurn($c, 'Merlin');
    ok($conjured($c) === 0 && count($c['inventory']) === $before - 4, 'conjured items still there after ' . $i . ' turns');

    $c['life'] = $c['maxLife'] = 999;
    $c['hunger'] = $c['thirst'] = 0;
    [$attack, $dex, $dodge] = [Combat::meleeAttack($c), Character::dexterity($c), Combat::dodge($c, true)];
    foreach (['PRECISION', 'CONCENTRATION', 'TRUE_STRIKE', 'HASTE', 'INVULNERABILITY', 'CHRONOSHIELD'] as $k) {
        castUntil($me, $k, null, $level, $mons, fn($c) => Magic::enchantment($c, $k) > 0);
    }
    ok(Combat::meleeAttack($c) >= $attack + 50, 'precision: at least +5 attack');
    ok(Character::dexterity($c) >= $dex + 3, 'concentration');
    ok(Combat::dodge($c, true) >= $dodge + 20 + 30, 'haste and dexterity help dodging');
    ok(Magic::enchantment($c, 'CHRONOSHIELD') >= 30, 'chrono shield chance');
    ok(Combat::damagePlayer($c, 50, 'NORMAL') === 0 && Combat::damagePlayer($c, 5, 'TRUE') === 5, 'invulnerable to blows only');
    $hits = 0;
    for ($i = 0; $i < 20; $i++) {
        $g = $goblin(6, 5, 9999);
        $g['status'] = Monsters::STATUS_ALERT;
        $r = Combat::playerAttack($c, 'Merlin', $g, 1);
        if (in_array('MESSAGE_hit', array_column($r['events'], 0), true)) $hits++;
    }
    ok($hits === 20, "true strike missed ($hits of 20)");
});

check('mental bolt, balance, teleport and dimensional swap', function () use ($goblin) {
    rng_seed(16);
    $me = master(['WARLOCK', 'TIME_MAGIC']);
    $level = room();
    $mons = ['8,5' => $goblin(8, 5, 500)];
    castUntil($me, 'MENTAL_BOLT', [8, 5], $level, $mons, fn($c, $m) => $m['8,5']['hp'] < 500);

    $me['character']['life'] = $me['character']['maxLife'] - 20;
    $mons['8,5']['hp'] = 500;
    castUntil($me, 'BALANCE', [8, 5], $level, $mons, fn($c, $m) => $m['8,5']['hp'] < 500);
    ok($mons['8,5']['hp'] === 460, 'balance: twice the lost life, got ' . (500 - $mons['8,5']['hp']));

    for ($i = 0; $i < 30 && $me['x'] !== 8; $i++) Magic::cast($me, 'DIMENSIONAL_SWAP', [8, 5], $level, $mons, []);
    ok($me['x'] === 8 && isset($mons['5,5']) && $mons['5,5']['x'] === 5 && !isset($mons['8,5']), 'swapped');

    $level->setTile(10, 9, F('WALL'));
    for ($i = 0, $r = []; $i < 30 && empty($r['moved']); $i++) $r = Magic::cast($me, 'TELEPORT', [10, 9], $level, $mons, []);
    ok(!empty($r['moved']) && max(abs($me['x'] - 10), abs($me['y'] - 9)) === 1 && !$level->isImpassable($me['x'], $me['y']), 'teleported next to the wall');
    $r = Magic::cast($me, 'TELEPORT', [1, 1], $level, $mons, []);
    ok(!$r['cast'], 'too far');
});

check('elements: stone skin, auras, soul of fire, remove traps', function () use ($goblin) {
    rng_seed(17);
    $me = master(['ELEMENTARMAGIE']);
    $c = &$me['character'];
    $level = new Level(30, 1);
    for ($x = 0; $x <= 30; $x++) for ($y = 0; $y <= 30; $y++) $level->setTile($x, $y, $x % 30 === 0 || $y % 30 === 0 ? F('WALL') : F('EMPTY'));
    $mons = [];
    $armour = Inventory::armour($c);
    foreach (['STONESKIN', 'FIREAURA', 'BREATH_OF_WINTER', 'SOUL_OF_FIRE', 'FLY', 'WINDMASTER'] as $k) {
        castUntil($me, $k, null, $level, $mons, fn($c) => Magic::enchantment($c, $k) > 0);
    }
    ok(Inventory::armour($c)[1] >= $armour[1] + 2 && Inventory::armour($c)[0] >= $armour[0] + 1, 'stone skin');
    ok(Magic::enchantment($c, 'FIREAURA') >= 1 && Magic::enchantment($c, 'BREATH_OF_WINTER') >= 1, 'auras');
    $c['life'] = 10;
    castUntil($me, 'SPARK', [8, 5], $level, $mons, fn($c) => $c['life'] > 10);
    ok($c['life'] === 12, 'soul of fire heals 2 after a fire spell, life ' . $c['life']);

    $level->setTile(9, 9, F('EMPTY'), F('SPEARTRAP2'));
    $level->setTile(25, 25, F('EMPTY'), F('SPEARTRAP2'));
    castUntil($me, 'REMOVE_TRAPS', null, $level, $mons, fn() => true);
    for ($i = 0; $i < 30 && $level->fg[$level->idx(9, 9)]; $i++) Magic::cast($me, 'REMOVE_TRAPS', null, $level, $mons, []);
    ok($level->fg[$level->idx(9, 9)] === 0 && $level->fg[$level->idx(25, 25)] !== 0, 'traps near removed, far ones stay');
});

check('elements: petrify, vacuum, eternal winter, blow away, disintegration, boulders, hurricane', function () use ($goblin) {
    rng_seed(18);
    $me = master(['ELEMENTARMAGIE']);
    $level = room();
    $mons = ['8,5' => $goblin(8, 5, 500)];
    castUntil($me, 'PETRIFY', [8, 5], $level, $mons, fn($c, $m) => !empty($m['8,5']['dead']));
    $mons = ['8,5' => $goblin(8, 5, 500)];
    castUntil($me, 'VACUUM', [8, 5], $level, $mons, fn($c, $m) => !empty($m['8,5']['dead']));
    $mons = ['8,5' => $goblin(8, 5, 500)];
    castUntil($me, 'ETERNAL_WINTER', [8, 5], $level, $mons, fn($c, $m) => !empty($m['8,5']['dead']));
    ok($level->fg[$level->idx(8, 5)] === F('ICE'), 'a block of ice where the goblin stood');
    $mons = ['5,8' => ['kind' => 'monsters/ambergolem/'] + $goblin(5, 8, 500)];
    $r = castUntil($me, 'PETRIFY', [5, 8], $level, $mons, fn($c, $m) => true);

    $level->clearTile(8, 5);
    $mons = ['8,5' => $goblin(8, 5, 500)];
    castUntil($me, 'BLOW_AWAY', [8, 5], $level, $mons, fn($c, $m) => !isset($m['8,5']));
    $m = array_values($mons)[0];
    ok(abs($m['x'] - 8) + abs($m['y'] - 5) >= 1 && !$level->isImpassable($m['x'], $m['y']), 'blown to a free tile');

    // a wall two tiles away: disintegrated; the outer wall stays
    $level->setTile(5, 3, F('WALL'));
    castUntil($me, 'DISINTEGRATION', [5, 3], $level, $mons, fn() => !$level->isImpassable(5, 3));
    $r = castUntil($me, 'DISINTEGRATION', [5, 0], $level, $mons, fn() => true);
    ok($level->isImpassable(5, 0), 'outer wall disintegrated');

    $level->setTile(3, 5, F('EMPTY'), F('ROCK'));
    $r = castUntil($me, 'BREAK_BOWLDER', [3, 5], $level, $mons, fn() => $level->fg[$level->idx(3, 5)] === 0);
    ok(count($r['items']) === 1 && $r['items'][0][0] === 3, 'something lies where the boulder was');
    $r = Magic::cast($me, 'BREAK_BOWLDER', [3, 5], $level, $mons, []);
    ok(!$r['cast'], 'no boulder');

    $mons = ['9,9' => $goblin(9, 9, 500), '10,10' => $goblin(10, 10, 500)];
    castUntil($me, 'HURRICANE', [9, 9], $level, $mons, fn($c, $m) => $m['9,9']['hp'] < 500);
});

check('reagents: armageddon over the whole level for a valuable item, the money bag pays with gold', function () use ($goblin) {
    rng_seed(19);
    $me = master(['ELEMENTARMAGIE']);
    $c = &$me['character'];
    $me['gold'] = 0;
    $c['inventory'] = [];
    $level = new Level(30, 1);
    for ($x = 0; $x <= 30; $x++) for ($y = 0; $y <= 30; $y++) $level->setTile($x, $y, $x % 30 === 0 || $y % 30 === 0 ? F('WALL') : F('EMPTY'));
    $mons = ['25,25' => $goblin(25, 25, 1)];
    ok(Magic::reagent('ARMAGEDDON') === [null, 100] && Magic::reagent('CHEAT_DEATH') === ['EMERALD', 0], 'reagent data');

    $r = Magic::cast($me, 'ARMAGEDDON', null, $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0595', 'nothing chosen');
    Inventory::add($c, Items::spawn(Items::id('DAGGER')));
    $r = Magic::cast($me, 'ARMAGEDDON', null, $level, $mons, [], 0);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0596', 'a dagger is not worth enough');

    Inventory::add($c, Items::spawn(Items::id('BEUTEL')));
    $r = Magic::cast($me, 'ARMAGEDDON', null, $level, $mons, [], 1);
    ok(!$r['cast'], 'an empty money bag pays nothing');
    $me['gold'] = 150;
    for ($i = 0; $i < 30 && empty($mons['25,25']['dead']); $i++) {
        $c['life'] = $c['maxLife'];
        $c['castCount'] = [];
        Magic::cast($me, 'ARMAGEDDON', null, $level, $mons, [], 1);
    }
    ok(!empty($mons['25,25']['dead']), 'the goblin far away survived');
    ok($me['gold'] <= 50 && count($c['inventory']) === 2, 'paid with gold, the bag stays');
    $r = Magic::cast($me, 'ARMAGEDDON', null, $level, $mons, [], 1);
    ok(!$r['cast'], 'once per level');
});

check('reagents: energy of stones, swords to ploughshares, transmigration, cheat death and the heart stone', function () {
    rng_seed(20);
    $me = master(['ERDMAGIE', 'HEXEREI', 'STERNENMAGIE', 'SCHWARZE_MAGIE']);
    $c = &$me['character'];
    $c['inventory'] = [];
    $level = room();
    $mons = [];
    $gem = function () use (&$c) { Inventory::add($c, Items::spawn(Items::randomOfType('EMERALD', false, 10))); };
    $gem();
    $c['mana'] = 20;
    castUntil($me, 'ENERGY_OF_STONES', null, $level, $mons, fn($c) => $c['mana'] === $c['maxMana'], 0);
    ok($c['inventory'] === [], 'the emerald is gone');

    Inventory::add($c, Items::spawn(Items::id('LONGSWORD')));
    castUntil($me, 'SWORD_TO_PLOUGHSHARE', null, $level, $mons, fn($c) => Items::get($c['inventory'][0]['id'])['type'] === 'FOOD', 0);
    ok(count($c['inventory']) === 1, 'the sword became food');

    [$c['life'], $c['maxLife'], $c['mana'], $c['maxMana']] = [30, 40, 100, 500];
    $c['inventory'] = [];
    Inventory::add($c, Items::spawn(Items::id('LONGSWORD')));
    castUntil($me, 'TRANSMIGRATION', null, $level, $mons, fn($c) => $c['maxLife'] === 500, 0);
    ok($c['life'] === 100 && $c['maxMana'] === 40, 'swapped');

    $c['inventory'] = [];
    $gem();
    $c['mana'] = $c['maxMana'] = 500;
    $r = Magic::cast($me, 'CHEAT_DEATH', null, $level, $mons, [], 0);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0638', 'only a black emerald');
    $c['inventory'] = [Items::spawn(Items::id('EDELSTEIN_SCHWARZ'))];
    castUntil($me, 'CHEAT_DEATH', null, $level, $mons, fn($c) => ($c['inventory'][0]['id'] ?? 0) === Items::id('HERZ1'), 0);
    $c['life'] = -5;
    $ev = Combat::killPlayer($c);
    ok(empty($c['dead']) && $c['life'] === $c['maxLife'] && $c['inventory'] === [] && count($ev) === 2, 'the heart stone saves');
    Magic::itemSpell($c, 'HASTE', 1);
    $c['enchantments'][] = ['spell' => 'REINCARNATION', 'power' => 1, 'duration' => 10, 'source' => 0];
    Combat::killPlayer($c);
    ok(empty($c['dead']) && !Magic::enchantment($c, 'REINCARNATION'), 'reincarnation saves once');
    Combat::killPlayer($c);
    ok(!empty($c['dead']), 'then death');
});

check('reagents: genocide and nexus', function () use ($goblin) {
    rng_seed(21);
    $me = master(['SCHWARZE_MAGIE', 'HOHE_MAGIE']);
    $c = &$me['character'];
    $c['inventory'] = [];
    $level = room();
    $mons = ['8,5' => $goblin(8, 5), '9,9' => $goblin(9, 9), '5,8' => ['kind' => 'monsters/skeleton/'] + $goblin(5, 8)];
    $r = Magic::cast($me, 'GENOCIDE', [5, 8], $level, $mons, [], null);
    ok(!$r['cast'], 'needs a reagent');
    $c['inventory'] = [Items::spawn(Items::id('BEUTEL'))];
    $me['gold'] = 1000;
    $r = Magic::cast($me, 'GENOCIDE', [5, 8], $level, $mons, [], 0);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0840', 'no genocide of the undead');
    $r = castUntil($me, 'GENOCIDE', [8, 5], $level, $mons, fn($c, $m) => !empty($m['9,9']['dead']), 0);
    ok(($r['genocide'] ?? null) === 'monsters/goblin/' && empty($mons['5,8']['dead']), 'all goblins');
    $c['inventory'] = [Items::spawn(Items::id('BEUTEL'))];
    castUntil($me, 'NEXUS', [5, 3], $level, $mons, fn() => $level->fg[$level->idx(5, 3)] === F('NEXUS'), 0);
    ok($level->stat1[$level->idx(5, 3)] === 2, 'two charges');
});

check('curses: adding, the cursed suffer twice as long, the favoured half; breaking, shortening, the end of the turn', function () use ($S) {
    rng_seed(30);
    $c = mage([])['character'];
    $luck = Character::luck($c);
    ok(Curses::add($c, 'FORTUNA', 10) === 'FORTUNA' && Curses::has($c, 'FORTUNA') === 10, 'fortuna');
    Curses::add($c, 'FORTUNA', 5);
    ok(Curses::has($c, 'FORTUNA') === 15 && count($c['curses']) === 1, 'the same curse adds up');
    ok(Character::luck($c) === $luck - 10, 'luck -10');
    $cursed = mage($S('VERFLUCHT'))['character'];
    Curses::add($cursed, 'HEX', 10);
    ok(Curses::has($cursed, 'HEX') === 20, 'cursed: twice as long');
    $fav = mage($S('FAVOURED_OF_THE_GODS'))['character'];
    Curses::add($fav, 'HEX', 1);
    ok(Curses::has($fav, 'HEX') === 1, 'favoured: half, at least 1');
    for ($i = 0; $i < 40; $i++) ok(isset(Curses::ALL[Curses::add($c, null, 3)]), 'a random curse');

    $c['curses'] = [];
    Curses::add($c, 'DER_TIAMAT', 1);
    Curses::add($c, 'MANABURN', 5);
    [$c['life'], $c['mana'], $c['maxMana'], $c['resistMagic']] = [50, 100, 100, 0];
    $ev = Curses::endTurn($c, 'Merlin');
    ok($c['mana'] === 94 && $c['life'] === 50 - 1 - 6 && count($ev) === 2, "tiamat and the mana burn: {$c['life']} {$c['mana']}");
    ok(!Curses::has($c, 'DER_TIAMAT') && Curses::has($c, 'MANABURN') === 4, 'one turn less');
    $c['mana'] = 0;
    Curses::endTurn($c, 'Merlin');
    ok(!Curses::has($c, 'MANABURN'), 'no mana, no burn');

    Curses::add($c, 'HEX', 10);
    Curses::add($c, 'VEXX', 10);
    ok(Curses::reduce($c, 4) && Curses::has($c, 'HEX') === 6, 'the first one shortened');
    ok(Curses::reduce($c, 6) && !Curses::has($c, 'HEX') && Curses::has($c, 'VEXX'), 'and gone');
    ok(Curses::remove($c) && $c['curses'] === [] && !Curses::reduce($c, 1), 'all gone');
});

check('curses: what they do to attributes, combat, magic, hunger and poison', function () {
    rng_seed(31);
    $c = mage([])['character'];
    $c['dexterity'] = $c['strength'] = 5;
    $vision = Character::vision($c);
    foreach (['DER_ARTEMIS', 'WEAKNESS', 'BLINDHEIT', 'DES_ARES', 'DER_HEKATE'] as $k) Curses::add($c, $k, 5);
    ok(Character::dexterity($c) === 1 && Character::strength($c) === 1, 'dexterity and strength 1');
    ok($vision > 20 && Character::vision($c) === 20, 'blind');
    ok(Combat::meleeAttack($c) === 10, 'ares');
    ok(Magic::power($c, 'MOONLIGHT') === 1, 'hekate');

    $c = mage([])['character'];
    [$c['life'], $c['maxLife'], $c['mana'], $c['maxMana']] = [10, 40, 5, 30];
    Curses::add($c, 'HEX', 5);
    Curses::add($c, 'VEXX', 5);
    Inventory::heal($c, 20);
    Inventory::castItemSpell($c, 'MANA', 1, fn() => null);
    ok($c['life'] === 10 && $c['mana'] === 5, 'no healing under hex and vexx');
    $c['curses'] = [];
    Inventory::heal($c, 20);
    ok($c['life'] === 30, 'healing again');

    Curses::add($c, 'DES_ACHILLES', 5);
    $c['life'] = 30;
    Combat::damagePlayer($c, 5, 'TRUE');
    ok($c['life'] === 20, 'achilles: double damage');

    $c = mage([])['character'];
    Magic::addEnchantment($c, 'MOONLIGHT', 3, 20);
    $full = $c['enchantments'][0]['duration'];
    $c['enchantments'] = [];
    Curses::add($c, 'DER_TANIS', 5);
    Magic::addEnchantment($c, 'MOONLIGHT', 3, 20);
    ok($c['enchantments'][0]['duration'] === intdiv($full, 2), 'tanis: half as long');

    $c = mage([])['character'];
    $c['inventory'] = [Items::spawn(Items::id('PLATTENPANZER1')) + ['equipped' => true]];
    $c['inventory'][0]['equipped'] = true;
    ok(Inventory::armour($c)[1] > 1, 'armour');
    Curses::add($c, 'CHICKEN', 5);
    ok(Inventory::armour($c) === [0, 1, 0] && Character::maxLife($c) === 1 && Character::dexterity($c) === 1, 'a chicken');

    $c = mage([])['character'];
    for ($i = 0; $i < 6; $i++) $c['inventory'][] = Items::spawn(Items::id('PLATTENPANZER1'));
    $enc = Inventory::encumbrance($c);
    Curses::add($c, 'MAGNETO', 5);
    ok(Inventory::encumbrance($c) > $enc, "magneto: heavier ($enc)");

    $c = mage([])['character'];
    [$c['hunger'], $c['thirst'], $c['poison'], $c['life']] = [0, 0, 40, 99];
    foreach (['DES_DAGDA', 'DER_NAIADEN', 'DES_APOPHIS'] as $k) Curses::add($c, $k, 5);
    Inventory::endTurn($c, 'Merlin');
    ok($c['hunger'] === 2 && $c['thirst'] === 2 && $c['poison'] === 40, "dagda, naiads, apophis: {$c['hunger']} {$c['thirst']} {$c['poison']}");

    $c = mage([])['character'];
    Inventory::castItemSpell($c, 'PARALYSIS', 1, fn() => null);
    Inventory::castItemSpell($c, 'WEAKNESS', 1, fn() => null);
    ok(Curses::has($c, 'PARALYSE') === 10 && Curses::has($c, 'WEAKNESS') === 10, 'bad mushrooms');
});

check('curses: monsters - athene hits, paralysing blows, the unlucky mirror', function () use ($goblin) {
    rng_seed(32);
    $c = mage([])['character'];
    $c['dexterity'] = 20;                               // dodges nearly everything
    $c['life'] = $c['maxLife'] = 100000;
    $hits = function () use (&$c, $goblin) { return count(array_filter(array_map(fn() => Combat::monsterAttack($c, 'Merlin', $goblin(5, 6)), range(1, 200)),
        fn($e) => $e && str_starts_with($e[0][0], 'MESSAGE_DAMAGE_TAKEN'))); };
    $before = $hits();
    Curses::add($c, 'DER_ATHENE', 999);
    $after = $hits();
    ok($before < 40 && $after > 150, "athene: $before -> $after hits of 200");

    $c = mage([])['character'];
    $c['life'] = $c['maxLife'] = 100000;
    $c['resistMagic'] = 0;
    $shadow = ['kind' => 'monsters/bloodshadow/'] + $goblin(5, 6);
    for ($i = 0; $i < 100 && !Curses::has($c, 'PARALYSE'); $i++) Combat::monsterAttack($c, 'Merlin', $shadow);
    ok(Curses::has($c, 'PARALYSE') > 0, 'paralysed by the blood shadow');

    $c = mage([])['character'];
    $mirror = ['kind' => 'monsters/hauntedmirror/', 'hp' => 1] + $goblin(5, 6);
    $r = Combat::damageMonster($c, 'Merlin', $mirror, 999, 'TRUE', 1);
    ok($r['killed'] && Curses::has($c, 'FORTUNA') >= 22, 'a broken mirror brings bad luck');
});

check('curses: break curse; heal others, cure their poison, break their curses; resurrection', function () {
    rng_seed(33);
    $me = master(['WEISSE_MAGIE']);
    $c = &$me['character'];
    $level = room();
    $mons = [];
    Curses::add($c, 'HEX', 50);
    Curses::add($c, 'VEXX', 50);
    castUntil($me, 'BREAK_CURSE', null, $level, $mons, fn($c) => empty($c['curses']));

    $friend = mage([])['character'];
    [$friend['life'], $friend['maxLife'], $friend['poison']] = [5, 60, 30];
    Curses::add($friend, 'DES_ARES', 50);
    Magic::$players = [7 => ['id' => 7, 'name' => 'Morgana', 'depth' => 1, 'x' => 5, 'y' => 8, 'character' => $friend]];
    $r = Magic::cast($me, 'HEAL_OTHERS', [6, 6], $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0233', 'not in a straight line');
    $r = Magic::cast($me, 'HEAL_OTHERS', [5, 7], $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0246', 'nobody there');
    $level->setTile(5, 7, F('WALL'));
    $r = Magic::cast($me, 'HEAL_OTHERS', [5, 8], $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0233', 'behind a wall');
    $level->setTile(5, 7, F('EMPTY'));
    $t = fn() => Magic::$players[7]['character'];
    castUntil($me, 'HEAL_OTHERS', [5, 8], $level, $mons, fn() => $t()['life'] > 5);
    castUntil($me, 'REMOVE_OTHERS_POISON', [5, 8], $level, $mons, fn() => $t()['poison'] === 0);
    castUntil($me, 'BREAK_OTHERS_CURSES', [5, 8], $level, $mons, fn() => empty($t()['curses']));
    ok($c['life'] > 0, 'the caster');

    Magic::$players[7]['character']['dead'] = true;
    Magic::$players[7]['character']['life'] = 0;
    Magic::$players[7]['depth'] = 4;                    // anywhere
    $r = Magic::cast($me, 'HEAL_OTHERS', [5, 8], $level, $mons, []);
    ok(!$r['cast'], 'the dead are not healed');
    castUntil($me, 'RESURRECTION', null, $level, $mons, fn() => empty($t()['dead']));
    ok($t()['maxLife'] === 30 && $t()['life'] === 30, 'back with half the life');
    Magic::$players = [];
});

check('black magic: wither, word of death, cloud of death, dark mana, vampiric aura', function () use ($goblin) {
    rng_seed(40);
    $me = master(['SCHWARZE_MAGIE']);
    $c = &$me['character'];
    $level = room();
    $mons = ['8,5' => $goblin(8, 5, 40)];
    castUntil($me, 'WITHER', [8, 5], $level, $mons, fn($c, $m) => $m['8,5']['hp'] < 40);
    ok($mons['8,5']['hp'] === 20, 'half the life: ' . $mons['8,5']['hp']);
    $mons['8,5']['hp'] = 1;
    castUntil($me, 'WITHER', [8, 5], $level, $mons, fn($c, $m) => !empty($m['8,5']['dead']));

    $mons = ['5,8' => ['kind' => 'monsters/grapplevines/'] + $goblin(5, 8)];
    $r = castUntil($me, 'WORD_OF_DEATH', [5, 8], $level, $mons, fn() => true);
    ok(empty($mons['5,8']['dead']), 'no word of death for plants');
    $mons = ['5,8' => $goblin(5, 8, 500)];
    castUntil($me, 'WORD_OF_DEATH', [5, 8], $level, $mons, fn($c, $m) => !empty($m['5,8']['dead']));

    $mons = ['8,5' => $goblin(8, 5, 2), '9,6' => $goblin(9, 6, 2), '10,5' => $goblin(10, 5, 2), '9,5' => $goblin(9, 5, 9999)];
    castUntil($me, 'CLOUD_OF_DEATH', [9, 5], $level, $mons, fn($c, $m) => !empty($m['8,5']['dead']) && !empty($m['9,6']['dead']));
    ok(empty($mons['9,5']['dead']), 'too much life to die');

    $r = Magic::cast($me, 'DARK_MANA', null, $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0182', 'no bones here');
    $level->setTile(5, 5, F('EMPTY'), F('SKELETON'));
    $c['mana'] = 10;
    castUntil($me, 'DARK_MANA', null, $level, $mons, fn($c) => $c['mana'] > 10);
    ok($level->fg[$level->idx(5, 5)] === 0, 'the bones are gone');

    $c['enchantments'] = [];
    castUntil($me, 'VAMPIRIC_AURA', null, $level, $mons, fn($c) => Magic::enchantment($c, 'VAMPIRIC_AURA') > 1);
});

check('druid magic: neutralize poison, calm, regeneration', function () use ($goblin) {
    rng_seed(41);
    $me = master(['DRUIDENMAGIE']);
    $c = &$me['character'];
    $level = room();
    foreach ([[8, 5], [9, 5], [8, 6], [9, 6]] as [$x, $y]) $level->setTile($x, $y, F('EMPTY'), F('POISONEOUS'), 3);
    $mons = [];
    castUntil($me, 'NEUTRALIZE_POISON', [8, 5], $level, $mons, fn() => $level->fg[$level->idx(9, 6)] === 0);
    ok($level->fg[$level->idx(8, 5)] === 0 && $level->bg[$level->idx(8, 5)] === F('EMPTY'), 'the clouds are gone');

    $mons = ['8,5' => ['status' => Monsters::STATUS_ALERT] + $goblin(8, 5), '6,6' => ['status' => Monsters::STATUS_ALERT] + $goblin(6, 6)];
    $r = castUntil($me, 'CALM', null, $level, $mons, fn($c, $m) => $m['8,5']['status'] === Monsters::STATUS_NORMAL && $m['6,6']['status'] === Monsters::STATUS_NORMAL);
    ok(count($r['hits']) >= 1, 'stored');

    castUntil($me, 'REGENERATION', null, $level, $mons, fn($c) => Magic::enchantment($c, 'REGENERATION') > 0);
    [$c['life'], $c['maxLife'], $c['hunger'], $c['thirst'], $c['poison']] = [10, 50, 0, 0, 0];
    Inventory::endTurn($c, 'Merlin');
    ok($c['life'] === 11, 'regenerated 1');
    $vamp = mage([Skills::id('VAMPIRISM'), Skills::id('DRUIDENMAGIE')]);
    $vamp['character']['circle'] = 15;
    $vamp['character']['mana'] = 100;
    $vamp['character']['spellsKnown']['REGENERATION'] = 100;
    $r = Magic::cast($vamp, 'REGENERATION', null, $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0127', 'not for vampires');
});

check('witchcraft: shock, poison bolt, open, steal water, life bond, self hypnosis', function () use ($goblin) {
    rng_seed(42);
    $me = master(['HEXEREI']);
    $c = &$me['character'];
    $level = room();
    $mons = [];
    [$attack, [$min, $max]] = [Combat::meleeAttack($c), Combat::damageRange($c)];
    castUntil($me, 'SHOCK', null, $level, $mons, fn($c) => Magic::enchantment($c, 'SHOCK') > 0);
    $p = Magic::enchantment($c, 'SHOCK');
    ok(Combat::meleeAttack($c) === $attack + 10 * $p && Combat::damageRange($c) === [$min + $p, $max + $p], 'shock');

    $mons = ['8,5' => $goblin(8, 5)];
    castUntil($me, 'POISON_BOLT', [8, 5], $level, $mons, fn($c, $m) => ($m['8,5']['poison'] ?? 0) > 0);
    ok($mons['8,5']['poison'] >= 5, 'poisoned');

    $level->setTile(5, 7, F('EMPTY'), F('DOOR2'), 0);
    $level->setTile(7, 5, F('EMPTY'), F('BLUECHEST1'));
    $level->setTile(5, 3, F('EMPTY'), F('PORTCULIS2'));
    $r = Magic::cast($me, 'OPEN', [3, 5], $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_1049', 'nothing to open');
    castUntil($me, 'OPEN', [5, 7], $level, $mons, fn() => $level->stat1[$level->idx(5, 7)] === 2);
    castUntil($me, 'OPEN', [7, 5], $level, $mons, fn() => $level->fg[$level->idx(7, 5)] === F('BLUECHEST2'));
    castUntil($me, 'OPEN', [5, 3], $level, $mons, fn() => $level->fg[$level->idx(5, 3)] === F('PORTCULIS1'));
    $level->setTile(5, 7, F('EMPTY'), F('DOOR2'), 1);
    $r = castUntil($me, 'OPEN', [5, 7], $level, $mons, fn() => true);
    ok($level->stat1[$level->idx(5, 7)] === 1, 'a reinforced door stays locked');
    $level->clearTile(5, 7);

    $mons = ['5,7' => $goblin(5, 7)];
    $r = castUntil($me, 'STEAL_WATER', [5, 7], $level, $mons, fn() => true);
    ok($mons['5,7']['hp'] === 50, 'goblins have no water');
    $mons = ['5,7' => ['kind' => 'monsters/grapplevines/'] + $goblin(5, 7, 500)];
    $c['thirst'] = 500;
    castUntil($me, 'STEAL_WATER', [5, 7], $level, $mons, fn($c) => $c['thirst'] < 500);
    ok($mons['5,7']['hp'] < 500, 'the plant lost water');

    castUntil($me, 'LIFEBOND', null, $level, $mons, fn($c) => Magic::enchantment($c, 'LIFEBOND') > 0);
    castUntil($me, 'SELF_HYPNOSIS', null, $level, $mons, fn($c) => Magic::enchantment($c, 'SELF_HYPNOSIS') > 0);
    [$c['hunger'], $c['thirst'], $c['hungerFraction'], $c['thirstFraction'], $c['poison']] = [0, 0, 0, 0, 0];
    Inventory::endTurn($c, 'Merlin');
    Inventory::endTurn($c, 'Merlin');
    ok($c['hunger'] === 1 && $c['thirst'] === 1, "half the hunger and thirst: {$c['hunger']} {$c['thirst']}");
});

function scroll(string $key): array
{
    $item = Items::spawn(Items::id('SCHRIFTROLLE'));
    $item['status'] = Magic::spell($key)['id'];
    $item['power'] = 7;
    return $item;
}

check('scrolls: the spell without mana, schools or circle, always a plain success', function () use ($goblin) {
    $me = mage([]);                                   // circle 1, no fire magic
    $c = &$me['character'];
    $c['mana'] = 0;
    $level = room();
    $monsters = ['7,5' => $goblin(7, 5, 200)];
    ok(!Magic::canCast($c, 'SPARK'), 'precondition: cannot cast a spark');
    $known = $c['spellsKnown'];
    $r = Magic::castScroll($me, scroll('SPARK'), [7, 5], $level, $monsters, []);
    ok($r['cast'] && $r['special'] === 1, 'scroll spell not cast: ' . json_encode($r['events']));
    ok($monsters['7,5']['hp'] < 200, 'the spark did no damage');
    ok($c['mana'] === 0, 'mana was spent');
    ok($c['spellsKnown']['SPARK'] === $known['SPARK'] + 5 && !Magic::canCast($c, 'SPARK'), 'reading a scroll trains the spell, but does not teach it');

    $r = Magic::castScroll($me, scroll('EARTHEN_STRENGTH'), null, $level, $monsters, []);
    $e = array_values(array_filter($c['enchantments'] ?? [], fn($e) => $e['spell'] === 'EARTHEN_STRENGTH'))[0] ?? null;
    ok($r['special'] === 1 && $e && $e['source'] === -1, 'scroll enchantment from source -1: ' . json_encode($c['enchantments'] ?? []));
    ok($e['power'] === 3 + intdiv(7, 4) && $e['duration'] === Magic::spell('EARTHEN_STRENGTH')['duration'] * 7,
        "the scroll's own spell level 7: " . json_encode($e));

    $r = Magic::castScroll($me, scroll('SPARK'), [8, 8], $level, $monsters, []);   // not in a straight line
    ok($r['special'] <= 0, 'a spark without a target used the scroll up');
});

check('scroll lore: one spell per circle from scrolls, cast with slow training', function () use ($S) {
    $c = mage($S('SCROLLORE'))['character'];
    $c['circle'] = 3;
    ok(Magic::learnScrollSpell($c, scroll('SPARK')) === 'MESSAGE_0483', 'spark not learned');
    ok(Magic::canCast($c, 'SPARK'), 'learned spark cannot be cast');
    $l1 = Magic::spell('SPARK')['level'];
    $other = array_key_first(array_filter(Magic::all(),
        fn($s, $k) => $s['level'] === $l1 && ($s['school'] ?? null) !== null && !Magic::canCast($c, $k), ARRAY_FILTER_USE_BOTH));
    ok($other !== null && Magic::learnScrollSpell($c, scroll($other)) === 'MESSAGE_0482', "a second spell of circle $l1 ($other)");
    $high = array_key_first(array_filter(Magic::all(), fn($s) => $s['level'] > 3 && ($s['school'] ?? null) !== null));
    ok(Magic::learnScrollSpell($c, scroll($high)) === null, 'a spell above the circle');
    ok(Magic::learnScrollSpell(mage([])['character'], scroll('SPARK')) === null, 'without scroll lore');

    $me = mage($S('SCROLLORE'));
    $me['character']['learned'] = ['SPARK' => 'SCROLL'];
    $me['character']['spellsKnown']['SPARK'] = 50;
    $me['character']['mana'] = 50;
    $level = room();
    $monsters = [];
    Magic::cast($me, 'SPARK', [7, 5], $level, $monsters, []);
    ok($me['character']['spellsKnown']['SPARK'] === 51, 'training not 1: ' . $me['character']['spellsKnown']['SPARK']);
});

check('free magic: a spell of every circle, chosen from any school but the bard songs', function () use ($S) {
    $c = Character::build($S('FREIE_MAGIE', 'MAGIELEHRE'));
    ok(($c['freeMagic'] ?? null) === range(1, $c['circle']), 'circles waiting: ' . json_encode($c['freeMagic'] ?? null));
    $next = Magic::freeMagicNext($c);
    ok($next['circle'] === 1 && in_array('SPARK', $next['choices'], true), 'spark is a choice in circle 1');
    ok(!array_filter($next['choices'], fn($k) => in_array(Magic::spell($k)['school'] ?? null, [null, 'BARD'], true) || Magic::canCast($c, $k)),
        'bard songs, special or castable spells offered');
    Magic::learnFreeMagic($c, 'SPARK');
    ok(Magic::canCast($c, 'SPARK') && $c['learned']['SPARK'] === 'FREE', 'spark not learned');
    ok(Magic::freeMagicNext($c)['circle'] === 2, 'circle 2 is next');
    $threw = false;
    try { Magic::learnFreeMagic($c, 'SPARK'); } catch (GameError) { $threw = true; }
    ok($threw, 'a spell of the wrong circle');
});

check('sight and level spells: the automap, vanish, star money, rain, aurora, exorcism, midas touch', function () use ($goblin) {
    rng_seed(11);
    $me = master([]);
    $c = &$me['character'];
    $c['learned'] = array_fill_keys(array_keys(Magic::all()), 'FREE');     // every spell at hand
    $level = room();
    $mons = [];
    foreach (['STARSIGHT' => 3, 'SENSE_EARTH' => 4, 'FIND_NEXUS' => 5, 'FIND_SANCTUM' => 6] as $key => $mode) {
        $r = castUntil($me, $key, null, $level, $mons, fn() => true);
        $maps = array_filter(array_map(fn($e) => json_decode($e[1] ?? '', true)['map'] ?? null, $r['events']));
        ok($r['special'] < 1 || in_array($mode, $maps, true), "$key: no map $mode");
    }

    $r = castUntil($me, 'VANISH', null, $level, $mons, fn() => true);
    ok($r['special'] < 1 || (!empty($r['moved']) && !$level->isImpassable($me['x'], $me['y'])), 'vanish');
    [$me['x'], $me['y']] = [5, 5];

    castUntil($me, 'STAR_MONEY', null, $level, $mons, fn() => in_array(F('GOLD'), $level->fg, true));
    $gold = count(array_filter($level->fg, fn($f) => $f === F('GOLD')));
    ok($gold >= 2, "star money: $gold piles");

    $level->setTile(3, 3, F('EMPTY'), F('FIRE2'));
    castUntil($me, 'RAIN', null, $level, $mons, fn() => $level->getFg(3, 3) !== F('FIRE2'));
    ok(in_array(F('TRICKLE'), $level->fg, true), 'no trickles after the rain');

    $mons = ['7,5' => $goblin(7, 5), '6,6' => ['kind' => 'monsters/skeleton/', 'x' => 6, 'y' => 6, 'hp' => 50, 'status' => 1, 'skilldrop' => 0, 'id' => 2]];
    castUntil($me, 'AURORA', null, $level, $mons, fn($c, $m) => $m['7,5']['status'] === Monsters::STATUS_BLIND || $m['6,6']['status'] === Monsters::STATUS_BLIND);
    $r = castUntil($me, 'EXORCISM', null, $level, $mons, fn($c, $m) => !empty($m['6,6']['dead']));
    ok(empty($mons['7,5']['dead']), 'exorcism killed a goblin');

    $c['inventory'] = [];
    Inventory::add($c, Items::spawn(Items::id('LONGSWORD')));
    $gold = $me['gold'] = 0;
    castUntil($me, 'MIDAS_TOUCH', null, $level, $mons, fn($c) => !$c['inventory'], 0);
    ok($me['gold'] > 0, 'midas touch gave no gold');
});

check('freeze water, lava to rock, dig treasure; true light, sense traps, blessings of the stars', function () {
    rng_seed(5);
    $me = master([]);
    $c = &$me['character'];
    $c['learned'] = array_fill_keys(array_keys(Magic::all()), 'FREE');
    $level = room();
    $mons = [];
    for ($x = 7; $x <= 9; $x++) for ($y = 4; $y <= 6; $y++) $level->setTile($x, $y, F('WATER'));
    $r = Magic::cast($me, 'FREEZE_WATER', [5, 8], $level, $mons, []);
    ok(!$r['cast'] && $r['events'][0][0] === 'MESSAGE_0952', 'no water there');
    castUntil($me, 'FREEZE_WATER', [8, 5], $level, $mons, fn() => $level->getBg(8, 5) === F('FROZEN_WATER'));
    ok($level->getBg(7, 5) === F('FROZEN_WATER'), 'only one tile froze');

    $level->setTile(5, 8, F('LAVA'));
    castUntil($me, 'LAVA_TO_ROCK', [5, 8], $level, $mons, fn() => $level->getBg(5, 8) === F('CAVE2_EMPTY'));

    $level->setTile(3, 5, F('EMPTY'), F('HIDDEN_TREASURE2'), F('CHEST'), 0);
    castUntil($me, 'DIG_TREASURE', [3, 5], $level, $mons, fn() => $level->getFg(3, 5) === F('CHEST'));

    castUntil($me, 'TRUE_LIGHT', null, $level, $mons, fn($c) => Magic::enchantment($c, 'TRUE_LIGHT') > 0);
    $find = Traps::findSkill($c, 1);
    castUntil($me, 'SENSE_TRAPS', null, $level, $mons, fn($c) => Magic::enchantment($c, 'SENSE_TRAPS') > 0);
    ok(Traps::findSkill($c, 1) > $find || $find >= 90, 'sense traps did not help');
    $str = Character::strength($c);
    castUntil($me, 'BLESSINGS_OF_THE_STARS', null, $level, $mons, fn($c) => Magic::enchantment($c, 'BLESSINGS_OF_THE_STARS') > 0);
    ok(Character::strength($c) === $str + Magic::enchantment($c, 'BLESSINGS_OF_THE_STARS'), 'blessings: strength');
});

check('invisibility: monsters mostly miss, attacking or casting disrupts it for a turn', function () use ($goblin) {
    rng_seed(8);
    $me = master([]);
    $c = &$me['character'];
    $c['learned'] = array_fill_keys(array_keys(Magic::all()), 'FREE');
    $level = room();
    $mons = [];
    castUntil($me, 'INVISIBILITY', null, $level, $mons, fn($c) => Magic::invisible($c));
    $c['life'] = $c['maxLife'] = 9999;
    $missed = 0;
    for ($i = 0; $i < 100; $i++) {
        $e = Combat::monsterAttack($c, 'Merlin', $goblin(6, 5));
        if (($e[0][0] ?? '') === 'MESSAGE_0444') $missed++;
    }
    ok($missed > 60 && $missed < 95, "invisible: $missed of 100 attacks lost the target");
    $m = $goblin(6, 5);
    Combat::playerAttack($c, 'Merlin', $m, 1);
    ok(!Magic::invisible($c), 'attacking did not disrupt the invisibility');
    Magic::tick($c);
    ok(Magic::invisible($c), 'invisible again after a turn');
});

check('dark mana and dead man\'s gold on a skeleton in the water: the water stays', function () {
    $me = master([]);
    $me['character']['learned'] = array_fill_keys(array_keys(Magic::all()), 'FREE');
    $level = room();
    $mons = [];
    $level->setTile(5, 5, F('WATER'), F('WATER_SKELETON'));
    $me['character']['mana'] = 10;
    castUntil($me, 'DARK_MANA', null, $level, $mons, fn($c) => $level->getFg(5, 5) === 0);
    ok($level->getBg(5, 5) === F('WATER'), 'dark mana: ' . $level->getBg(5, 5));
    $level->setTile(5, 3, F('WATER'), F('WATER_SKELETON'));
    castUntil($me, 'DEAD_MANS_GOLD', [5, 3], $level, $mons, fn($c) => $level->getFg(5, 3) === 0);
    ok($level->getBg(5, 3) === F('WATER_GOLD'), 'dead man\'s gold: ' . $level->getBg(5, 3));
});

require_once __DIR__ . '/../lib/game.php';
check('charm, the call of the siren, talk to animals: monsters become friends; friends fight the others', function () use ($goblin) {
    rng_seed(21);
    $me = master(['ILLUSIONSMAGIE', 'WASSERMAGIE', 'DRUIDENMAGIE']);
    $level = room();
    $mons = ['8,5' => $goblin(8, 5), '5,8' => ['kind' => 'monsters-extended/pig/'] + $goblin(5, 8)];
    castUntil($me, 'CHARM', [8, 5], $level, $mons, fn($c, $m) => $m['8,5']['status'] === Monsters::STATUS_FRIEND);
    ok($mons['8,5']['duration'] === 0, 'a charm lasts for ever');
    $c = $me['character'];
    ok(Combat::monsterAttack($c, 'Merlin', $mons['8,5']) === [], 'a friend attacks');
    ok(!MonsterRanged::canAct($mons['8,5']), 'a friend shoots');

    // talk to animals: not on a goblin; the pig becomes a friend and shows the way out, or is alert
    $mons['5,2'] = $goblin(5, 2);
    for ($i = 0, $msgs = []; $i < 30 && !in_array('MESSAGE_0189', $msgs, true); $i++) {
        $msgs = array_column(Magic::cast($me, 'TALK_TO_ANIMALS', [5, 2], $level, $mons, [])['events'], 0);
    }
    ok(in_array('MESSAGE_0189', $msgs, true) && $mons['5,2']['status'] === Monsters::STATUS_NORMAL, 'talked to a goblin');
    $r = castUntil($me, 'TALK_TO_ANIMALS', [5, 8], $level, $mons, fn($c, $m) => $m['5,8']['status'] !== Monsters::STATUS_NORMAL);
    $msgs = array_column($r['events'], 0);
    ok($mons['5,8']['status'] === Monsters::STATUS_FRIEND ? in_array('MESSAGE_0603', $msgs, true) : in_array('MESSAGE_0599', $msgs, true),
        'talk: ' . json_encode($msgs));

    // the siren: all around, for a while
    $mons = ['6,5' => $goblin(6, 5), '5,4' => $goblin(5, 4)];
    castUntil($me, 'CALL_OF_THE_SIREN', null, $level, $mons, fn($c, $m) => $m['6,5']['status'] === Monsters::STATUS_FRIEND
        && $m['5,4']['status'] === Monsters::STATUS_FRIEND);
    ok($mons['6,5']['duration'] >= 12, 'siren duration ' . $mons['6,5']['duration']);

    // a friend hits a neighbour: 10..90 %, the goblin (attack 2, defence 1) at 10 %
    $hits = 0;
    for ($i = 0; $i < 400; $i++) {
        $t = $goblin(7, 5, 1000);
        [$ev, $killed] = Combat::charmedAttack($mons['6,5'], $t, 1);
        if ($t['hp'] < 1000 || $ev[0][0] === 'MESSAGE_DAMAGE_TAKEN') $hits++;
        ok(!$killed, 'killed with 1000 hp');
    }
    ok($hits > 15 && $hits < 70, "hits $hits of 400");
    $t = $goblin(7, 5, 1);
    for ($i = 0; $i < 200 && $t['hp'] >= 1; $i++) [, $killed] = Combat::charmedAttack($mons['6,5'], $t, 1);
    ok($killed, 'never killed');
});

check('shapes: life a third / half / four times, own armour, steps and sight; one shape at a time; back again', function () use ($goblin) {
    rng_seed(31);
    $me = master(['SCHWARZE_MAGIE', 'DRUIDENMAGIE', 'HEXEREI']);
    $c = &$me['character'];
    $c['maxLife'] = $c['life'] = 30;
    $c['strength'] = $c['dexterity'] = 5;
    $level = room();
    $mons = [];
    castUntil($me, 'BATSHAPE', null, $level, $mons, fn($c) => Character::shape($c) === 'BATSHAPE');
    ok($c['life'] === 10 && Character::maxLife($c) === 10, 'bat life ' . $c['life'] . '/' . Character::maxLife($c));
    ok(Character::strength($c) === 1 && Character::dexterity($c) === 11, 'bat strength/dexterity');
    ok(Inventory::armour($c)[0] === 0 && Inventory::armour($c)[1] === 4, 'bat armour');
    $empty = $c;
    $empty['inventory'] = [];                                       // the backpack still weighs (encumbrance)
    ok(GameService::maxSpeed($empty) === 10, 'bat steps ' . GameService::maxSpeed($empty));
    ok(Character::shapeRow($c) === 4, 'bat picture');

    // the dragon replaces the bat: back to 30 first, then four times (at most three times the maximum)
    castUntil($me, 'DRAGONSHAPE', null, $level, $mons, fn($c) => Character::shape($c) === 'DRAGONSHAPE');
    ok(count(array_filter($c['enchantments'], fn($e) => isset(Character::SHAPES[$e['spell']]))) === 1, 'two shapes');
    ok(Character::maxLife($c) === 90 && $c['life'] === 90, 'dragon life ' . $c['life'] . '/' . Character::maxLife($c));
    ok(Character::strength($c) === 25 && Inventory::armour($c)[1] === 12, 'dragon strength/armour');

    // the dragon ends: a quarter of the life
    foreach ($c['enchantments'] as &$e) if ($e['spell'] === 'DRAGONSHAPE') $e['duration'] = 1;
    unset($e);
    Magic::tick($c);
    ok(Character::shape($c) === null && $c['life'] === 22 && Character::maxLife($c) === 30, 'back: ' . $c['life']);

    // a cat hunts rats: +30 attack, +3 damage
    castUntil($me, 'CATSHAPE', null, $level, $mons, fn($c) => Character::shape($c) === 'CATSHAPE');
    ok($c['life'] === 11, 'cat life ' . $c['life']);
    $rat = ['kind' => 'monsters/giantrat/'] + $goblin(6, 5, 1000);
    $gob = $goblin(6, 5, 1000);
    [$hitsRat, $hitsGob] = [0, 0];
    for ($i = 0; $i < 300; $i++) {
        $r = $rat; $g = $gob;
        Combat::playerAttack($c, 'Merlin', $r, 1);
        Combat::playerAttack($c, 'Merlin', $g, 1);
        $hitsRat += $r['hp'] < 1000;
        $hitsGob += $g['hp'] < 1000;
    }
    ok($hitsRat > $hitsGob, "cat vs rat $hitsRat, vs goblin $hitsGob");
});

check('sneaking: the chance, shapes, sleeping and alert monsters', function () use ($goblin) {
    rng_seed(41);
    $thief = mage([Skills::id('SCHLEICHEN')])['character'];
    $thief['dexterity'] = 5;
    $thief['luck'] = 0;
    foreach ($thief['inventory'] as &$i) $i['equipped'] = false;
    unset($i);
    ok(Character::sneakSkill($thief) === 75, 'stealth: 25 + 10 per dexterity, got ' . Character::sneakSkill($thief));
    $plain = mage([])['character'];
    $plain['dexterity'] = 5;
    $plain['luck'] = 0;
    foreach ($plain['inventory'] as &$i) $i['equipped'] = false;
    unset($i);
    ok(Character::sneakSkill($plain) === 25, 'without: 5 per dexterity, got ' . Character::sneakSkill($plain));
    $plain['enchantments'] = [['spell' => 'CATSHAPE', 'power' => 1, 'duration' => 5, 'source' => 0]];
    ok(Character::sneakSkill($plain) === 70, 'cat 70 %');
    $plain['enchantments'] = [['spell' => 'DRAGONSHAPE', 'power' => 1, 'duration' => 5, 'source' => 0]];
    ok(Character::sneakSkill($plain) === 0, 'dragon 0 %');

    $sleeping = ['status' => Monsters::STATUS_ASLEEP] + $goblin(6, 5);
    $alert = ['status' => Monsters::STATUS_ALERT] + $goblin(6, 5);
    $big = ['kind' => 'monsters/toad/'] + $goblin(6, 5);
    ok(!Character::sneaksPast($thief, $sleeping), 'not sneaking, yet past');
    $thief['sneaking'] = true;
    for ($n = 0, $past = 0; $n < 100; $n++) $past += Character::sneaksPast($thief, $sleeping);
    ok($past === 100, "75 + 40 for sleeping, capped at 100: $past");
    for ($n = 0, $past = 0; $n < 100; $n++) $past += Character::sneaksPast($thief, $alert);
    ok($past === 0, "past an alert monster: $past");
    for ($n = 0, $past = 0; $n < 100; $n++) $past += Character::sneaksPast($thief, $big);
    ok($past === 0, "past a level 200 monster: $past");
    $empty = $thief;
    $empty['inventory'] = [];
    $speed = GameService::maxSpeed(['sneaking' => false] + $empty);
    ok(GameService::maxSpeed($empty) === $speed - intdiv($speed, 3), 'sneaking: a third fewer steps');
});

check('skills as spells: first aid, leylines (no turn, once per level), the vampire bat (four times)', function () {
    $me = mage([Skills::id('HEILKUNDE'), Skills::id('LEYKONTAKT'), Skills::id('VAMPIRISM')]);
    $c = &$me['character'];
    $level = room();
    $mons = [];
    $c['maxLife'] = 30;
    $c['life'] = 10;
    $r = Magic::cast($me, 'FIRST_AID', null, $level, $mons, []);
    ok($c['life'] === 30 && !$r['endsTurn'], 'first aid: ' . $c['life']);
    $c['life'] = 10;
    $r = Magic::cast($me, 'FIRST_AID', null, $level, $mons, []);
    ok($c['life'] === 10 && in_array('MESSAGE_0049', array_column($r['events'], 0), true), 'twice on one level');

    $c['maxMana'] = 20;
    $c['mana'] = 3;
    $c['enchantments'] = [['spell' => 'CATSHAPE', 'power' => 1, 'duration' => 5, 'source' => 0]];
    $c['life'] = 15;                                                // half of 30 as a cat
    Magic::cast($me, 'LEYLINES', null, $level, $mons, []);
    ok($c['mana'] === 20 && $c['enchantments'] === [] && $c['life'] === 30, 'leylines: ' . json_encode([$c['mana'], $c['life']]));

    for ($n = 0; $n < 4; $n++) {
        $r = Magic::cast($me, 'BATSHAPE_VAMPIRE', null, $level, $mons, []);
        ok(Character::shape($c) === 'BATSHAPE' && $r['endsTurn'], "bat $n");
    }
    $r = Magic::cast($me, 'BATSHAPE_VAMPIRE', null, $level, $mons, []);
    ok(in_array('MESSAGE_0049', array_column($r['events'], 0), true), 'a fifth bat');
    ok(!Magic::canCast(mage([])['character'], 'FIRST_AID'), 'first aid without the skill');
});

check('spell weaving: + (level - 1) mana for weavable spells, durations and damage x level, reset after use', function () use ($goblin) {
    rng_seed(61);
    $me = master(['FEUERMAGIE', 'ZAUBERWEBEN']);
    $c = &$me['character'];
    $level = room();
    $mons = [];
    $base = Magic::cost($c, 'FIRESHIELD');
    $c['spellweaving'] = 4;
    ok(Magic::weaving($c) === 4 && Magic::cost($c, 'FIRESHIELD') === $base + 3, 'cost ' . Magic::cost($c, 'FIRESHIELD'));
    $plain = master(['FEUERMAGIE']);
    $plain['character']['spellweaving'] = 4;
    ok(Magic::weaving($plain['character']) === 1, 'weaving without the skill');

    castUntil($me, 'FIRESHIELD', null, $level, $mons, fn($c) => Magic::enchantment($c, 'FIRESHIELD') > 0);
    $woven = array_values(array_filter($c['enchantments'], fn($e) => $e['spell'] === 'FIRESHIELD'))[0]['duration'];
    castUntil($plain, 'FIRESHIELD', null, $level, $mons, fn($c) => Magic::enchantment($c, 'FIRESHIELD') > 0);
    $once = array_values(array_filter($plain['character']['enchantments'], fn($e) => $e['spell'] === 'FIRESHIELD'))[0]['duration'];
    ok($woven >= 4 * $once / 2 && $woven % 4 === 0, "duration $woven vs $once");

    // fireballs: 4 times the damage on average
    [$sumWoven, $sumPlain] = [0, 0];
    for ($i = 0; $i < 40; $i++) {
        $c['mana'] = 500;
        $plain['character']['mana'] = 500;
        $m1 = ['6,5' => $goblin(6, 5, 100000)];
        $m2 = ['6,5' => $goblin(6, 5, 100000)];
        Magic::cast($me, 'FIREBALL', [6, 5], $level, $m1, []);
        Magic::cast($plain, 'FIREBALL', [6, 5], $level, $m2, []);
        $sumWoven += 100000 - $m1['6,5']['hp'];
        $sumPlain += 100000 - $m2['6,5']['hp'];
    }
    ok($sumWoven > 2.5 * $sumPlain, "fireball damage $sumWoven vs $sumPlain");

    // reset after use: back to 1 after a weavable spell
    $c['weaveReset'] = 'USE';
    $c['spellweaving'] = 3;
    castUntil($me, 'FIRESHIELD', null, $level, $mons, fn($c) => ($c['spellweaving'] ?? 1) === 1);
    ok($c['spellweaving'] === 1, 'not reset');
});

check('summoning school: heal creature (creatures only), remove runes around', function () {
    rng_seed(91);
    $me = master(['BESCHWOERER']);
    $me['character']['circle'] = 15;
    $level = room();
    $mons = [];
    Magic::$players = [7 => ['id' => 7, 'name' => 'Bob', 'depth' => 1, 'x' => 7, 'y' => 5, 'character' => ['life' => 5, 'maxLife' => 50, 'skills' => []]],
        8 => ['id' => 8, 'name' => 'Skelett', 'depth' => 1, 'x' => 5, 'y' => 7, 'character' => ['life' => 5, 'maxLife' => 50, 'skills' => [], 'creature' => 'SKELETON']]];
    $r = Magic::cast($me, 'HEAL_CREATURE', [7, 5], $level, $mons, []);
    ok(in_array('MESSAGE_0246', array_column($r['events'], 0), true) && Magic::$players[7]['character']['life'] === 5, 'healed a person');
    castUntil($me, 'HEAL_CREATURE', [5, 7], $level, $mons, fn() => Magic::$players[8]['character']['life'] > 5);
    $level->setTile(6, 7, F('EMPTY'), F('RUNE2'));
    castUntil($me, 'REMOVE_RUNES', null, $level, $mons, fn() => $level->getFg(6, 7) === 0);
    Magic::$players = [];
});

check('sleep powder (an item): asleep without a roll, not the sleepless; nightmare kills only the sleeping', function () use ($goblin) {
    rng_seed(5);
    $me = master(['ILLUSIONSMAGIE']);
    $level = room();
    $mons = ['8,5' => $goblin(8, 5), '5,8' => $goblin(5, 8)];
    $r = Magic::cast($me, 'SLEEP_POWDER', [8, 5], $level, $mons, [], null, 12);
    ok($mons['8,5']['status'] === Monsters::STATUS_ASLEEP, 'asleep at once');
    $bolt = array_values(array_filter(array_map(fn($e) => json_decode($e[1] ?? '{}', true)['bolt'] ?? null, $r['events'])))[0] ?? null;
    ok($bolt && array_slice($bolt, 6) === [4, 6], 'the powder flies (projektile.png col 4, row 6): ' . json_encode($bolt));
    $mons['8,5']['kind'] = 'monsters/skeleton/';
    $mons['8,5']['status'] = Monsters::STATUS_NORMAL;
    $def = Monsters::get('monsters/skeleton/');
    $r = Magic::cast($me, 'SLEEP_POWDER', [8, 5], $level, $mons, [], null, 12);
    if (Monsters::hasTrait($def, 'SLEEPIMMUNE')) ok($mons['8,5']['status'] === Monsters::STATUS_NORMAL && in_array('MESSAGE_0480', array_column($r['events'], 0), true), 'the sleepless');
    // nightmare: an awake goblin is no target, a sleeping one dies
    $r = Magic::cast($me, 'NIGHTMARE', [5, 8], $level, $mons, []);
    ok(in_array('MESSAGE_1049', array_column($r['events'], 0), true) && empty($mons['5,8']['dead']), 'awake: no target');
    $mons['5,8']['status'] = Monsters::STATUS_ASLEEP;
    castUntil($me, 'NIGHTMARE', [5, 8], $level, $mons, fn($c, $m) => !empty($m['5,8']['dead']));
});

check('swarm: insects for a while, half defense; toad: weak living monsters only', function () use ($goblin) {
    rng_seed(7);
    $me = master(['DRUIDENMAGIE', 'HEXEREI']);
    $level = room();
    $mons = ['8,5' => $goblin(8, 5), '5,8' => $goblin(5, 8, 1), '2,5' => $goblin(2, 5, 1)];
    castUntil($me, 'SWARM', [8, 5], $level, $mons, fn($c, $m) => $m['8,5']['status'] === Monsters::STATUS_SWARM);
    ok($mons['8,5']['duration'] > 0 && $mons['8,5']['duration'] <= 99, 'duration ' . $mons['8,5']['duration']);
    castUntil($me, 'TOAD', [5, 8], $level, $mons, fn($c, $m) => $m['5,8']['kind'] === 'monsters/toad/');
    ok($mons['5,8']['hp'] === 1 && $mons['5,8']['skilldrop'] === 0 && $mons['5,8']['id'] === 1, 'a toad with 1 life, same id');
    $mons['2,5']['kind'] = 'monsters/skeleton/';
    for ($i = 0; $i < 20; $i++) {
        $r = Magic::cast($me, 'TOAD', [2, 5], $level, $mons, []);
        if (in_array('MESSAGE_0200', array_column($r['events'], 0), true)) break;
    }
    ok($i < 20 && $mons['2,5']['kind'] === 'monsters/skeleton/', 'undead stay');
    // too strong: more life than power x 10
    $mons['2,5'] = $goblin(2, 5, 5000);
    for ($i = 0; $i < 20; $i++) Magic::cast($me, 'TOAD', [2, 5], $level, $mons, []);
    ok($mons['2,5']['kind'] === 'monsters/goblin/', 'too strong');
});

check('create broomstick, telekinesis needs something to fetch, stone to flesh', function () {
    rng_seed(9);
    $me = master(['HEXEREI', 'ILLUSIONSMAGIE', 'ERDMAGIE']);
    $level = room();
    $mons = [];
    castUntil($me, 'CREATE_BROOMSTICK', null, $level, $mons, fn($c) => in_array('BESEN', array_map(fn($it) => Items::get($it['id'])['key'], array_filter($c['inventory'] ?? [])), true));
    $r = Magic::cast($me, 'TELEKINESIS', [8, 5], $level, $mons, []);
    ok(in_array('MESSAGE_1049', array_column($r['events'], 0), true) && !isset($r['telekinesis']), 'nothing there');
    $level->setTile(8, 5, F('EMPTY'), F('GOLD'));
    $r = castUntil($me, 'TELEKINESIS', [8, 5], $level, $mons, fn() => true);
    for ($i = 0; $i < 30 && !isset($r['telekinesis']); $i++) $r = Magic::cast($me, 'TELEKINESIS', [8, 5], $level, $mons, []);
    ok(($r['telekinesis'] ?? null) === [8, 5], 'the gold comes');
    Magic::$floorItems = ['3,5' => true];
    for ($i = 0, $r = []; $i < 30 && !isset($r['telekinesis']); $i++) $r = Magic::cast($me, 'TELEKINESIS', [3, 5], $level, $mons, []);
    ok(($r['telekinesis'] ?? null) === [3, 5], 'an item on the floor');
    Magic::$floorItems = [];
    Magic::$players = [7 => ['id' => 7, 'name' => 'Bob', 'depth' => 1, 'x' => 7, 'y' => 5,
        'character' => ['life' => 0, 'dead' => true, 'petrified' => 23, 'maxLife' => 50, 'skills' => []]]];
    castUntil($me, 'STONE_TO_FLESH', [7, 5], $level, $mons, fn() => !isset(Magic::$players[7]['character']['petrified']));
    $b = Magic::$players[7]['character'];
    ok($b['life'] === 23 && $b['dead'] === false, 'alive with the old life');
    $r = Magic::cast($me, 'STONE_TO_FLESH', [7, 5], $level, $mons, []);
    ok(in_array('MESSAGE_1049', array_column($r['events'], 0), true), 'not petrified any more');
    Magic::$players = [];
});

echo $fail ? "\n$fail FAILED\n" : "\nall passed\n";
exit($fail ? 1 : 0);
