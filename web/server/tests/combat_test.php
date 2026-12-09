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

check('fighting styles: only with the skill and the weapon; attack, damage, crit, dodge as in attributes.pbi', function () use ($S) {
    rng_seed(51);
    $c = Character::build($S('KAMPFTECHNIKEN'));
    $c['inventory'] = [['equipped' => true] + Items::spawn(Items::id('DAGGER'))];
    $base = [Combat::meleeAttack($c), Combat::damageRange($c), Combat::criticalChance($c), Combat::dodge($c, true)];
    ok(Combat::styleAllowed($c, 'OFFENSIVE') && Combat::styleAllowed($c, 'HIDDEN_BLADE'), 'dagger styles');
    ok(!Combat::styleAllowed($c, 'RECKLESS_ATTACK'), 'reckless without an axe');
    ok(!Combat::styleAllowed(Character::build([]), 'OFFENSIVE'), 'a style without fighting techniques');

    $c['style'] = 'OFFENSIVE';
    $att = intdiv($base[0], 2);
    ok(Combat::meleeAttack($c) === $att, 'offensive: half the attack');
    ok(Combat::damageRange($c) === [$base[1][0] + intdiv($att, 5), $base[1][1] + intdiv($att, 5)], 'offensive damage');
    $c['style'] = 'DEFENSIVE';
    ok(Combat::dodge($c, true) === $base[3] + intdiv($att, 2) && Combat::dodge($c, false) === $base[3], 'defensive dodge');
    $c['style'] = 'RECKLESS_ATTACK';                                // no axe: normal
    ok(Combat::style($c) === 'NORMAL' && Combat::meleeAttack($c) === $base[0], 'a style without its weapon');

    // the hidden blade kills a sleeping goblin at once
    $c['style'] = 'HIDDEN_BLADE';
    $c['attack'] = 20;
    $c['misses'] = 0;
    for ($i = 0, $dead = 0; $i < 30; $i++) {
        $g = ['kind' => 'monsters/goblin/', 'x' => 1, 'y' => 1, 'hp' => 999, 'status' => Monsters::STATUS_ASLEEP, 'skilldrop' => 0];
        $r = Combat::playerAttack($c, 'Hero', $g, 1);
        $dead += $r['killed'];
    }
    ok($dead === 30, "hidden blade: $dead of 30 sleeping goblins dead");

    // reckless: monsters hit twice as often
    $axe = Character::build($S('KAMPFTECHNIKEN'));
    $axe['inventory'] = [['equipped' => true] + Items::spawn(Items::id('POLEAXE'))];
    $axe['style'] = 'RECKLESS_ATTACK';
    ok(Combat::style($axe) === 'RECKLESS_ATTACK', 'axe style: ' . Combat::style($axe));
});

check('weapon enchantments in melee: magic, slayers, true strike, poison, the elements; auras and light from the weapon', function () use ($S) {
    rng_seed(71);
    $c = Character::build([]);
    $c['attack'] = 3;
    $sword = ['equipped' => true] + Items::spawn(Items::id('LONGSWORD'));
    $c['inventory'] = [$sword];
    $ghost = ['kind' => 'monsters/phantom/', 'x' => 1, 'y' => 1, 'hp' => 9999, 'status' => Monsters::STATUS_NORMAL, 'skilldrop' => 0];
    $r = Combat::playerAttack($c, 'Hero', $ghost, 1);
    ok(in_array('MESSAGE_0736', array_column($r['events'], 0), true), 'a plain sword hurt the invulnerable');
    $c['inventory'][0]['enchantments'] = 1;                    // magic
    for ($i = 0, $hurt = false; $i < 30 && !$hurt; $i++) {
        $g = $ghost;
        $r = Combat::playerAttack($c, 'Hero', $g, 1);
        $hurt = $g['hp'] < 9999 || $r['killed'];
    }
    ok($hurt, 'a magic sword never hurt the invulnerable');

    // true strike: never misses, even with attack 0
    $c['attack'] = -20;
    $c['inventory'][0]['enchantments'] = 1 << 10;
    for ($i = 0, $miss = 0; $i < 50; $i++) {
        $g = ['kind' => 'monsters/goblin/', 'x' => 1, 'y' => 1, 'hp' => 9999, 'status' => Monsters::STATUS_NORMAL, 'skilldrop' => 0];
        $r = Combat::playerAttack($c, 'Hero', $g, 1);
        $miss += str_starts_with($r['events'][0][0], 'MESSAGE_0016');
    }
    ok($miss === 0, "true strike missed $miss times");
    ok(Magic::enchantment($c, 'TRUE_STRIKE') === 1, 'no true strike enchantment from the weapon');

    // fire and poison: extra fire damage and poison on a hit
    $c['attack'] = 20;
    $c['inventory'][0]['enchantments'] = (1 << 11) | (1 << 2);
    for ($i = 0, $fire = false, $poison = false; $i < 30 && !($fire && $poison); $i++) {
        $g = ['kind' => 'monsters/goblin/', 'x' => 1, 'y' => 1, 'hp' => 9999, 'status' => Monsters::STATUS_NORMAL, 'skilldrop' => 0];
        $r = Combat::playerAttack($c, 'Hero', $g, 1);
        $fire = $fire || str_contains(json_encode($r['events']), 'MESSAGE_DAMAGE_TYPE_FIRE');
        $poison = $poison || ($g['poison'] ?? 0) >= 5;
    }
    ok($fire && $poison, 'fire ' . var_export($fire, true) . ', poison ' . var_export($poison, true));

    // the auras and the light come with the weapon in hand, and go with it
    $c['inventory'][0]['enchantments'] = (1 << 9) | (1 << 8) | (1 << 6);
    ok(Magic::enchantment($c, 'FIREAURA') === 2 && Magic::enchantment($c, 'VAMPIRIC_AURA') === 1, 'auras');
    ok(Inventory::light($c) === 12, 'light ' . Inventory::light($c));
    $c['inventory'][0]['equipped'] = false;
    ok(Magic::enchantment($c, 'FIREAURA') === 0 && Inventory::light($c) === 0, 'still there without the weapon');
});

check('worn items: rings, robes, helmets and amulets add their bonuses and spells while worn', function () use ($S) {
    $c = Character::build([]);
    $c['strength'] = 5;
    $wear = fn(string $key, int $power = 0) => ['equipped' => true, 'power' => $power] + Items::spawn(Items::id($key));
    $base = [Character::strength($c), Magic::power($c), Character::resist($c, 'FIRE'), Character::maxLife($c), Character::maxMana($c)];
    $c['inventory'] = [$wear('TOTENKOPFRING', 3), $wear('RUESTUNG_ROT'), $wear('GRUENERHELM'), $wear('AMULETT4', 2)];
    ok(Character::strength($c) === $base[0] + 3, 'skull ring: strength ' . Character::strength($c));
    ok(Magic::power($c) === $base[1] + 2, 'amulet: power ' . Magic::power($c));
    ok(Character::resist($c, 'FIRE') === $base[2] + 30, 'red armour: fire ' . Character::resist($c, 'FIRE'));
    ok(Character::maxLife($c) === $base[3] + 7, 'green helmet: life ' . Character::maxLife($c));

    // spells of worn items: the cloak of invisibility, disrupted by an attack for a turn
    $c['inventory'] = [$wear('TARNKAPPE')];
    ok(Magic::invisible($c) && Character::perception($c) === $c['perception'] - 3, 'cloak');
    Magic::disruptInvisibility($c);
    ok(!Magic::invisible($c), 'not disrupted');
    Magic::tick($c);
    ok(Magic::invisible($c), 'invisible again after the turn');
    $c['inventory'][0]['equipped'] = false;
    ok(!Magic::invisible($c), 'invisible without the cloak');

    // the blue amulet: luck for as long as it is worn; a DURATION ring keeps its spell up
    $c['inventory'] = [$wear('AMULETT1_BLAU', 2)];
    ok(Magic::enchantment($c, 'LUCK_SPELL') === 2, 'luck amulet');
    $ring = Items::spawn(Items::id('RING2'));
    $c['inventory'] = [['equipped' => true] + $ring];
    $spell = array_search(Items::get(Items::id('RING2'))['a2'], array_column(Magic::all(), 'id', null) ?: [], true);
    ok(count(Inventory::itemSpells($c)) === 1, 'duration ring: ' . json_encode(Inventory::itemSpells($c)));

    // one ring without ring mastery
    $c['inventory'] = [Items::spawn(Items::id('RING1')), Items::spawn(Items::id('RING_BLAU'))];
    Inventory::toggleEquip($c, 0);
    Inventory::toggleEquip($c, 1);
    ok(count(Inventory::equipped($c, 'RING')) === 1, 'two rings without ring mastery');
});

check('wear: hits wear the weapon, monsters wear the armour, sunderers more so; broken items come off', function () use ($S) {
    rng_seed(81);
    $c = Character::build([]);
    $c['attack'] = 20;
    $c['luck'] = 0;
    $c['inventory'] = [['equipped' => true] + Items::spawn(Items::id('LONGSWORD')), ['equipped' => true] + Items::spawn(Items::id('LEDERRUESTUNG1'))];
    $full = [$c['inventory'][0]['durability'], $c['inventory'][1]['durability']];
    for ($i = 0; $i < 60; $i++) {
        $g = ['kind' => 'monsters/goblin/', 'x' => 1, 'y' => 1, 'hp' => 99999, 'status' => Monsters::STATUS_NORMAL, 'skilldrop' => 0];
        Combat::playerAttack($c, 'Hero', $g, 1);
        $c['life'] = 999;
        Combat::monsterAttack($c, 'Hero', $g);
    }
    ok($c['inventory'][0]['durability'] < $full[0], 'the sword did not wear');
    ok($c['inventory'][1]['durability'] < $full[1], 'the armour did not wear');

    // wear to nothing: the item comes off with a message
    $events = Inventory::wear($c, 0, 9999);
    ok($c['inventory'][0]['durability'] === 0 && !$c['inventory'][0]['equipped'], 'broken but still in hand');
    ok(str_starts_with($events[0][0] ?? '', 'MESSAGE_0449'), 'no message: ' . json_encode($events));

    // the curse of Gaia doubles it
    $c['inventory'][1]['durability'] = 100;
    Curses::add($c, 'GAIA', 10);
    Inventory::wear($c, 1, 3);
    ok($c['inventory'][1]['durability'] === 94, 'gaia: ' . $c['inventory'][1]['durability']);
    ok(Merchants::repairCost($c['inventory'][1], []) >= 1, 'repair cost');
});

check('disease: contagious monsters pass it on, it weakens, hurts now and then, wears off; heal disease cures it', function () use ($S) {
    rng_seed(101);
    $c = Character::build([]);
    $c['resistPoison'] = 0;
    $c['life'] = $c['maxLife'] = 9999;
    $base = [Character::strength($c), Character::dexterity($c), Combat::meleeAttack($c)];
    // a contagious monster (20 % + its level): sooner or later
    $kind = null;
    foreach (Monsters::$byHash as $h => $m) if (Monsters::hasTrait($m, 'CONTAGIOUS')) { $kind = $h; break; }
    ok($kind !== null, 'no contagious monster');
    for ($i = 0; $i < 200 && empty($c['disease']); $i++) Combat::monsterAttack($c, 'Hero', ['kind' => $kind, 'status' => 1, 'hp' => 10]);
    ok(($c['disease'] ?? 0) >= 1 && $c['diseaseTurns'] >= 1, 'not infected');
    $c['disease'] = 2;
    ok(Character::strength($c) === max(1, $base[0] - 2) && Combat::meleeAttack($c) === $base[2] - 20, 'no malus');
    $c['diseaseTurns'] = 1;
    Inventory::endTurn($c, 'Hero');
    ok($c['disease'] === 0, 'still ill after its last turn');
    $c['disease'] = 3;
    $c['diseaseTurns'] = 50;
    $me = ['id' => 0, 'name' => 'Hero', 'x' => 5, 'y' => 5, 'depth' => 1, 'character' => $c];
    $me['character']['skills'][] = Skills::id('WEISSE_MAGIE');
    $me['character']['circle'] = 15;
    $me['character']['mana'] = $me['character']['maxMana'] = 500;
    $me['character']['spellsKnown']['HEAL_DISEASE'] = 100;
    $level = new Level(12, 1);
    $mons = [];
    for ($i = 0; $i < 30 && $me['character']['disease'] > 0; $i++) Magic::cast($me, 'HEAL_DISEASE', null, $level, $mons, []);
    ok($me['character']['disease'] === 0, 'not cured');
});

check('leaders and thieves: a leader of their kind makes monsters hit harder; thieves steal with half of their blows in melee', function () {
    require_once __DIR__ . '/../lib/monster_ranged.php';
    rng_seed(38);
    ok(Monsters::leaders([['kind' => 'monsters/kingrat/'], ['kind' => 'monsters/goblin/']]) === ['RAT' => true, 'ANIMAL' => true], 'king rat');
    ok(Monsters::leaders([['kind' => 'monsters/kingrat/', 'dead' => true]]) === [], 'a dead leader');
    $c = Character::build([]);
    $c['inventory'] = [];
    $most = function (array $leaders) use ($c): int {
        Combat::$leaders = $leaders;
        $max = 0;
        for ($i = 0; $i < 400; $i++) {
            $c['life'] = 999;
            Combat::monsterAttack($c, 'Hero', ['kind' => 'monsters/goblin/', 'status' => 1, 'hp' => 2]);
            $max = max($max, 999 - $c['life']);
        }
        Combat::$leaders = [];
        return $max;
    };
    $dmg = Monsters::get('monsters/goblin/')['damage'];
    ok($most([]) === $dmg + 1, 'without a leader');
    ok($most(['GOBLINOID' => true]) === $dmg + 3, 'with a goblin leader');
    ok($most(['RAT' => true]) === $dmg + 1, 'a rat leader for goblins');

    // thieves: the steal callback instead of damage, about half of the hits; never from afar
    $steals = 0;
    $hurt = 0;
    $steal = function (array &$c) use (&$steals) { $steals++; return [['MESSAGE_0037', null, 'BLUE']]; };
    $thief = ['kind' => 'monsters/thief/', 'status' => 1, 'hp' => 5, 'x' => 1, 'y' => 1];
    for ($i = 0; $i < 300; $i++) {
        $c['life'] = 999;
        Combat::monsterAttack($c, 'Hero', $thief, [1, 2, 1], false, $steal);
        if ($c['life'] < 999) $hurt++;
    }
    ok($steals > 30 && $hurt > 30, "steals $steals, hurt $hurt");
    $steals = 0;
    for ($i = 0; $i < 100; $i++) Combat::monsterAttack($c, 'Hero', $thief, [1, 2, 1], true, $steal);
    ok($steals === 0, 'stolen with a shot');
    $steals = 0;
    for ($i = 0; $i < 100; $i++) Combat::monsterAttack($c, 'Hero', ['kind' => 'monsters/goblin/', 'status' => 1, 'hp' => 2], null, false, $steal);
    ok($steals === 0, 'a goblin stole');

    // StealFromPlayer: something from the backpack, never what is worn
    $c['inventory'] = [['equipped' => true] + Items::spawn(Items::id('LONGSWORD')), ['equipped' => false] + Items::spawn(Items::id('LONGSWORD'))];
    $stealer = MonsterRanged::stealer(fn($item) => 'Schwert');
    for ($i = 0; $i < 100 && count($c['inventory']) === 2; $i++) $events = $stealer($c);
    ok(count($c['inventory']) === 1 && $c['inventory'][0]['equipped'], 'not stolen: ' . json_encode($c['inventory']));
    ok($events[0][0] === 'MESSAGE_0871+#' && $events[0][1] === 'Schwert', json_encode($events));
});

exit($fail ? 1 : 0);
