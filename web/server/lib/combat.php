<?php
// Melee combat between players and monsters. Pure rules on arrays, no database:
// the game service loads and stores, these functions change the given character/monster
// and return the messages for the log.
//
// Ported from combat.pbi (PlayerDoMeleeAttack, DamageMonster, KillMonster, GivePlayerCombatExperience,
// MonsterDropTreasure, MonsterDoAttack, DamagePlayer) and attributes.pbi (PlayerGetMeleeAttack,
// PlayerGetMinDamage, PlayerGetMaxDamage, PlayerGetCriticalChance, PlayerGetDodge).
// Not yet ported: special item bonuses, durability loss, most enchantments, fight styles,
// poison/disease/paralysis, stealing, big monsters. Ranged attacks: ranged.php.

require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/character.php';
require_once __DIR__ . '/monsters.php';
require_once __DIR__ . '/inventory.php';
require_once __DIR__ . '/magic.php';
require_once __DIR__ . '/curses.php';

final class Combat
{
    /** Monster type => [lore key in character.lore, message key naming the lore] (GivePlayerCombatExperience) */
    private const LORE = [
        'SPIDER' => 'MESSAGE_0619', 'UNDEAD' => 'MESSAGE_0620', 'GOBLINOID' => 'MESSAGE_0618',
        'ANIMAL' => 'MESSAGE_0621', 'PLANT' => 'MESSAGE_0628',
        'DEMON' => 'MESSAGE_0618', // sic: the original names demon lore "goblin lore" too
    ];

    /** Weapon class needed by each weapon skill for its +2 damage */
    private const WEAPON_SKILLS = ['SCHWERTKAMPF' => 'LONGBLADE', 'AXTKAMPF' => 'AXE', 'SPEERKAMPF' => 'POLEARM', 'HAMMERKAMPF' => 'HAMMER'];

    public static function has(array $c, string $skill): bool
    {
        return in_array(Skills::id($skill), $c['skills'], true);
    }

    /**
     * The fighting styles (#FIGHTSTYLE_*, in this order; the skill FIGHTSTYLE_<style> names each one) and
     * the weapon class each needs (ChangeFightingStyle)
     */
    public const STYLES = ['NORMAL' => null, 'OFFENSIVE' => null, 'DEFENSIVE' => null, 'SUNDER_HAMMER' => 'HAMMER',
        'IMPALE_SPEAR' => 'POLEARM', 'WHIRLING_BLADE' => 'LONGBLADE', 'STAFF_DEFENSE' => 'POLEARM', 'SWIFTBLADE' => 'SHORTBLADE',
        'HIDDEN_BLADE' => 'DAGGER', 'SWEEPING_ATTACK' => 'POLEARM', 'RECKLESS_ATTACK' => 'AXE'];

    /** Can the character use the style now (fighting techniques, and the weapon it needs)? */
    public static function styleAllowed(array $c, string $style): bool
    {
        if (!array_key_exists($style, self::STYLES)) return false;
        if ($style === 'NORMAL') return true;
        if (!self::has($c, 'KAMPFTECHNIKEN')) return false;
        $class = self::STYLES[$style];
        return $class === null || in_array($class, array_column(Inventory::weapons($c), 'class'), true);
    }

    /** The fighting style in effect: the chosen one, as long as its weapon is in hand (else normal) */
    public static function style(array $c): string
    {
        $style = $c['style'] ?? 'NORMAL';
        return self::styleAllowed($c, $style) ? $style : 'NORMAL';
    }

    /** get_chance(#CHANCE_PERCENT) and friends: 1..100 */
    private static function chance(): int
    {
        return rnd(99) + 1;
    }

    // ---- player attributes -------------------------------------------------------------------

    /** Sum of the equipped weapons' attack, damage or crit (PlayerGetWeaponAttack etc.) */
    private static function weaponSum(array $c, string $field): int
    {
        return array_sum(array_column(Inventory::weapons($c), $field));
    }

    /** PlayerGetMeleeAttack */
    public static function meleeAttack(array $c): int
    {
        if (Curses::has($c, 'DES_ARES')) return 10;                  // the curse of Ares: 10 %
        // precision and the song of battles add to the attack
        $rating = Character::attackRating($c);                       // PlayerGetAttack (drunk: -2, drunken master +5)
        if (self::has($c, 'DUELIST')) $rating += intdiv(Character::dexterity($c), 2);
        if (self::has($c, 'BATTLELUST')) $rating += intdiv(Character::strength($c), 2);
        $attack = 40 + $rating * 10 + self::weaponSum($c, 'attack') * 10;
        if (!self::has($c, 'KAMPF_IN_RUESTUNG')) $attack = intdiv($attack * (50 - Inventory::armour($c)[2]), 50);
        $attack += Magic::enchantment($c, 'SHOCK') * 10;              // the shock spell: + 10 per point
        $attack += ($c['enhance'] ?? 0) * 10;                          // a creature enchanted by its owner (get_enchant_creature)
        $attack -= ($c['disease'] ?? 0) * 10;                          // a disease weakens the attack (krankheit)
        // fighting styles: offensive, defensive, impale and sunder halve it, swift blade and sweeping take 20
        $style = self::style($c);
        if (in_array($style, ['OFFENSIVE', 'DEFENSIVE', 'IMPALE_SPEAR', 'SUNDER_HAMMER'], true)) $attack = intdiv($attack, 2);
        if ($style === 'SWIFTBLADE' || $style === 'SWEEPING_ATTACK') $attack -= 20;
        return $attack;
    }

    /** PlayerGetMinDamage / PlayerGetMaxDamage */
    public static function damageRange(array $c): array
    {
        $str = Character::strength($c) * (self::has($c, 'BERSERKER') ? 2 : 1);
        $weapons = Inventory::weapons($c);
        $weapon = $weapons[0] ?? null;
        $w = max(0, self::weaponSum($c, 'damage'));
        $min = $str + $w;
        $max = 2 + $str * 2 + $w;

        $bonus = 0;
        if (self::has($c, 'WEAPONS_GRANDMASTERY')) {
            if ($weapon) $bonus = 2;
        } else {
            foreach (self::WEAPON_SKILLS as $skill => $class) {
                if (self::has($c, $skill) && in_array($class, array_column($weapons, 'class'), true)) $bonus += 2;
            }
        }
        $min += $bonus;
        $max += $bonus;

        if (!$weapon) {
            if (self::has($c, 'WAFFENLOSER_KAMPF')) { $min += 2; $max += 2; }
            else { $min = intdiv($min, 2); $max = intdiv($max, 2); }
        }

        if (self::has($c, 'BLUTRAUSCH')) {
            $life = $c['life'];
            $full = $c['maxLife'];
            $factor = match (true) {
                $life <= intdiv($full, 4) => 5,
                $life <= intdiv($full, 3) => 4,
                $life <= intdiv($full, 2) => 3,
                $life <= $full / 1.5 => 2,
                default => 1,
            };
            $min *= $factor;
            $max *= $factor;
        }
        // power strike and the song of battles add to both
        $strike = Magic::enchantment($c, 'POWER_STRIKE') + Magic::enchantment($c, 'SONG_OF_BATTLES') + Magic::enchantment($c, 'SHOCK');
        $worn = Inventory::bonus($c, 'damage') + ($c['enhance'] ?? 0);   // the green ring; an enchanted creature
        [$min, $max] = [$min + $strike + $worn, $max + $strike + $worn];
        // a creature hits at least as hard as it is made to (creature_schaden_min/max)
        if (isset($c['creatureDamage'])) [$min, $max] = [max($min, $c['creatureDamage'][0]), max($max, $c['creatureDamage'][1])];
        // fighting styles: whirling blades and staff defence a quarter less, offensive + attack / 5
        $style = self::style($c);
        if ($style === 'WHIRLING_BLADE' || $style === 'STAFF_DEFENSE') [$min, $max] = [$min - intdiv($min, 4), $max - intdiv($max, 4)];
        if ($style === 'OFFENSIVE') [$min, $max] = [$min + intdiv(self::meleeAttack($c), 5), $max + intdiv(self::meleeAttack($c), 5)];
        return [$min, $max];
    }

    /** PlayerGetCriticalChance */
    public static function criticalChance(array $c): int
    {
        $crit = max(0, self::weaponSum($c, 'crit')) + Character::dexterity($c) + Character::luck($c);
        if (self::has($c, 'ASSASSINE')) $crit *= 2;
        $crit += Magic::enchantment($c, '1000_BLADES') * 4;       // a thousand blades
        $crit = min(self::has($c, 'ASSASSINE') ? 45 : 30, $crit);
        return self::style($c) === 'IMPALE_SPEAR' ? $crit * 2 : $crit;    // impaling doubles it
    }

    /** PlayerGetDodge (haste: +20) */
    public static function dodge(array $c, bool $melee): int
    {
        $chance = Character::dexterity($c) * 10;
        if (!self::has($c, 'KAMPF_IN_RUESTUNG')) $chance -= intdiv(Inventory::armour($c)[2], 2) * 5;
        if ($melee && self::has($c, 'PARRY')) {
            $parry = self::meleeAttack($c) - 40;
            $chance += Inventory::equipped($c, 'SHIELD') ? $parry : intdiv($parry, 2);
        }
        $chance -= Inventory::encumbrance($c) * 10;
        if ($melee && self::style($c) === 'DEFENSIVE') $chance += intdiv(self::meleeAttack($c), 2);   // defensive style
        if (Magic::enchantment($c, 'HASTE')) $chance += 20;
        if (Character::drunk($c)) $chance += self::has($c, 'DRUNKEN_MASTER') ? 50 : -20;   // the drunken master sways out of the way
        return $chance;
    }

    // ---- player hits monster -----------------------------------------------------------------

    /**
     * PlayerDoMeleeAttack + DamageMonster + KillMonster.
     * @param array $c      the attacker's character (changed: misses, lore, life/mana from gods/paladin)
     * @param array $mon    monster row: kind, x, y, hp, status, skilldrop (changed: hp, status)
     * @param ?array $self  [x, y] of the attacker: on a miss the browser lets the figure hop
     * @return array{events: array, killed: bool, gold: int, dropGold: bool}
     *         dropGold: put a gold pile on the monster's tile (if it is empty)
     */
    public static function playerAttack(array &$c, string $name, array &$mon, int $depth, ?array $self = null): array
    {
        $def = Monsters::get($mon['kind']);
        $out = ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false];

        // the weapon's enchantments (PlayerGetWeaponEnchants): magic hurts the invulnerable
        $ench = Inventory::weaponEnchants($c);
        if (Monsters::hasTrait($def, 'INVULNERABLE') && !($ench & 1) && !self::has($c, 'GEISTERJAEGER')) {
            $out['events'][] = ['MESSAGE_0736', null, 'RED'];
            return $out;
        }

        [$mini, $maxi] = self::damageRange($c);
        $attack = self::meleeAttack($c);
        // sleeping and blind monsters cannot dodge; to one that cannot see the invisible attacker it is the same as blind
        $blind = $mon['status'] === Monsters::STATUS_BLIND || (Magic::invisible($c) && !Monsters::hasTrait($def, 'SEE_INVISIBLE'));
        // (a swarmed monster defends itself only half as well: #MONSTERSTATUS_SCHWARM)
        if ($mon['status'] !== Monsters::STATUS_ASLEEP && !$blind) $attack -= $def['defense'] * ($mon['status'] === Monsters::STATUS_SWARM ? 5 : 10);
        Magic::disruptInvisibility($c);                               // attacking makes one visible
        if (self::has($c, 'COMBAT_TRAINING')) $attack += ($c['misses'] ?? 0) * 10;

        $bonus = function (int $att, int $dam) use (&$attack, &$mini, &$maxi) {
            $attack += $att;
            $mini += $dam;
            $maxi += $dam;
        };
        $is = fn(string $type) => Monsters::hasType($def, $type);
        $lore = $c['lore'] ?? [];
        if ($is('ANIMAL') && self::has($c, 'HUNTER')) $bonus(30, 3);
        if ($is('DRAGON') && ($ench & (1 << 4))) $bonus(70, 7);           // dragonslayer
        if ($is('DEMON') && ($ench & (1 << 3))) $bonus(70, 7);            // demonslayer
        if ($is('RAT') && Character::shape($c) === 'CATSHAPE') $bonus(30, 3);      // a cat hunts rats
        if ($is('HUMAN') && self::has($c, 'KOPFGELDJAEGER')) $bonus(30, 3);
        if ($is('GHOST') && self::has($c, 'GEISTERJAEGER')) $bonus(50, 5);
        if ($is('GOBLINOID')) $bonus(($lore['GOBLINOID'] ?? 0) * 20, ($lore['GOBLINOID'] ?? 0) * 2);
        if ($is('SPIDER')) $bonus(($lore['SPIDER'] ?? 0) * 20, ($lore['SPIDER'] ?? 0) * 2);
        if ($is('UNDEAD')) {
            $bonus(($lore['UNDEAD'] ?? 0) * 20, ($lore['UNDEAD'] ?? 0) * 2);
            if (self::has($c, 'PALADIN')) $bonus(30, 3);
        }
        if ($is('ANIMAL')) $bonus(($lore['ANIMAL'] ?? 0) * 20, ($lore['ANIMAL'] ?? 0) * 2);
        if ($is('PLANT')) $bonus(($lore['PLANT'] ?? 0) * 20, ($lore['PLANT'] ?? 0) * 2);
        if ($is('DEMON')) {
            $attack += ($lore['DEMON'] ?? 0) * 20;
            $mini += ($lore['DEMON'] ?? 0) * 2;           // sic: only the minimum
        }
        $style = self::style($c);
        if ($style === 'RECKLESS_ATTACK') $attack *= 2;                // reckless: twice the chance to hit
        $attack = max(1, min(99, $attack));
        if ($style === 'WHIRLING_BLADE') $attack += intdiv(100 - $attack, 2);   // whirling blades: half the misses
        // true strike always hits (the original rolls 1..100 against 100 and misses on a 100)
        $sure = Magic::enchantment($c, 'TRUE_STRIKE') > 0 || ($ench & (1 << 10));
        if ($sure) $attack = 100;

        if (!$sure && self::chance() >= $attack) {
            $c['misses'] = ($c['misses'] ?? 0) + 1;
            $out['events'][] = ['MESSAGE_0016+ (+MESSAGE_0615+#a+%)',
                self::args(['a' => (string)$attack] + ($self ? ['hop' => [$self[0], $self[1], $depth]] : [])), 'WHITE'];
            return $out;
        }
        $c['misses'] = 0;
        foreach (Inventory::wearWeapons($c, $def) as $e) $out['events'][] = $e;   // DamagePlayerWeapons
        // explosive and ice ray weapons: up to a third of the minimum damage around / along the line (done by the caller)
        if ($ench & (1 << 13)) $out['explode'] = intdiv($mini, 3);
        if ($ench & (1 << 14)) $out['iceray'] = intdiv($mini, 3);

        $critical = !Monsters::hasTrait($def, 'RESISTCRITICAL') && self::chance() < self::criticalChance($c);
        $amount = $mini + rnd(max(0, $maxi - $mini));
        // the hidden blade: double damage against a monster that is not alert, a sleeping one dies at once
        if ($style === 'HIDDEN_BLADE' && $mon['status'] !== Monsters::STATUS_ALERT) {
            $out['events'][] = ['SKILL_Fightstyle_Hidden_Blade_name+!', null, 'RED'];
            $amount *= 2;
            if ($mon['status'] === Monsters::STATUS_ASLEEP) $critical = true;
        }
        if ($critical) {
            $amount = 0;
        } elseif (!Magic::enchantment($c, 'BREAKER') && $style !== 'SUNDER_HAMMER' && !($ench & (1 << 5))) {
            // DamageMonster: armour soaks 0..armor, unless the blow is piercing (the breaker spell, sundering)
            $amount = max(0, $amount - rnd($def['armor']));
        }
        $mon['hp'] -= $amount;
        // "at": where the browser shows the damage splash (DisplayDamage)
        $at = ['at' => [$mon['x'], $mon['y'], $depth, $critical ? -1 : $amount]];
        $out['events'][] = ['MESSAGE_hit', self::args(($critical
            ? ['a' => $name, 'b' => '@' . $def['hash'], 'd' => '@MESSAGE_Critical']
            : ['a' => $name, 'b' => '@' . $def['hash'], 'd' => '@MESSAGE_damage_type', 'x' => (string)$amount, 't' => '@MESSAGE_DAMAGE_TYPE_PHYSICAL']
        ) + $at), 'WHITE'];

        if ($mon['hp'] < 1 || $critical) {
            if (self::has($c, 'PALADIN') && $is('UNDEAD')) self::heal($c, 1, 1);  // DamageMonster
            self::kill($c, $mon, $def, $depth, $out);
            return $out;
        }
        // poison (+5..25) and the elements: half the damage again as fire, cold, lightning (DamageMonster)
        if ($ench & (1 << 2)) $mon['poison'] = ($mon['poison'] ?? 0) + rnd(20) + 5;
        $extra = $amount - intdiv($amount, 2);
        foreach ([1 << 11 => 'FIRE', 1 << 12 => 'ICE', 1 << 7 => 'LIGHTNING'] as $bit => $type) {
            if (!($ench & $bit)) continue;
            $more = self::damageMonster($c, $name, $mon, $extra, $type, $depth);
            foreach ($more['events'] as $e) $out['events'][] = $e;
            $out['gold'] += $more['gold'];
            $out['dropGold'] = $out['dropGold'] || $more['dropGold'];
            if ($more['killed']) {
                $out['killed'] = true;
                return $out;
            }
        }
        if ($mon['status'] === Monsters::STATUS_NORMAL) $mon['status'] = Monsters::STATUS_ALERT;
        elseif ($mon['status'] === Monsters::STATUS_ASLEEP) $mon['status'] = Monsters::STATUS_NORMAL;
        return $out;
    }

    /**
     * DamageMonster for spells (and later other non-melee damage): flying and wind-proof monsters,
     * invulnerability, resistance by damage type (rounded), armour only against physical damage.
     * @param string $type NORMAL, FIRE, ICE, LIGHTNING, POISON, MAGIC, BANISH, TRUE, AIR, FLY, GROUND, WATER
     * @param bool $magic     the damage is magical (ENCHANT_MAGIC): hurts invulnerable monsters
     * @param bool $piercing  ENCHANT_PIERCING: physical damage ignores the armour
     * @return array same as playerAttack; 'hit' = the monster was damaged at all
     */
    public static function damageMonster(array &$c, string $name, array &$mon, int $amount, string $type, int $depth, bool $magic = true,
                                         bool $piercing = false): array
    {
        $def = Monsters::get($mon['kind']);
        $out = ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => false];
        $flies = Monsters::hasTrait($def, 'FLYING');

        if ($type === 'GROUND' || $type === 'WATER') {
            if ($flies) return $out;
            $type = 'NORMAL';
        }
        if ($type === 'FLY') {
            if (!$flies) return $out;
            $type = 'AIR';
        }
        if ($type === 'AIR') {
            if (Monsters::hasTrait($def, 'AIRRESIST')) {
                $out['events'][] = ['MESSAGE_0834', null, 'BLUE'];
                return $out;
            }
            $type = 'NORMAL';
        }
        if ($type !== 'TRUE' && !$magic && Monsters::hasTrait($def, 'INVULNERABLE') && !self::has($c, 'GEISTERJAEGER')) {
            $out['events'][] = ['MESSAGE_0736', null, 'RED'];
            return $out;
        }

        $typeKey = 'MESSAGE_DAMAGE_TYPE_PHYSICAL';
        if ($type !== 'TRUE') {
            [$resist, $immune, $color, $typeKey] = match ($type) {
                'LIGHTNING' => [$def['resist']['lightning'], 'MESSAGE_0329', 'BLUE', 'MESSAGE_DAMAGE_TYPE_LIGHTNING'],
                'FIRE' => [$def['resist']['fire'], 'MESSAGE_0265', 'RED', 'MESSAGE_DAMAGE_TYPE_FIRE'],
                'ICE' => [$def['resist']['cold'], 'MESSAGE_0267', 'WHITE', 'MESSAGE_DAMAGE_TYPE_COLD'],
                'POISON' => [$def['resist']['poison'], 'MESSAGE_0456', 'GREEN', 'MESSAGE_DAMAGE_TYPE_POISON'],
                'MAGIC' => [$def['resist']['magic'], 'MESSAGE_0312', 'PURPLE', 'MESSAGE_DAMAGE_TYPE_ARCANE'],
                'BANISH' => [$def['resist']['banish'], null, 'RED', 'MESSAGE_DAMAGE_TYPE_ARCANE'],
                default => [0, null, 'WHITE', 'MESSAGE_DAMAGE_TYPE_PHYSICAL'],
            };
            if ($resist >= 100) {
                if ($immune) $out['events'][] = [$immune, null, $color];
                elseif ($type === 'BANISH') $out['events'][] = ['MESSAGE_banish_resisted', self::args(['m' => '@' . $def['hash']]), 'RED'];
            }
            $amount = intdiv($amount * (100 - $resist) + 50, 100);
            if ($type === 'NORMAL' && !$piercing) $amount = max(0, $amount - rnd($def['armor']));
        } else {
            $typeKey = 'MESSAGE_DAMAGE_TYPE_TRUE';
        }

        $out['hit'] = true;
        $mon['hp'] -= $amount;
        $out['events'][] = ['MESSAGE_hit', self::args([
            'a' => $name, 'b' => '@' . $def['hash'], 'd' => '@MESSAGE_damage_type', 'x' => (string)$amount, 't' => '@' . $typeKey,
            'at' => [$mon['x'], $mon['y'], $depth, $amount, $type],
        ]), 'WHITE'];

        if ($mon['hp'] < 1) {
            if (self::has($c, 'PALADIN') && Monsters::hasType($def, 'UNDEAD')) self::heal($c, 1, 1);
            self::kill($c, $mon, $def, $depth, $out);
            return $out;
        }
        if ($mon['status'] === Monsters::STATUS_NORMAL) $mon['status'] = Monsters::STATUS_ALERT;
        elseif ($mon['status'] === Monsters::STATUS_ASLEEP) $mon['status'] = Monsters::STATUS_NORMAL;
        return $out;
    }

    /**
     * The banish spells (banish_monster): kills the monster outright, if it is of the type and does not
     * resist (bosses always, else its banish resistance in percent).
     * @return array same as damageMonster
     */
    public static function banish(array &$c, array &$mon, int $depth): array
    {
        $def = Monsters::get($mon['kind']);
        $out = ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => false];
        $resist = $def['resist']['banish'] ?? 0;
        if (Monsters::hasTrait($def, 'BOSSMONSTER') || $resist > 99 || ($resist > 0 && 99 - rnd(99) < $resist)) {
            $out['events'][] = ['MESSAGE_banish_resisted', self::args(['m' => '@' . $def['hash']]), 'RED'];
            return $out;
        }
        $out['hit'] = true;
        $mon['hp'] = 0;
        self::kill($c, $mon, $def, $depth, $out);
        return $out;
    }

    /** KillMonster by a spell that kills outright (petrify, vacuum, eternal winter). @return array same as damageMonster */
    public static function slay(array &$c, array &$mon, int $depth): array
    {
        $out = ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true];
        $mon['hp'] = 0;
        self::kill($c, $mon, Monsters::get($mon['kind']), $depth, $out);
        return $out;
    }

    /** CheckMonsterMagicResist: the monster shrugs the spell off (chance = its magic resistance) */
    public static function resistsMagic(array $mon): bool
    {
        return 100 - self::chance() < Monsters::get($mon['kind'])['resist']['magic'];
    }

    /** KillMonster (+ GivePlayerCombatExperience, gold part of MonsterDropTreasure) */
    private static function kill(array &$c, array $mon, array $def, int $depth, array &$out): void
    {
        $out['killed'] = true;
        if (Monsters::hasType($def, 'UNDEAD') && self::has($c, 'PALADIN')) self::heal($c, 1, 1);
        $out['events'][] = [$def['hash'] . '+MESSAGE_0627', null, 'BLUE'];
        if (Monsters::hasTrait($def, 'UNLUCKYKILL')) {             // broke a mirror: the curse of Fortuna
            Curses::add($c, 'FORTUNA', rnd($def['minlevel']) + $def['minlevel']);
            $out['events'][] = [Curses::name('FORTUNA'), null, 'GREY'];
        }
        if ($mon['skilldrop'] >= Monsters::LATE_SPAWN) return;

        // lore: chance (5 - lore) % per kill, doubled for fast learners
        $learn = self::chance();
        $factor = self::has($c, 'FAST_LEARNER') ? 2 : 1;
        foreach (self::LORE as $type => $msg) {
            if (!Monsters::hasType($def, $type)) continue;
            $have = $c['lore'][$type] ?? 0;
            if ($learn < (5 - $have) * $factor) {
                $c['lore'][$type] = $have + 1;
                $out['events'][] = ["MESSAGE_0625+$msg", null, 'PURPLE'];
            }
        }

        // MonsterDropTreasure (gold only; food, blood and items come with the item system)
        if (self::has($c, 'SOELDNER')) $out['gold'] += min(5, $depth);
        $drop = $mon['skilldrop'];
        if (Monsters::hasType($def, 'ANIMAL') && self::has($c, 'HUNTER') && $drop >= 250 && $drop < 500) $out['dropGold'] = true;
        if (Monsters::hasType($def, 'HUMAN') && $drop < 600) {
            if (self::has($c, 'KOPFGELDJAEGER')) $out['dropGold'] = true;
            if (self::has($c, 'BOUNTY_HUNTER') && Monsters::hasTrait($def, 'THIEVERY')) $out['dropGold'] = true;
        }

        // gods of war and death: chance 200 / max to raise max life / mana by one
        if (self::has($c, 'GOTT_DES_KRIEGES') && $c['maxLife'] < $c['lifeLimit'] && self::chance() < intdiv(200, max(1, $c['maxLife']))) {
            $c['maxLife']++;
            $out['events'][] = ['MESSAGE_0321', null, 'YELLOW'];
        }
        if (self::has($c, 'GOTT_DES_TODES') && $c['maxMana'] > 0 && $c['maxMana'] < $c['manaLimit'] && self::chance() < intdiv(200, $c['maxMana'])) {
            $c['maxMana']++;
            $out['events'][] = ['MESSAGE_0322', null, 'YELLOW'];
        }
    }

    private static function heal(array &$c, int $life, int $mana): void
    {
        $c['life'] = min(Character::maxLife($c), $c['life'] + $life);
        $c['mana'] = min(Character::maxMana($c), $c['mana'] + $mana);
    }

    // ---- monster hits player -----------------------------------------------------------------

    /**
     * MonsterDoAttack + DamagePlayer.
     * @param ?array $at [x, y, depth] of the player, for the damage splash in the browser;
     *                    with it the attacking monster hops (every attack, hit or not)
     * @return array events; $c['life'] and $c['dead'] are updated
     */
    /**
     * CharmedMonsterDoAttack: a charmed monster hits a neighbour that is not charmed.
     * Chance attack - defence (10..90 %), damage 1..strength minus 0..armour; poisonous monsters poison.
     * @return array [events, killed]; $target['hp'] and ['poison'] are updated
     */
    public static function charmedAttack(array $mon, array &$target, int $depth): array
    {
        $def = Monsters::get($mon['kind']);
        $tdef = Monsters::get($target['kind']);
        $hop = ['hop' => [(int)$mon['x'], (int)$mon['y'], $depth]];
        $chance = max(10, min(90, $def['attack'] - $tdef['defense']));
        if (self::chance() >= $chance) return [[['MESSAGE_0291', self::args($hop), 'BLUE']], false];
        $amount = max(0, rnd($def['damage']) + 1 - rnd($tdef['armor']));
        if ($amount > 0 && Monsters::hasTrait($def, 'POISON') && self::chance() > $tdef['resist']['poison']) {
            $target['poison'] = ($target['poison'] ?? 0) + rnd($def['damage'] + 1) + 2;
        }
        $target['hp'] -= $amount;
        $events = [['MESSAGE_DAMAGE_TAKEN', self::args(['m' => '@' . $def['hash'], 'p' => '@' . $tdef['hash'], 'd' => (string)$amount,
            'at' => [(int)$target['x'], (int)$target['y'], $depth, $amount]] + $hop), 'GREEN']];
        return [$events, $target['hp'] < 1];
    }

    /**
     * Level\MonsterLeaders: type => true for every type (and subtype) of a leader alive on the level; set by the
     * game for the monsters' turn. Their followers hit 20 % more often and 2 harder (MonsterDoAttack).
     */
    public static array $leaders = [];

    /**
     * @param ?callable $steal fn(array &$c): events, StealFromPlayer; a thief takes something instead of hurting
     *                         with half of its blows in melee (DIEBSTAHL)
     */
    public static function monsterAttack(array &$c, string $name, array $mon, ?array $at = null, bool $ranged = false, ?callable $steal = null): array
    {
        $def = Monsters::get($mon['kind']);
        $led = isset(self::$leaders[$def['type']]) || ($def['subtype'] !== null && isset(self::$leaders[$def['subtype']]));
        // sleeping, frightened and charmed monsters do not attack
        if ($mon['status'] === Monsters::STATUS_ASLEEP || $mon['status'] === Monsters::STATUS_FRIEND || ($mon['fear'] ?? 0) > 0 || !empty($c['dead'])) return [];
        $hop = $at && isset($mon['x'], $mon['y']) && !$ranged ? ['hop' => [(int)$mon['x'], (int)$mon['y'], $at[2]]] : [];

        // arrows and stones: the ward against missiles stops them
        if ($ranged && Magic::enchantment($c, 'WARD_AGAINST_MISSILES')) return [['MESSAGE_0025', null, 'BLUE']];
        // invisible: most of the time the monster does not find its target
        if (Magic::invisible($c) && !Monsters::hasTrait($def, 'SEE_INVISIBLE') && self::chance() <= 80) return [['MESSAGE_0444', null, 'BLUE']];
        // dodging, and the staff defence against blows
        if ((self::has($c, 'DODGE') || (!$ranged && self::style($c) === 'STAFF_DEFENSE')) && self::chance() < 50) {
            return [['MESSAGE_0178', $hop ? self::args($hop) : null, 'BLUE']];
        }

        // the curse of the Morrigu: arrows and stones hit half again as often
        $attack = 30 + $def['attack'] * ($ranged && Curses::has($c, 'DER_MORRIGU') ? 15 : 10) - self::dodge($c, !$ranged);
        if ($led) $attack += 20;                                       // a leader on the level
        if (!$ranged && self::style($c) === 'RECKLESS_ATTACK') $attack *= 2;   // reckless: hit twice as often
        $attack = max(10, min(90, $attack));
        if (Curses::has($c, 'DER_ATHENE')) $attack = 90;               // the curse of Athene: 90 %
        if ($mon['status'] === Monsters::STATUS_BLIND) $attack = intdiv($attack, 2);   // blind: 5..45 %

        if (self::chance() >= $attack) {
            return self::has($c, 'MONSTERKUNDE')
                ? [['MESSAGE_0291+ (+MESSAGE_0615+#a+%)', self::args(['a' => (string)$attack] + $hop), 'BLUE']]
                : [['MESSAGE_0291', $hop ? self::args($hop) : null, 'BLUE']];
        }

        // a thief steals with half of its blows in melee, instead of hurting
        if (!$ranged && $steal && Monsters::hasTrait($def, 'THIEVERY') && rnd(1)) {
            return [...($hop ? [['', self::args($hop), 'WHITE']] : []), ...$steal($c)];
        }
        if (Magic::enchantment($c, 'INVULNERABILITY')) return [['MESSAGE_0431', null, 'BLUE']];   // no physical damage
        $amount = rnd($def['damage']) + 1 + ($led ? 2 : 0);
        $amount = Magic::shieldAbsorb($c, $amount);              // DamagePlayer: the shield spell first
        // DamagePlayer, physical: armour soaks min..max (not under the curse of Hephaistos), toughness,
        // double damage under the curse of Achilles, at least 1 half of the time
        if (!Curses::has($c, 'DES_HEPHAISTOS')) {
            [$amin, $amax] = Inventory::armour($c);
            $amount = max(0, $amount - rnd(max(0, $amax - $amin)) - $amin);
        }
        if (self::has($c, 'TOUGHNESS')) $amount = intdiv($amount * 2, 3);
        if (Magic::enchantment($c, 'SONG_OF_PROTECTION')) $amount = max(0, $amount - 3);
        $amount = Magic::whiteProtection($c, $amount);           // white protection pays damage with mana
        if (Curses::has($c, 'DES_ACHILLES')) $amount *= 2;
        if (!self::has($c, 'TOUGHNESS') && $amount <= 0 && rnd(1)) $amount = 1;

        $c['life'] -= $amount;
        $events = [['MESSAGE_DAMAGE_TAKEN+ (+MESSAGE_DAMAGE_TYPE_PHYSICAL+)',
            self::args(['m' => '@' . $def['hash'], 'p' => $name, 'd' => (string)$amount] + ($at ? ['at' => [...$at, $amount]] : []) + $hop), 'RED']];
        array_push($events, ...Inventory::wearArmour($c, $def));      // DamagePlayerArmor
        // paralysing blows (only when they hurt): 20 % + the monster's level, magic resistance protects
        // contagious monsters: 20 % + their level, poison resistance protects; one more point of disease for 1..31 turns
        if ($amount > 0 && Monsters::hasTrait($def, 'CONTAGIOUS') && self::chance() >= Character::resist($c, 'POISON')
            && 101 - self::chance() <= 20 + $def['minlevel']) {
            $c['disease'] = ($c['disease'] ?? 0) + 1;
            $c['diseaseTurns'] = ($c['diseaseTurns'] ?? 0) + rnd(30) + 1;
            $events[] = ['MESSAGE_0825+!', null, 'GREEN'];
        }
        if ($amount > 0 && Monsters::hasTrait($def, 'PARALYSIS') && self::chance() >= Character::resist($c, 'MAGIC')
            && 101 - self::chance() <= 20 + $def['minlevel']) {
            Curses::add($c, 'PARALYSE', rnd($def['damage'] + 1) + 2);
            $events[] = [Curses::name('PARALYSE'), null, 'RED'];
        }
        if ($c['life'] < 1) array_push($events, ...self::killPlayer($c));
        return $events;
    }

    /**
     * KillPlayer: a heart stone in the backpack or the reincarnation spell brings the player back with full life
     * (and is used up), otherwise the character is dead. @return array events
     */
    public static function killPlayer(array &$c): array
    {
        if (!empty($c['dead'])) return [];
        $heart = array_search(Items::id('HERZ1'), array_column($c['inventory'] ?? [], 'id'), true);
        if ($heart === false && !Magic::enchantment($c, 'REINCARNATION')) {
            $c['life'] = 0;
            $c['dead'] = true;
            return [['MESSAGE_0083', null, 'RED']];
        }
        if (Magic::enchantment($c, 'REINCARNATION')) {
            $c['enchantments'] = array_values(array_filter($c['enchantments'], fn($e) => $e['spell'] !== 'REINCARNATION'));
            $saved = Magic::spell('REINCARNATION')['hash'] . '_name';
        } else {
            Inventory::removeOne($c, $heart);
            $saved = 'ITEM_Heartstone_name';
        }
        $c['life'] = max(1, $c['maxLife']);
        return [['MESSAGE_0083', null, 'RED'], [$saved . '+: +MESSAGE_0176', null, 'GREEN']];
    }

    /**
     * DamagePlayer for damage that is not a monster's blow (traps, burning tiles):
     * physical damage is soaked by armour (unless armour piercing), elemental damage by resistance
     * (rounded), toughness takes a third off everything but true damage, the song of protection 3.
     * White protection turns damage (but true damage) into mana loss.
     * @param string $type NORMAL, FIRE, COLD, LIGHTNING, POISON, MAGIC, DRAIN or TRUE
     * @return int damage done; life may drop below 1, the caller handles death
     */
    public static function damagePlayer(array &$c, int $amount, string $type, bool $piercing = false): int
    {
        if ($type === 'NORMAL' && Magic::enchantment($c, 'INVULNERABILITY')) return 0;
        if ($type === 'NORMAL' && !$piercing) {
            $amount = Magic::shieldAbsorb($c, $amount);
            if (!Curses::has($c, 'DES_HEPHAISTOS')) {                 // the curse of Hephaistos: no armour
                [$amin, $amax] = Inventory::armour($c);
                $amount = max(0, $amount - rnd(max(0, $amax - $amin)) - $amin);
            }
        }
        $resist = match ($type) {
            'FIRE', 'COLD', 'POISON', 'LIGHTNING', 'MAGIC' => Character::resist($c, $type),
            'DRAIN' => self::has($c, 'VAMPIRISM') ? 100 : Character::resist($c, 'MAGIC'),    // life drain
            default => 0,
        };
        $amount = intdiv($amount * (100 - $resist) + 50, 100);
        if (self::has($c, 'TOUGHNESS') && $type !== 'TRUE') $amount = intdiv($amount * 2, 3);
        if (Magic::enchantment($c, 'SONG_OF_PROTECTION')) $amount -= 3;     // the song of protection takes 3 off everything
        $amount = max(0, $amount);
        if ($type !== 'TRUE') $amount = Magic::whiteProtection($c, $amount);
        if (Curses::has($c, 'DES_ACHILLES')) $amount *= 2;            // the curse of Achilles: double damage
        $c['life'] -= $amount;
        return $amount;
    }

    /** Placeholder values for a message: #k is replaced by the value, values starting with @ are language keys. */
    public static function args(array $values): string
    {
        return json_encode($values, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    }
}
