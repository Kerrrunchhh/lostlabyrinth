<?php
// Run: php web/server/tests/traps_test.php   (no database needed)

require_once __DIR__ . '/../lib/labyrinth.php';
require_once __DIR__ . '/../lib/traps.php';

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

check('trap data from init_fields.pbi', function () {
    ok(Traps::isTrap(F('SPEARTRAP2')) && Traps::isTrap(F('TRAPDOOR2')) && !Traps::isTrap(F('NET')), 'flags');
    ok(Traps::flags(F('TRAPDOOR2')) & Traps::PERSISTS, 'trapdoor persists');
    ok(Traps::flags(F('RUNETRAP_FIRE2')) & Traps::RUNETRAP, 'rune trap');
});

check('random traps respect min and max level', function () {
    rng_seed(4);
    $seen = [];
    for ($i = 0; $i < 400; $i++) $seen[Traps::random(3)] = true;
    $names = array_map(fn($id) => array_search($id, Fields::$ID, true), array_keys($seen));
    sort($names);
    ok($names === ['ALARM_TRAP', 'NET_TRAP', 'SPEARTRAP2'], 'level 3: ' . implode(',', $names));
    for ($i = 0; $i < 400; $i++) ok(Traps::random(60) !== F('SPEARTRAP2'), 'spear trap 2 ends at level 54');
});

check('labyrinth: no traps before level 3, about one per 30 free tiles after', function () {
    $count = fn(Level $l) => count(array_filter($l->fg, fn($f) => Traps::isTrap($f)));
    for ($seed = 1; $seed <= 10; $seed++) ok($count(generate_labyrinth(2, $seed)) === 0, 'traps on level 2');
    $total = 0;
    for ($seed = 1; $seed <= 10; $seed++) {
        $l = generate_labyrinth(12, $seed);
        $total += $count($l);
        foreach ($l->fg as $i => $f) {
            if (!Traps::isTrap($f) || $f === F('NAILPIT')) continue;          // nail pits: seen from the start (999, -1)
            ok($l->stat1[$i] >= 0 && $l->stat1[$i] <= 99 && $l->stat2[$i] >= 0 && $l->stat2[$i] <= 99, 'difficulties');
        }
        ok($l->getFg($l->entrance['x'], $l->entrance['y']) === F('STAIRS_UP'), 'entrance kept');
    }
    ok($total >= 10, "only $total traps in 10 levels");
});

check('hidden traps are not sent to the browser', function () {
    $l = generate_labyrinth(12, 3);
    $fg = array_values(unpack('C*', base64_decode($l->clientTiles()['fg'])));
    foreach ($l->fg as $i => $f) {
        if ($f === F('NAILPIT')) ok($fg[$i] === $f, 'nail pit not shown');
        elseif (Traps::isTrap($f)) ok($fg[$i] === 0, 'trap visible before it was found');
    }
    foreach ($l->fg as $i => $f) {
        if (!Traps::isTrap($f)) continue;
        $l->stat2[$i] = -1;
        $fg = array_values(unpack('C*', base64_decode($l->clientTiles()['fg'])));
        ok($fg[$i] === $f, 'found trap not shown');
        break;
    }
});

check('finding and dodging traps (attributes.pbi, traps.pbi)', function () use ($S) {
    $c = Character::build([]);                                    // perception 1
    ok(Traps::findSkill($c, 1) === 29, 'find: 10 - 1 + 20 = ' . Traps::findSkill($c, 1));
    ok(Traps::findSkill(Character::build($S('UNAUFMERKSAM')), 1) === 0, 'unobservant never finds');
    ok(Traps::findSkill(Character::build($S('FALLENKUNDE')), 1) === 59, 'trap lore skill +30');
    ok(Traps::findSkill(Character::build($S('GEFAHREN_SPUEREN')), 1) === 90, 'danger sense, capped at 90');
    ok(Traps::dodgeChance($c, 1) === 10 && Traps::dodgeChance($c, 11) === 5, 'dodge minus one per two levels');
    $c['trapLore'] = 2;
    ok(Traps::dodgeChance($c, 1) === 14, 'trap lore +2 each');
});

check('damage to the player: armour, resistance, toughness (DamagePlayer)', function () use ($S) {
    $c = Character::build([]);
    $c['resistFire'] = 50;
    $life = $c['life'];
    ok(Combat::damagePlayer($c, 5, 'FIRE') === 3 && $c['life'] === $life - 3, '5 fire at 50 % resist: 3 (rounded)');
    $t = Character::build($S('TOUGHNESS'));
    ok(Combat::damagePlayer($t, 6, 'TRUE') === 6, 'true damage ignores toughness');
    ok(Combat::damagePlayer($t, 6, 'COLD') === 4, 'toughness: two thirds');
});

echo $fail ? "\n$fail FAILED\n" : "\nall passed\n";
exit($fail ? 1 : 0);
