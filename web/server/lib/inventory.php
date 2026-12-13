<?php
// The backpack: adding, equipping, using items, and what happens to a player every turn
// (hunger, thirst, poison, burning light sources).
// Ported from inventory.pbi (AddBackpackItem, StackItem, RemoveInventoryItem, DoPlayerEat/Drink),
// itemtest.pbi (PlayerEquipItem, PlayerUnEquipItem, ActivateItem), check_spells.pbi (the instant
// spells of potions and mushrooms), traps.pbi (PlayerAddPoison) and after_turn.pbi (PlayerEndTurn).
//
// The character keeps: inventory (list of item instances, see items.php), known (identified potion and
// mushroom ids), hunger, thirst, hungerFraction, thirstFraction, poison.
// Not yet ported: special bonuses of magic items, enchantments, durability loss, scrolls and books,
// tools (shovel, pickaxe, rope, ...), staffs and wands, drunkenness.

require_once __DIR__ . '/items.php';
require_once __DIR__ . '/character.php';
require_once __DIR__ . '/curses.php';

final class Inventory
{
    /** Slot types that hold exactly one equipped item */
    private const SINGLE_SLOT = ['HELMET', 'GLOVE', 'BOOTS', 'ARMOR', 'SHIELD', 'MASK', 'BELT', 'NECKLACE', 'BOW', 'AMMUNITION', 'LIGHT'];
    private const ARMOUR = ['HELMET', 'GLOVE', 'BOOTS', 'ARMOR', 'SHIELD', 'MASK'];

    public static function has(array $c, string $skill): bool
    {
        return in_array(Skills::id($skill), $c['skills'], true);
    }

    public static function size(array $c): int
    {
        // #BACKPACK_LIMIT - 10, Pack Mule: #BACKPACK_LIMIT - 2
        return self::has($c, 'PACK_MULE') ? Items::$data['backpack'] + 8 : Items::$data['backpack'];
    }

    private static function type(array $item): string
    {
        return Items::get($item['id'])['type'];
    }

    // ---- adding and removing ---------------------------------------------------------------

    /** StackItem: same kind, same state -> one stack */
    private static function stacks(array $a, array $b): bool
    {
        return $a['id'] === $b['id'] && Items::get($a['id'])['stackable']
            && $a['status'] === $b['status'] && $a['power'] === $b['power'] && $a['durability'] === $b['durability']
            && ($a['duration'] ?? 0) === ($b['duration'] ?? 0) && ($a['enchantments'] ?? null) === ($b['enchantments'] ?? null);
    }

    /**
     * AddBackpackItem: stack it or put it into a free slot.
     * @return ?int slot index, null if the backpack is full
     */
    public static function add(array &$c, array $item): ?int
    {
        $c['inventory'] ??= [];
        if (Items::get($item['id'])['stackable']) {
            foreach ($c['inventory'] as $n => $other) {
                if (!$other['equipped'] && self::stacks($item, $other)) {
                    $c['inventory'][$n]['amount'] += $item['amount'];
                    return $n;
                }
            }
        }
        if (count($c['inventory']) >= self::size($c)) return null;
        $c['inventory'][] = $item;
        return count($c['inventory']) - 1;
    }

    /** RemoveInventoryItem: one piece (a full bundle of ammunition) */
    public static function removeOne(array &$c, int $slot): void
    {
        $item = &$c['inventory'][$slot];
        $p = Items::get($item['id']);
        if ($p['type'] === 'AMMUNITION') $item['amount'] = 1 + $item['amount'] - max(1, $p['a1']);
        if ($item['amount'] > 1) {
            $item['amount']--;
            return;
        }
        unset($item);
        array_splice($c['inventory'], $slot, 1);
    }

    /** Take a whole stack out of the backpack (to drop it) */
    public static function take(array &$c, int $slot): array
    {
        $item = $c['inventory'][$slot];
        $item['equipped'] = false;
        array_splice($c['inventory'], $slot, 1);
        return $item;
    }

    /** SplitItemStack (reverse): one piece stays in the slot to be equipped, the rest moves to a free slot */
    private static function splitOne(array &$c, int $slot): bool
    {
        $item = $c['inventory'][$slot];
        if ($item['amount'] <= 1) return true;
        if (count($c['inventory']) >= self::size($c)) return false;
        $rest = $item;
        $rest['amount']--;
        $rest['equipped'] = false;
        $c['inventory'][$slot]['amount'] = 1;
        $c['inventory'][] = $rest;
        return true;
    }

    // ---- equipment ---------------------------------------------------------------------------

    /** Equipped items of one type */
    public static function equipped(array $c, string $type): array
    {
        return array_values(array_filter($c['inventory'] ?? [], fn($i) => $i['equipped'] && self::type($i) === $type));
    }

    /**
     * PlayerEquipItem / PlayerUnEquipItem.
     * @return array events
     */
    public static function toggleEquip(array &$c, int $slot): array
    {
        $item = $c['inventory'][$slot];
        if ($item['equipped']) {
            $c['inventory'][$slot]['equipped'] = false;
            return [];
        }
        $p = Items::get($item['id']);
        $type = $p['type'];
        $broom = $p['key'] === 'BESEN';                                  // the broom is worn (and flies) by witches only
        if ($broom && !self::has($c, 'HEXEREI')) return [['MESSAGE_0864', null, 'RED']];
        if ($p['key'] === 'BOOK_OF_SORCERY' && self::has($c, 'NO_MAGIC')) return [];
        if ($p['use'] !== 'EQUIP' && $p['use'] !== 'IGNITE' && !$broom && !in_array($type, ['RING', 'NECKLACE', 'MASK', 'BELT'], true)) {
            return [['MESSAGE_0255', null, 'WHITE']];
        }
        if (in_array($type, ['WEAPON', 'MASK', ...self::ARMOUR], true) && $p['durability'] && $item['durability'] === 0) return [];

        // who may wear what
        if ($type === 'LIGHT' && self::has($c, 'PAWS')) return [['MESSAGE_0803', null, 'RED']];
        if (in_array($type, ['HELMET', 'BOOTS', 'ARMOR', 'GLOVE'], true) && self::has($c, 'VERUNSTALTET')) return [['MESSAGE_0872', null, 'RED']];
        if ($type === 'WEAPON' && (self::has($c, 'SCHWACHE_ARME') || self::has($c, 'PAWS'))) return [['MESSAGE_0873', null, 'RED']];
        if ($type === 'BOW' && self::has($c, 'PAWS')) return [['MESSAGE_0803', null, 'RED']];
        if ($type === 'BOW' && self::has($c, 'CLUMSY')) return [['MESSAGE_0874', null, 'RED']];
        if ($type === 'RING' && self::has($c, 'NO_RINGS')) return [];
        if ($type === 'NECKLACE' && self::has($c, 'NO_AMULETS')) return [];
        if ($type === 'LIGHT' && $item['status'] < 1) return [];      // burnt out

        if ($type !== 'AMMUNITION' && !self::splitOne($c, $slot)) return [['MESSAGE_0945', null, 'RED']];

        $unequip = function (callable $which) use (&$c) {
            foreach ($c['inventory'] as $n => $i) if ($i['equipped'] && $which($i)) $c['inventory'][$n]['equipped'] = false;
        };
        $twoHanded = fn($i) => self::type($i) === 'WEAPON' && Items::get($i['id'])['a4'] === 2 && !self::has($c, 'MONKEY_GRIP');

        if ($type === 'WEAPON') {
            $weapons = self::equipped($c, 'WEAPON');
            $shield = self::equipped($c, 'SHIELD');
            if ($twoHanded($item)) {
                $unequip(fn($i) => in_array(self::type($i), ['WEAPON', 'SHIELD'], true));
            } elseif ($shield || count($weapons) > 1 || array_filter($weapons, $twoHanded) || !self::has($c, 'TWOHANDED_FIGHTING')) {
                // one free hand is needed: the first weapon goes
                $first = true;
                $unequip(function ($i) use (&$first) {
                    if (self::type($i) !== 'WEAPON' || !$first) return false;
                    $first = false;
                    return true;
                });
            }
        } elseif ($type === 'SHIELD') {
            $unequip(fn($i) => self::type($i) === 'SHIELD' || $twoHanded($i));
        } elseif ($type === 'RING') {
            // one ring only, unless with ring mastery (then two)
            $rings = self::equipped($c, 'RING');
            if (count($rings) >= (self::has($c, 'RINGMEISTERUNG') ? 2 : 1)) {
                $first = true;
                $unequip(function ($i) use (&$first) {
                    if (self::type($i) !== 'RING' || !$first) return false;
                    $first = false;
                    return true;
                });
            }
        } elseif (in_array($type, self::SINGLE_SLOT, true)) {
            $unequip(fn($i) => self::type($i) === $type);
        } elseif ($broom || $p['key'] === 'BOOK_OF_SORCERY') {
            $unequip(fn($i) => $i['id'] === $item['id']);
        }
        $c['inventory'][$slot]['equipped'] = true;
        return [];
    }

    /** Equipped weapons as [name, class, attack, damage, crit] (two with two-weapon fighting) */
    public static function weapons(array $c): array
    {
        if (!isset($c['inventory'])) return isset($c['weapon']) && $c['weapon'] ? [$c['weapon']] : []; // characters from before items
        return array_map(function ($i) {
            $p = Items::get($i['id']);
            $half = $p['durability'] && $i['durability'] < intdiv($p['durability'], 2);
            $v = fn(int $x) => $i['durability'] === 0 && $p['durability'] ? 0 : ($half ? intdiv($x, 2) : $x);
            return ['name' => $p['hash'], 'class' => $p['class'] ?? null, 'attack' => $v($p['a1']), 'damage' => $v($p['a2']), 'crit' => $v($p['a3'])];
        }, self::equipped($c, 'WEAPON'));
    }

    /** PlayerGetArmor: [min, max, encumbrance] of all worn armour (attri2, attri3, attri1) */
    public static function armour(array $c): array
    {
        $min = $max = $enc = 0;
        $chicken = class_exists('Curses') && Curses::has($c, 'CHICKEN');     // a chicken: 0..1, no armour worn
        $shape = $chicken ? null : Character::shape($c);                    // a shape: its own armour instead
        if ($chicken) $max = 1;
        if ($shape) [$min, $max] = Character::SHAPES[$shape]['armour'];
        foreach ($chicken || $shape ? [] : $c['inventory'] ?? [] as $i) {
            if (!$i['equipped'] || !in_array(self::type($i), self::ARMOUR, true)) continue;
            $p = Items::get($i['id']);
            $half = $p['durability'] && $i['durability'] < intdiv($p['durability'], 2);
            $broken = $p['durability'] && $i['durability'] === 0;
            $min += $broken ? 0 : ($half ? intdiv($p['a2'], 2) : $p['a2']);
            $max += $broken ? 0 : ($half ? intdiv($p['a3'], 2) : $p['a3']);
            $enc += $p['a1'];
        }
        $stone = class_exists('Magic') ? Magic::enchantment($c, 'STONESKIN') : 0;   // stone skin: + power, min + half
        return [$min + intdiv($stone, 2), $max + $stone, $enc];
    }

    /** PlayerGetEncumberance: every 10 kg above 10 kg, less half the strength */
    public static function encumbrance(array $c): int
    {
        if (self::has($c, 'PACK_MULE')) return 0;
        $grams = 0;
        foreach ($c['inventory'] ?? [] as $i) $grams += Items::get($i['id'])['weight'] * $i['amount'];
        if (Curses::has($c, 'MAGNETO')) $grams *= 2;                  // the curse of Magneto
        $level = intdiv(max(0, intdiv($grams, 1000) - 10), 10);
        return max(0, $level - intdiv(Character::strength($c), 2));
    }

    /** Light of the burning light sources (torch 9, lamp 16, candle 4) */
    public static function light(array $c): int
    {
        if (!isset($c['inventory'])) return $c['light'] ?? 0;
        $light = 0;
        foreach (self::equipped($c, 'LIGHT') as $i) if ($i['status'] > 0) $light += Items::lightOf($i['id']);
        // a weapon of light shines too (PlayerEquipItem: light + 3*4)
        if (self::weaponEnchants($c) & (1 << 6)) $light += 12;
        $light += $c['creatureLight'] ?? 0;                        // a creature's own light (creature(typ)\light)
        return max(0, $light + self::bonus($c, 'light'));      // the cloak of invisibility darkens
    }

    /**
     * The special bonuses of worn items (PlayerEquipItem: *Player\...gegenstand, PlayerChangeResistance,
     * new_active_spell with #ENDLESS). 'P' stands for the item's power level.
     * Stats: str power mana life perception luck speed damage stealth bowAttack bowDamage steal light,
     * resistances FIRE COLD LIGHTNING POISON MAGIC, spells: [spell => power]
     */
    private const BONUS = [
        'UMHANG_VIOLETT' => ['power' => 'P'], 'UMHANG_BLAU' => ['life' => 4], 'UMHANG2' => ['stealth' => 2],
        'UMHANG_ROT' => ['str' => 'P'], 'UMHANG_GRAU' => ['MAGIC' => 20], 'UMHANG_HELLBLAU' => ['spells' => ['BREATH_OF_WINTER' => 1]],
        'ARCHMAGE_ROBE' => ['MAGIC' => 20, 'mana' => 10], 'RUESTUNG_ROT' => ['FIRE' => 30], 'RUESTUNG_BLAU' => ['COLD' => 30],
        'RUESTUNG_GOLD' => ['POISON' => 50],
        'HANDSCHUHE3' => ['str' => 2], 'GLOVES_OF_PICKPOCKET' => ['steal' => 20],
        'SCHILD_ROTBLAU' => ['FIRE' => 15, 'COLD' => 15, 'LIGHTNING' => 15], 'SCHILD_GOLDROT' => ['spells' => ['WARD_AGAINST_MISSILES' => 6]],
        'SCHILD_LOEWE_BLAUWEISS' => ['luck' => 2],
        'RING1' => ['mana' => 4], 'RING_BLAU' => ['power' => 'P'], 'RING_ROT' => ['perception' => 'P'], 'RING_GRUEN' => ['damage' => 'P'],
        'TOTENKOPFRING' => ['str' => 'P'], 'RING_KLEIN1' => ['stealth' => 'P'], 'RING_KLEIN2' => ['bowAttack' => 'P'],
        'RING_KLEIN3' => ['bowDamage' => 'P'], 'RING_KLEIN4' => ['MAGIC' => 'P10'],
        'AMULETT2' => ['LIGHTNING' => 'P10'], 'AMULETT4' => ['power' => 'P'], 'AMULETT1_BLAU' => ['spells' => ['LUCK_SPELL' => 'P']],
        'AMULETT1_GELB' => ['spells' => ['HELPFUL_WINDS' => 'P']], 'TALISMAN_OF_THE_SUN' => ['spells' => ['SOUL_OF_FIRE' => 1], 'COLD' => -25],
        'MASK_VISION' => ['spells' => ['VIEW_INVISIBLE' => 1]], 'MASK_PURIFY' => ['POISON' => 30], 'MASK_PERCEPTION' => ['perception' => 'P'],
        'GUERTEL_DUNKEL' => ['stealth' => 10], 'GUERTEL' => ['str' => 'P'],
        'STIEFEL_DUNKEL' => ['speed' => 3], 'SCHUHE1' => ['spells' => ['WALK_ON_WATER' => 1]], 'SCHUHE3' => ['FIRE' => 'P10'],
        'SCHUHE2' => ['COLD' => 'P10'],
        'FEDERHUT' => ['bowAttack' => 10], 'GRUENERHELM' => ['life' => 7], 'ZAUBERERHUT' => ['mana' => 7], 'KRONE1' => ['power' => 'P'],
        'KRONE2' => ['str' => 'P'], 'HELM_WEISS' => ['mana' => 4], 'ADVENTURER_HAT' => ['luck' => 1, 'perception' => 1],
        'TARNKAPPE' => ['perception' => -3, 'light' => -4, 'spells' => ['INVISIBILITY' => 1]],
        'BESEN' => ['spells' => ['FLY' => 1]], 'BOOK_OF_SORCERY' => ['power' => 1],
    ];

    /**
     * DamagePlayerItem: the item in the slot loses durability (twice as much under the curse of Gaia); broken
     * (0) it is taken off, below half it is damaged. @return array events
     */
    public static function wear(array &$c, int $slot, int $damage): array
    {
        $item = &$c['inventory'][$slot];
        $p = Items::get($item['id']);
        if (!$p['durability'] || $item['durability'] <= 0) return [];
        if (Curses::has($c, 'GAIA')) $damage *= 2;
        $before = $item['durability'];
        $item['durability'] = max(0, $before - $damage);
        $name = ' (+' . $p['hash'] . '_name+)';
        if ($item['durability'] === 0) {
            $item['equipped'] = false;
            return [[match ($p['type']) { 'WEAPON' => 'MESSAGE_0449' . $name, 'ARMOR' => 'MESSAGE_0451' . $name,
                default => $p['hash'] . '_name+MESSAGE_0254' }, null, 'RED']];
        }
        $half = intdiv($p['durability'], 2);
        if ($before >= $half && $item['durability'] < $half && in_array($p['type'], ['WEAPON', 'ARMOR'], true)) {
            return [[($p['type'] === 'WEAPON' ? 'MESSAGE_0448' : 'MESSAGE_0450') . $name, null, 'RED']];
        }
        return [];
    }

    /** The chance in percent that a blow wears the equipment: 25 - luck (at least 5), x 5 against sunderers, x 2 under Gaia */
    public static function wearChance(array $c, bool $sunder): int
    {
        return max(5, 25 - Character::luck($c)) * ($sunder ? 5 : 1) * (Curses::has($c, 'GAIA') ? 2 : 1);
    }

    /** DamagePlayerWeapons: after a hit each weapon in hand may lose 1..3 (sundering monsters 2..6) */
    public static function wearWeapons(array &$c, array $def): array
    {
        $sunder = Monsters::hasTrait($def, 'SUNDERWEAPON');
        $events = [];
        foreach ($c['inventory'] ?? [] as $n => $i) {
            if (!$i['equipped'] || self::type($i) !== 'WEAPON' || rnd(99) + 1 >= self::wearChance($c, $sunder)) continue;
            array_push($events, ...self::wear($c, $n, $sunder ? 2 + rnd(4) : 1 + rnd(2)));
        }
        return $events;
    }

    /** DamagePlayerArmor: a hit may wear one piece of armour picked at random, 1..3 (sundering monsters 5..15) */
    public static function wearArmour(array &$c, array $def): array
    {
        $sunder = Monsters::hasTrait($def, 'SUNDERARMOR');
        if (rnd(99) + 1 > self::wearChance($c, $sunder)) return [];
        $pieces = [];
        foreach ($c['inventory'] ?? [] as $n => $i) {
            if ($i['equipped'] && in_array(self::type($i), ['HELMET', 'GLOVE', 'BOOTS', 'ARMOR', 'SHIELD'], true)) $pieces[] = $n;
        }
        if (!$pieces) return [];
        return self::wear($c, $pieces[rnd(count($pieces) - 1)], $sunder ? 5 + rnd(10) : 1 + rnd(2));
    }

    /** The sum of one bonus of all worn items (see BONUS) */
    public static function bonus(array $c, string $stat): int
    {
        $sum = 0;
        foreach ($c['inventory'] ?? [] as $i) {
            if (!$i['equipped']) continue;
            $value = self::BONUS[Items::get($i['id'])['key']][$stat] ?? 0;
            $sum += match ($value) { 'P' => (int)$i['power'], 'P10' => (int)$i['power'] * 10, default => $value };
        }
        return $sum;
    }

    /**
     * The spells worn items keep up (new_active_spell(..., #ENDLESS, item)) as [spell => power]: the items of BONUS,
     * the enchanted weapons (auras, true strike) and the items of quality DURATION (attri2 = spell, power level;
     * a limited one while its turns last - not regeneration for vampires)
     */
    public static function itemSpells(array $c): array
    {
        $out = [];
        $ench = self::weaponEnchants($c);
        foreach (Magic::WEAPON_SPELLS as $key => [$bit, $power]) if ($ench & $bit) $out[$key] = max($out[$key] ?? 0, $power);
        static $byId = null;
        $byId ??= array_combine(array_column(Magic::all(), 'id'), array_keys(Magic::all()));
        foreach ($c['inventory'] ?? [] as $i) {
            if (!$i['equipped']) continue;
            $p = Items::get($i['id']);
            foreach (self::BONUS[$p['key']]['spells'] ?? [] as $key => $power) {
                $out[$key] = max($out[$key] ?? 0, $power === 'P' ? max(1, (int)$i['power']) : $power);
            }
            if ($p['quality'] === 'DURATION' && ($p['a1'] === 0 || $i['status'] > 0) && isset($byId[$p['a2']])) {
                $key = $byId[$p['a2']];
                if ($key === 'REGENERATION' && self::has($c, 'VAMPIRISM')) continue;
                $out[$key] = max($out[$key] ?? 0, max(1, (int)$i['power']));
            }
        }
        return $out;
    }

    /**
     * PlayerGetWeaponEnchants: the #ENCHANT_* bits of all weapons in hand (the item's own, else its kind's);
     * fighting unarmed with magic gloves counts as magical
     */
    public static function weaponEnchants(array $c): int
    {
        $bits = 0;
        $armed = false;
        $gloves = false;
        foreach ($c['inventory'] ?? [] as $i) {
            if (!$i['equipped']) continue;
            $p = Items::get($i['id']);
            if ($p['type'] === 'WEAPON') {
                $bits |= (int)($i['enchantments'] ?? $p['enchantments'] ?? 0);
                $armed = true;
            } elseif ($p['type'] === 'GLOVE' && ($p['magic'] ?? 0)) {
                $gloves = true;
            }
        }
        return !$armed && $gloves ? $bits | 1 : $bits;
    }

    // ---- using items -------------------------------------------------------------------------

    /**
     * ActivateItem for what can be used without a target.
     * @param array $effects  item id => spell key of this game's potions and mushrooms
     * @return array{events: array, endsTurn: bool}
     */
    public static function useItem(array &$c, int $slot, array $effects): array
    {
        $item = $c['inventory'][$slot];
        $p = Items::get($item['id']);
        $out = ['events' => [], 'endsTurn' => false];
        $say = function (string $msg, ?string $arg = null, string $color = 'WHITE') use (&$out) {
            $out['events'][] = [$msg, $arg, $color];
        };
        $noConsume = self::has($c, 'NO_CONSUMPTION');

        switch ($p['type']) {
            case 'POTION':
                if ($noConsume) { $say('MESSAGE_0802', null, 'RED'); return $out; }
                self::drink($c, 10);
                self::identify($c, $item['id']);
                self::removeOne($c, $slot);
                self::castItemSpell($c, $effects[$item['id']] ?? null, 20, $say);
                $out['endsTurn'] = true;
                return $out;

            case 'MUSHROOM':
                if ($noConsume || self::has($c, 'VAMPIRISM')) return $out;
                self::eat($c, 10);
                self::identify($c, $item['id']);
                self::removeOne($c, $slot);
                self::castItemSpell($c, $effects[$item['id']] ?? null, 1, $say);
                $out['endsTurn'] = true;
                return $out;

            case 'FOOD':
                if (self::has($c, 'VAMPIRISM')) return $out;
                if ($p['key'] === 'HUMAN_MEAT' && !self::has($c, 'CANNIBAL')) { $say('MESSAGE_0770', null, 'BLUE'); return $out; }
                if ($p['a3'] && self::has($c, 'VEGETARIAN')) { $say('MESSAGE_1030', null, 'BLUE'); return $out; }
                self::eat($c, $p['key'] === 'TOFU' && self::has($c, 'VEGETARIAN') ? $p['a1'] * 2 : $p['a1']);
                self::drink($c, $p['a2']);
                self::removeOne($c, $slot);
                $out['endsTurn'] = true;
                return $out;

            case 'ALCOHOLIC':
                // drunk for a1/2 + 0..a1/2 turns; the drunken master heals 1-6 (itemtest.pbi)
                self::drink($c, $p['a2']);
                $c['drunk'] = max(0, (int)($c['drunk'] ?? 0)) + rnd(intdiv($p['a1'], 2)) + intdiv($p['a1'], 2);
                if (self::has($c, 'DRUNKEN_MASTER')) {
                    self::heal($c, rnd(5) + 1);
                    $say('MESSAGE_0039', null, 'GREEN');
                }
                self::removeOne($c, $slot);
                $out['endsTurn'] = true;
                return $out;
        }

        switch ($p['key']) {
            case 'WASSERSCHLAUCH':
                if ($item['status'] > 0 && ($c['thirst'] ?? 0) > 0) {
                    $c['inventory'][$slot]['status']--;
                    self::drink($c, $p['a2']);
                    $out['endsTurn'] = true;
                }
                return $out;

            case 'BLOOD':
                if (self::has($c, 'CANNIBAL')) {
                    self::drink($c, $p['a1']);
                } elseif (self::has($c, 'VAMPIRISM')) {
                    self::heal($c, 9 + rnd(5) + 1);
                    self::drink($c, $p['a1'], true);
                    $say('MESSAGE_0039', null, 'GREEN');
                } else {
                    $say('MESSAGE_0770', null, 'BLUE');
                    return $out;
                }
                self::removeOne($c, $slot);
                $out['endsTurn'] = true;
                return $out;

            case 'KRAEUTER':
                if ($noConsume) { $say('MESSAGE_0802', null, 'RED'); return $out; }
                if (self::has($c, 'VAMPIRISM')) { $say('MESSAGE_0987', null, 'RED'); return $out; }
                $amount = rnd(5) + 1;                            // get_chance(#CHANCE_HERBHEAL): 1..6
                if (self::has($c, 'HEILKUNDE')) $amount *= 2;
                self::heal($c, $amount);
                self::removeOne($c, $slot);
                $say('MESSAGE_0039', null, 'GREEN');
                $out['endsTurn'] = true;
                return $out;

            case 'CRYSOLIT':                                     // itemtest.pbi: 1-6 mana, twice with sorcery
                if ($noConsume) { $say('MESSAGE_0802', null, 'RED'); return $out; }
                $amount = rnd(5) + 1;                            // get_chance(#CHANCE_CRYSOLITE): 1..6
                if (self::has($c, 'SORCERY')) $amount *= 2;
                $c['mana'] = min(Character::maxMana($c), $c['mana'] + $amount);
                self::removeOne($c, $slot);
                $say('MESSAGE_0043', null, 'BLUE');
                $out['endsTurn'] = true;
                return $out;

            case 'HORN':
                self::heal($c, rnd(15) + 5);
                $c['poison'] = 0;
                self::removeOne($c, $slot);
                $say('MESSAGE_0039', null, 'BLUE');
                $out['endsTurn'] = true;
                return $out;
        }

        if (in_array($p['use'], ['EQUIP', 'IGNITE'], true) || in_array($p['type'], ['RING', 'NECKLACE', 'MASK', 'BELT'], true)) {
            $out['events'] = self::toggleEquip($c, $slot);
            return $out;
        }
        $say('MESSAGE_0255');   // not usable (yet)
        return $out;
    }

    /** Potions and mushrooms: AddBackpackItem/ActivateItem remember the kind once tried */
    public static function identify(array &$c, int $id): void
    {
        $c['known'] ??= [];
        if (!in_array($id, $c['known'], true)) $c['known'][] = $id;
    }

    /** Learn the name of a scroll (#L_SCROLLNAME): from now on every scroll of that spell is identified; not when illiterate */
    public static function learnScroll(array &$c, array $item): void
    {
        if (Items::get($item['id'])['type'] !== 'SCROLL' || $item['status'] <= 0 || self::has($c, 'ILLITERATE')) return;
        $c['scrolls'] ??= [];
        if (!in_array($item['status'], $c['scrolls'], true)) $c['scrolls'][] = $item['status'];
    }

    /** Is this item identified for the character: potions and mushrooms by kind, scrolls by spell, everything else always */
    public static function identified(array $c, array $item): bool
    {
        return match (Items::get($item['id'])['type']) {
            'POTION', 'MUSHROOM' => in_array($item['id'], $c['known'] ?? [], true),
            'SCROLL' => in_array($item['status'], $c['scrolls'] ?? [], true),
            default => true,
        };
    }

    /**
     * The instant spells of potions and mushrooms (PlayerCastSpell from an item, check_spells.pbi).
     * @param int $power item spell power: 20 for potions, 1 for mushrooms
     */
    public static function castItemSpell(array &$c, ?string $spell, int $power, callable $say): void
    {
        switch ($spell) {
            case null:
                $say('MESSAGE_0038', null, 'GREEN');                  // no effect, tastes awful
                return;
            case 'HEAL':
                self::heal($c, rnd(3) + $power * 2);
                $say('MESSAGE_0039', null, 'GREEN');
                return;
            case 'TRUE_HEALING':
                $c['life'] = Character::maxLife($c);
                $say('MESSAGE_0039', null, 'GREEN');
                return;
            case 'MANA':
                $c['mana'] = min(Character::maxMana($c), $c['mana'] + rnd(10) + 3);
                $say('MESSAGE_0043', null, 'GREEN');
                return;
            case 'GREATER_MANA':
                $c['mana'] = Character::maxMana($c);
                $say('MESSAGE_0043', null, 'GREEN');
                return;
            case 'MANA_VOID':
                $c['mana'] = 0;
                $say('MESSAGE_0222', null, 'GREEN');
                return;
            case 'CURE_POISON':
                $c['poison'] = 0;
                $say('MESSAGE_0222', null, 'GREEN');
                return;
            case 'WEAK_POISON':
                self::addPoison($c, rnd(10) + 1);
                $say('MESSAGE_0040', null, 'GREEN');
                return;
            case 'STRONG_POISON':
                self::addPoison($c, rnd(15) + 15);
                $say('MESSAGE_0040', null, 'GREEN');
                return;
            case 'GAIN_LIFE':
                if ($c['maxLife'] >= $c['lifeLimit']) { $say('MESSAGE_0038', null, 'BLUE'); return; }
                $c['maxLife']++;
                $c['life']++;
                $say('MESSAGE_1076+1 +PLAYER_STAT_4', null, 'GREEN');
                return;
            case 'GAIN_MANA':
                if ($c['maxMana'] >= $c['manaLimit']) { $say('MESSAGE_0038', null, 'BLUE'); return; }
                $c['maxMana']++;
                $c['mana']++;
                $say('MESSAGE_1076+1 +PLAYER_STAT_8', null, 'GREEN');
                return;
            case 'LOSE_LIFE':
                if ($c['maxLife'] <= 1) { $say('MESSAGE_0038', null, 'BLUE'); return; }
                $c['maxLife']--;
                if ($c['life'] > 1) $c['life']--;
                $say('MESSAGE_1077+1 +PLAYER_STAT_4', null, 'RED');
                return;
            case 'LOSE_MANA':
                if ($c['maxMana'] <= 1) { $say('MESSAGE_0038', null, 'BLUE'); return; }
                $c['maxMana']--;
                if ($c['mana'] > 1) $c['mana']--;
                $say('MESSAGE_1077+1 +PLAYER_STAT_8', null, 'RED');
                return;
            case 'GAIN_MAGIC_RESIST':
                if (self::has($c, 'MAGIESCHWAECHE')) { $say('MESSAGE_0038', null, 'BLUE'); return; }
                $c['resistMagic']++;
                $say('MESSAGE_1076+1% +MESSAGE_0703', null, 'GREEN');
                return;
            case 'GAIN_POISON_RESIST':
                if (self::has($c, 'GIFTSCHWAECHE')) { $say('MESSAGE_0038', null, 'BLUE'); return; }
                $c['resistPoison']++;
                $say('MESSAGE_1076+1% +MESSAGE_0787', null, 'GREEN');
                return;
            case 'LOSE_MAGIC_RESIST':
                $c['resistMagic']--;
                $say('MESSAGE_1077+1% +MESSAGE_0703', null, 'RED');
                return;
            case 'WEAKNESS':                                        // bad mushrooms: curses for 10 turns
            case 'PARALYSIS':
                $curse = Curses::add($c, $spell === 'WEAKNESS' ? 'WEAKNESS' : 'PARALYSE', 10);
                $say(Curses::name($curse), null, 'RED');
                return;
            case 'LOSE_POISON_RESIST':
                $c['resistPoison']--;
                $say('MESSAGE_1077+1% +MESSAGE_0787', null, 'RED');
                return;
        }
        $name = Items::spellName($spell);
        if (Magic::itemSpell($c, $spell, $power)) {
            $say($name ?? 'MESSAGE_0553', null, 'CYAN');
            return;
        }
        // the other enchantments (haste, shapes, ...) come with the next schools
        $say(($name ?? 'MESSAGE_0553') . '+ (noch ohne Wirkung)', null, 'GREY');
    }

    public static function heal(array &$c, int $amount): void
    {
        $c['life'] = min(Character::maxLife($c), $c['life'] + $amount);
    }

    /** PlayerAddPoison: reduced by poison resistance, the fraction rounds up by chance */
    public static function addPoison(array &$c, int $amount): void
    {
        $damage = $amount * (100 - Character::resist($c, 'POISON')) / 100;
        if ($damage <= 0) return;
        $c['poison'] = ($c['poison'] ?? 0) + (int)floor($damage);
        $fraction = (int)round(($damage - floor($damage)) * 100);
        if (100 - (rnd(99) + 1) < $fraction) $c['poison']++;
    }

    /** DoPlayerEat */
    public static function eat(array &$c, int $value): void
    {
        if (self::has($c, 'UEBERLEBEN')) $value *= 2;
        $c['hunger'] = max(0, ($c['hunger'] ?? 0) - $value);
    }

    /** DoPlayerDrink */
    public static function drink(array &$c, int $value, bool $blood = false): void
    {
        if (self::has($c, 'UEBERLEBEN')) $value *= 2;
        if ($blood || !self::has($c, 'VAMPIRISM')) $c['thirst'] = max(0, ($c['thirst'] ?? 0) - $value);
    }

    // ---- every turn ----------------------------------------------------------------------------

    /**
     * PlayerEndTurn: thirst and hunger grow (scale 100 % = 1 per turn) and hurt when too high,
     * poison works, burning lights burn down.
     * @return array events (life may drop below 1: the caller handles death)
     */
    public static function endTurn(array &$c, string $name): array
    {
        $events = [];
        if (($c['drunk'] ?? 0) > 0) $c['drunk']--;            // sobering up (after_turn.pbi)
        // worn items with a limited spell (quality DURATION) wear out turn by turn
        foreach ($c['inventory'] ?? [] as $n => $i) {
            $p = Items::get($i['id']);
            if ($i['equipped'] && $p['quality'] === 'DURATION' && $p['a1'] > 0 && $i['status'] > 0) $c['inventory'][$n]['status']--;
        }
        // 'self': the damage splash over the character, in the colour of its type (DisplayDamage: hunger and thirst
        // are true damage, poison and disease inner poison); the caller puts in where the character stands
        $hurt = function (int $amount, string $reason, string $type) use (&$c, &$events, $name) {
            $c['life'] -= $amount;
            $events[] = ["MESSAGE_DAMAGE_SUFFERED+ (+$type+)", json_encode(['m' => "@$reason", 'p' => $name, 'd' => (string)$amount,
                'self' => [$amount, substr($type, strlen('MESSAGE_DAMAGE_TYPE_'))]]), 'RED'];
        };
        [$d1, $d2, $d3, $d4] = Items::$data['dehydration'];
        [$s1, $s2, $s3, $s4, $s5] = Items::$data['starving'];

        // thirst (vampires get thirsty slowly)
        // (the curse of the Naiads doubles it)
        $hypnosis = class_exists('Magic') && Magic::enchantment($c, 'SELF_HYPNOSIS') ? 50 : 0;   // self hypnosis halves both
        $creature = !empty($c['creature']);                // creatures neither thirst nor hunger (after_turn.pbi)
        $c['thirstFraction'] = ($c['thirstFraction'] ?? 0) + ($creature ? 0 : (self::has($c, 'VAMPIRISM') ? 34 : 100 - $hypnosis)
            + (Curses::has($c, 'DER_NAIADEN') ? 100 : 0));
        $add = intdiv($c['thirstFraction'], 100);
        $c['thirst'] = ($c['thirst'] ?? 0) + $add;
        $c['thirstFraction'] -= 100 * $add;
        if ($c['thirst'] >= $d4) $hurt(2 + intdiv($c['thirst'] - $d4, 50), 'MESSAGE_ROD_Thirst', 'MESSAGE_DAMAGE_TYPE_TRUE');
        elseif ($c['thirst'] >= $d3) $hurt(1, 'MESSAGE_ROD_Thirst', 'MESSAGE_DAMAGE_TYPE_TRUE');

        // hunger
        if (!self::has($c, 'VAMPIRISM') && !$creature) {
            $c['hungerFraction'] = ($c['hungerFraction'] ?? 0) + (self::has($c, 'GLUTTONY') ? 200 : 100) - $hypnosis
                + (Curses::has($c, 'DES_DAGDA') ? 100 : 0);                 // the curse of Dagda doubles it
            $add = intdiv($c['hungerFraction'], 100);
            $c['hunger'] = ($c['hunger'] ?? 0) + $add;
            $c['hungerFraction'] -= 100 * $add;
            if ($c['hunger'] >= $s5) $hurt(2 + intdiv($c['hunger'] - $s5, 50), 'MESSAGE_ROD_Hunger', 'MESSAGE_DAMAGE_TYPE_TRUE');
            elseif ($c['hunger'] >= $s4) $hurt(1, 'MESSAGE_ROD_Hunger', 'MESSAGE_DAMAGE_TYPE_TRUE');
        }

        // burning light sources; burnt torches and candles are gone
        foreach ($c['inventory'] ?? [] as $n => $i) {
            if (!$i['equipped'] || self::type($i) !== 'LIGHT') continue;
            $c['inventory'][$n]['status']--;
            if ($c['inventory'][$n]['status'] < 1) {
                $c['inventory'][$n]['equipped'] = false;
                $key = Items::get($i['id'])['key'];
                $events[] = [Items::get($i['id'])['hash'] . '_name+MESSAGE_0257', null, 'BLUE'];
                if ($key === 'CANDLE' || $key === 'FACKEL1') $c['inventory'][$n]['gone'] = true;
            }
        }
        $c['inventory'] = array_values(array_filter($c['inventory'] ?? [], fn($i) => empty($i['gone'])));

        // conjured items vanish when their time is up (after_turn.pbi)
        foreach ($c['inventory'] ?? [] as $n => $i) {
            if (($i['duration'] ?? 0) <= 0) continue;
            if ($i['duration'] === 1) {
                $c['inventory'][$n]['gone'] = true;
                $events[] = [Items::get($i['id'])['hash'] . '_name+MESSAGE_0257', null, 'BLUE'];
            } else {
                $c['inventory'][$n]['duration']--;
            }
        }
        $c['inventory'] = array_values(array_filter($c['inventory'] ?? [], fn($i) => empty($i['gone'])));

        // curses: Tiamat, the mana burn, one turn less for each
        array_push($events, ...Curses::endTurn($c, $name));

        // disease (after_turn.pbi): 20 % 1..strength damage, 5 % it grows worse, it lasts its turns
        if (($c['disease'] ?? 0) > 0) {
            if (rnd(99) + 1 <= 20) $hurt(rnd($c['disease']) + 1, 'MESSAGE_ROD_Disease', 'MESSAGE_DAMAGE_TYPE_POISON');
            if (rnd(99) + 1 <= 5) $c['disease']++;
            $c['diseaseTurns'] = ($c['diseaseTurns'] ?? 1) - 1;
            if ($c['diseaseTurns'] <= 0) [$c['disease'], $c['diseaseTurns']] = [0, 0];
        }

        // poison (lasts forever under the curse of Apophis)
        $poison = $c['poison'] ?? 0;
        if ($poison === 1) {
            $c['poison'] = 0;
            $hurt(1, 'MESSAGE_ROD_Poison', 'MESSAGE_DAMAGE_TYPE_POISON');
        } elseif ($poison > 1) {
            $damage = intdiv($poison, 20) + 1;               // #POISON_DAMAGE_FACTOR
            if (!Curses::has($c, 'DES_APOPHIS')) $c['poison'] = $poison - $damage;
            $hurt($damage, 'MESSAGE_ROD_Poison', 'MESSAGE_DAMAGE_TYPE_POISON');
        }

        // the regeneration spell heals 1 (not the undead)
        if (class_exists('Magic') && Magic::enchantment($c, 'REGENERATION') && !self::has($c, 'VAMPIRISM') && $c['life'] > 0) {
            self::heal($c, 1);
        }
        return $events;
    }
}
