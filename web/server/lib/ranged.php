<?php
// Ranged combat of the players: bows, crossbows and slings with the equipped ammunition.
// Pure rules on arrays like combat.php; the game service loads the monsters and stores the results
// (the result has the same form as a spell's, so GameService::castWith can store it).
//
// Ported from ranged_combat.pbi (FireRangedWeapon, PlayerCheckRangedAttack, animate_projectile) and
// attributes.pbi (ranged_basic, ranged_weapon, ranged_ammunition, ranged_final), DamageMonster's
// enchantments (combat.pbi), SpawnExplosion and SpawnRay (magic.pbi).
// Throwing weapons (inventory.pbi throw, itemtest.pbi Throwable) and the blind shot into the dark
// (PlayerCheckRangedAttack: noVision) since stage 35. Not yet ported: the leader skill's bonus.

require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/combat.php';
require_once __DIR__ . '/magic.php';

final class Ranged
{
    // #ENCHANT_* (constants.pbi)
    public const MAGIC = 1 << 0;
    public const POISON = 1 << 2;
    public const DEMONSLAYER = 1 << 3;
    public const DRAGONSLAYER = 1 << 4;
    public const PIERCING = 1 << 5;
    public const LIGHTNING = 1 << 7;
    public const TRUESTRIKE = 1 << 10;
    public const FIRE = 1 << 11;
    public const COLD = 1 << 12;
    public const EXPLODING = 1 << 13;
    public const ICERAY = 1 << 14;

    /** Range of a shot in the facing direction (FireRangedWeapon: i = 0 To 5) */
    public const RANGE = 5;

    private static function has(array $c, string $skill): bool
    {
        return Combat::has($c, $skill);
    }

    private static function chance(): int
    {
        return rnd(99) + 1;
    }

    /** The equipped bow (or sling, crossbow): backpack slot or null */
    public static function weaponSlot(array $c): ?int
    {
        foreach ($c['inventory'] ?? [] as $n => $i) {
            if ($i['equipped'] && Items::get($i['id'])['type'] === 'BOW') return $n;
        }
        return null;
    }

    /** The enchantments of an item in the backpack (Inventory\Enchantments; from the item kind) */
    private static function enchantments(array $item): int
    {
        return (int)($item['enchantments'] ?? Items::get($item['id'])['enchantments'] ?? 0);
    }

    /**
     * ranged_basic(type 1) + ranged_weapon + ranged_ammunition + ranged_final: what a shot would do.
     * @param bool $arcane the arcane shot: magic instead of the ammunition (needs the skill and 1 mana)
     * @return array{weapon: ?int, ammo: ?int, attack: int, min: int, max: int, crit: int, enchant: int, bow: bool, arcane: bool}
     *         weapon/ammo: backpack slots (ammo -1 for the arcane shot); attack in percent (after ranged_final)
     */
    /**
     * ranged_basic: PlayerGetAttack + 4; bow mastery (type 1, shooting) or throwing weapons (type 2, throwing)
     * +2 attack and damage; critical luck + dexterity (x 2 sharpshooter); dexterity and precise shot add damage.
     * @return array{0: int, 1: int, 2: int, 3: int} attack, min, max, critical
     */
    private static function basic(array $c, bool $throw): array
    {
        $dex = Character::dexterity($c);
        $attack = 4 + $c['attack'] + Magic::enchantment($c, 'PRECISION') + Magic::enchantment($c, 'SONG_OF_BATTLES') - Character::daylight($c);
        $min = $max = 0;
        if (self::has($c, $throw ? 'WURFWAFFEN' : 'BOGENSCHIESSEN')) { $attack += 2; $min += 2; $max += 2; }
        $crit = Character::luck($c) + $dex;
        if (self::has($c, 'SCHARFSCHUETZE')) $crit *= 2;
        $min += intdiv($dex, 2);                                  // dexterity adds to the damage
        $max += $dex;
        if (self::has($c, 'PRECISE_SHOT')) {                      // precise shot: perception too
            $min += intdiv(Character::perception($c), 2);
            $max += Character::perception($c);
        }
        return [$attack, $min, $max, $crit];
    }

    /**
     * ranged_final: percent; accuracy + dexterity/2; armour encumbrance -5 % a point; the curse of Ares
     * @return array{0: int, 1: int} attack in percent, critical
     */
    private static function finish(array $c, int $attack, int $crit): array
    {
        $attack *= 10;
        if (self::has($c, 'ACCURACY')) $attack += intdiv(Character::dexterity($c) * 10, 2);
        if (!self::has($c, 'KAMPF_IN_RUESTUNG')) $attack = intdiv($attack * (20 - Inventory::armour($c)[2]), 20);
        if (Curses::has($c, 'DES_ARES') || $attack < 10) $attack = 10;
        return [$attack, min(self::has($c, 'SCHARFSCHUETZE') ? 45 : 30, $crit)];
    }

    public static function values(array $c, bool $arcane = false): array
    {
        [$attack, $min, $max, $crit] = self::basic($c, false);

        // ranged_weapon: attack, damage and critical of the bow
        $weapon = self::weaponSlot($c);
        $ammo = null;
        $bow = false;
        $enchant = 0;
        if ($weapon !== null) {
            $w = $c['inventory'][$weapon];
            $p = Items::get($w['id']);
            $attack += $p['a1'];
            $min += $p['a2'];
            $max += $p['a2'];
            $crit += $p['a3'];
            $attack += Inventory::bonus($c, 'bowAttack');           // bogentreffergegenstand, bogenschadengegenstand
            $min += Inventory::bonus($c, 'bowDamage');
            $max += Inventory::bonus($c, 'bowDamage');
            $sling = $p['key'] === 'SCHLEUDER';
            $bow = !$sling;
            $enchant = self::enchantments($w);
            // ranged_ammunition: the first equipped ammunition; stones and steel balls only for the sling,
            // everything else not for it
            foreach ($c['inventory'] as $n => $i) {
                $a = Items::get($i['id']);
                if (!$i['equipped'] || $a['type'] !== 'AMMUNITION') continue;
                if (in_array($a['key'], ['STEINE', 'STAHLKUGELN'], true) !== $sling) break;
                $attack += $a['a2'];
                $min += $a['a3'];
                $max += $a['a3'];
                $crit += $a['a4'];
                $ammo = $n;
                break;
            }
        }
        // the arcane shot: 1 mana instead of an arrow; the spell power adds to attack and damage
        $arcane = $arcane && self::has($c, 'ARCANE_SHOT') && $c['mana'] >= 1;
        if ($arcane) {
            $power = Magic::power($c);
            $ammo = -1;
            $attack += $power;
            $min += $power * 2;
            $max += $power * 3;
            $enchant |= self::MAGIC;
        } elseif ($ammo !== null) {
            $enchant |= self::enchantments($c['inventory'][$ammo]);
        }
        if (Magic::enchantment($c, 'BREAKER')) $enchant |= self::PIERCING;

        [$attack, $crit] = self::finish($c, $attack, $crit);

        return ['weapon' => $weapon, 'ammo' => $ammo, 'attack' => $attack, 'min' => $min, 'max' => $max,
                'crit' => $crit, 'enchant' => $enchant, 'bow' => $bow, 'arcane' => $arcane];
    }

    /**
     * FireRangedWeapon: shoot in the facing direction (up to 5 tiles, the first monster or wall) or at a
     * chosen tile in a straight line (attackGround). Zen archery shoots again while the monster still stands.
     * @param array $me      player row with 'character', 'name', 'x', 'y', 'face', 'depth' (changed)
     * @param ?array $target [x, y] or null for the facing direction
     * @param array $monsters monster rows of the level keyed "x,y" (changed)
     * @return array{events: array, endsTurn: bool, hits: array} like Magic::cast
     */
    public static function fire(array &$me, ?array $target, Level $level, array &$monsters, bool $arcane = false): array
    {
        $c = &$me['character'];
        $depth = (int)$me['depth'];
        $out = ['events' => [], 'endsTurn' => false, 'hits' => [], 'cast' => false];
        $say = function (string $msg, $arg = null, string $color = 'WHITE') use (&$out) { $out['events'][] = [$msg, $arg, $color]; };

        if ($target !== null) {
            [$tx, $ty] = $target;
            if (!Magic::inSight($level, $me['x'], $me['y'], $tx, $ty, true)) throw new GameError('Kein Ziel in gerader Linie');
            $me['face'] = $tx < $me['x'] ? 3 : ($tx > $me['x'] ? 1 : ($ty < $me['y'] ? 0 : 2));
        }
        $v = self::values($c, $arcane);
        if ($v['weapon'] === null || $v['ammo'] === null) {
            $say('MESSAGE_0014', null, 'RED');
            return $out;
        }
        if ($v['arcane']) {
            $c['mana']--;
            $say('MESSAGE_0983', null, 'BLUE');
        }
        [$dx, $dy] = [[0, -1], [1, 0], [0, 1], [-1, 0]][$me['face']] ?? [0, 1];
        $ammoKey = $v['ammo'] >= 0 ? Items::get($c['inventory'][$v['ammo']]['id'])['key'] : null;

        for ($shots = self::has($c, 'ZEN_BOGEN') ? 2 : 1; $shots > 0; $shots--) {
            $wall = false;
            if ($target !== null) {
                [$x, $y] = $target;
            } else {
                for ($i = 0; $i <= self::RANGE; $i++) {
                    [$x, $y] = [$me['x'] + $i * $dx, $me['y'] + $i * $dy];
                    if (self::monsterAt($monsters, $x, $y)) break;
                    if ($level->isImpassable($x, $y)) { $wall = true; break; }
                }
            }
            // the projectile flies; against a wall it stops in front of it
            [$ex, $ey] = $wall ? [$x - $dx, $y - $dy] : [$x, $y];
            if ($ex !== $me['x'] || $ey !== $me['y']) {
                $say('', Combat::args(['shot' => [$me['x'], $me['y'], $ex, $ey, $depth, ...self::sprite($v, $ammoKey, $me['face'])]]));
            }
            if (self::monsterAt($monsters, $x, $y)) {
                self::hit($me, $monsters, "$x,$y", $v, $out, !self::canSee($c, $x - $me['x'], $y - $me['y']));
            }
            if ($v['enchant'] & self::EXPLODING) {
                // SpawnExplosion: fire on the 3x3 tiles around, not magical (no resistance roll)
                $say('', Combat::args(['area' => [$x, $y, $depth, Magic::spell('FIREBALL')['icon'] ?? 0, 1]]));
                for ($ox = -1; $ox <= 1; $ox++) for ($oy = -1; $oy <= 1; $oy++) {
                    Magic::damageTile($me, $level, $monsters, $x + $ox, $y + $oy, $v['min'], 'FIRE', false, $out);
                }
            }
            if ($v['enchant'] & self::ICERAY) self::iceRay($me, $level, $monsters, $x, $y, $dx, $dy, $v['min'], $out);
            if (!self::monsterAt($monsters, $x, $y)) break;
        }

        $out['endsTurn'] = true;
        Magic::disruptInvisibility($c);
        if ($v['ammo'] >= 0) {                                    // one arrow less
            $c['inventory'][$v['ammo']]['amount']--;
            if ($c['inventory'][$v['ammo']]['amount'] < 1) {
                array_splice($c['inventory'], $v['ammo'], 1);
                $say('MESSAGE_0263');
            }
        }
        return $out;
    }

    /**
     * PlayerGetVision: the light radius in pixels (lamps and torches, the light spell squared, the song of hope,
     * perception; a shape sees as far as its kind; night vision sees the whole view, short sight halves it,
     * the curse of blindness leaves 20). The same as the browser's vision().
     */
    public static function vision(array $c): int
    {
        if (Curses::has($c, 'BLINDHEIT')) return 20;
        $shape = Character::shape($c);
        $area = $shape ? Character::SHAPES[$shape]['sight'] : sqrt(Inventory::light($c) + Magic::light($c) ** 2) + 0.8;
        $sight = (int)floor(($area + Magic::enchantment($c, 'SONG_OF_HOPE')) * 24 + Character::perception($c) * 4);
        if (self::has($c, 'NACHTSICHT') || !empty($c['outdoor'])) $sight = (int)floor(32 * sqrt(2 * (7 - 1.5) ** 2)) + 1;
        if (self::has($c, 'KURZSICHTIG')) $sight = intdiv($sight, 2);
        if (!empty($c['darkness'])) $sight = intdiv($sight, 2);       // the level modifier magical darkness
        return max(20, $sight);
    }

    /**
     * Is the tile at (dx, dy) from me lit enough to aim at (the visibility matrix of procs_graphics.pbi >= 2:
     * the light radius reaches past the tile's far corner minus 16 pixels)? The true light and the aurora light
     * everything. Walls are not looked at: a target in a straight line is checked for them already.
     */
    public static function canSee(array $c, int $dx, int $dy): bool
    {
        if (abs($dx) > 6 || abs($dy) > 6) return false;
        if (Magic::enchantment($c, 'TRUE_LIGHT') || Magic::enchantment($c, 'AURORA')) return true;
        if (!empty($c['outdoor']) && !self::has($c, 'KURZSICHTIG')) return true;     // daylight: all is seen (AlwaysVisible)
        if ($dx === 0 && $dy === 0) return true;
        $sight = self::vision($c);
        $pp = 7 * 32 - 16;                                        // the centre of my tile in the 13x13 view
        $x = 7 + $dx;
        $y = 7 + $dy;
        $fx = max(abs($pp - ($x - 1) * 32), abs($pp - $x * 32));
        $fy = max(abs($pp - ($y - 1) * 32), abs($pp - $y * 32));
        return ($sight + 16) ** 2 > $fx * $fx + $fy * $fy;
    }

    /** Throwable: daggers, axes and spears (not conjured ones), stones and steel balls */
    public static function throwable(array $item): bool
    {
        if (($item['duration'] ?? 0) > 0) return false;
        $p = Items::get($item['id']);
        if (in_array($p['key'], ['STEINE', 'STAHLKUGELN'], true)) return true;
        return $p['type'] === 'WEAPON' && in_array($p['class'] ?? '', ['DAGGER', 'AXE', 'POLEARM'], true);
    }

    /**
     * throw (inventory.pbi): throw a dagger, axe or spear, a stone or a steel ball at a monster in a straight line.
     * ranged_basic with throwing weapons instead of bow mastery, plus attack, damage and critical of the thrown
     * item (a stone: like ammunition), ranged_final; the item's enchantments count. A stone is used up; a weapon
     * lands on the monster's tile or next to it ('thrown': [x, y, item], the game service puts it down) and may wear.
     * Nobody there (MESSAGE_0246) or a wall in between (MESSAGE_0233): nothing happens, the turn goes on.
     * @return array like fire()
     */
    public static function throwItem(array &$me, int $slot, array $target, Level $level, array &$monsters): array
    {
        $c = &$me['character'];
        $depth = (int)$me['depth'];
        $out = ['events' => [], 'endsTurn' => false, 'hits' => [], 'cast' => false];
        $say = function (string $msg, $arg = null, string $color = 'WHITE') use (&$out) { $out['events'][] = [$msg, $arg, $color]; };
        $item = $c['inventory'][$slot] ?? null;
        if (!$item || !self::throwable($item)) throw new GameError('Das lässt sich nicht werfen');
        $p = Items::get($item['id']);
        $stone = $p['type'] === 'AMMUNITION';
        [$tx, $ty] = $target;
        if (($tx === $me['x']) === ($ty === $me['y']) || !Magic::inSight($level, $me['x'], $me['y'], $tx, $ty)) {
            $say('MESSAGE_0233', null, 'RED');
            return $out;
        }
        if (!self::monsterAt($monsters, $tx, $ty)) {
            $say('MESSAGE_0246', null, 'RED');
            return $out;
        }
        if ($item['amount'] === 1) $c['inventory'][$slot]['equipped'] = false;   // PlayerUnEquipItem
        $me['face'] = $tx < $me['x'] ? 3 : ($tx > $me['x'] ? 1 : ($ty < $me['y'] ? 0 : 2));

        [$attack, $min, $max, $crit] = self::basic($c, true);
        if ($stone) {
            [$attack, $min, $max, $crit] = [$attack + $p['a2'], $min + $p['a3'], $max + $p['a3'], $crit + $p['a4']];
        } else {
            [$attack, $min, $max, $crit] = [$attack + $p['a1'], $min + $p['a2'], $max + $p['a2'], $crit + $p['a3']];
        }
        [$attack, $crit] = self::finish($c, $attack, $crit);
        $v = ['attack' => $attack, 'min' => $min, 'max' => $max, 'crit' => $crit, 'enchant' => self::enchantments($item),
              'bow' => false, 'arcane' => false];
        if (Magic::enchantment($c, 'BREAKER')) $v['enchant'] |= self::PIERCING;

        // animate_projectile: 7 dagger, 8 axe (both spinning), 9 spear (by direction), 11 stone, 16 steel ball
        $sprite = match (true) {
            $stone => self::sprite($v, $p['key'], $me['face']),
            ($p['class'] ?? '') === 'DAGGER' => ['projectiles', 0, 0, 32, 32],
            ($p['class'] ?? '') === 'AXE' => ['projectiles', 0, 32, 32, 32],
            default => ['projectiles', $me['face'] * 32, 64, 32, 32],
        };
        $say('', Combat::args(['shot' => [$me['x'], $me['y'], $tx, $ty, $depth, ...$sprite]]));
        $def = Monsters::get($monsters["$tx,$ty"]['kind']);
        self::hit($me, $monsters, "$tx,$ty", $v, $out, !self::canSee($c, $tx - $me['x'], $ty - $me['y']));

        $out['endsTurn'] = true;
        Magic::disruptInvisibility($c);
        if ($stone) {
            $c['inventory'][$slot]['amount']--;
            if ($c['inventory'][$slot]['amount'] < 1) {
                array_splice($c['inventory'], $slot, 1);
                $say('MESSAGE_0263');
            }
            return $out;
        }
        // the weapon flies away: worn like a weapon after a blow (DamagePlayerWeapons), then it lies there
        $thrown = ['amount' => 1, 'equipped' => false] + $item;
        $thrown['amount'] = 1;
        $sunder = Monsters::hasTrait($def, 'SUNDERWEAPON');
        if (rnd(99) + 1 < Inventory::wearChance($c, $sunder) && $p['durability'] > 0) {
            $thrown['durability'] = max(0, ($thrown['durability'] ?? $p['durability']) - ($sunder ? 2 + rnd(4) : 1 + rnd(2)));
        }
        Inventory::removeOne($c, $slot);
        $out['thrown'] = [$tx, $ty, $thrown];
        return $out;
    }

    private static function monsterAt(array $monsters, int $x, int $y): bool
    {
        return isset($monsters["$x,$y"]) && empty($monsters["$x,$y"]['dead']);
    }

    /**
     * animate_projectile: the picture of the shot, [sheet, sx, sy, w, h]: an arrow (5) or the arcane
     * shot (15) by the direction it flies, a stone (11) or a steel ball (16) from the items.
     */
    public static function sprite(array $v, ?string $ammoKey, int $face): array
    {
        if ($v['arcane']) return ['projectiles', $face * 32, 10 * 32, 32, 32];
        if ($v['bow']) return ['projectiles', $face * 32, 3 * 32, 32, 32];
        if ($ammoKey === 'STAHLKUGELN') return ['items', 3 * 32, 18 * 32, 32, 32];
        return ['items', 62, 576, 18, 18];
    }

    /** PlayerCheckRangedAttack + DamageMonster with the enchantments of bow and ammunition */
    private static function hit(array &$me, array &$monsters, string $k, array $v, array &$out, bool $dark = false): void
    {
        $c = &$me['character'];
        $mon = &$monsters[$k];
        $def = Monsters::get($mon['kind']);
        $depth = (int)$me['depth'];
        $enchant = $v['enchant'];
        [$attack, $min, $max, $crit] = [$v['attack'], $v['min'], $v['max'], $v['crit']];
        $say = function (string $msg, $arg = null, string $color = 'WHITE') use (&$out) { $out['events'][] = [$msg, $arg, $color]; };

        // to a monster that cannot see the invisible shooter it is the same as blind: no defence
        $blind = $mon['status'] === Monsters::STATUS_BLIND || (Magic::invisible($c) && !Monsters::hasTrait($def, 'SEE_INVISIBLE'));
        if ($mon['status'] !== Monsters::STATUS_ASLEEP && !$blind) $attack -= $def['defense'] * 10;

        $bonus = function (int $att, int $dam) use (&$attack, &$min, &$max) {
            $attack += $att;
            $min += $dam;
            $max += $dam;
        };
        $is = fn(string $type) => Monsters::hasType($def, $type);
        $lore = $c['lore'] ?? [];
        if ($is('HUMAN') && self::has($c, 'KOPFGELDJAEGER')) $bonus(30, 3);
        if ($is('GHOST') && self::has($c, 'GEISTERJAEGER')) $bonus(50, 5);
        if ($is('GOBLINOID')) $bonus(($lore['GOBLINOID'] ?? 0) * 20, ($lore['GOBLINOID'] ?? 0) * 2);
        if ($is('SPIDER')) $bonus(($lore['SPIDER'] ?? 0) * 20, ($lore['SPIDER'] ?? 0) * 2);
        if ($is('UNDEAD')) {
            $bonus(($lore['UNDEAD'] ?? 0) * 20, ($lore['UNDEAD'] ?? 0) * 2);
            if (self::has($c, 'PALADIN')) $bonus(30, 3);
        }
        if ($is('ANIMAL')) {
            $bonus(($lore['ANIMAL'] ?? 0) * 20, ($lore['ANIMAL'] ?? 0) * 2);
            if (self::has($c, 'HUNTER')) $bonus(30, 3);
        }
        if ($is('PLANT')) $bonus(($lore['PLANT'] ?? 0) * 20, ($lore['PLANT'] ?? 0) * 2);
        if ($is('DEMON')) {
            $attack += ($lore['DEMON'] ?? 0) * 20;
            $min += ($lore['DEMON'] ?? 0) * 2;                    // sic: only the minimum
            if ($enchant & self::DEMONSLAYER) $bonus(70, 7);
        }
        if ($is('DRAGON') && ($enchant & self::DRAGONSLAYER)) $bonus(70, 7);
        $attack = max(1, min(99, $attack));

        $magical = ($enchant & self::MAGIC) || self::has($c, 'GEISTERJAEGER');
        $sure = (bool)($enchant & self::TRUESTRIKE);              // the soul seeker: never misses
        if (Monsters::hasTrait($def, 'INVULNERABLE') && !$magical) {
            $say('MESSAGE_0736', null, 'RED');
            return;
        }
        // a monster in the dark (not lit enough to aim, matrix < 2) or an invisible one: half the shots miss,
        // unless one shoots with accuracy or a soul seeker
        $dark = $dark && !self::has($c, 'ACCURACY') && !$sure;
        $invisible = !$dark && Monsters::hasTrait($def, 'INVISIBLE') && !Magic::seesInvisible($c) && !self::has($c, 'ACCURACY') && !$sure;
        $chance = self::chance();
        if (($dark || $invisible) && $chance > 50) {
            $say($dark ? 'MESSAGE_BLIND_ATTACK' : 'MESSAGE_0441', null, 'RED');
            return;
        }
        if ($sure) $attack = 100;
        if ($chance >= $attack) {
            $say('MESSAGE_0016+ (+MESSAGE_0615+#a+%)', Combat::args(['a' => (string)$attack]));
            return;
        }

        $critical = !Monsters::hasTrait($def, 'RESISTCRITICAL') && self::chance() < $crit;
        if ($critical) {
            $say('MESSAGE_hit', Combat::args(['a' => $me['name'], 'b' => '@' . $def['hash'], 'd' => '@MESSAGE_Critical',
                'at' => [$mon['x'], $mon['y'], $depth, -1]]));
            $r = Combat::slay($c, $mon, $depth);
        } else {
            $amount = $min + rnd(max(0, $max - $min));
            $r = Combat::damageMonster($c, $me['name'], $mon, $amount, 'NORMAL', $depth, $magical, (bool)($enchant & self::PIERCING));
            if ($r['hit'] && !$r['killed']) {
                // the poisoned arrow; fire, cold and lightning add half the damage again
                if ($enchant & self::POISON) $mon['poison'] = ($mon['poison'] ?? 0) + rnd(20) + 5;
                $extra = $amount - intdiv($amount, 2);
                foreach ([self::FIRE => 'FIRE', self::COLD => 'ICE', self::LIGHTNING => 'LIGHTNING'] as $bit => $type) {
                    if (!($enchant & $bit) || $r['killed']) continue;
                    $more = Combat::damageMonster($c, $me['name'], $mon, $extra, $type, $depth);
                    $r['events'] = array_merge($r['events'], $more['events']);
                    foreach (['killed', 'dropGold'] as $f) $r[$f] = $r[$f] || $more[$f];
                    $r['gold'] += $more['gold'];
                }
            }
        }
        foreach ($r['events'] as $e) $out['events'][] = $e;
        if ($r['killed']) $mon['dead'] = true;
        $out['hits'][] = [$k, $r];
    }

    /** SpawnRay: frost on every tile from the shooter to where the arrow struck; 2 cold damage to players there */
    public static function iceRay(array &$me, Level $level, array &$monsters, int $x, int $y, int $dx, int $dy, int $amount, array &$out): void
    {
        $depth = (int)$me['depth'];
        $len = $dx * ($x - $me['x']) + $dy * ($y - $me['y']);
        for ($i = 1; $i <= $len; $i++) {
            [$rx, $ry] = [$me['x'] + $i * $dx, $me['y'] + $i * $dy];
            $out['events'][] = ['', Combat::args(['field' => [$rx, $ry, $depth, F('SNOW')]]), 'WHITE'];
            foreach (Magic::$players as &$p) {
                if ($p['depth'] === $depth && $p['x'] === $rx && $p['y'] === $ry && empty($p['character']['dead'])) {
                    Combat::damagePlayer($p['character'], 2, 'ICE');
                }
            }
            unset($p);
        }
        for ($i = 1; $i <= $len; $i++) {
            Magic::damageTile($me, $level, $monsters, $me['x'] + $i * $dx, $me['y'] + $i * $dy, $amount, 'ICE', true, $out);
        }
    }
}
