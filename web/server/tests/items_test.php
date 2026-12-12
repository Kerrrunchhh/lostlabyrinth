<?php
// Run: php web/server/tests/items_test.php   (no database needed)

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
$slotOf = fn(array $c, string $key) => array_search(Items::id($key), array_column($c['inventory'], 'id'), true);
$effects = Items::effects(12345);

check('item data from init_items.pbi', function () {
    $dagger = Items::get(Items::id('DAGGER'));
    ok($dagger['type'] === 'WEAPON' && $dagger['a2'] === 1 && $dagger['a3'] === 5, 'dagger');
    ok(Items::get(Items::id('FACKEL1'))['a1'] === 100, 'torch burns 100 turns');
    ok(Items::get(Items::id('BRANDY'))['type'] === 'ALCOHOLIC', 'items defined via ItemID = ...');
    ok(count(array_filter(Items::$byId, fn($i) => $i['type'] === 'POTION')) === 41, '41 potions');
});

check('potion and mushroom effects are shuffled per game', function () use ($effects) {
    ok(Items::effects(12345) === $effects, 'same seed, same effects');
    ok(Items::effects(54321) !== $effects, 'other game, other effects');
    $potions = array_filter($effects, fn($s, $id) => Items::get($id)['type'] === 'POTION', ARRAY_FILTER_USE_BOTH);
    ok(in_array('TRUE_HEALING', $potions, true), 'some potion heals');
});

check('starting equipment (InitializePlayer)', function () use ($S, $slotOf, $effects) {
    $c = Character::build([], $effects);
    $keys = array_map(fn($i) => Items::get($i['id'])['key'], $c['inventory']);
    foreach (['FACKEL1', 'HUEHNCHEN', 'WASSERSCHLAUCH', 'DAGGER', 'SCHLEUDER', 'STEINE'] as $k) ok(in_array($k, $keys, true), "has $k");
    ok($c['inventory'][$slotOf($c, 'FACKEL1')]['amount'] === 5, '5 torches');
    $healing = array_search('TRUE_HEALING', $effects, true);
    ok(in_array($healing, $c['known'], true) && $c['inventory'][$slotOf($c, 'STEINE') + 1]['id'] === $healing, 'known healing potions');

    $v = Character::build($S('VETERAN', 'VEGETARIAN'), $effects);
    ok($slotOf($v, 'TOFU') !== false && $slotOf($v, 'HUEHNCHEN') === false, 'vegetarian gets tofu');
    ok(Inventory::armour($v) === [4, 9, 6], 'veteran armour ' . json_encode(Inventory::armour($v)));
    ok($v['lore']['GOBLINOID'] === 2, 'veteran lore');
    ok(Combat::meleeAttack($v) === intdiv(50 * (50 - 6), 50), 'armour encumbrance lowers attack');

    // every selectable skill builds
    foreach (Skills::$data['skills'] as $s) if ($s['group'] > 0) Character::build([$s['id']], $effects);
});

check('stacking and the backpack limit', function () use ($effects) {
    $c = Character::build([], $effects);
    $n = count($c['inventory']);
    $slot = Inventory::add($c, Items::spawn(Items::id('FACKEL1'), 2));
    ok(count($c['inventory']) === $n && $c['inventory'][$slot]['amount'] === 7, 'torches stack');
    while (count($c['inventory']) < Inventory::size($c)) Inventory::add($c, Items::spawn(Items::id('LEDERRUESTUNG1')));
    ok(Inventory::add($c, Items::spawn(Items::id('HELM1'))) === null, 'full');
    ok(Inventory::add($c, Items::spawn(Items::id('FACKEL1'))) !== null, 'stack still fits');
});

check('light a torch: one of the stack burns down, then it is gone', function () use ($slotOf, $effects) {
    $c = Character::build([], $effects);
    $slot = $slotOf($c, 'FACKEL1');
    Inventory::toggleEquip($c, $slot);
    ok(Inventory::light($c) === 9 && Character::vision($c) > 50, 'lit');
    ok($c['inventory'][$slot]['amount'] === 1 && $c['inventory'][count($c['inventory']) - 1]['amount'] === 4, 'split off the stack');
    for ($i = 0; $i < 100; $i++) $events = Inventory::endTurn($c, 'Bob');
    ok(Inventory::light($c) === 0, 'burnt out');
    ok(str_contains($events[0][0] ?? '', 'MESSAGE_0257') || array_filter($events, fn($e) => str_contains($e[0], 'MESSAGE_0257')), 'message');
    ok(array_sum(array_map(fn($i) => $i['id'] === Items::id('FACKEL1') ? $i['amount'] : 0, $c['inventory'])) === 4, 'four torches left');
});

check('weapon slots: two-handed weapons, shields', function () use ($S, $slotOf, $effects) {
    $c = Character::build([], $effects);
    $axe = Inventory::add($c, Items::spawn(Items::id('AXE3')));
    Inventory::toggleEquip($c, $axe);
    ok(array_column(Inventory::weapons($c), 'name') === ['ITEM_Axe_(2H)'], 'axe replaces dagger');
    $shield = Inventory::add($c, Items::spawn(Items::id('SCHILD1')));
    Inventory::toggleEquip($c, $shield);
    ok(Inventory::weapons($c) === [] && Inventory::equipped($c, 'SHIELD'), 'shield takes off the two-handed axe');
    Inventory::toggleEquip($c, $slotOf($c, 'DAGGER'));
    ok(count(Inventory::weapons($c)) === 1 && Inventory::equipped($c, 'SHIELD'), 'dagger with shield');
    $parry = Character::build($S('PARRY'), $effects);
    $without = Combat::dodge($parry, true);
    $s = Inventory::add($parry, Items::spawn(Items::id('SCHILD1')));
    Inventory::toggleEquip($parry, $s);
    ok(Combat::dodge($parry, true) > $without - 10, 'parry doubled with shield');

    $paws = Character::build($S('SCHWACHE_ARME'), $effects);
    ok(Inventory::toggleEquip($paws, $slotOf($paws, 'DAGGER'))[0][0] === 'MESSAGE_0873', 'weak arms: no weapon');
});

check('armour soaks damage', function () use ($S, $effects) {
    $c = Character::build($S('VETERAN'), $effects);     // armour 2..8
    $c['life'] = $c['maxLife'] = 1000;
    $ogre = ['kind' => 'monsters/goblin/', 'x' => 1, 'y' => 1, 'hp' => 2, 'status' => 0, 'skilldrop' => 0];
    rng_seed(3);
    for ($i = 0; $i < 300; $i++) Combat::monsterAttack($c, 'Bob', $ogre);
    ok($c['life'] >= 1000 - 300, 'goblin (damage 1..3) hardly hurts through armour: ' . $c['life']);
});

check('eating, drinking, hunger and thirst', function () use ($slotOf, $effects) {
    $c = Character::build([], $effects);
    for ($i = 0; $i < 160; $i++) Inventory::endTurn($c, 'Bob');
    ok($c['hunger'] === 160 && $c['thirst'] === 160, 'grow by one per turn');
    ok($c['life'] < $c['maxLife'], 'thirst hurts from 120 turns on');
    $r = Inventory::useItem($c, $slotOf($c, 'HUEHNCHEN'), $effects);
    ok($r['endsTurn'] && $c['hunger'] === 60, 'chicken: -100 hunger, got ' . $c['hunger']);
    $skin = $slotOf($c, 'WASSERSCHLAUCH');
    Inventory::useItem($c, $skin, $effects);
    ok($c['thirst'] === 100 && $c['inventory'][$skin]['status'] === 4, 'waterskin: -60 thirst, one charge less');
});

check('crysolite: 1-6 mana back (2-12 with sorcery), used up, ends the turn; not with no consumption', function () use ($S, $effects) {
    rng_seed(5);
    foreach ([[[], 1, 6], [$S('SORCERY'), 2, 12]] as [$skills, $min, $max]) {
        $c = Character::build($skills, $effects);
        $c['maxMana'] = 50;
        $c['mana'] = 0;
        $slot = Inventory::add($c, Items::spawn(Items::id('CRYSOLIT'), 2));
        $r = Inventory::useItem($c, $slot, $effects);
        ok($r['endsTurn'] && $c['mana'] >= $min && $c['mana'] <= $max && in_array('MESSAGE_0043', array_column($r['events'], 0), true),
            "mana $min-$max, got {$c['mana']}");
        ok($c['inventory'][$slot]['amount'] === 1, 'not used up');
    }
    $c['mana'] = Character::maxMana($c);
    Inventory::useItem($c, $slot, $effects);
    ok($c['mana'] === Character::maxMana($c), 'mana over the maximum');
    $n = Character::build($S('NO_CONSUMPTION'), $effects);
    $slot = Inventory::add($n, Items::spawn(Items::id('CRYSOLIT')));
    $r = Inventory::useItem($n, $slot, $effects);
    ok(!$r['endsTurn'] && $r['events'][0][0] === 'MESSAGE_0802' && isset($n['inventory'][$slot]), 'no consumption: still used');
});

check('drunk: alcohol makes drunk for a while; attack, perception, dodge, spells and sneaking suffer, the drunken master gains', function () use ($S, $effects) {
    rng_seed(4);
    $c = Character::build([], $effects);
    $sober = [Character::attackRating($c), Character::perception($c), Combat::dodge($c, true), Character::sneakSkill($c, false)];
    $beer = Inventory::add($c, Items::spawn(Items::id('BIER')));       // a1 15: 7 + 0..7 turns
    $r = Inventory::useItem($c, $beer, $effects);
    ok($r['endsTurn'] && $c['drunk'] >= 7 && $c['drunk'] <= 14, 'beer: drunk for 7-14 turns, got ' . ($c['drunk'] ?? 0));
    $drunk = [Character::attackRating($c), Character::perception($c), Combat::dodge($c, true), Character::sneakSkill($c, false)];
    ok($drunk[0] === max(1, $sober[0] - 2) && $drunk[1] === $sober[1] - 2 && $drunk[2] === $sober[2] - 20 && $drunk[3] === $sober[3] - 50,
        'drunk: attack -2, perception -2, dodge -20, sneak -50: ' . json_encode([$sober, $drunk]));
    $turns = $c['drunk'];
    Inventory::endTurn($c, 'Bob');
    ok($c['drunk'] === $turns - 1, 'not sobering up');
    for ($i = 0; $i < 20; $i++) Inventory::endTurn($c, 'Bob');
    ok($c['drunk'] === 0 && Character::attackRating($c) === $sober[0], 'still drunk after 20 turns');

    $m = Character::build($S('DRUNKEN_MASTER'), $effects);
    $soberM = [Character::attackRating($m), Character::perception($m), Combat::dodge($m, true)];
    $m['life'] = 1;
    $r = Inventory::useItem($m, Inventory::add($m, Items::spawn(Items::id('BRANDY'))), $effects);
    ok($m['life'] >= 2 && $m['life'] <= 7 && in_array('MESSAGE_0039', array_column($r['events'], 0), true), 'drunken master: alcohol heals 1-6, got ' . $m['life']);
    ok(Character::attackRating($m) === $soberM[0] + 5 && Character::perception($m) === $soberM[1] && Combat::dodge($m, true) === $soberM[2] + 50,
        'drunken master: attack +5, perception as ever, dodge +50');
});

check('potions: unknown until drunk, effect per game', function () use ($effects) {
    $c = Character::build([], $effects);
    $heal = array_search('HEAL', $effects, true);
    $slot = Inventory::add($c, Items::spawn($heal));
    $c['life'] = 1;
    $r = Inventory::useItem($c, $slot, $effects);
    ok($r['endsTurn'] && $c['life'] > 1 && in_array($heal, $c['known'], true), 'healed and identified');
    $poison = array_search('STRONG_POISON', $effects, true);
    $slot = Inventory::add($c, Items::spawn($poison));
    Inventory::useItem($c, $slot, $effects);
    ok($c['poison'] >= 15, 'poisoned: ' . $c['poison']);
    [$life, $before] = [$c['life'], $c['poison']];
    Inventory::endTurn($c, 'Bob');
    $dose = intdiv($before, 20) + 1;                                 // #POISON_DAMAGE_FACTOR
    ok($c['life'] === $life - $dose && $c['poison'] === $before - $dose, 'poison hurts each turn: ' . json_encode([$life, $c['life'], $before, $c['poison']]));
});

check('treasure tables give items of the right level', function () {
    rng_seed(5);
    for ($i = 0; $i < 300; $i++) {
        foreach ([Items::mundaneTreasure(1), Items::uncommonTreasure(1), Items::magicTreasure(3)] as $id) {
            // RandomItem gives the first one of a list when fewer than two are allowed (staffs start deep)
            if (Items::get($id)['type'] === 'BASTON') continue;
            ok(Items::get($id)['minlevel'] <= 3 || Items::get($id)['minlevel'] === 0, "item $id too deep");
        }
    }
});

check('labyrinth: chests hold items, mushrooms grow in dead ends, herbs and scrolls lie about', function () {
    $chests = $mushrooms = 0;
    for ($seed = 1; $seed <= 30; $seed++) {
        $level = generate_labyrinth(5, $seed);
        foreach ($level->fg as $i => $f) {
            if ($f === F('CHEST')) {
                $chests++;
                ok($level->stat1[$i] > 0 && isset(Items::$byId[$level->stat1[$i]]), 'chest content');
            }
            if ($f === F('HIDDEN_TREASURE') && $level->stat1[$i] === F('CHEST')) ok($level->stat2[$i] > 0, 'hidden chest content');
        }
        foreach ($level->items as $it) {
            $p = Items::get($it['item']['id']);
            ok($p['type'] === 'MUSHROOM' || in_array($p['key'], ['KRAEUTER', 'CRYSOLIT', 'SCHRIFTROLLE'], true), 'floor item ' . $p['key']);
            if ($p['type'] === 'MUSHROOM') $mushrooms++;
        }
    }
    ok($chests > 5 && $mushrooms > 5, "chests $chests mushrooms $mushrooms");
});

check('monster treasure (SpawnMonster)', function () {
    rng_seed(9);
    $gold = $chests = 0;
    $m = Monsters::get('monsters/darkelf/');
    ok(Monsters::hasTrait($m, 'TREASURE') || Monsters::hasTrait($m, 'MAGICTREASURE'), 'dark elves carry treasure');
    for ($i = 0; $i < 400; $i++) {
        [$container, $item] = Monsters::treasure($m);
        if ($container === F('GOLD')) $gold++;
        elseif ($container) $chests++;
    }
    ok($gold > 50 && $chests > 10, "gold $gold chests $chests");
});

echo $fail ? "\n$fail FAILED\n" : "\nall passed\n";
exit($fail ? 1 : 0);
