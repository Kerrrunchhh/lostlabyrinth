<?php
// Run: php web/server/tests/ranged_test.php   (no database needed)
// Ranged combat of the players: bows, slings, ammunition, zen archery, arcane shot, enchanted arrows.

require_once __DIR__ . '/../lib/labyrinth.php';
require_once __DIR__ . '/../lib/character.php';
require_once __DIR__ . '/../lib/ranged.php';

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

/** An archer at (5, 5) facing right, with the given items equipped (key => amount, -1 = default) */
function archer(array $skills, array $items): array
{
    $c = Character::build($skills);
    $c['inventory'] = [];
    foreach ($items as $key => $amount) {
        $item = Items::spawn(Items::id($key), $amount);
        $item['equipped'] = true;
        $c['inventory'][] = $item;
    }
    return ['name' => 'Robin', 'x' => 5, 'y' => 5, 'face' => 1, 'depth' => 1, 'character' => $c];
}
function room(): Level
{
    $level = new Level(12, 1);
    for ($x = 0; $x <= 12; $x++) for ($y = 0; $y <= 12; $y++) {
        $level->setTile($x, $y, $x === 0 || $y === 0 || $x === 12 || $y === 12 ? F('WALL') : F('EMPTY'));
    }
    return $level;
}
function mon(string $kind, int $x, int $y, int $hp = 50): array
{
    return ['id' => 1, 'kind' => "monsters/$kind/", 'x' => $x, 'y' => $y, 'hp' => $hp, 'status' => Monsters::STATUS_NORMAL,
            'skilldrop' => 0, 'poison' => 0];
}
/** The 'shot' pictures of a result */
function shots(array $r): array
{
    $list = [];
    foreach ($r['events'] as [, $arg]) {
        $a = is_string($arg) && str_starts_with($arg, '{') ? json_decode($arg, true) : null;
        if (isset($a['shot'])) $list[] = $a['shot'];
    }
    return $list;
}
$msgs = fn(array $r): array => array_column($r['events'], 0);

check('values: ranged_basic, bow, arrows and ranged_final as in attributes.pbi', function () use ($S) {
    $me = archer([], ['BOGEN' => -1, 'PFEIL' => -1]);
    $c = $me['character'];
    $v = Ranged::values($c);
    $dex = Character::dexterity($c);
    // (4 + attack + bow 1 + arrows 0) * 10, no armour
    ok($v['attack'] === (4 + $c['attack'] + 1) * 10, 'attack ' . $v['attack']);
    ok($v['min'] === intdiv($dex, 2) + 3 + 1 && $v['max'] === $dex + 3 + 1, "damage {$v['min']}-{$v['max']}");
    ok($v['crit'] === min(30, Character::luck($c) + $dex + 10 + 5), 'crit ' . $v['crit']);
    ok($v['bow'] && $v['weapon'] === 0 && $v['ammo'] === 1, 'slots');

    $m = archer($S('BOGENSCHIESSEN'), ['BOGEN' => -1, 'PFEIL' => -1])['character'];
    ok(Ranged::values($m)['attack'] === $v['attack'] + 20 && Ranged::values($m)['min'] === $v['min'] + 2, 'bow mastery +2/+2');
    $m['curses'] = [['curse' => 'DES_ARES', 'duration' => 10]];
    ok(Ranged::values($m)['attack'] === 10, 'the curse of Ares: 10 %');
});

check('the sling needs stones or steel balls, bows need arrows', function () {
    ok(Ranged::values(archer([], ['SCHLEUDER' => -1, 'PFEIL' => -1])['character'])['ammo'] === null, 'sling with arrows');
    ok(Ranged::values(archer([], ['BOGEN' => -1, 'STEINE' => -1])['character'])['ammo'] === null, 'bow with stones');
    $v = Ranged::values(archer([], ['SCHLEUDER' => -1, 'STAHLKUGELN' => -1])['character']);
    ok($v['ammo'] === 1 && !$v['bow'], 'sling with steel balls');
    ok(Ranged::sprite($v, 'STAHLKUGELN', 1) === ['items', 96, 576, 32, 32], 'steel ball picture');
    ok(Ranged::sprite($v, 'STEINE', 1) === ['items', 62, 576, 18, 18], 'stone picture');
});

check('without bow or ammunition: MESSAGE_0014, the turn goes on', function () {
    $level = room();
    $mons = [];
    foreach ([[], ['BOGEN' => -1]] as $items) {
        $me = archer([], $items);
        $r = Ranged::fire($me, null, $level, $mons);
        ok($r['events'][0][0] === 'MESSAGE_0014' && !$r['endsTurn'], json_encode($r['events']));
    }
});

check('a shot flies in the facing direction to the first monster, uses one arrow', function () use ($msgs) {
    rng_seed(7);
    $level = room();
    $me = archer([], ['BOGEN' => -1, 'PFEIL' => -1]);
    $mons = ['8,5' => mon('goblin', 8, 5, 500), '10,5' => mon('goblin', 10, 5, 500)];
    $r = Ranged::fire($me, null, $level, $mons);
    ok($r['endsTurn'], 'turn ends');
    ok(shots($r) === [[5, 5, 8, 5, 1, 'projectiles', 32, 96, 32, 32]], 'arrow to the right ' . json_encode(shots($r)));
    ok($me['character']['inventory'][1]['amount'] === 9, 'one arrow used');
    $m = $msgs($r);
    ok(in_array('MESSAGE_hit', $m, true) || str_starts_with($m[1] ?? '', 'MESSAGE_0016'), json_encode($m));
    ok($mons['10,5']['hp'] === 500, 'the monster behind is safe');
});

check('walls stop the arrow in front of them; range 5', function () {
    $level = room();
    $mons = [];
    $me = archer([], ['BOGEN' => -1, 'PFEIL' => -1]);
    $me['x'] = 9;
    ok(shots(Ranged::fire($me, null, $level, $mons))[0] === [9, 5, 11, 5, 1, 'projectiles', 32, 96, 32, 32], 'stops before the wall');
    $me['x'] = 1;
    $me['face'] = 2;                                 // down: arrow picture (2, 3)
    ok(shots(Ranged::fire($me, null, $level, $mons))[0] === [1, 5, 1, 10, 1, 'projectiles', 64, 96, 32, 32], 'five tiles far');
});

check('aimed shot: only in a straight line, turns the shooter', function () {
    $level = room();
    $mons = ['5,2' => mon('goblin', 5, 2, 500)];
    $me = archer([], ['BOGEN' => -1, 'PFEIL' => -1]);
    try {
        Ranged::fire($me, [7, 7], $level, $mons);
        ok(false, 'diagonal target accepted');
    } catch (GameError) {
    }
    $r = Ranged::fire($me, [5, 2], $level, $mons);
    ok($me['face'] === 0 && shots($r)[0] === [5, 5, 5, 2, 1, 'projectiles', 0, 96, 32, 32], 'shot upwards ' . json_encode(shots($r)));
});

check('the last arrow: removed with MESSAGE_0263', function () use ($msgs) {
    $level = room();
    $mons = [];
    $me = archer([], ['BOGEN' => -1, 'PFEIL' => 1]);
    $r = Ranged::fire($me, null, $level, $mons);
    ok(count($me['character']['inventory']) === 1 && in_array('MESSAGE_0263', $msgs($r), true), json_encode($r['events']));
});

check('aiming arrows never miss; zen archery shoots twice', function () use ($S) {
    rng_seed(3);
    $level = room();
    $me = archer($S('ZEN_BOGEN'), ['BOGEN' => -1, 'PFEIL4' => -1]);
    $mons = ['7,5' => mon('goblin', 7, 5, 5000)];
    $r = Ranged::fire($me, null, $level, $mons);
    ok(count($r['hits']) === 2 && count(shots($r)) === 2, 'two hits ' . json_encode($r['events']));
    ok($me['character']['inventory'][1]['amount'] === 9, 'zen archery still costs one arrow');
    $me = archer([], ['BOGEN' => -1, 'PFEIL4' => -1]);
    ok(count(Ranged::fire($me, null, $level, $mons)['hits']) === 1, 'one shot without zen archery');
});

check('invulnerable monsters: only magic arrows hurt them', function () use ($msgs) {
    $level = room();
    $mons = ['7,5' => mon('poltergeist', 7, 5, 5000)];
    $me = archer([], ['BOGEN' => -1, 'PFEIL' => -1]);
    ok(in_array('MESSAGE_0736', $msgs(Ranged::fire($me, null, $level, $mons)), true), 'plain arrow');
    $me = archer([], ['BOGEN' => -1, 'PFEIL4' => -1]);         // aiming arrows: magic + true strike
    $r = Ranged::fire($me, null, $level, $mons);
    ok(count($r['hits']) === 1 && $mons['7,5']['hp'] < 5000, json_encode($r['events']));
});

check('exploding arrows burn the tiles around, freezing arrows leave an ice ray', function () {
    rng_seed(2);
    $level = room();
    $me = archer([], ['BOGEN' => -1, 'PFEIL1' => -1]);
    $mons = ['8,5' => mon('goblin', 8, 5, 5000), '8,6' => mon('goblin', 8, 6, 5000)];
    $r = Ranged::fire($me, null, $level, $mons);
    ok($mons['8,6']['hp'] < 5000, 'the neighbour burns: ' . json_encode($r['events']));
    $me = archer([], ['BOGEN' => -1, 'PFEIL3' => -1]);
    $mons = ['8,5' => mon('goblin', 8, 5, 5000), '6,5' => mon('goblin', 6, 5, 5000)];
    $me['x'] = 4;                                   // the goblin at 6 is hit first; the ray runs to it
    $r = Ranged::fire($me, null, $level, $mons);
    $fields = array_filter($r['events'], fn($e) => is_string($e[1]) && str_contains($e[1], '"field"'));
    ok(count($fields) === 2 && $mons['8,5']['hp'] === 5000, 'ice ray over 2 tiles: ' . count($fields));
});

check('poisoned arrows poison the monster', function () {
    $level = room();
    for ($seed = 1; $seed < 50; $seed++) {
        rng_seed($seed);
        $me = archer([], ['BOGEN' => -1, 'PFEIL2' => -1]);
        $mons = ['7,5' => mon('goblin', 7, 5, 5000)];
        $r = Ranged::fire($me, null, $level, $mons);
        if ($r['hits']) {
            ok($mons['7,5']['poison'] >= 5, 'poison ' . $mons['7,5']['poison']);
            return;
        }
    }
    ok(false, 'never hit');
});

check('arcane shot: 1 mana instead of an arrow, magical, only with the skill', function () use ($S, $msgs) {
    $level = room();
    $mons = ['7,5' => mon('poltergeist', 7, 5, 5000)];
    $me = archer([], ['BOGEN' => -1]);
    ok(Ranged::fire($me, null, $level, $mons, true)['events'][0][0] === 'MESSAGE_0014', 'without the skill');
    $me = archer($S('ARCANE_SHOT'), ['BOGEN' => -1]);
    $mana = $me['character']['mana'];
    $r = Ranged::fire($me, null, $level, $mons, true);
    ok($msgs($r)[0] === 'MESSAGE_0983' && $me['character']['mana'] === $mana - 1, 'mana ' . json_encode($r['events']));
    ok(!in_array('MESSAGE_0736', $msgs($r), true), 'hurts the invulnerable');
    ok(shots($r)[0][5] === 'projectiles' && shots($r)[0][7] === 320, 'arcane picture');
});

check('shooting makes the invisible visible', function () {
    $level = room();
    $mons = [];
    $me = archer([], ['BOGEN' => -1, 'PFEIL' => -1]);
    $me['character']['enchantments'] = [['spell' => 'INVISIBILITY', 'power' => 1, 'duration' => 10]];
    Ranged::fire($me, null, $level, $mons);
    ok(!Magic::invisible($me['character']), 'still invisible');
});

check('throwing: daggers, axes, spears, stones; throwing weapons skill; the weapon lands at the monster', function () use ($S, $msgs) {
    $level = room();
    $light = ['equipped' => true] + Items::spawn(Items::id('LAMPE1'));
    $me = archer([], []);
    $me['character']['inventory'] = [Items::spawn(Items::id('DAGGER')), Items::spawn(Items::id('STEINE'), 3), Items::spawn(Items::id('LONGSWORD')), $light];
    ok(Ranged::throwable($me['character']['inventory'][0]) && Ranged::throwable($me['character']['inventory'][1]), 'dagger and stones');
    ok(!Ranged::throwable($me['character']['inventory'][2]), 'a long sword is not throwable');
    ok(!Ranged::throwable(['duration' => 5] + Items::spawn(Items::id('DAGGER'))), 'a conjured dagger is not throwable');

    // nobody there, not in a straight line: nothing happens
    $mons = [];
    $r = Ranged::throwItem($me, 0, [7, 5], $level, $mons);
    ok(!$r['endsTurn'] && $msgs($r) === ['MESSAGE_0246'], 'nobody: ' . json_encode($msgs($r)));
    $mons = ['7,7' => mon('goblin', 7, 7, 500)];
    ok($msgs(Ranged::throwItem($me, 0, [7, 7], $level, $mons)) === ['MESSAGE_0233'], 'diagonal');

    // the dagger flies, the turn ends, it lands at the goblin
    $mons = ['7,5' => mon('goblin', 7, 5, 500)];
    $r = Ranged::throwItem($me, 0, [7, 5], $level, $mons);
    ok($r['endsTurn'], 'the turn goes on');
    ok(shots($r)[0] === [5, 5, 7, 5, 1, 'projectiles', 0, 0, 32, 32], 'dagger picture ' . json_encode(shots($r)));
    ok($r['thrown'][0] === 7 && $r['thrown'][1] === 5 && Items::get($r['thrown'][2]['id'])['key'] === 'DAGGER', 'lands at the goblin');
    ok(count($me['character']['inventory']) === 3, 'the dagger left the backpack');

    // a stone: one less, the last one gone
    $mons = ['5,8' => mon('goblin', 5, 8, 500)];
    $r = Ranged::throwItem($me, 0, [5, 8], $level, $mons);
    ok(!isset($r['thrown']) && $me['character']['inventory'][0]['amount'] === 2, 'one stone less');
    ok(shots($r)[0][5] === 'items', 'stone picture');

    // throwing weapons skill: +2 attack and damage, as bow mastery for bows; many hits at a sleeping goblin
    $hits = ['plain' => 0, 'skill' => 0];
    foreach (['plain' => [], 'skill' => $S('WURFWAFFEN')] as $k => $skills) {
        for ($i = 0; $i < 60; $i++) {
            $me = archer($skills, []);
            $me['character']['inventory'] = [Items::spawn(Items::id('SPEAR1')), $light];
            $mons = ['7,5' => ['status' => Monsters::STATUS_ASLEEP] + mon('goblin', 7, 5, 5000)];
            $r = Ranged::throwItem($me, 0, [7, 5], $level, $mons);
            if ($mons['7,5']['hp'] < 5000) $hits[$k]++;
        }
    }
    ok($hits['plain'] > 10 && $hits['skill'] > 10, 'spear throws hit: ' . json_encode($hits));
});

check('into the dark: half the shots at a monster out of the light miss (MESSAGE_BLIND_ATTACK); accuracy does not', function () use ($S, $msgs) {
    $level = room();
    $count = function (array $skills, bool $lamp) use ($level, $msgs): int {
        $blind = 0;
        for ($i = 0; $i < 80; $i++) {
            $me = archer($skills, ['BOGEN' => -1, 'PFEIL' => -1]);
            if ($lamp) $me['character']['inventory'][] = ['equipped' => true] + Items::spawn(Items::id('LAMPE1'));
            $mons = ['8,5' => mon('goblin', 8, 5, 5000)];
            $r = Ranged::fire($me, null, $level, $mons);
            if (in_array('MESSAGE_BLIND_ATTACK', $msgs($r), true)) $blind++;
        }
        return $blind;
    };
    $c = archer([], [])['character'];
    ok(!Ranged::canSee($c, 3, 0) && Ranged::canSee($c, 0, 0), 'no light: dark three tiles away');
    $c['enchantments'] = [['spell' => 'TRUE_LIGHT', 'power' => 1, 'duration' => 9, 'source' => 0]];
    ok(Ranged::canSee($c, 5, 5), 'the true light shows everything');
    $dark = $count([], false);
    ok($dark >= 20 && $dark <= 60, "dark shots missing: $dark of 80");
    ok($count([], true) === 0, 'with a lamp the goblin three tiles away is lit');
    ok($count($S('ACCURACY'), false) === 0, 'accuracy shoots into the dark');
});
echo $fail ? "\n$fail FAILED\n" : "\nall passed\n";
exit($fail ? 1 : 0);
