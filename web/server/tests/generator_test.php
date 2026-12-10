<?php
// Run: php web/server/tests/generator_test.php   (no database needed)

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

/** flood fill, doors/secret doors/boulders count as passable */
function reachable(Level $l, array $from, array $to): bool
{
    $pass = [F('DOOR2'), F('SECRET_DOOR'), F('ROCK')];
    $seen = [$l->idx($from['x'], $from['y']) => true];
    $q = [$from];
    while ($q) {
        $p = array_shift($q);
        if ($p['x'] === $to['x'] && $p['y'] === $to['y']) return true;
        foreach ([[0, -1], [1, 0], [0, 1], [-1, 0]] as [$dx, $dy]) {
            $x = $p['x'] + $dx;
            $y = $p['y'] + $dy;
            if (!$l->inBounds($x, $y) || isset($seen[$l->idx($x, $y)])) continue;
            if (!in_array($l->getFg($x, $y), $pass, true) && $l->isImpassable($x, $y)) continue;
            $seen[$l->idx($x, $y)] = true;
            $q[] = ['x' => $x, 'y' => $y];
        }
    }
    return false;
}

check('200 labyrinths: stairs placed, exit reachable', function () {
    for ($s = 1; $s <= 200; $s++) {
        $depth = 1 + $s % 60;
        $l = generate_labyrinth($depth, $s);
        ok($l->size === 9 + $depth, "seed $s: size");
        ok($l->getFg($l->entrance['x'], $l->entrance['y']) === F('STAIRS_UP'), "seed $s: no up stairs");
        ok($l->getFg($l->exit['x'], $l->exit['y']) === F('STAIRS_DOWN'), "seed $s: no down stairs");
        ok($l->entrance !== $l->exit, "seed $s: exit == entrance");
        ok(reachable($l, $l->entrance, $l->exit), "seed $s: exit unreachable");
    }
});

check('same seed -> same level', function () {
    $a = generate_labyrinth(5, 42);
    $b = generate_labyrinth(5, 42);
    ok($a->bg === $b->bg && $a->fg === $b->fg, 'levels differ');
});

check('pack/unpack roundtrip incl. negative stats', function () {
    $a = generate_labyrinth(20, 7);
    $a->stat1[3] = -1;
    $a->stat2[5] = 32000;
    $b = new Level($a->size, $a->depth);
    $b->unpackTiles($a->packTiles());
    ok($a->bg === $b->bg && $a->fg === $b->fg && $a->stat1 === $b->stat1 && $a->stat2 === $b->stat2, 'roundtrip differs');
});

check('client view hides secrets', function () {
    $l = generate_labyrinth(30, 3);
    $l->setTile(2, 2, $l->floorType, F('HIDDEN_TREASURE'));
    $l->setTile(3, 3, $l->floorType, F('SECRET_DOOR'));
    $fg = array_values(unpack('C*', base64_decode($l->clientTiles()['fg'])));
    ok(!in_array(F('HIDDEN_TREASURE'), $fg, true), 'hidden treasure leaked');
    ok(!in_array(F('SECRET_DOOR'), $fg, true), 'secret door leaked');
});

check('every level has a nexus and a sanctum, herbs and scrolls; altars and fountains deeper down', function () {
    $altars = $fountains = 0;
    for ($s = 1; $s <= 40; $s++) {
        $l = generate_labyrinth(6, $s);
        $count = fn(string $f) => count(array_filter($l->fg, fn($v) => $v === F($f)));
        ok($count('NEXUS') === 1 && $count('SANKTUM') === 1, "seed $s: nexus/sanctum");
        $ids = array_map(fn($it) => Items::get($it['item']['id'])['key'], $l->items);
        ok(in_array('SCHRIFTROLLE', $ids, true) && (in_array('KRAEUTER', $ids, true) || in_array('CRYSOLIT', $ids, true)), "seed $s: items");
        $altars += $count('ALTAR');
        $fountains += $count('FOUNTAIN_BLUE') + $count('FOUNTAIN_RED');
    }
    ok($altars > 3 && $altars < 25 && $fountains > 6 && $fountains < 30, "altars $altars, fountains $fountains of 40");
    $l = generate_labyrinth(2, 1);
    ok(!in_array(F('ALTAR'), $l->fg, true) && !in_array(F('FOUNTAIN_BLUE'), $l->fg, true), 'too early');
});

check('rivers from level 10: a quarter of the levels, no rooms, water monsters in the water, lurkers under it', function () {
    $rivers = 0;
    $lurkers = 0;
    $swimmers = 0;
    for ($s = 1; $s <= 120; $s++) {
        $depth = 10 + $s % 40;
        $l = generate_labyrinth($depth, $s);
        $water = count(array_filter($l->bg, fn($b) => $b === F('WATER')));
        if ($depth < 10) ok($water === 0, "seed $s: water above level 10");
        if (!$water) continue;
        $rivers++;
        ok(!$l->rooms, "seed $s: rooms on a river level");
        // a band a third of the level wide, from one edge to the other
        $cols = $rows = [];
        for ($x = 0; $x <= $l->size; $x++) for ($y = 0; $y <= $l->size; $y++) {
            if (Fields::prop($l->getBg($x, $y), 'water')) { $cols[$x] = ($cols[$x] ?? 0) + 1; $rows[$y] = ($rows[$y] ?? 0) + 1; }
        }
        $width = intdiv($l->size, 3) + 1;
        ok(count($cols) === $width && max($cols) >= $l->size || count($rows) === $width && max($rows) >= $l->size,
            "seed $s: not a band: " . count($cols) . ' columns, ' . count($rows) . ' rows');
        ok(reachable($l, $l->entrance, $l->exit), "seed $s: exit unreachable");
        foreach ($l->monsters as $m) {
            $wet = (bool)Fields::prop($l->getBg($m['x'], $m['y']), 'water');
            ok($wet === Monsters::hasType(Monsters::get($m['kind']), 'WATER'), "seed $s: {$m['kind']} on the wrong ground");
            if ($wet) $swimmers++;
        }
        foreach ($l->fg as $i => $f) {
            if ($f !== F('WATERMONSTER')) continue;
            $lurkers++;
            ok($l->bg[$i] === F('WATER'), "seed $s: lurker not in the water");
            $hash = Monsters::byNumber($l->stat1[$i]);
            ok($hash && Monsters::hasType(Monsters::get($hash), 'WATER'), "seed $s: lurker is no water monster: $hash");
        }
        ok(!array_filter($l->clientTiles()) || !str_contains(base64_decode($l->clientTiles()['fg']), chr(F('WATERMONSTER'))),
            "seed $s: the browser sees the lurkers");
    }
    ok($rivers > 15 && $rivers < 50, "$rivers rivers in 120 levels");
    ok($lurkers > 0 && $swimmers > 0, "lurkers $lurkers, water monsters in sight $swimmers");
});

check('deep down rivers may be of lava', function () {
    $lava = 0;
    for ($s = 1; $s <= 30 && !$lava; $s++) {
        $l = generate_labyrinth(101, $s);
        $lava = count(array_filter($l->bg, fn($b) => $b === F('LAVA')));
    }
    ok($lava > 0, 'no lava river in 30 levels');
});

check('bones: level + 1 piles, a quarter of them bone lurkers; skeletons in the river', function () {
    $lurkers = $bones = $wet = 0;
    for ($s = 1; $s <= 60; $s++) {
        $depth = 1 + $s % 30;
        $l = generate_labyrinth($depth, $s);
        $n = 0;
        foreach ($l->fg as $i => $f) {
            if (!$f || !Fields::prop($f, 'hasBones')) continue;
            $n++;
            if ($f === F('WATER_SKELETON')) {
                $wet++;
                ok($l->bg[$i] === F('WATER') && $l->stat1[$i] === 0, "seed $s: water skeleton on land or lurking");
                continue;
            }
            if ($l->stat1[$i] === 0) continue;
            $lurkers++;
            $hash = Monsters::byNumber($l->stat1[$i]);
            ok($hash && Monsters::hasTrait(Monsters::get($hash), 'BONELURKER'), "seed $s: no bone lurker: " . $l->stat1[$i]);
            ok(Monsters::get($hash)['minlevel'] <= $depth, "seed $s: $hash too strong for level $depth");
        }
        $bones += $n;
        ok($n <= $depth + 1 + count($l->rooms) * 30, "seed $s: $n bones on level $depth");
    }
    ok($lurkers > $bones / 8 && $lurkers < $bones / 2, "$lurkers lurkers in $bones bones");
    ok($wet > 0, 'no skeleton in a river');
});

check('mine shafts from level 3 (0-2, where gold was) and unmarked graves (20 %, with a container)', function () {
    $shafts = $graves = 0;
    foreach ([1, 2] as $d) {
        $l = generate_labyrinth($d, 77 + $d);
        ok(!in_array(F('SHAFT'), $l->fg, true), "a shaft on level $d");
    }
    for ($seed = 1; $seed <= 40; $seed++) {
        $l = generate_labyrinth(5 + $seed % 20, $seed);
        $n = count(array_keys($l->fg, F('SHAFT'), true));
        ok($n <= 2, "$n shafts");
        $shafts += $n;
        foreach (array_keys($l->fg, F('UNMARKED_GRAVE'), true) as $i) {
            $graves++;
            ok(in_array($l->stat1[$i], [F('GREENCHEST1'), F('GREENCHEST2'), F('CHEST'), F('GOLD')], true), 'a grave without a container');
        }
    }
    ok($shafts >= 5 && $shafts <= 65, "shafts in 40 levels: $shafts");   // only where gold lies near, so fewer than 1 per level
    ok($graves >= 1 && $graves <= 20, "graves in 40 levels: $graves");
});

check('special levels: own floor, walls, music and monsters, bosses, no traps in the wild ones; the exit tells what comes', function () {
    $spiders = ['giantspider', 'jumpingspider', 'tarantula', 'giantbirdspider', 'giantcrossspider', 'spiderqueen'];
    foreach (LevelTypes::BUILT as $type) {
        $l = generate_labyrinth(20, 500 + $type, 7, null, $type, ['next' => 99, 'number' => 2]);
        [$floor, $wall] = LevelTypes::tiles($type);
        ok($l->type === $type && $l->wallType === ($wall ?? $l->wallType) && $l->floorType === ($floor ?? $l->floorType), "tiles of $type");
        ok($l->music === LevelTypes::music($type) && $l->music !== null, "music of $type");
        ok(reachable($l, $l->entrance, $l->exit), "exit of $type not reachable");
        $kinds = array_map(fn($m) => basename($m['kind']), $l->monsters);
        ok(count($kinds) > 20, "few monsters on $type");
        if (isset(LevelTypes::BOSS[$type])) ok(in_array(LevelTypes::BOSS[$type], array_column($l->monsters, 'kind'), true), "no boss on $type");
        $traps = count(array_filter($l->fg, fn($f) => $f && Fields::prop($f, 'isTrap')));
        if (in_array($type, [LevelTypes::SWAMP, LevelTypes::FOREST, LevelTypes::SPIDERLAIR, LevelTypes::ICE_CAVERN, LevelTypes::HALL_OF_ILLUSIONS], true)) {
            ok($traps === 0 && !in_array(F('SHAFT'), $l->fg, true), "traps or shafts on $type");
        }
        if ($type === LevelTypes::SPIDERLAIR) {
            ok(!array_diff($kinds, $spiders), 'not a spider: ' . json_encode(array_values(array_diff($kinds, $spiders))));
            ok(count(array_keys($l->fg, F('NET'), true)) >= 20, 'few webs');
        }
        if ($type === LevelTypes::HALL_OF_THE_DEAD) {
            foreach ($l->monsters as $m) ok(Monsters::hasType(Monsters::get($m['kind']), 'UNDEAD'), "not undead: {$m['kind']}");
        }
        if ($type === LevelTypes::LAVA_CAVERN) ok(in_array(F('LAVA'), $l->bg, true) && !in_array(F('NET'), $l->fg, true), 'lava cavern');
        if ($type === LevelTypes::SWAMP) ok(in_array(F('PLANT'), $l->fg, true) && in_array(F('POISONEOUS'), $l->fg, true), 'swamp');
        if ($type === LevelTypes::ICE_CAVERN) ok(count(array_keys($l->fg, F('ICE'), true)) > 20, 'ice cavern');
        ok(!array_filter($l->rooms ?? []), "rooms on $type");
    }
    // the hall of illusions: teleporters in pairs, each pointing at its partner
    $l = generate_labyrinth(20, 3, 7, null, LevelTypes::HALL_OF_ILLUSIONS);
    $teles = array_keys($l->fg, F('TELEPORTER'), true);
    ok(count($teles) > 40, 'few teleporters: ' . count($teles));
    foreach ($teles as $i) {
        $j = $l->idx($l->stat1[$i], $l->stat2[$i]);
        ok($l->fg[$j] === F('TELEPORTER') && $l->idx($l->stat1[$j], $l->stat2[$j]) === $i, 'teleporter not paired');
    }
    // the next level: 20 % special from level 10 on (not while the staff piece is due), shown by the exit
    $special = 0;
    for ($s = 0; $s < 300; $s++) {
        $l = generate_labyrinth(12, 900 + $s, 7, null, LevelTypes::LABYRINTH, ['next' => 30, 'number' => 2]);
        $i = $l->idx($l->exit['x'], $l->exit['y']);
        ok($l->fg[$i] === LevelTypes::exitTile($l->stat1[$i]), 'exit tile does not match the type');
        if (LevelTypes::isSpecial($l->stat1[$i])) $special++;
    }
    ok($special > 25 && $special < 80, "special levels below: $special of 300");
    $l = generate_labyrinth(12, 5, 7, null, LevelTypes::LABYRINTH, ['next' => 11, 'number' => 2]);
    ok($l->stat1[$l->idx($l->exit['x'], $l->exit['y'])] === LevelTypes::LABYRINTH, 'special level although the staff piece is due');
    ok(generate_labyrinth(9, 5, 7, null, LevelTypes::LABYRINTH, ['next' => 30, 'number' => 2])->fg[0] !== null, 'level 9');
});

check('the labyrinth looks different every five levels (the same for all levels of a block)', function () {
    ok(LevelTypes::labyrinthTiles(3, 7) === [F('EMPTY'), F('WALL')], 'levels 1-4');
    ok(LevelTypes::labyrinthTiles(10, 7) === LevelTypes::labyrinthTiles(14, 7), 'a block differs');
    $looks = [];
    for ($b = 1; $b <= 40; $b++) $looks[implode('/', LevelTypes::labyrinthTiles($b * 5, 7))] = true;
    ok(count($looks) > 5, 'always the same look');
    $l = generate_labyrinth(15, 1, 7);
    ok([$l->floorType, $l->wallType] === LevelTypes::labyrinthTiles(15, 7) && reachable($l, $l->entrance, $l->exit), 'level 15');
});

$t = microtime(true);
generate_labyrinth(100, 1);
printf("info: depth-100 level (109x109) generated in %.0f ms\n", (microtime(true) - $t) * 1000);

exit($fail ? 1 : 0);
