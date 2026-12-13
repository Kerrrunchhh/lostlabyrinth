<?php
// Ranged attacks and spells of monsters (ranged_combat.pbi: MonsterDoRangedAttack, the ranged part of
// DoAllMonsterAttacks in combat.pbi). Monsters never move in Lost Labyrinth; they shoot, breathe, gaze,
// cast spells or charge at a player in a straight line within their range.
//
// Events use the same format as Combat; 'shot' => [fromX, fromY, toX, toY, depth, sheet, sx, sy, w, h]
// lets the browser fly a projectile picture (animate_projectile) from the monster to the player.

declare(strict_types=1);

require_once __DIR__ . '/level.php';
require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/monsters.php';
require_once __DIR__ . '/combat.php';
require_once __DIR__ . '/character.php';
require_once __DIR__ . '/inventory.php';
require_once __DIR__ . '/magic.php';

final class MonsterRanged
{
    /** Monster traits (load_monsters.pbi spellings) => ranged ability */
    private const TRAITS = [
        'CHARGE' => 'CHARGE', 'CHARGING' => 'CHARGE', 'ARCHERY' => 'ARCHERY', 'STONETHROW' => 'STONE',
        'FIREBREATH' => 'FIRE', 'FROSTBREATH' => 'FROST', 'COLDBREATH' => 'FROST', 'POISONBREATH' => 'POISON',
        'POISIONBREATH' => 'POISON', 'LIGHTNING' => 'LIGHTNING', 'PETRIFY' => 'PETRIFY', 'STONEGAZE' => 'PETRIFY',
        'DEATHGAZE' => 'DEATHGAZE', 'DATHGAZE' => 'DEATHGAZE', 'WEB' => 'WEB',
    ];

    /** animate_projectile pictures in projektile.png (32 px cells): [column, row] */
    private const PIC = ['SPARK' => [0, 6], 'BLUE' => [1, 4], 'GREEN' => [2, 4], 'LIGHTNING' => [1, 8], 'DRAGONFIRE' => [3, 6], 'WEB' => [4, 3]];

    private const HALF_MATRIX_SIZE = 7;

    /** Neither asleep, blind, charmed nor afraid: the monster may attack */
    public static function canAct(array $mon): bool
    {
        return !in_array($mon['status'], [Monsters::STATUS_ASLEEP, Monsters::STATUS_BLIND, Monsters::STATUS_FRIEND], true) && ($mon['fear'] ?? 0) <= 0;
    }

    /** DoAllMonsterAttacks: a spellcaster next to the player casts instead of hitting half of the time */
    public static function castsInstead(array $mon): bool
    {
        return Monsters::get($mon['kind'])['spells'] && rnd(1) === 1 && self::canAct($mon);
    }

    /**
     * DoAllMonsterAttacks, ranged part: the monsters 2 or more tiles away in the 4 directions that can
     * reach the player (range); the search stops behind impassable tiles, monsters do not block it.
     * @return string[] monster keys "x,y" in the original's order
     */
    public static function attackers(array $me, Level $level, array $monsters): array
    {
        $queue = [];
        foreach ([[0, -1], [1, 0], [0, 1], [-1, 0]] as [$dx, $dy]) {
            for ($i = 2; $i <= intdiv($level->size, 2); $i++) {
                $x = $me['x'] + $i * $dx;
                $y = $me['y'] + $i * $dy;
                if ($level->isImpassable($x - $dx, $y - $dy)) break;
                $mon = $monsters["$x,$y"] ?? null;
                if ($mon && empty($mon['dead']) && Monsters::get($mon['kind'])['range'] >= $i && self::canAct($mon)) $queue[] = "$x,$y";
            }
        }
        return $queue;
    }

    /**
     * MonsterDoRangedAttack: one of the monster's ranged abilities or spells, picked at random.
     * Changes the player (life, mana, poison, items, enchantments, position: 'teleported'), the
     * monsters (hp, a charge moves one, a summoned one is added without id) and the level (webs).
     * @param callable $label fn(array $item): string, the item's name as the player knows it
     * @return array events
     */
    public static function attack(array &$me, string $k, Level $level, array &$monsters, callable $label): array
    {
        $mon = $monsters[$k];
        $def = Monsters::get($mon['kind']);
        $c = &$me['character'];
        $depth = (int)$me['depth'];
        $mx = $mon['x'];
        $my = $mon['y'];
        if (abs($me['x'] - $mx) + abs($me['y'] - $my) > $def['range']) return [];
        // sneaking: a monster that is not alert may not notice the player (MonsterDoRangedAttack)
        if (Character::sneaksPast($me['character'], $mon)) return [['MESSAGE_0701', null, 'BLUE']];

        $options = [];
        foreach ($def['traits'] as $t) if (isset(self::TRAITS[$t])) $options[] = self::TRAITS[$t];
        if ($def['spells']) $options[] = 'SPELL';
        if (!$options) return [];

        $events = [];
        $say = function (string $msg, $arg = null, string $color = 'WHITE') use (&$events) {
            $events[] = [$msg, is_array($arg) ? Combat::args($arg) : $arg, $color];
        };
        $shot = fn(array $cell) => ['shot' => [$mx, $my, $me['x'], $me['y'], $depth, 'projectiles', $cell[0] * 32, $cell[1] * 32, 32, 32]];
        $hurt = function (int $amount, string $type) use (&$c, $me, $def, $depth, $say) {
            $done = Combat::damagePlayer($c, $amount, $type);
            $key = ['FIRE' => 'FIRE', 'COLD' => 'COLD', 'LIGHTNING' => 'LIGHTNING', 'POISON' => 'POISON', 'DRAIN' => 'ARCANE', 'TRUE' => 'TRUE'][$type] ?? 'PHYSICAL';
            $say("MESSAGE_DAMAGE_TAKEN+ (+MESSAGE_DAMAGE_TYPE_$key+)", ['m' => '@' . $def['hash'], 'p' => $me['name'], 'd' => (string)$done,
                'at' => [$me['x'], $me['y'], $depth, $done, $type === 'DRAIN' ? 'MAGIC' : $type]], 'RED');
            if ($c['life'] < 1) self::die($c, $say);
            return $done;
        };
        $dodged = function () use ($c, $say): bool {
            if (!Inventory::has($c, 'DODGE') || rnd(99) >= 50) return false;
            $say('MESSAGE_0178', null, 'RED');
            return true;
        };
        $breath = rnd($def['damage'] + 1) + 2;

        switch ($options[rnd(count($options) - 1)]) {
            case 'CHARGE':
                // run up to the player (every tile on the way must be free), then hit
                [$dx, $dy] = [$mx <=> $me['x'], $my <=> $me['y']];
                $occupied = [$level->idx($me['x'], $me['y']) => true];
                foreach ($monsters as $m) if (empty($m['dead'])) $occupied[$level->idx($m['x'], $m['y'])] = true;
                [$x, $y] = [$mx, $my];
                while ($x !== $me['x'] + $dx || $y !== $me['y'] + $dy) {
                    $x -= $dx;
                    $y -= $dy;
                    if (!Monsters::tileIsFree($level, $x, $y, $occupied)) return [];
                }
                $say('MESSAGE_1052', ['hop' => [$x, $y, $depth]], 'RED');
                unset($monsters[$k]);
                $mon['x'] = $x;
                $mon['y'] = $y;
                $monsters["$x,$y"] = $mon;
                foreach (Combat::monsterAttack($c, $me['name'], $mon, [$me['x'], $me['y'], $depth], false, self::stealer($label)) as $e) $events[] = $e;
                break;

            case 'ARCHERY':
                // the arrow points the way it flies
                $cell = $mx < $me['x'] ? [1, 3] : ($mx > $me['x'] ? [3, 3] : ($my < $me['y'] ? [2, 3] : [0, 3]));
                $say('MESSAGE_0024', $shot($cell), 'RED');
                foreach (Combat::monsterAttack($c, $me['name'], $mon, [$me['x'], $me['y'], $depth], true) as $e) $events[] = $e;
                break;

            case 'STONE':
                $say('MESSAGE_0679', ['shot' => [$mx, $my, $me['x'], $me['y'], $depth, 'items', 62, 576, 18, 18]], 'RED');
                foreach (Combat::monsterAttack($c, $me['name'], $mon, [$me['x'], $me['y'], $depth], true) as $e) $events[] = $e;
                break;

            case 'FIRE':
                $say('MESSAGE_0313', $shot(self::PIC['SPARK']), 'RED');
                if (!$dodged()) $hurt($breath, 'FIRE');
                break;

            case 'FROST':
                $say('MESSAGE_0314', $shot(self::PIC['BLUE']), 'BLUE');
                if (!$dodged()) $hurt($breath, 'COLD');
                break;

            case 'POISON':
                $say('MESSAGE_0316', $shot(self::PIC['GREEN']), 'GREEN');
                if (!$dodged()) Inventory::addPoison($c, $breath);
                break;

            case 'LIGHTNING':
                $say('MESSAGE_0317', $shot(self::PIC['LIGHTNING']), 'BLUE');
                if (!$dodged()) $hurt($breath, 'LIGHTNING');
                break;

            case 'PETRIFY':
                // PetrifyPlayer: sense of earth or the protection spell, the gods' favour, luck
                if (Magic::enchantment($c, 'PROTECTION_PETRIFY') || Inventory::has($c, 'ERDE_SPUEREN')) {
                    $say('MESSAGE_0266', null, 'GREY');
                } elseif (Inventory::has($c, 'FAVOURED_OF_THE_GODS') && rnd(1)) {
                    $say('MESSAGE_0429+ (+SKILL_Favoured_of_the_Gods_name+)', null, 'YELLOW');
                } elseif (rnd(99) + 1 <= min(Character::luck($c) * 10, 90)) {
                    $say('MESSAGE_0429', null, 'RED');
                } else {
                    $say('MESSAGE_0318', null, 'RED');
                    $c['petrified'] = max(1, $c['life']);    // a statue: stone to flesh brings it back with this life
                    $c['life'] = 0;
                    self::die($c, $say);
                    if (empty($c['dead'])) unset($c['petrified']);   // a heart stone or reincarnation
                }
                break;

            case 'DEATHGAZE':
                if (Inventory::has($c, 'MONSTER_SPUEREN')) {
                    $say('MESSAGE_0430+ (+SKILL_Monstersense_name+)', null, 'YELLOW');
                } elseif (Inventory::has($c, 'FAVOURED_OF_THE_GODS') && rnd(1)) {
                    $say('MESSAGE_0430+ (+SKILL_Favoured_of_the_Gods_name+)', null, 'YELLOW');
                } elseif (rnd(99) + 1 <= min(Character::luck($c) * 5, 90)) {
                    $say('MESSAGE_0430', null, 'RED');
                } else {
                    $say('MESSAGE_0319', null, 'RED');
                    $c['life'] = 0;
                    self::die($c, $say);
                }
                break;

            case 'WEB':
                // 30 %: a net on the player's tile
                if (rnd(99) + 1 <= 30 && $level->isEmpty($me['x'], $me['y'])) {
                    $say($def['hash'] . '+MESSAGE_0862', $shot(self::PIC['WEB']), 'WHITE');
                    $level->setTile($me['x'], $me['y'], $level->floorType, F('NET'));
                }
                break;

            default:
                self::spell($me, $k, $level, $monsters, $label, $say, $shot, $hurt);
        }
        return $events;
    }

    /** The spell part of MonsterDoRangedAttack */
    private static function spell(array &$me, string $k, Level $level, array &$monsters, callable $label, callable $say, callable $shot, callable $hurt): void
    {
        $c = &$me['character'];
        $mon = $monsters[$k];
        $def = Monsters::get($mon['kind']);
        $depth = (int)$me['depth'];
        $sp = $def['spellpower'];
        $spell = $def['spells'][rnd(count($def['spells']) - 1)];
        $resist = Character::resist($c, 'MAGIC');

        // only stealing, teleport and dispel are resisted outright; the rest is weakened by the resistance
        if (in_array($spell, ['STEAL', 'TELEPORT', 'DISPEL'], true) && rnd(99) + 1 <= $resist) {
            $say('MESSAGE_0187', null, 'BLUE');
            return;
        }
        $factor = 1 - $resist / 100;
        $roll = fn() => rnd($sp + 1) + 2;

        switch ($spell) {
            case 'FIREBALL':
                $say('MESSAGE_0027', $shot(self::PIC['SPARK']), 'BLUE');
                $hurt((int)($roll() * $factor), 'FIRE');
                break;

            case 'FROSTBALL':
                $say('MESSAGE_0027', $shot(self::PIC['BLUE']), 'BLUE');
                $hurt((int)($roll() * $factor), 'COLD');
                break;

            case 'THUNDERBOLT':
                $say('', $shot(self::PIC['LIGHTNING']));
                $hurt((int)((rnd($sp + 2) + 1) * $factor), 'LIGHTNING');
                break;

            case 'CURSE':
                // a random curse for (spell power * 2) + 5 turns (times the factor of this attack)
                $turns = (int)((rnd($sp * 2) + 5) * $factor);
                if ($turns > 0) {
                    $curse = Curses::add($c, null, $turns);
                    $say('MESSAGE_0029+: +' . Curses::name($curse), ['fx' => [$me['x'], $me['y'], $depth, 0]], 'BLUE');
                } else {
                    $say('MESSAGE_0187', null, 'BLUE');
                }
                break;

            case 'STEAL':
                self::steal($c, $label, $say);
                break;

            case 'DRAINMANA':
                $say('MESSAGE_0031', null, 'BLUE');
                $c['mana'] = max(0, $c['mana'] - (int)($roll() * $factor));
                break;

            case 'DRAINLIFE':
                // the monster heals by what it drains (not from a vampire)
                $say('MESSAGE_0032', ['anim' => [$me['x'], $me['y'], $depth, 'drain']], 'BLUE');   // sog() on the player
                $done = $hurt($roll(), 'DRAIN');
                if (!Inventory::has($c, 'VAMPIRISM')) {
                    $monsters[$k]['hp'] = min($def['life'], $monsters[$k]['hp'] + $done);
                }
                break;

            case 'TELEPORT':
                if (Magic::enchantment($c, 'TELEPORT_SHIELD')) {
                    $say('MESSAGE_1050', null, 'PURPLE');
                    break;
                }
                $say('MESSAGE_0521', null, 'BLUE');
                $me['x'] = $level->entrance['x'];
                $me['y'] = $level->entrance['y'];
                $me['teleported'] = true;
                break;

            case 'DISPEL':
                $say('MESSAGE_0594', null, 'BLUE');
                $c['enchantments'] = [];
                break;

            case 'FIRELANCE':
                // flames from the monster through the player and beyond; they burn monsters and the player
                $say('MESSAGE_0756', null, 'BLUE');
                [$dx, $dy] = [$me['x'] <=> $mon['x'], $me['y'] <=> $mon['y']];
                $range = abs($me['x'] - $mon['x']) + abs($me['y'] - $mon['y']) + self::HALF_MATRIX_SIZE;
                $end = [$mon['x'] + $range * $dx, $mon['y'] + $range * $dy];
                $say('', ['shot' => [$mon['x'], $mon['y'], $end[0], $end[1], $depth, 'projectiles', 96, 192, 32, 32]]);
                $nobody = $c;                                  // monsters burnt by monsters give the player nothing
                for ($i = 1; $i <= $range; $i++) {
                    [$x, $y] = [$mon['x'] + $i * $dx, $mon['y'] + $i * $dy];
                    if ($x === $me['x'] && $y === $me['y']) {
                        $hurt(intdiv($roll() * (100 - $resist), 100), 'FIRE');
                    } elseif (isset($monsters["$x,$y"]) && empty($monsters["$x,$y"]['dead'])) {
                        $r = Combat::damageMonster($nobody, $def['hash'], $monsters["$x,$y"], $roll(), 'FIRE', $depth);
                        if ($r['killed']) $monsters["$x,$y"]['dead'] = true;
                    }
                }
                break;

            case 'HEALING':
                // itself first; when unhurt, a hurt living monster on its row it can see
                $target = $k;
                if ($mon['hp'] >= $def['life']) {
                    for ($i = -$def['range']; $i <= $def['range']; $i++) {
                        $t = ($mon['x'] + $i) . ",{$mon['y']}";
                        $m = $monsters[$t] ?? null;
                        if (!$m || !empty($m['dead']) || $m['hp'] >= Monsters::get($m['kind'])['life']) continue;
                        $md = Monsters::get($m['kind']);
                        if (Monsters::hasType($md, 'UNDEAD') || Monsters::hasType($md, 'CONSTRUCT') || Monsters::hasType($md, 'GHOST')) continue;
                        if (!self::lineOfSight($level, $mon['x'], $mon['y'], $m['x'], $m['y'])) continue;
                        $target = $t;
                        break;
                    }
                }
                $tm = &$monsters[$target];
                $tm['hp'] = min(Monsters::get($tm['kind'])['life'], $tm['hp'] + 2 * rnd($sp + 1) + 1);
                $say(Monsters::get($tm['kind'])['hash'] . '+: +' . Magic::spell('HEAL')['hash'] . '_name',
                    ['anim' => [$tm['x'], $tm['y'], $depth, 'heal']], 'BLUE');      // the heal rings
                break;

            case 'SUMMONMONSTER':
                // a random monster of about its level close to the player, where the summoner can see it
                $new = Monsters::random(max(1, intdiv($def['minlevel'], 2) + $sp));
                if (!$new) break;
                $occupied = [$level->idx($me['x'], $me['y']) => true];
                foreach ($monsters as $m) if (empty($m['dead'])) $occupied[$level->idx($m['x'], $m['y'])] = true;
                for ($tx = 0; $tx <= $def['range']; $tx++) {
                    for ($ty = 0; $ty <= $def['range']; $ty++) {
                        foreach ([1, -1] as $sign) {
                            [$x, $y] = [$me['x'] + $sign * $tx, $me['y'] + $sign * $ty];
                            if (!$level->inBounds($x, $y) || !Monsters::tileIsFree($level, $x, $y, $occupied)) continue;
                            if (abs($x - $mon['x']) + abs($y - $mon['y']) > $def['range'] || !self::lineOfSight($level, $mon['x'], $mon['y'], $x, $y)) continue;
                            $monsters["$x,$y"] = ['kind' => $new['hash'], 'x' => $x, 'y' => $y, 'hp' => $new['life'],
                                'status' => Monsters::STATUS_NORMAL, 'skilldrop' => Monsters::LATE_SPAWN, 'duration' => 0, 'fear' => 0];
                            $say('MESSAGE_0982', ['fx' => [$x, $y, $depth, 0]], 'BLUE');
                            return;
                        }
                    }
                }
                break;
        }
    }

    /** StealFromPlayer for Combat::monsterAttack: fn(array &$c) returning the events */
    public static function stealer(callable $label): callable
    {
        return function (array &$c) use ($label): array {
            $events = [];
            self::steal($c, $label, function (string $msg, $arg = null, string $color = 'WHITE') use (&$events) {
                $events[] = [$msg, $arg, $color];
            });
            return $events;
        };
    }

    /** StealFromPlayer: perception (and bounty hunting) may stop it; a waterskin only loses a sip or two */
    private static function steal(array &$c, callable $label, callable $say): void
    {
        $prevent = Character::perception($c) * 3 + (Inventory::has($c, 'BOUNTY_HUNTER') ? 50 : 0);
        if (rnd(99) < min($prevent, 90)) {
            $say('MESSAGE_0880', null, 'BLUE');
            return;
        }
        $slots = array_keys(array_filter($c['inventory'] ?? [], fn($it) => !$it['equipped']));
        if (!$slots) {
            $say('MESSAGE_0037', null, 'BLUE');
            return;
        }
        $slot = $slots[rnd(count($slots) - 1)];
        $item = $c['inventory'][$slot];
        $say('MESSAGE_0871+#', $label($item), 'BLUE');
        if (Items::get($item['id'])['key'] === 'WASSERSCHLAUCH' && $item['status'] > 0) {
            $c['inventory'][$slot]['status'] -= min($item['status'], rnd(1) + 1);
        } else {
            Inventory::removeOne($c, $slot);
        }
    }

    private static function die(array &$c, callable $say): void
    {
        foreach (Combat::killPlayer($c) as [$msg, $arg, $color]) $say($msg, $arg, $color);
    }

    /** CheckLineOfSight: no tile blocking the sight on the straight line between the two (Bresenham) */
    private static function lineOfSight(Level $level, int $x0, int $y0, int $x1, int $y1): bool
    {
        $dx = abs($x1 - $x0);
        $dy = -abs($y1 - $y0);
        $sx = $x0 < $x1 ? 1 : -1;
        $sy = $y0 < $y1 ? 1 : -1;
        $err = $dx + $dy;
        [$x, $y] = [$x0, $y0];
        while ($x !== $x1 || $y !== $y1) {
            $e2 = 2 * $err;
            if ($e2 >= $dy) { $err += $dy; $x += $sx; }
            if ($e2 <= $dx) { $err += $dx; $y += $sy; }
            if ($x === $x1 && $y === $y1) break;
            $i = $level->idx($x, $y);
            if (Fields::prop($level->bg[$i], 'blockLos') || ($level->fg[$i] && Fields::prop($level->fg[$i], 'blockLos'))) return false;
        }
        return true;
    }
}
