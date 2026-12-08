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

$t = microtime(true);
generate_labyrinth(100, 1);
printf("info: depth-100 level (109x109) generated in %.0f ms\n", (microtime(true) - $t) * 1000);

exit($fail ? 1 : 0);
