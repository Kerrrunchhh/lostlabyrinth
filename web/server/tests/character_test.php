<?php
// Run: php web/server/tests/character_test.php   (no database needed)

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
$S = fn(string ...$keys): array => array_map(fn($k) => Skills::id($k), $keys);
$template = function (string $key): array {
    foreach (Skills::$data['templates'] as $t) if ($t['key'] === $key) return $t['skills'];
    throw new RuntimeException("no template $key");
};

check('all 9 class templates are valid and cost exactly 14', function () {
    ok(count(Skills::$data['templates']) === 9, 'expected 9 templates');
    foreach (Skills::$data['templates'] as $t) {
        $err = Character::validate($t['skills']);
        ok($err === null, "{$t['key']}: $err");
        ok(Character::build($t['skills'])['pointsLeft'] === 0, "{$t['key']}: points left");
    }
});

check('empty selection is allowed (14 points unspent)', function () {
    ok(Character::validate([]) === null, 'empty rejected');
    ok(Character::build([])['pointsLeft'] === 14, 'points');
});

check('too many points rejected, flaws give points back', function () use ($S) {
    // 8 skills of cost 2 = 16 > 14
    $two = array_slice(array_map(fn($s) => $s['id'], array_filter(Skills::$data['skills'], fn($s) => $s['cost'] === 2 && $s['group'] > 0)), 0, 8);
    ok(Character::validate($two) !== null, '16 points accepted');
    // a flaw worth >= 2 makes it fit
    $flaw = array_values(array_filter(Skills::$data['skills'], fn($s) => $s['cost'] <= -2 && $s['group'] > 0))[0]['id'];
    $withFlaw = array_merge($two, [$flaw]);
    $excl = array_filter(Skills::$data['exclusive'], fn($p) => in_array($p[0], $withFlaw) && in_array($p[1], $withFlaw));
    if (!$excl) ok(Character::validate($withFlaw) === null, 'flaw did not pay for it: ' . Character::validate($withFlaw));
});

check('exclusive skills rejected (No Magic + Mana)', function () use ($S) {
    ok(str_contains((string)Character::validate($S('NO_MAGIC', 'MANA')), 'schließen sich aus'), 'accepted');
});

check('internal skills (group -1) cannot be picked', function () use ($S) {
    ok(Character::validate($S('FIGHTSTYLE_NORMAL')) !== null, 'internal skill accepted');
    ok(Character::validate([99999]) !== null, 'unknown id accepted');
});

check('Cannibal needs Outcast, Vampirism also Forsaken', function () use ($S) {
    ok(Character::validate($S('CANNIBAL')) !== null, 'cannibal alone accepted');
    ok(Character::validate($S('CANNIBAL', 'AUSGESTOSSEN')) === null, 'cannibal + outcast rejected');
    ok(Character::validate($S('VAMPIRISM', 'AUSGESTOSSEN')) !== null, 'vampire without forsaken accepted');
});

check('starting values: defaults (SpawnPlayer)', function () {
    $c = Character::build([]);
    ok($c['maxLife'] === 12 && $c['maxMana'] === 12 && $c['attack'] === 1 && $c['strength'] === 1, 'defaults');
    ok(Inventory::light($c) === 0, 'torch not lit yet (as in the original)');
});

check('starting values: warrior template', function () use ($template) {
    $c = Character::build($template('WARRIOR'));
    ok($c['maxLife'] === 21 && $c['life'] === 21, 'constitution: 12 + 9 = 21, got ' . $c['maxLife']);
    ok($c['attack'] === 4, 'combat training: 1 + 3, got ' . $c['attack']);
    ok($c['maxMana'] === 0 && $c['power'] === 0, 'no magic');
});

check('starting values: white mage (Mana, Weak, Poverty)', function () use ($template) {
    $c = Character::build($template('WHITE_MAGE'));
    ok($c['maxMana'] === 21 && $c['manaLimit'] === 200, 'mana skill');
    ok($c['maxLife'] === 10 && $c['lifeLimit'] === 50, 'weak');
    $candle = array_search(Items::id('CANDLE'), array_column($c['inventory'], 'id'), true);
    ok($candle !== false && Inventory::light($c) === 0, 'poverty: candles');
    Inventory::toggleEquip($c, $candle);
    ok(Inventory::light($c) === 4, 'poverty: candle 2*2 when lit');
    ok($c['power'] === 4 && $c['circle'] === 4, 'power/circle got ' . $c['power'] . '/' . $c['circle']);
});

check('starting values: thief (Dexterity, Luck)', function () use ($template) {
    $c = Character::build($template('THIEF'));
    ok($c['dexterity'] === 4 && $c['dexterityLimit'] === 20, 'dexterity');
    ok($c['luck'] === 4 && $c['luckLimit'] === 20, 'luck');
});

exit($fail ? 1 : 0);
