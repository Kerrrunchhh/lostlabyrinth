<?php
// Spells: who may cast what, cast chance, mana cost, success/botch, spell power, enchantments
// and the effects of the spells ported so far. Pure rules on arrays like combat.php: the game
// service loads and stores, Magic::cast changes the character and the given monsters and
// returns the messages for the log.
//
// Ported from magic.pbi (PlayerHasSpellSchool, PlayerCanCastSpell, GetCastSuccess, botch,
// GetSpellCost, attackspell, attack_area, damage, DamageTile, new_active_spell, duration_factor),
// check_spells.pbi (PlayerCastSpell, IsValidCastLimit), attributes.pbi (PlayerGetSpellPower,
// PlayerGetCastChance, SoftLimit), other_procs.pbi (select_field, CheckLineOfSight) and
// after_turn.pbi (ReduceDuration).
// Not yet ported: spell weaving, scroll lore and free magic, reagents, global cast limits,
// the magelord bonus of other players, item spell power bonuses, meta magic and most schools.

require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/errors.php';
require_once __DIR__ . '/items.php';
require_once __DIR__ . '/combat.php';
require_once __DIR__ . '/traps.php';

final class Magic
{
    public const ENDLESS = -1;
    public const META_MAGIC = -2;

    /** PlayerHasSpellSchool: the skill that opens each school */
    private const SCHOOL_SKILL = [
        'EARTH' => 'ERDMAGIE', 'FIRE' => 'FEUERMAGIE', 'WATER' => 'WASSERMAGIE', 'AIR' => 'LUFTMAGIE',
        'BLACK' => 'SCHWARZE_MAGIE', 'DRUID' => 'DRUIDENMAGIE', 'STAR' => 'STERNENMAGIE', 'WHITE' => 'WEISSE_MAGIE',
        'BARD' => 'ZAUBERLIEDER', 'ILLUSION' => 'ILLUSIONSMAGIE', 'HIGH' => 'HOHE_MAGIE', 'WITCH' => 'HEXEREI',
        'WARLOCK' => 'WARLOCK', 'TIME' => 'TIME_MAGIC', 'SUMMON' => 'BESCHWOERER', 'FREE' => 'FREIE_MAGIE',
        'SCROLL' => 'SCROLLORE',
    ];
    private const ELEMENTS = ['FIRE', 'WATER', 'EARTH', 'AIR'];

    /** Light spells: light radius of the enchantment (new_active_spell(SpellID, light, duration)) */
    private const LIGHT = ['MOONLIGHT' => 3, 'MAGIC_FLAME' => 4, 'STARLIGHT' => 4, 'POLARLIGHT' => 5, 'SUNLIGHT' => 8];

    /** attackspell: bolt spells at one target in a straight line => damage type */
    private const BOLT = [
        'SPARK' => 'FIRE', 'DRAGONFIRE' => 'FIRE', 'FIREBOLT' => 'FIRE', 'LIGHTNING_BOLT' => 'LIGHTNING',
        'FROSTBOLT' => 'ICE', 'ARCANE_BOLT' => 'MAGIC', 'WHIRLWIND' => 'AIR',
    ];

    /** attack_area: damage on every tile around the caster (whole level: true) => [damage type, whole level] */
    private const AREA = [
        'EARTHQUAKE' => ['GROUND', false], 'SEA_OF_FLAMES' => ['FIRE', false], 'STARFIRE' => ['FIRE', false],
        'TIDAL_WAVE' => ['WATER', false], 'PRISMATIC_SPRAY' => ['ANY', false], 'CALL_WINDS' => ['FLY', false],
    ];

    /** Protection spells: resistance 20 + 5 per spell power (at most 100), lasting duration x power (x special) */
    private const PROTECTION = ['FIRESHIELD', 'ICESHIELD', 'POISON_PROTECTION', 'PROTECTION_LIGHTNING', 'WARD_AGAINST_MAGIC'];

    /** Strengthening spells: bonus 3 + power / 4 (strength, luck, spell power) */
    private const BOOST = ['EARTHEN_STRENGTH', 'LUCK_SPELL', 'MIGHT'];

    /** Enchantments whose bonus is the spell power itself (perception, melee damage, see invisible) */
    private const PLAIN = ['WITCH_SIGHT', 'POWER_STRIKE', 'VIEW_INVISIBLE'];

    /** Spells without a target */
    private const SELF = ['HEAL', 'EASE_PAIN', 'SHOW_TRAPS', 'IDENTIFY', 'SHIELD', 'WHITE_PROTECTION', 'CURE_POISON',
        'TRUE_HEALING', 'REFRESH', 'INFERNO'];

    /** Spells with a target tile and what may be targeted (monster: a visible monster, free: any tile, no straight line) */
    private const TARGET = ['DESTROY_TRAP' => 'tile', 'VORTEX' => 'tile', 'DESTROY_RUNE' => 'tile', 'FIREBALL' => 'tile',
        'FLAMEBURST' => 'tile', 'DEHYDRATION' => 'tile', 'DRAIN_LIFE' => 'monster', 'COSMIC_BLAST' => 'monster', 'METEOR' => 'free'];

    public static function all(): array
    {
        return Items::$data['spells'];
    }

    public static function spell(string $key): array
    {
        return Items::$data['spells'][$key] ?? throw new GameError('Unbekannter Zauber');
    }

    /** Can this spell be cast in the web version yet? */
    public static function implemented(string $key): bool
    {
        return isset(self::BOLT[$key]) || isset(self::AREA[$key]) || in_array($key, self::SELF, true) || isset(self::TARGET[$key])
            || self::isEnchantment($key);
    }

    /** What the browser has to ask for: null (nothing), 'monster' or 'tile' (a target in a straight line) */
    public static function targetKind(string $key): ?string
    {
        if (isset(self::BOLT[$key])) return self::BOLT[$key] === 'MAGIC' ? 'monster' : 'tile';
        return self::TARGET[$key] ?? null;
    }

    private static function has(array $c, string $skill): bool
    {
        return Combat::has($c, $skill);
    }

    // ---- learning ------------------------------------------------------------------------------

    /** InitializePlayerSpells (advance.pbi): 50 % for every school spell, bard songs 100 %, special spells 0 */
    public static function initialKnown(array $c): array
    {
        $known = [];
        foreach (self::all() as $key => $s) {
            $known[$key] = match ($s['school'] ?? null) { 'BARD' => 100, null => 0, default => 50 };
        }
        if (self::has($c, 'LEYKONTAKT')) $known['LEYLINES'] = 100;
        if (self::has($c, 'HEILKUNDE')) $known['FIRST_AID'] = 100;
        if (self::has($c, 'VAMPIRISM')) $known['BATSHAPE_VAMPIRE'] = 100;
        return $known;
    }

    /** PlayerHasSpellSchool */
    public static function hasSchool(array $c, ?string $school): bool
    {
        if ($school === 'BASIC') return !self::has($c, 'KEINE_BASISMAGIE');
        if (in_array($school, self::ELEMENTS, true) && self::has($c, 'ELEMENTARMAGIE')) return true;
        $skill = self::SCHOOL_SKILL[$school] ?? null;
        return $skill !== null && self::has($c, $skill);
    }

    /** PlayerCanCastSpell: the circle is high enough and the school is open (the web version is the extended one) */
    public static function canCast(array $c, string $key): bool
    {
        $s = self::all()[$key] ?? null;
        if (!$s || $s['level'] > $c['circle']) return false;
        if ((($s['summoning'] ?? 0) || ($s['school'] ?? null) === 'SUMMON') && self::has($c, 'BESCHWOERER')) return true;
        return self::hasSchool($c, $s['school'] ?? null);
    }

    // ---- numbers -------------------------------------------------------------------------------

    /** PlayerGetCastChance */
    public static function castChance(array $c, string $key): int
    {
        $s = self::spell($key);
        if (($s['school'] ?? null) === 'BARD' && self::has($c, 'ZAUBERLIEDER')) return 100;
        if (!self::canCast($c, $key)) return 0;
        $chance = $c['spellsKnown'][$key] ?? 0;
        if (self::has($c, 'SORCERY')) $chance = max(99, $chance);
        if (self::has($c, 'NATIVE_MAGIE')) $chance = min(100, $chance + 25);
        if (!self::has($c, 'KAMPF_IN_RUESTUNG')) $chance -= Inventory::armour($c)[2] * 5;
        return max(0, $chance);
    }

    /** GetSpellCost (no syphon or weaving yet) */
    public static function cost(array $c, string $key): int
    {
        $s = self::spell($key);
        $cost = $s['cost'];
        if (self::has($c, 'ALTE_MAGIE') && $cost > 1) $cost--;
        if (self::has($c, 'BESCHWOERER') && ($s['summoning'] ?? 0) > 0) $cost = intdiv($cost + 1, 2);
        return $cost;
    }

    /** SoftLimit: above the limit values grow ever slower */
    public static function softLimit(int $value, int $min, int $max): int
    {
        if ($value <= $min) return $min;
        if ($value <= $max) return $value;
        $scalar = intdiv($max, 4);
        $v = (sqrt(($value - $max) * 2 / $scalar + 0.25) - 0.5) * $scalar;
        return $max + (int)floor($v);
    }

    /** PlayerGetSpellPower; $itemPower: the spell comes from a potion or wand of that power */
    public static function power(array $c, ?string $key = null, int $itemPower = 0): int
    {
        if ($itemPower) return abs($itemPower);
        $power = $c['power'] + self::enchantment($c, 'MIGHT') + self::enchantment($c, 'BLESSINGS_OF_THE_STARS');
        $blood = 0;
        $scale = intdiv($c['maxLife'] * 2, 3);
        if (self::has($c, 'BLUTMAGIE') && $scale > 0 && $c['life'] <= $scale) $blood = 1 + intdiv(($scale - $c['life']) * 10, $scale);
        $power = self::softLimit($power + $blood, 1, $c['powerLimit'] + $blood);
        if ($key !== null && self::has($c, 'ARKANE_GABE')) $power += self::spell($key)['level'];
        return $power;
    }

    /** IsValidCastLimit (cast counts per spell and level; global limits count per player for now) */
    public static function castLimitReached(array $c, string $key, int $depth): bool
    {
        $max = abs(self::spell($key)['maxCast'] ?? 0);
        return $max > 0 && ($c['castCount']["$key:$depth"] ?? 0) >= $max;
    }

    // ---- enchantments --------------------------------------------------------------------------

    /** PlayerHasEnchantment: power of the active enchantment (at least 1), 0 if none */
    public static function enchantment(array $c, string $key): int
    {
        foreach ($c['enchantments'] ?? [] as $e) if ($e['spell'] === $key) return max(1, $e['power']);
        return 0;
    }

    /** Light of the active light spell (PlayerGetVision adds its square to the light of lamps and torches) */
    public static function light(array $c): int
    {
        foreach ($c['enchantments'] ?? [] as $e) if (self::all()[$e['spell']]['light'] ?? 0) return $e['power'];
        return 0;
    }

    /** duration_factor */
    private static function durationFactor(array $c): float
    {
        $f = 1.0;
        if (self::has($c, 'BESTAENDIGKEIT')) $f *= 2;
        if (self::has($c, 'KURZE_MAGIE')) $f /= 2;
        return $f;
    }

    /**
     * new_active_spell: the same spell again only renews the duration; only one light spell
     * and one shape at a time.
     */
    public static function addEnchantment(array &$c, string $key, int $power, int $duration, int $source = 0): void
    {
        if ($duration !== self::ENDLESS && $duration !== self::META_MAGIC) $duration = (int)($duration * self::durationFactor($c));
        $s = self::spell($key);
        $list = [];
        foreach ($c['enchantments'] ?? [] as $e) {
            if ($e['spell'] === $key && $e['source'] === $source) {
                $e['duration'] = $duration;
                $list[] = $e;
                $key = null;                                  // renewed, nothing to add
                continue;
            }
            $other = self::all()[$e['spell']] ?? [];
            if (($s['light'] ?? 0) && ($other['light'] ?? 0)) continue;
            if (($s['shapechanging'] ?? 0) && ($other['shapechanging'] ?? 0)) continue;
            $list[] = $e;
        }
        if ($key !== null) $list[] = ['spell' => $key, 'power' => $power, 'duration' => $duration, 'source' => $source];
        $c['enchantments'] = $list;
    }

    /** ReduceDuration, at the end of every turn */
    public static function tick(array &$c): void
    {
        $list = [];
        foreach ($c['enchantments'] ?? [] as $e) {
            if ($e['duration'] > 1) $e['duration']--;
            elseif ($e['duration'] !== self::ENDLESS) continue;
            $list[] = $e;
        }
        $c['enchantments'] = $list;
    }

    /** DamagePlayer, physical damage: the shield spell takes it first. @return int damage left */
    public static function shieldAbsorb(array &$c, int $amount): int
    {
        foreach ($c['enchantments'] ?? [] as $n => $e) {
            if ($e['spell'] !== 'SHIELD') continue;
            if ($e['power'] > $amount) {
                $c['enchantments'][$n]['power'] -= $amount;
                return 0;
            }
            array_splice($c['enchantments'], $n, 1);
            return $amount - $e['power'];
        }
        return $amount;
    }

    /**
     * Enchantments from a potion (PlayerCastSpell with an item spell: always a success, the item's power,
     * source -1). @return bool the spell is known here
     */
    public static function itemSpell(array &$c, string $key, int $power): bool
    {
        if (!self::isEnchantment($key)) return false;
        self::enchant($c, $key, 1, $power, -1);
        return true;
    }

    /** A spell that only puts an enchantment on the caster */
    private static function isEnchantment(string $key): bool
    {
        return isset(self::LIGHT[$key]) || in_array($key, [...self::PROTECTION, ...self::BOOST, ...self::PLAIN, 'SHIELD', 'WHITE_PROTECTION'], true);
    }

    /**
     * The enchantment of such a spell (the cases in PlayerCastSpell): its power and duration from the
     * spell power and the success (2 = special success).
     */
    private static function enchant(array &$c, string $key, int $special, int $power, int $source = 0): void
    {
        $duration = self::spell($key)['duration'];
        if (isset(self::LIGHT[$key])) {
            self::addEnchantment($c, $key, self::LIGHT[$key], $duration * $special * $power, $source);
        } elseif (in_array($key, self::PROTECTION, true)) {
            self::addEnchantment($c, $key, min(20 + 5 * $power, 100), $special * $duration * $power, $source);
        } elseif (in_array($key, self::BOOST, true)) {
            $p = $special * $power;
            self::addEnchantment($c, $key, 3 + intdiv($p, 4), $duration * $p, $source);
        } elseif ($key === 'SHIELD') {
            $p = $special * $power;
            self::addEnchantment($c, $key, rnd(3) + $p * 2, $duration * $p, $source);
        } elseif ($key === 'WHITE_PROTECTION') {
            self::addEnchantment($c, $key, rnd(4), $duration * $special * $power, $source);
        } else {
            $p = $special * $power;
            self::addEnchantment($c, $key, $p, $duration * $p, $source);
        }
    }

    /**
     * DamagePlayer: white protection turns damage into mana loss (2 damage per mana, 5 for white mages);
     * the enchantment's power keeps the rest of the rounding. @return int damage left
     */
    public static function whiteProtection(array &$c, int $amount): int
    {
        foreach ($c['enchantments'] ?? [] as $n => $e) {
            if ($e['spell'] !== 'WHITE_PROTECTION') continue;
            $factor = self::hasSchool($c, 'WHITE') ? 5 : 2;
            $reduction = min($amount, max(0, $c['mana']) * $factor);
            $c['mana'] -= intdiv($reduction, $factor);
            $power = $e['power'] + $reduction % $factor;
            if ($power >= $factor) {
                $power -= $factor;
                $c['mana']--;
            }
            $c['mana'] = max(0, $c['mana']);
            $c['enchantments'][$n]['power'] = $power;
            return $amount - $reduction;
        }
        return $amount;
    }

    // ---- casting -------------------------------------------------------------------------------

    /**
     * GetCastSuccess: training (+5 per cast up to 100), success roll, botch and special success.
     * @return int 0 failed, 1 success, 2 special success
     */
    private static function castSuccess(array &$c, string $key, callable $say): int
    {
        $s = self::spell($key);
        $chance = self::castChance($c, $key);
        $base = $c['spellsKnown'][$key] ?? 0;
        if ($base < 100) $c['spellsKnown'][$key] = $base + min(5, 100 - $base);

        $ok = $chance > 99 || rnd(99) + 1 < $chance;
        $botch = self::has($c, 'SORCERY') ? 2 : 1;
        $luck = max(1, 21 - Character::luck($c));
        if ($ok) {
            if (rnd(2000 * $botch - 1) < $luck) {
                self::botch($c, $key, $say);
                return 0;
            }
            $factor = self::has($c, 'MAGIELEHRE') ? 2 : 1;
            if (($s['weavable'] ?? 0) && rnd(199) < (5 + Character::luck($c)) * $factor) {
                $say('MESSAGE_0737', null, 'GREEN');
                return 2;
            }
            return 1;
        }
        if (rnd(200 * $botch - 1) < $luck) self::botch($c, $key, $say);
        else $say('MESSAGE_0048', null, 'BLUE');
        return 0;
    }

    /** botch: true damage growing with the circle, or a loss of up to 10 % cast chance */
    private static function botch(array &$c, string $key, callable $say): void
    {
        $level = self::spell($key)['level'];
        $say('MESSAGE_0979', null, 'BLUE');
        if (rnd(1)) {
            $amount = 1 + intdiv($level + 1, 4) + rnd(intdiv($level + 1, 2));
            $done = Combat::damagePlayer($c, $amount, 'TRUE');
            $say('MESSAGE_DAMAGE_TYPE_TRUE+: #d', ['d' => (string)$done, 'atSelf' => $done], 'RED');
        } else {
            $c['spellsKnown'][$key] = ($c['spellsKnown'][$key] ?? 0) - min($c['spellsKnown'][$key] ?? 0, 10);
            $say('MESSAGE_Botch2', null, 'RED');
        }
    }

    /** damage(): the damage of a bolt by the spell's min/max table */
    private static function boltDamage(array $c, string $key, int $special): int
    {
        $s = self::spell($key);
        $p = self::power($c, $key);
        $min = match ($s['minDamage'] ?? 0) { 2 => $p + 1, 3 => $p + 2, 4 => $p * 2, 5 => $p * 3, 6 => $p * 4, default => $p };
        $max = match ($s['maxDamage'] ?? 0) {
            1 => $p + 2, 2 => $p * 2, 3 => $p * 2 + 2, 4 => $p * 2 + 4, 5 => $p * 3, 6 => $p * 4, 7 => $p * 6, default => $p,
        };
        $min *= $special;
        $max *= $special;
        return $min + rnd(max(0, $max - $min));
    }

    /**
     * select_field + CheckLineOfSight: the target must lie in a straight line at most 5 tiles away,
     * nothing between may block the sight and the target itself must not be impassable.
     */
    private static function inSight(Level $level, int $x, int $y, int $tx, int $ty): bool
    {
        if ($x !== $tx && $y !== $ty) return false;
        if (abs($tx - $x) > 5 || abs($ty - $y) > 5 || ($tx === $x && $ty === $y)) return false;
        if (!$level->inBounds($tx, $ty) || $level->isImpassable($tx, $ty)) return false;
        $dx = $tx <=> $x;
        $dy = $ty <=> $y;
        for ($cx = $x + $dx, $cy = $y + $dy; $cx !== $tx || $cy !== $ty; $cx += $dx, $cy += $dy) {
            $i = $level->idx($cx, $cy);
            if (Fields::prop($level->bg[$i], 'blockLos') || Fields::prop($level->fg[$i], 'blockLos')) return false;
        }
        return true;
    }

    /**
     * PlayerCastSpell.
     * @param array $me       player row with 'character', 'name', 'x', 'y', 'depth' (character is changed)
     * @param ?array $target  [x, y] for spells with a target
     * @param array $monsters monster rows of the level keyed "x,y" (changed: hp, status; 'killed' results are returned)
     * @param array $effects  this game's potion and mushroom effects (for identify)
     * @return array{events: array, cast: bool, endsTurn: bool, hits: array}
     *         hits: [monster key, Combat result] of every monster that was damaged
     */
    public static function cast(array &$me, string $key, ?array $target, Level $level, array &$monsters, array $effects): array
    {
        $c = &$me['character'];
        $s = self::spell($key);
        $depth = (int)$me['depth'];
        $out = ['events' => [], 'cast' => false, 'endsTurn' => false, 'hits' => []];
        $say = function (string $msg, $arg = null, string $color = 'WHITE') use (&$out, $me, $depth) {
            if (is_array($arg) && isset($arg['atSelf'])) {
                $arg['at'] = [$me['x'], $me['y'], $depth, $arg['atSelf']];
                unset($arg['atSelf']);
            }
            $out['events'][] = [$msg, is_array($arg) ? Combat::args($arg) : $arg, $color];
        };

        if (!self::canCast($c, $key)) throw new GameError('Diesen Zauber beherrschst du nicht');
        if (!self::implemented($key)) throw new GameError('Dieser Zauber ist in der Web-Version noch nicht verfügbar');
        if ($c['mana'] < self::cost($c, $key)) {
            $say('MESSAGE_0194', null, 'BLUE');
            return $out;
        }
        if (self::castLimitReached($c, $key, $depth)) {
            $say('MESSAGE_0049', ['' => (string)abs($s['maxCast'])], 'RED');   // "Nur # Mal pro Ebene!"
            return $out;
        }

        $special = self::effect($me, $key, $target, $level, $monsters, $effects, $say, $out);
        if ($special < 0) return $out;                     // aborted: no target

        $out['cast'] = true;
        $c['mana'] -= self::cost($c, $key);
        if ($special > 0) {
            $c['spellsCast'] = ($c['spellsCast'] ?? 0) + 1;
            if ($s['maxCast'] ?? 0) $c['castCount']["$key:$depth"] = ($c['castCount']["$key:$depth"] ?? 0) + 1;
            if (($s['school'] ?? null) === 'FIRE' && (self::has($c, 'ELEMENTARMAGIE') || self::has($c, 'FEUERMAGIE'))) {
                $c['mana'] += rnd(1);                       // 1 mana back half of the time
            }
        }
        $c['mana'] = min($c['mana'], $c['maxMana']);
        $out['endsTurn'] = true;
        return $out;
    }

    /**
     * The spell's own code (the Select in PlayerCastSpell).
     * @return int -1 aborted (no mana spent), 0 failed, 1 success, 2 special success
     */
    private static function effect(array &$me, string $key, ?array $target, Level $level, array &$monsters, array $effects, callable $say, array &$out): int
    {
        $c = &$me['character'];
        $s = self::spell($key);
        $depth = (int)$me['depth'];
        $fx = fn(int $x, int $y) => ['fx' => [$x, $y, $depth, $s['icon'] ?? 0]];
        $named = fn(array $more = []) => ['s' => '@' . $s['hash'] . '_name'] + $more;

        // ---- enchantments on the caster: light, protection, strength, shield, ...
        if (self::isEnchantment($key)) {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                self::enchant($c, $key, $special, self::power($c, $key));
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            }
            return $special;
        }

        // ---- cure poison (white mages: all of it), true healing, refresh (a drink)
        if ($key === 'CURE_POISON' || $key === 'TRUE_HEALING' || $key === 'REFRESH') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                if ($key === 'CURE_POISON') {
                    $c['poison'] = self::hasSchool($c, 'WHITE') ? 0 : max(0, ($c['poison'] ?? 0) - $special * self::power($c, $key) * 2);
                } elseif ($key === 'TRUE_HEALING') {
                    $c['life'] = max($c['life'], $c['maxLife']);
                } else {
                    Inventory::drink($c, 60);
                }
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            }
            return $special;
        }

        // ---- inferno: a fireball in each open direction, exploding (3x3) at the first monster or wall
        if ($key === 'INFERNO') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            foreach ([[0, -1], [1, 0], [0, 1], [-1, 0]] as [$dx, $dy]) {
                if ($level->isImpassable($me['x'] + $dx, $me['y'] + $dy)) continue;
                for ($i = 1; $i <= 6; $i++) {
                    $x = $me['x'] + $i * $dx;
                    $y = $me['y'] + $i * $dy;
                    $hit = isset($monsters["$x,$y"]) && empty($monsters["$x,$y"]['dead']);
                    if (!$level->isImpassable($x, $y) && !$hit) continue;
                    $say('', Combat::args(['bolt' => [$me['x'], $me['y'], $x, $y, $depth, $s['icon'] ?? 0], 'area' => [$x, $y, $depth, $s['icon'] ?? 0, 1]]), 'CYAN');
                    for ($ox = -1; $ox <= 1; $ox++) for ($oy = -1; $oy <= 1; $oy++) {
                        self::damageTile($me, $level, $monsters, $x + $ox, $y + $oy, self::boltDamage($c, $key, $special), 'FIRE', true, $out);
                    }
                    break;
                }
            }
            return $special;
        }

        // ---- healing
        if ($key === 'HEAL' || $key === 'EASE_PAIN') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $gain = rnd(3) + $special * self::power($c, $key) * ($key === 'HEAL' ? 2 : 3);
                $before = $c['life'];
                if ($c['life'] < $c['maxLife']) $c['life'] = min($c['maxLife'], $c['life'] + $gain);
                $say('#s: +#x', $named($fx($me['x'], $me['y']) + ['x' => (string)($c['life'] - $before)]), 'GREEN');
            }
            return $special;
        }

        // ---- show traps: every trap in a circle that grows with the spell power is found
        if ($key === 'SHOW_TRAPS') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $found = 0;
                foreach (self::circle(12 + $special * self::power($c, $key) * 12) as [$dx, $dy]) {
                    $x = $me['x'] + $dx;
                    $y = $me['y'] + $dy;
                    if (!$level->inBounds($x, $y)) continue;
                    $i = $level->idx($x, $y);
                    if (Traps::isTrap($level->fg[$i]) && $level->stat2[$i] > -1 && $level->stat2[$i] < 80) {
                        $level->stat2[$i] = -1;
                        $found++;
                    }
                }
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            }
            return $special;
        }

        // ---- identify: potions and mushrooms in the backpack
        if ($key === 'IDENTIFY') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
                foreach ($c['inventory'] ?? [] as $item) {
                    $type = Items::get($item['id'])['type'];
                    if (($type !== 'POTION' && $type !== 'MUSHROOM') || in_array($item['id'], $c['known'] ?? [], true)) continue;
                    Inventory::identify($c, $item['id']);
                    $what = Items::spellName($effects[$item['id']] ?? null) ?? 'MESSAGE_0553';
                    $say('#s: +' . Items::get($item['id'])['hash'] . '+ (+' . $what . '+)', $named(), 'PURPLE');
                }
            }
            return $special;
        }

        // ---- area: every tile up to 5 steps away
        if (isset(self::AREA[$key])) {
            [$type] = self::AREA[$key];
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named(['area' => [$me['x'], $me['y'], $depth, $s['icon'] ?? 0]]), 'CYAN');
            $power = $special * self::power($c, $key);
            $min = $power * match ($s['minDamage'] ?? 0) { 2 => 2, 3 => 3, default => 1 };
            $max = $power * match ($s['maxDamage'] ?? 0) { 2 => 3, 3 => 4, default => 2 };
            for ($x = max(0, $me['x'] - 5); $x <= min($level->size, $me['x'] + 5); $x++) {
                for ($y = max(0, $me['y'] - 5); $y <= min($level->size, $me['y'] + 5); $y++) {
                    self::damageTile($me, $level, $monsters, $x, $y, $min + rnd($max - $min), $type, true, $out);
                }
            }
            return $special;
        }

        // ---- everything else needs a target
        if (!$target) throw new GameError('Ziel fehlt');
        [$tx, $ty] = [(int)$target[0], (int)$target[1]];

        // meteor: any tile up to 5 steps away; 2/3 physical and 1/3 fire damage on it and the 8 around it
        if ($key === 'METEOR') {
            if (abs($tx - $me['x']) > 5 || abs($ty - $me['y']) > 5 || !$level->inBounds($tx, $ty)) return -1;
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $damage = self::boltDamage($c, $key, $special);
                $fire = intdiv($damage, 3);
                $say('#s', $named(['area' => [$tx, $ty, $depth, $s['icon'] ?? 0, 1]]), 'CYAN');
                for ($ox = -1; $ox <= 1; $ox++) for ($oy = -1; $oy <= 1; $oy++) {
                    self::damageTile($me, $level, $monsters, $tx + $ox, $ty + $oy, $damage - $fire, 'NORMAL', true, $out);
                    if ($fire) self::damageTile($me, $level, $monsters, $tx + $ox, $ty + $oy, $fire, 'FIRE', true, $out);
                }
            }
            return $special;
        }

        if (!self::inSight($level, $me['x'], $me['y'], $tx, $ty)) {
            $say('MESSAGE_0233', null, 'BLUE');
            return -1;
        }
        $mon = $monsters["$tx,$ty"] ?? null;
        $visible = $mon && (!Monsters::hasTrait(Monsters::get($mon['kind']), 'INVISIBLE') || self::enchantment($c, 'VIEW_INVISIBLE')
            || self::has($c, 'MONSTER_SPUEREN'));

        if (isset(self::BOLT[$key])) {
            $type = self::BOLT[$key];
            if ($type === 'MAGIC' && !$visible) {               // SELECT_MONSTER_DIRECT
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named(['bolt' => [$me['x'], $me['y'], $tx, $ty, $depth, $s['icon'] ?? 0]]), 'CYAN');
                self::damageTile($me, $level, $monsters, $tx, $ty, self::boltDamage($c, $key, $special), $type, true, $out);
            }
            return $special;
        }

        // fireball: one damage roll on the target and the 8 tiles around it
        if ($key === 'FIREBALL') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $damage = self::boltDamage($c, $key, $special);
                $say('#s', $named(['bolt' => [$me['x'], $me['y'], $tx, $ty, $depth, $s['icon'] ?? 0], 'area' => [$tx, $ty, $depth, $s['icon'] ?? 0, 1]]), 'CYAN');
                for ($ox = -1; $ox <= 1; $ox++) for ($oy = -1; $oy <= 1; $oy++) {
                    self::damageTile($me, $level, $monsters, $tx + $ox, $ty + $oy, $damage, 'FIRE', true, $out);
                }
            }
            return $special;
        }

        // flame burst: flames on the 5 tiles in the target's direction, up to the first wall
        if ($key === 'FLAMEBURST') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                [$dx, $dy] = [$tx <=> $me['x'], $ty <=> $me['y']];
                $end = 0;
                while ($end < 5 && !$level->isImpassable($me['x'] + ($end + 1) * $dx, $me['y'] + ($end + 1) * $dy)) $end++;
                $say('#s', $named(['bolt' => [$me['x'], $me['y'], $me['x'] + $end * $dx, $me['y'] + $end * $dy, $depth, $s['icon'] ?? 0]]), 'CYAN');
                for ($i = 1; $i <= $end; $i++) {
                    self::damageTile($me, $level, $monsters, $me['x'] + $i * $dx, $me['y'] + $i * $dy, self::boltDamage($c, $key, $special), 'FIRE', true, $out);
                }
            }
            return $special;
        }

        // drain life: magic damage (at most what the monster has left) heals the caster; not on undead, constructs, ghosts
        if ($key === 'DRAIN_LIFE') {
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $p = $special * self::power($c, $key);
                $damage = rnd($p) + $p;
                $def = Monsters::get($mon['kind']);
                $say('#s', $named(['bolt' => [$tx, $ty, $me['x'], $me['y'], $depth, $s['icon'] ?? 0]]), 'CYAN');
                if (!Monsters::hasType($def, 'UNDEAD') && !Monsters::hasType($def, 'CONSTRUCT') && !Monsters::hasType($def, 'GHOST')) {
                    if (!Combat::resistsMagic($mon)) {
                        $damage = min($damage, $mon['hp']);
                        self::hitMonster($me, $monsters, "$tx,$ty", $damage, 'MAGIC', $out);
                        $c['life'] = min($c['maxLife'], $c['life'] + $damage);
                    } else {
                        $say('MESSAGE_0735', null, 'BLUE');
                    }
                }
            }
            return $special;
        }

        // cosmic blast: fire, cold and lightning, half a damage roll each
        if ($key === 'COSMIC_BLAST') {
            if (!$visible) {
                $say('MESSAGE_1049', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named(['bolt' => [$me['x'], $me['y'], $tx, $ty, $depth, $s['icon'] ?? 0]]), 'CYAN');
                if (!self::resisted($mon, $say)) {
                    foreach (['FIRE', 'ICE', 'LIGHTNING'] as $type) {
                        if (!empty($monsters["$tx,$ty"]['dead'])) break;
                        self::hitMonster($me, $monsters, "$tx,$ty", intdiv(self::boltDamage($c, $key, $special), 2), $type, $out);
                    }
                }
            }
            return $special;
        }

        // dehydration: true damage to anything that is not dry, and water turns into land
        if ($key === 'DEHYDRATION') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $p = $special * self::power($c, $key);
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                if ($mon) {
                    if (Monsters::hasTrait(Monsters::get($mon['kind']), 'DRY')) $say('MESSAGE_0268', null, 'BLUE');
                    elseif (!self::resisted($mon, $say)) self::hitMonster($me, $monsters, "$tx,$ty", rnd($p) + $p * 2, 'TRUE', $out);
                }
                $i = $level->idx($tx, $ty);
                $bg = $level->bg[$i];
                if (in_array($bg, [F('WATER'), F('WATERMONSTER'), F('PARTIALLY_WATER')], true)) $level->clearTile($tx, $ty);
                elseif ($bg === F('WATER_SKELETON')) $level->setTile($tx, $ty, $level->floorType, F('SKELETON'), $level->stat1[$i]);
                elseif ($bg === F('WATER_CHEST')) $level->setTile($tx, $ty, $level->floorType, F('CHEST'), $level->stat1[$i]);
                elseif ($bg === F('WATER_GREEN_CHEST')) $level->setTile($tx, $ty, $level->floorType, F('GREENCHEST1'), $level->stat1[$i]);
                elseif ($bg === F('WATER_GOLD')) $level->setTile($tx, $ty, $level->floorType, F('GOLD'));
                if ($level->fg[$i] === F('TRICKLE')) $level->clearTile($tx, $ty);
            }
            return $special;
        }

        if ($key === 'VORTEX') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                if ($mon && !self::resisted($mon, $say)) self::hitMonster($me, $monsters, "$tx,$ty", self::boltDamage($c, $key, $special), 'MAGIC', $out);
            }
            return $special;
        }

        $i = $level->idx($tx, $ty);
        if ($key === 'DESTROY_TRAP') {
            if (!Traps::isTrap($level->fg[$i]) || $level->stat2[$i] >= 0) return -1;   // no known trap there: nothing happens
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $level->clearTile($tx, $ty);
                $say('MESSAGE_0953', Combat::args($fx($tx, $ty)), 'BLUE');
            }
            return $special;
        }
        if ($key === 'DESTROY_RUNE') {
            if (!in_array($level->fg[$i], [F('RUNE1'), F('RUNE2'), F('RUNE3')], true)) {
                $say('MESSAGE_0882', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $level->clearTile($tx, $ty);
                $say('MESSAGE_0881', Combat::args($fx($tx, $ty)), 'BLUE');
            }
            return $special;
        }
        return -1;
    }

    /** CheckMonsterMagicResist with its message */
    private static function resisted(array $mon, callable $say): bool
    {
        if (!Combat::resistsMagic($mon)) return false;
        $say('MESSAGE_0312', null, 'BLUE');
        return true;
    }

    private static function hitMonster(array &$me, array &$monsters, string $k, int $amount, string $type, array &$out): void
    {
        $r = Combat::damageMonster($me['character'], $me['name'], $monsters[$k], $amount, $type, (int)$me['depth']);
        foreach ($r['events'] as $e) $out['events'][] = $e;
        if ($r['killed']) $monsters[$k]['dead'] = true;
        $out['hits'][] = [$k, $r];
    }

    /**
     * DamageTile: hurts the monster on the tile (unless it resists the magic) and burns, freezes
     * or blows away what the damage destroys.
     */
    private static function damageTile(array &$me, Level $level, array &$monsters, int $x, int $y, int $amount, string $type, bool $magic, array &$out): void
    {
        if (!$level->inBounds($x, $y)) return;
        if ($type === 'ANY') $type = ['FIRE', 'ICE', 'LIGHTNING', 'MAGIC', 'POISON'][rnd(4)];
        $k = "$x,$y";
        if (isset($monsters[$k]) && empty($monsters[$k]['dead'])) {
            $say = function (string $msg, $arg = null, string $color = 'WHITE') use (&$out) { $out['events'][] = [$msg, $arg, $color]; };
            if (!$magic || !self::resisted($monsters[$k], $say)) self::hitMonster($me, $monsters, $k, $amount, $type, $out);
        }
        if ($amount <= 3) return;
        $i = $level->idx($x, $y);
        $tile = $level->fg[$i] ?: $level->bg[$i];
        if ($type === 'FIRE' && Fields::prop($tile, 'destroyedByFire')) {
            if ($tile === F('FROZEN_WATER')) $level->bg[$i] = F('WATER');
            elseif ($level->fg[$i]) $level->clearTile($x, $y);
        } elseif (($type === 'ICE' || $type === 'WATER') && Fields::prop($tile, 'destroyedByCold') && $level->fg[$i]) {
            $level->clearTile($x, $y);
        } elseif (($type === 'AIR' || $type === 'FLY') && Fields::prop($tile, 'destroyedByAir') && $level->fg[$i]) {
            $level->clearTile($x, $y);
        }
    }

    /**
     * neighbour() + NeighbourRoundUp: the $count nearest tiles (the caster's own first),
     * rounded up so that a ring of equal distance is never cut.
     * @return array [dx, dy] offsets
     */
    private static function circle(int $count): array
    {
        static $list = null;
        if ($list === null) {
            $list = [];
            for ($dx = -10; $dx <= 10; $dx++) for ($dy = -10; $dy <= 10; $dy++) $list[] = [$dx, $dy];
            usort($list, fn($a, $b) => ($a[0] ** 2 + $a[1] ** 2) <=> ($b[0] ** 2 + $b[1] ** 2));
        }
        $n = min($count, count($list) - 1);
        $r2 = $list[$n][0] ** 2 + $list[$n][1] ** 2;
        return array_values(array_filter($list, fn($o) => $o[0] ** 2 + $o[1] ** 2 <= $r2));
    }
}
