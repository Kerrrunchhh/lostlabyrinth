<?php
// Run: php web/server/tests/rooms_test.php   (no database needed)

require_once __DIR__ . '/../lib/labyrinth.php';
require_once __DIR__ . '/../lib/character.php';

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

check('all 44 room files are converted', function () {
    ok(count(Rooms::$rooms) === 44, 'rooms: ' . count(Rooms::$rooms));
    $m = Rooms::$rooms['merchant'];
    ok($m['size'] === 8 && $m['specials'] === [['x' => 3, 'y' => 3, 'field' => 5]] || count($m['specials']) === 1, 'merchant special');
    $boss = Rooms::$rooms['goblin_king2'];
    ok(count(array_filter($boss['tiles'], fn($t) => isset($t['monster']))) === 12, 'goblin king and 11 orcs');
});

check('random room table: multipliers, no staff pieces, no big monsters', function () {
    ok(!in_array('staff_piece', Rooms::$table, true), 'staff piece room');
    ok(!in_array('big_dragon2', Rooms::$table, true) && !in_array('hydra2', Rooms::$table, true), 'big monsters left out');
    ok(!in_array('treasure_hunt', Rooms::$table, true), 'unknown');
    ok(in_array('merchant', Rooms::$table, true) && in_array('goblin_king2', Rooms::$table, true), 'normal rooms');
    $sorted = Rooms::$table;
    sort($sorted, SORT_STRING);
    ok($sorted === Rooms::$table, 'sorted');
});

check('rooms appear from level 4 as 8x8 question marks', function () {
    $level = generate_labyrinth(3, 1234, 99);
    ok(!$level->rooms, 'no room on level 3');
    $found = 0;
    for ($seed = 1; $seed <= 20; $seed++) {
        $level = generate_labyrinth(8, $seed, 99);
        foreach ($level->rooms as $room) {
            $found++;
            ok(Rooms::$rooms[$room['type']]['minlevel'] <= 8, 'minlevel');
            for ($i = 0; $i < 8; $i++) for ($j = 0; $j < 8; $j++) {
                ok($level->getFg($room['x'] + $i, $room['y'] + $j) === F('QUESTIONMARK'), 'question mark');
                ok($level->getStat2($room['x'] + $i, $room['y'] + $j) === $room['nr'], 'room number');
            }
            foreach ($level->monsters as $m) ok($level->getFg($m['x'], $m['y']) !== F('QUESTIONMARK'), 'no monster inside');
        }
    }
    ok($found >= 15, "rooms found: $found");
});

check('exploring copies the room: boss, door trigger, enter position', function () {
    $level = generate_labyrinth(12, 77, 1);
    $level->rooms = [['nr' => 1, 'type' => 'goblin_king2', 'x' => 4, 'y' => 4, 'visions' => true]];
    $out = Rooms::explore($level, $level->rooms[0], 12);
    $kinds = array_count_values(array_map(fn($m) => $m['kind'], $out['monsters']));
    ok(($kinds['monsters/goblinking/'] ?? 0) === 1 && ($kinds['monsters/orc/'] ?? 0) === 11, json_encode($kinds));
    ok($out['enter'] === ['x' => 4 + 3, 'y' => 4 + 5], 'pulled in: ' . json_encode($out['enter']));
    ok($level->getFg(4, 4) !== F('QUESTIONMARK'), 'revealed');
    ok(count($level->triggers) === 1 && $level->triggers[0]['x'] === 7 && $level->triggers[0]['y'] === 6, json_encode($level->triggers));
    ok(!empty($level->rooms[0]['explored']), 'marked');

    // the king dies: the door opens
    ok(!Rooms::resolve($level, Rooms::SIGNAL_MONSTER_DIES, 5, 6), 'an orc');
    ok((bool)Rooms::resolve($level, Rooms::SIGNAL_MONSTER_DIES, 7, 6), 'the king');
    ok($level->getFg(7, 5) === F('OPEN_DOOR'), 'door');
    ok(!$level->triggers, 'one time trigger');
});

check('merchant room: a big merchant with wares', function () {
    $level = generate_labyrinth(6, 5, 1);
    $level->rooms = [['nr' => 1, 'type' => 'merchant', 'x' => 3, 'y' => 3, 'visions' => true]];
    Rooms::explore($level, $level->rooms[0], 6);
    $sp = Rooms::$rooms['merchant']['specials'][0];
    $fg = $level->getFg(3 + $sp['x'], 3 + $sp['y']);
    ok(Merchants::isTrader($fg), 'trader tile');
    $nr = $level->getStat1(3 + $sp['x'], 3 + $sp['y']);
    $wares = array_filter($level->merchants[$nr]['inventory']);
    ok(count($wares) >= 10, 'wares: ' . count($wares));
    ok($level->getBg(3 + $sp['x'], 3 + $sp['y']) !== 0, 'floor under the trader');
    // meta survives storage
    $copy = new Level($level->size, $level->depth);
    $copy->unpackMeta($level->packMeta());
    ok($copy->merchants == $level->merchants && $copy->rooms == $level->rooms, 'meta round trip');
});

check('small traders: one in each of the levels 1-3, 4-6, 7-9', function () {
    for ($game = 1; $game <= 30; $game++) {
        $with = [];
        for ($d = 1; $d <= 9; $d++) {
            $level = generate_labyrinth($d, $game * 1000 + $d * 7919, $game);
            $traders = 0;
            foreach ($level->fg as $f) if (Merchants::isTrader($f)) $traders++;
            if ($traders) $with[] = $d;
            ok($traders <= 1, 'one trader');
            if ($traders) ok(count($level->merchants) === 1 && count(array_filter($level->merchants[0]['inventory'])) >= 1, 'stock');
        }
        ok(count($with) === 3, "game $game: " . implode(',', $with));
        ok($with[0] <= 3 && $with[1] >= 4 && $with[1] <= 6 && $with[2] >= 7, "groups: " . implode(',', $with));
        ok($with[1] - $with[0] > 1 && $with[2] - $with[1] > 1, 'not next to each other: ' . implode(',', $with));
    }
});

check('every merchant face gets its wares', function () {
    rng_seed(3);
    foreach (Merchants::faces() as $face) {
        $m = Merchants::create($face, 20, false);
        ok($m['face'] === $face, 'face');
        ok(count(array_filter($m['inventory'])) >= 20, "face $face: " . count(array_filter($m['inventory'])));
    }
    for ($i = 0; $i < 50; $i++) {
        $m = Merchants::create(F('TRADER9'), 5, true);
        ok(count(array_filter($m['inventory'])) === 2, 'small trader: 2 items');
        foreach (array_filter($m['inventory']) as $it) ok(Items::get($it['id'])['key'] !== 'WASSERSCHLAUCH', 'no waterskins before level 20');
    }
});

check('item value (ItemGetValue) and prices', function () {
    $effects = Items::effects(1);
    $sword = Items::spawn(Items::id('KURZSCHWERT'));
    $p = Items::get($sword['id']);
    ok(Merchants::value($sword, true, $effects) === $p['a2'] * 20, 'weapon value by damage');
    $sword['durability'] = intdiv($p['durability'], 2);
    ok(Merchants::value($sword, true, $effects) === $p['a2'] * 20 - intdiv($p['a2'] * 20 * ($p['durability'] - $sword['durability']), $p['durability']), 'damaged');

    $potion = Items::spawn(75);
    ok(Merchants::value($potion, false, $effects) === 15, 'unknown potion');
    $spell = $effects[75];
    ok(Merchants::value($potion, true, $effects) === 15 + Items::$data['spells'][$spell]['level'] * 5, 'known potion');

    $arrows = Items::spawn(Items::id('PFEIL'));
    ok(Merchants::value($arrows, true, $effects) === 4, 'full bundle');
    $arrows['amount'] = 3;
    ok(Merchants::value($arrows, true, $effects) === 0, 'broken bundle');

    $c = Character::build([Skills::id('FEILSCHEN')]);
    $torch = Items::spawn(Items::id('LAMPE1'));
    $full = Merchants::value($torch, true, $effects);
    ok(Merchants::buyPrice($c, $torch, $effects) === max(1, intdiv($full * 3, 4)), 'haggling');
    ok(Merchants::sellPrice($c, $torch, $effects) === intdiv($full, 2), 'half when selling');
});

check('bought scrolls and potions are identified and sell by their worth', function () {
    $effects = Items::effects(1);
    $scroll = Items::spawn(Items::id('SCHRIFTROLLE'));
    $key = Items::scrollKey($scroll);
    ok($key !== null && $scroll['power'] >= 5, 'a scroll carries a spell');
    $c = Character::build([]);
    $base = Items::get($scroll['id'])['value'];
    ok(!Inventory::identified($c, $scroll) && Merchants::sellPrice($c, $scroll, $effects) === intdiv($base, 2), 'unknown scroll: plain price');
    Inventory::learnScroll($c, $scroll);
    $worth = Items::$data['spells'][$key]['level'] * 2 + $scroll['power'] * 5;
    ok(Inventory::identified($c, $scroll) && Merchants::sellPrice($c, $scroll, $effects) === intdiv($worth, 2), 'known scroll: by its spell');
    $illiterate = Character::build([Skills::id('ILLITERATE')]);
    Inventory::learnScroll($illiterate, $scroll);
    ok(!Inventory::identified($illiterate, $scroll), 'illiterate learns nothing');

    $potion = Items::spawn(75);
    Inventory::identify($c, 75);
    ok(Merchants::sellPrice($c, $potion, $effects) === intdiv(Merchants::value($potion, true, $effects), 2), 'known potion sells by its spell');
});

exit($fail ? 1 : 0);
