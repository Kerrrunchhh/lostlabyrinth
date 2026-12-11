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
// pick_inventory.pbi (SacrificeItem: reagents).
// Not yet ported: spell weaving, scroll lore and free magic, global cast limits,
// the magelord bonus of other players, item spell power bonuses, meta magic and most schools.
// Bard songs: magic.pbi (stop_songs), their effects in attributes.pbi, combat.pbi, traps.pbi and after_turn.pbi.

require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/errors.php';
require_once __DIR__ . '/items.php';
require_once __DIR__ . '/combat.php';
require_once __DIR__ . '/creatures.php';
require_once __DIR__ . '/traps.php';
require_once __DIR__ . '/rooms.php';
require_once __DIR__ . '/merchants.php';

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

    /**
     * The picture a bolt flies with (animate_projectile in attackspell and check_spells.pbi): column and row in
     * projektile.png - spark 1, firebolt 131, fireball 13, dragonfire 3, frostbolt 4, poison bolt 10, arcane bolt
     * and blind 2, lightning 6. Other bolts fly with their spell icon.
     */
    public const PROJECTILE = [
        'SPARK' => [0, 6], 'FIREBOLT' => [1, 6], 'FIREBALL' => [2, 6], 'DRAGONFIRE' => [3, 6], 'FROSTBOLT' => [1, 4],
        'POISON_BOLT' => [2, 4], 'ARCANE_BOLT' => [3, 4], 'BLIND' => [3, 4], 'LIGHTNING_BOLT' => [1, 8],
        'SLEEP_POWDER' => [4, 6],                     // animate_projectile(134): (134 - 100) mod 5, div 5
    ];

    /**
     * Spells with an animation of their own on the target tile instead of the rising icon: the heal rings
     * (animationen.png row 1, #SPELL_HEAL and the spells on others in check_spells.pbi), the dark pull of drain
     * life (sog), the whirlwind (the tornado of the bottom row)
     */
    private const ANIM = [
        'HEAL' => 'heal', 'EASE_PAIN' => 'heal', 'TRUE_HEALING' => 'heal', 'HEAL_OTHERS' => 'heal', 'HEAL_CREATURE' => 'heal', 'CURE_CREATURE_POISON' => 'heal',
        'REMOVE_OTHERS_POISON' => 'heal', 'BREAK_OTHERS_CURSES' => 'heal', 'DRAIN_LIFE' => 'drain', 'WHIRLWIND' => 'whirlwind', 'NIGHTMARE' => 'drain', 'SWARM' => 'stars6',
        'TOAD' => 'toad', 'STONE_TO_FLESH' => 'stars5', 'CREATE_BROOMSTICK' => 'stars6', 'DEAD_MANS_GOLD' => 'skull',
    ];

    /** attack_area: damage on every tile around the caster (whole level: true) => [damage type, whole level] */
    private const AREA = [
        'EARTHQUAKE' => ['GROUND', false], 'SEA_OF_FLAMES' => ['FIRE', false], 'STARFIRE' => ['FIRE', false],
        'TIDAL_WAVE' => ['WATER', false], 'PRISMATIC_SPRAY' => ['ANY', false], 'CALL_WINDS' => ['FLY', false],
        'ARMAGEDDON' => ['FIRE', true], 'PESTILENCE' => ['POISON', true],
    ];

    /** Protection spells: resistance 20 + 5 per spell power (at most 100), lasting duration x power (x special) */
    private const PROTECTION = ['FIRESHIELD', 'ICESHIELD', 'POISON_PROTECTION', 'PROTECTION_LIGHTNING', 'WARD_AGAINST_MAGIC'];

    /** Strengthening spells: bonus 3 + power / 4 (strength, luck, spell power) */
    private const BOOST = ['EARTHEN_STRENGTH', 'LUCK_SPELL', 'MIGHT', 'CONCENTRATION'];

    /**
     * Enchantments that are on or off (power 1), lasting duration x power x special: armour piercing blows,
     * no teleporting, always hit, no physical damage, haste (more dodging, a second blow)
     */
    private const FLAG = ['BREAKER', 'TELEPORT_SHIELD', 'TRUE_STRIKE', 'INVULNERABILITY', 'HASTE', 'SOUL_OF_FIRE', 'WINDMASTER',
        'REINCARNATION', 'REGENERATION', 'LIFEBOND', 'SELF_HYPNOSIS', 'TRUE_LIGHT', 'SENSE_TRAPS', 'INVISIBILITY'];

    /**
     * Spells that show the automap of the level (DisplayAutomap mode): 3 star sight (everything, with
     * monsters and items), 4 sense earth (the walls), 5 find nexus, 6 find sanctum (the walls and that tile)
     */
    private const MAP = ['STARSIGHT' => 3, 'SENSE_EARTH' => 4, 'FIND_NEXUS' => 5, 'FIND_SANCTUM' => 6];

    /** SacrificeItem: the reagent of this cast, [slot, item, value] (set by cast, used by the effect) */
    private static ?array $sacrifice = null;

    /**
     * The other players of the game, for the spells on them (heal others, resurrection): id => [id, name, depth,
     * x, y, character]. Set by the caller before cast(); the spells change the characters in here.
     */
    public static array $players = [];

    /** "x,y" => true for the tiles of the level with an item on the floor (telekinesis: #SELECT_COLLECTABLE); set by the caller */
    public static array $floorItems = [];

    /** Warlock spells that conjure an item for spell duration x power x special turns, equipped at once */
    private const CONJURE = [
        'ELDRITCH_SWORD' => 'ELDRITCH_SWORD', 'ELDRITCH_HAMMER' => 'ELDRITCH_HAMMER', 'ELDRITCH_SPEAR' => 'ELDRITCH_SPEAR',
        'ELDRITCH_AXE' => 'ELDRITCH_AXE', 'ELDRITCH_DAGGER' => 'ELDRITCH_DAGGER', 'ELDRITCH_STAFF' => 'ELDRITCH_STAFF',
        'ELDRITCH_HALBERD' => 'ELDRITCH_HALBERD', 'ELDRITCH_RAPIER' => 'ELDRITCH_RAPIER', 'ELDRITCH_SHIELD' => 'REGENBOGENSCHILD',
        'MAGICAL_ARMOR' => 'ZAUBERRUESTUNG1', 'MAGIC_BOW' => 'ZAUBERBOGEN', 'MAGIC_ARROWS' => 'KOECHER',
    ];

    /** Enchantments whose bonus is the spell power itself (perception, melee damage, see invisible, critical hits) */
    private const PLAIN = ['WITCH_SIGHT', 'POWER_STRIKE', 'VIEW_INVISIBLE', '1000_BLADES', 'WARD_AGAINST_MISSILES', 'PROTECTION_PETRIFY', 'FLY',
        'ENHANCE_CREATURE_1', 'ENHANCE_CREATURE_2', 'ENHANCE_CREATURE_3', 'ENHANCE_CREATURE_4'];

    /** Auras: 1 + power / 4 damage of their element to every monster that strikes the caster in melee */
    private const AURA = ['FIREAURA' => 'FIRE', 'BREATH_OF_WINTER' => 'ICE'];

    /** banish_monster: the monster type each banish spell kills, and the message for a wrong target */
    private const BANISH = [
        'BANISH_ANIMALS' => ['ANIMAL', 'MESSAGE_0189'], 'BANISH_UNDEAD' => ['UNDEAD', 'MESSAGE_0190'],
        'BANISH_GHOSTS' => ['GHOST', 'MESSAGE_0602'], 'DESTROY_PLANT' => ['PLANT', 'MESSAGE_0601'],
        'DESTROY_GOLEM' => ['CONSTRUCT', 'MESSAGE_1049'], 'BANISH_WATERMONSTER' => ['WATER', 'MESSAGE_1049'],
        'WORD_OF_DEATH' => ['HUMAN', 'MESSAGE_0887'],
    ];

    /**
     * Bard songs (check_spells.pbi): always succeed, cost nothing, play endlessly and silence the song before.
     * Power 1 (song of travels 2: one more step).
     */
    private const SONGS = ['SONG_OF_TRAVELS', 'SONG_OF_BATTLES', 'SONG_OF_HOPE', 'GHOSTDANCE', 'SONG_OF_DEATH', 'SONG_OF_MAGIC',
        'SONG_OF_PROTECTION', 'SONG_OF_LONELINESS', 'SONG_OF_WEALTH', 'LULLABY_OF_SLEEP', 'SONG_OF_LIFE', 'HYMN_OF_DEATH'];

    /** Chaos: a free cast of another spell with this power (instead of the caster's) */
    private static ?int $forced = null;

    /**
     * item_spell: the spell comes from a scroll with this power (negative: reagents still needed);
     * no mana, no spell knowledge, always a plain success, enchantments from source -1
     */
    private static int $itemSpell = 0;

    /** Spells without a target */
    private const SELF = ['HEAL', 'EASE_PAIN', 'SHOW_TRAPS', 'IDENTIFY', 'SHIELD', 'WHITE_PROTECTION', 'CURE_POISON', 'HEAL_DISEASE',
        'TRUE_HEALING', 'REFRESH', 'INFERNO', 'BANISH_FIRE', 'MAGIC_APPLE', 'CHAOS',
        'ELDRITCH_SWORD', 'ELDRITCH_HAMMER', 'ELDRITCH_SPEAR', 'ELDRITCH_AXE', 'ELDRITCH_DAGGER', 'ELDRITCH_STAFF',
        'ELDRITCH_HALBERD', 'ELDRITCH_RAPIER', 'ELDRITCH_SHIELD', 'MAGICAL_ARMOR', 'MAGIC_BOW', 'MAGIC_ARROWS', 'REMOVE_TRAPS',
        'ENERGY_OF_STONES', 'SWORD_TO_PLOUGHSHARE', 'TRANSMIGRATION', 'CHEAT_DEATH', 'BREAK_CURSE', 'RESURRECTION',
        'DARK_MANA', 'CALM', 'STARSIGHT', 'SENSE_EARTH', 'FIND_NEXUS', 'FIND_SANCTUM', 'VANISH', 'STAR_MONEY', 'RAIN', 'AURORA',
        'EXORCISM', 'MIDAS_TOUCH', 'CALL_OF_THE_SIREN', 'FIRST_AID', 'LEYLINES', 'BATSHAPE_VAMPIRE', 'REMOVE_RUNES',
        'FEATHERFALL', 'CREATE_BROOMSTICK'];

    /** Spells that are skills (ActivateSkill): first aid, contact to the leylines, the vampire's bat */
    public const SKILL_SPELLS = ['FIRST_AID' => 'HEILKUNDE', 'LEYLINES' => 'LEYKONTAKT', 'BATSHAPE_VAMPIRE' => 'VAMPIRISM'];

    /** Spells with a target tile and what may be targeted (monster: a visible monster, free: any tile, no straight line) */
    private const TARGET = ['DESTROY_TRAP' => 'tile', 'VORTEX' => 'tile', 'DESTROY_RUNE' => 'tile', 'FIREBALL' => 'tile',
        'FLAMEBURST' => 'tile', 'DEHYDRATION' => 'tile', 'DRAIN_LIFE' => 'monster', 'COSMIC_BLAST' => 'monster', 'METEOR' => 'free',
        'SLEEP' => 'monster', 'BLIND' => 'monster', 'FEAR' => 'monster', 'DEAD_MANS_GOLD' => 'tile', 'PORTAL' => 'tile',
        'FUTURESIGHT' => 'free', 'BANISH_ANIMALS' => 'monster', 'BANISH_UNDEAD' => 'monster', 'BANISH_GHOSTS' => 'monster',
        'DESTROY_PLANT' => 'monster', 'DESTROY_GOLEM' => 'monster', 'BANISH_WATERMONSTER' => 'monster',
        'MENTAL_BOLT' => 'monster', 'BALANCE' => 'monster', 'DIMENSIONAL_SWAP' => 'monster', 'TELEPORT' => 'free',
        'PETRIFY' => 'monster', 'VACUUM' => 'monster', 'ETERNAL_WINTER' => 'monster', 'BLOW_AWAY' => 'monster',
        'DISINTEGRATION' => 'wall', 'DISINTEGRATION_FIELD' => 'wall', 'BREAK_BOWLDER' => 'wall', 'HURRICANE' => 'free',
        'NEXUS' => 'tile', 'GENOCIDE' => 'monster',
        'SLEEP_POWDER' => 'monster', 'NIGHTMARE' => 'monster', 'SWARM' => 'monster', 'TOAD' => 'monster',
        'TELEKINESIS' => 'tile', 'STONE_TO_FLESH' => 'player',
        'HEAL_OTHERS' => 'player', 'REMOVE_OTHERS_POISON' => 'player', 'BREAK_OTHERS_CURSES' => 'player',
        'HEAL_CREATURE' => 'player', 'CURE_CREATURE_POISON' => 'player', 'DOPPELGANGER' => 'tile',
        'WORD_OF_DEATH' => 'monster', 'WITHER' => 'monster', 'CLOUD_OF_DEATH' => 'tile', 'NEUTRALIZE_POISON' => 'tile',
        'POISON_BOLT' => 'monster', 'STEAL_WATER' => 'monster', 'OPEN' => 'wall',
        'FREEZE_WATER' => 'tile', 'LAVA_TO_ROCK' => 'tile', 'DIG_TREASURE' => 'tile', 'CHARM' => 'monster', 'TALK_TO_ANIMALS' => 'monster',
        'SUMMON_HOMUNKULUS' => 'tile', 'SUMMON_BIRD' => 'tile', 'SUMMON_SKELETT' => 'tile', 'SUMMON_TODESRITTER' => 'tile',
        'SUMMON_STARFAERIE' => 'tile', 'SUMMON_TIGER' => 'tile', 'SUMMON_MUMMY' => 'tile', 'SUMMON_GOLEM' => 'tile',
        'SUMMON_SATYR' => 'tile', 'FIREELEMENTAL' => 'tile', 'WATERELEMENTAL' => 'tile', 'SUMMON_DEMON' => 'tile',
        'SUMMON_ANGEL' => 'tile', 'SUMMON_DRAGON' => 'tile', 'SUMMON_ELDER_FAY' => 'tile', 'SUMMON_DJINNI' => 'tile'];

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
        return isset(self::BOLT[$key]) || isset(self::AREA[$key]) || in_array($key, self::SONGS, true) || in_array($key, self::SELF, true) || isset(self::TARGET[$key])
            || self::isEnchantment($key);
    }

    /**
     * What the browser has to ask for: null (nothing), 'monster' or 'tile' (a target in a straight line),
     * 'wall' (the same, but walls may be the target), 'free' (any tile up to 5 steps away)
     */
    public static function targetKind(string $key): ?string
    {
        if (isset(self::BOLT[$key])) return self::BOLT[$key] === 'MAGIC' ? 'monster' : 'tile';
        return self::TARGET[$key] ?? null;
    }

    private static function has(array $c, string $skill): bool
    {
        return Combat::has($c, $skill);
    }

    /** The reagent a spell needs: [item type or null for any, minimum value], or null */
    public static function reagent(string $key): ?array
    {
        if ($key === 'MIDAS_TOUCH') return [null, 0];      // vergolden: any item of the backpack turns into gold
        $r = self::spell($key)['reagent'] ?? null;
        if ($r === null) return null;
        return [$r === 'PB_Any' ? null : $r, self::spell($key)['minValue'] ?? 0];
    }

    /**
     * SacrificeItem: is the item in this slot a valid reagent? The money bag pays with gold.
     * @return ?string null if fine, else the message key why not
     */
    public static function reagentProblem(array $me, string $key, ?int $slot, array $effects): ?string
    {
        [$type, $min] = self::reagent($key);
        $c = $me['character'];
        $item = $slot === null ? null : ($c['inventory'][$slot] ?? null);
        if (!$item) return match ($type) { 'WEAPON' => 'MESSAGE_0954', 'EMERALD' => 'MESSAGE_0604', default => 'MESSAGE_0595' };
        $p = Items::get($item['id']);
        $itemType = $p['type'] === 'BOW' ? 'WEAPON' : $p['type'];
        if ($type !== null && $itemType !== $type) return $type === 'WEAPON' ? 'MESSAGE_0955' : 'MESSAGE_0605';
        if (($item['duration'] ?? 0) > 0) return 'MESSAGE_1049';
        if ($key === 'MIDAS_TOUCH') return $p['key'] === 'BEUTEL' ? 'MESSAGE_1049' : null;   // can't midas the purse
        if ($p['key'] === 'BEUTEL' && $type === null && $me['gold'] >= $min) return null;
        $known = in_array($item['id'], $c['known'] ?? [], true) || $p['type'] !== 'POTION';
        if (Merchants::value($item, $known, $effects) < $min) return 'MESSAGE_0596';
        return null;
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
        if (isset(self::SKILL_SPELLS[$key])) return self::has($c, self::SKILL_SPELLS[$key]);
        if ($s && isset($c['learned'][$key])) return true;     // learned through scroll lore or free magic (#L_MASQ)
        if (!$s || $s['level'] > $c['circle']) return false;
        if ((($s['summoning'] ?? 0) || ($s['school'] ?? null) === 'SUMMON') && self::has($c, 'BESCHWOERER')) return true;
        return self::hasSchool($c, $s['school'] ?? null);
    }

    // ---- numbers -------------------------------------------------------------------------------

    /**
     * SelectFreeMagic: the spells of this circle one could learn with free magic (any school but the
     * bard songs and the special spells, not yet castable)
     */
    public static function freeMagicChoices(array $c, int $circle): array
    {
        $out = [];
        foreach (self::all() as $key => $s) {
            $school = $s['school'] ?? null;
            if ($s['level'] !== $circle || $school === null || $school === 'BARD' || self::canCast($c, $key)) continue;
            $out[] = $key;
        }
        return $out;
    }

    /** The next circle waiting for a free magic choice and its spells; circles without any are dropped */
    public static function freeMagicNext(array &$c): ?array
    {
        while ($c['freeMagic'] ?? []) {
            $choices = self::freeMagicChoices($c, $c['freeMagic'][0]);
            if ($choices) return ['circle' => $c['freeMagic'][0], 'choices' => $choices];
            array_shift($c['freeMagic']);
        }
        unset($c['freeMagic']);
        return null;
    }

    /** Learn the chosen free magic spell (#L_FREE) */
    public static function learnFreeMagic(array &$c, string $key): void
    {
        $next = self::freeMagicNext($c);
        if (!$next || !in_array($key, $next['choices'], true)) throw new GameError('Diesen Zauber kannst du jetzt nicht wählen');
        $c['learned'][$key] = 'FREE';
        array_shift($c['freeMagic']);
        self::freeMagicNext($c);
    }

    /**
     * Scroll lore (ActivateItem, secondary use of a scroll): learn its spell (#L_SCROLL) if its circle is
     * reached and no other spell of that circle was learned from a scroll. The scroll is used up; no turn.
     * @return string message key: MESSAGE_0483 learned, MESSAGE_0482 not
     */
    public static function learnScrollSpell(array &$c, array $scroll): ?string
    {
        if (!self::has($c, 'SCROLLORE')) return null;
        if (self::has($c, 'ILLITERATE')) return 'MESSAGE_0015';
        $key = Items::scrollKey($scroll);
        if ($key === null) return null;
        $level = self::spell($key)['level'];
        if ($level > $c['circle'] || self::canCast($c, $key)) return null;
        foreach ($c['learned'] ?? [] as $k => $how) {
            if ($how === 'SCROLL' && self::spell($k)['level'] === $level) return 'MESSAGE_0482';
        }
        $c['learned'][$key] = 'SCROLL';
        return 'MESSAGE_0483';
    }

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
        if (Character::drunk($c)) $chance -= self::has($c, 'DRUNKEN_MASTER') ? 20 : 50;   // PlayerGetCastChance: drunk
        return max(0, $chance);
    }

    /** GetSpellCost (no syphon or weaving yet) */
    public static function cost(array $c, string $key): int
    {
        $s = self::spell($key);
        $cost = $s['cost'];
        if (self::has($c, 'ALTE_MAGIE') && $cost > 1) $cost--;
        if (self::has($c, 'BESCHWOERER') && ($s['summoning'] ?? 0) > 0) $cost = intdiv($cost + 1, 2);
        // spell weaving: every step above 1 costs one mana more (weavable spells only)
        if (($s['weavable'] ?? 0) && self::has($c, 'ZAUBERWEBEN')) $cost += self::weaving($c) - 1;
        return $cost;
    }

    /**
     * PlayerGetSpellWeaving: 1..9, chosen by who knows spell weaving (always 1 for item spells and
     * without the skill); it multiplies duration, damage and area of most spells
     */
    public static function weaving(array $c): int
    {
        if (self::$itemSpell !== 0 || !self::has($c, 'ZAUBERWEBEN')) return 1;
        return max(1, min(9, (int)($c['spellweaving'] ?? 1)));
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
        if (self::$itemSpell) return abs(self::$itemSpell);
        if (self::$forced !== null) return self::$forced;
        if (Curses::has($c, 'DER_HEKATE')) return 1;                   // the curse of Hekate
        $power = $c['power'] + Inventory::bonus($c, 'power') + self::enchantment($c, 'MIGHT') + self::enchantment($c, 'BLESSINGS_OF_THE_STARS')
            - Character::daylight($c);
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
        // worn items keep their spells up for as long as they are worn (PlayerEquipItem: new_active_spell #ENDLESS)
        return Inventory::itemSpells($c)[$key] ?? 0;
    }

    /** Spell => [#ENCHANT_* bit of the weapon, power]: fire aura, frost aura, vampiric aura, true strike */
    public const WEAPON_SPELLS = ['FIREAURA' => [1 << 9, 2], 'BREATH_OF_WINTER' => [1 << 1, 2], 'VAMPIRIC_AURA' => [1 << 8, 1],
        'TRUE_STRIKE' => [1 << 10, 1]];

    /** The weapon's enchantments as endless entries, for the effect list (not stored) */
    public static function weaponSpellList(array $c): array
    {
        $out = [];
        foreach (Inventory::itemSpells($c) as $key => $power) {
            foreach ($c['enchantments'] ?? [] as $e) if ($e['spell'] === $key) continue 2;
            $out[] = ['spell' => $key, 'power' => $power, 'duration' => self::ENDLESS, 'source' => -2];
        }
        return $out;
    }

    /** Sees invisible monsters: see invisible, the dance of ghosts or sensing monsters */
    public static function seesInvisible(array $c): bool
    {
        return self::enchantment($c, 'VIEW_INVISIBLE') || self::enchantment($c, 'GHOSTDANCE') || self::has($c, 'MONSTER_SPUEREN');
    }

    /** The song that plays (stop_songs removes it when another one starts), null if none */
    public static function song(array $c): ?string
    {
        foreach ($c['enchantments'] ?? [] as $e) if (in_array($e['spell'], self::SONGS, true)) return $e['spell'];
        return null;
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
        if (Curses::has($c, 'DER_TANIS')) $f /= 2;                    // the curse of Tanis
        return $f;
    }

    /**
     * new_active_spell: the same spell again only renews the duration; only one light spell
     * and one shape at a time.
     */
    public static function addEnchantment(array &$c, string $key, int $power, int $duration, int $source = 0): void
    {
        if ($source === 0 && self::$itemSpell > 0) $source = -1;   // item spells act differently for extend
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
            if (str_starts_with($key ?? '', 'ENHANCE_CREATURE_') && str_starts_with($e['spell'], 'ENHANCE_CREATURE_')) continue;   // one at a time
            if (($s['shapechanging'] ?? 0) && ($other['shapechanging'] ?? 0)) {
                $c['enchantments'] = $list;
                self::shapeLife($c, $e['spell'], false);           // DeleteEnchantment: back to the own life first
                continue;
            }
            $list[] = $e;
        }
        if ($key !== null) $list[] = ['spell' => $key, 'power' => $power, 'duration' => $duration, 'source' => $source];
        $c['enchantments'] = $list;
        if ($key !== null) self::shapeLife($c, $key, true);
    }

    /**
     * TerminateEnchantment: end the enchantments the filter picks (fn(array $e): bool); a shape gives the
     * life back as when it runs out.
     */
    public static function terminate(array &$c, callable $which): void
    {
        $ended = [];
        $c['enchantments'] = array_values(array_filter($c['enchantments'] ?? [], function ($e) use ($which, &$ended) {
            if (!$which($e)) return true;
            $ended[] = $e['spell'];
            return false;
        }));
        foreach ($ended as $key) self::shapeLife($c, $key, false);
    }

    /** Invisible, and not disrupted this turn (PlayerHasEnchantment(#SPELL_INVISIBILITY) = 1) */
    public static function invisible(array $c): bool
    {
        foreach ($c['enchantments'] ?? [] as $e) if ($e['spell'] === 'INVISIBILITY') return $e['power'] === 1;
        // the cloak of invisibility: the same, its disruption counted in 'itemInvis'
        return isset(Inventory::itemSpells($c)['INVISIBILITY']) && ($c['itemInvis'] ?? 1) === 1;
    }

    /** Disrupt_Invisibility: attacking or casting makes one visible until the end of the next turn */
    public static function disruptInvisibility(array &$c): void
    {
        foreach ($c['enchantments'] ?? [] as $n => $e) if ($e['spell'] === 'INVISIBILITY') $c['enchantments'][$n]['power'] = 2;
        $c['itemInvis'] = 2;
    }

    /** ReduceDuration, at the end of every turn */
    public static function tick(array &$c): void
    {
        $list = [];
        if (($c['itemInvis'] ?? 1) > 1) $c['itemInvis']--;
        foreach ($c['enchantments'] ?? [] as $e) {
            if ($e['spell'] === 'INVISIBILITY' && $e['power'] > 1) $e['power']--;     // re-stabilize invisibility
            if ($e['duration'] > 1) $e['duration']--;
            elseif ($e['duration'] !== self::ENDLESS) {
                $ended[] = $e['spell'];
                continue;
            }
            $list[] = $e;
        }
        $c['enchantments'] = $list;
        foreach ($ended ?? [] as $key) self::shapeLife($c, $key, false);
    }

    /**
     * Life when a shape begins (new_active_spell) or ends (DeleteEnchantment): bat and bird a third, the cat
     * half, the dragon four times; back the other way round. Never below 1 or above the maximum.
     */
    private static function shapeLife(array &$c, string $key, bool $begins): void
    {
        if (!isset(Character::SHAPES[$key])) return;
        [$mul, $div] = Character::SHAPES[$key]['life'];
        if (!$begins) [$mul, $div] = [$div, $mul];
        $c['life'] = max(1, min(Character::maxLife($c), intdiv($c['life'] * $mul, $div)));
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
        return isset(self::LIGHT[$key]) || in_array($key, [...self::PROTECTION, ...self::BOOST, ...self::PLAIN, ...self::FLAG, 'SHIELD',
            'WHITE_PROTECTION', 'TRAP_ALERT', 'HELPFUL_WINDS', 'PRECISION', 'CHRONOSHIELD', 'STONESKIN', 'SHOCK', 'VAMPIRIC_AURA',
            'WALK_ON_WATER', 'BLESSINGS_OF_THE_STARS'], true) || isset(Character::SHAPES[$key])
            || isset(self::AURA[$key]);
    }

    /**
     * The enchantment of such a spell (the cases in PlayerCastSpell): its power and duration from the
     * spell power and the success (2 = special success).
     */
    private static function enchant(array &$c, string $key, int $special, int $power, int $source = 0): void
    {
        $w = self::weaving($c);
        $duration = self::spell($key)['duration'] * $w;           // every enchantment lasts (weaving) times as long
        if (isset(Character::SHAPES[$key])) {               // a shape (check_spells.pbi): one at a time
            self::addEnchantment($c, $key, 1, $duration * $power * $special, $source);
            $c['life'] = max(1, min(Character::maxLife($c), $c['life']));
        } elseif (isset(self::LIGHT[$key])) {
            self::addEnchantment($c, $key, self::LIGHT[$key], $duration * $special * $power, $source);
        } elseif (in_array($key, self::PROTECTION, true)) {
            self::addEnchantment($c, $key, min(20 + 5 * $power, 100), $special * $duration * $power, $source);
        } elseif (in_array($key, self::BOOST, true)) {
            $p = $special * $power;
            self::addEnchantment($c, $key, 3 + intdiv($p, 4), $duration * $p, $source);
        } elseif ($key === 'SHIELD') {
            $p = $special * $power;
            self::addEnchantment($c, $key, rnd(3) + $p * 2 * $w, $duration * $p, $source);
        } elseif ($key === 'WHITE_PROTECTION') {
            self::addEnchantment($c, $key, rnd(4), $duration * $special * $power, $source);
        } elseif ($key === 'TRAP_ALERT') {                  // +10 per point to find traps
            $p = $special * $power;
            self::addEnchantment($c, $key, 2 + intdiv($p, 4), $duration * $p, $source);
        } elseif ($key === 'HELPFUL_WINDS') {               // more steps
            $p = $special * $power;
            self::addEnchantment($c, $key, 2 + intdiv($p, 2), $duration * $p, $source);
        } elseif (in_array($key, self::FLAG, true)) {
            self::addEnchantment($c, $key, 1, $duration * $special * $power, $source);
        } elseif ($key === 'SHOCK') {                       // + 10 attack and + 1 damage per point
            $p = $special * $power;
            self::addEnchantment($c, $key, $p, $duration * $p, $source);
        } elseif ($key === 'VAMPIRIC_AURA') {               // a kill within (power) steps heals 1
            $p = $special * $power;
            self::addEnchantment($c, $key, $p + $w, $duration * $p, $source);
        } elseif ($key === 'PRECISION') {                   // + attack
            $p = $special * $power;
            self::addEnchantment($c, $key, 5 + intdiv($p, 2), $duration * $p, $source);
        } elseif (isset(self::AURA[$key])) {               // the power does not grow with a special success
            self::addEnchantment($c, $key, 1 + intdiv($power, 4), $duration * $special * $power, $source);
        } elseif ($key === 'STONESKIN') {                   // + armour (min: half of it), lasting regardless of success
            self::addEnchantment($c, $key, 1 + intdiv($special * $power, 2) + $w, $duration * $power, $source);
        } elseif ($key === 'BLESSINGS_OF_THE_STARS') {      // + 1 per 5 points to luck, power, dexterity, speed, strength, perception
            $p = $special * $power;
            self::addEnchantment($c, $key, 1 + intdiv($p, 5), $duration * $p, $source);
        } elseif ($key === 'CHRONOSHIELD') {                // chance in percent to undo the damage of a turn
            self::addEnchantment($c, $key, 20 + $power + $w + $special * 10, $special * $duration * $power, $source);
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
    /** GetCastSuccess from outside (arcane writings): 0 failed, 1 success, 2 special success; events into $events */
    public static function trySpell(array &$c, string $key, array &$events): int
    {
        return self::castSuccess($c, $key, function (string $msg, $arg = null, string $color = 'WHITE') use (&$events) {
            $events[] = [$msg, is_array($arg) ? Combat::args($arg) : $arg, $color];
        });
    }

    private static function castSuccess(array &$c, string $key, callable $say): int
    {
        if (self::$forced !== null) return 1;               // chaos: always works, no training
        $s = self::spell($key);
        $base = $c['spellsKnown'][$key] ?? 0;
        $chance = self::castChance($c, $key);
        // casting trains, with items too; scroll lore and free magic spells need longer: 1 instead of 5 per cast
        if ($base < 100) $c['spellsKnown'][$key] = $base + min(isset($c['learned'][$key]) ? 1 : 5, 100 - $base);
        if (self::$itemSpell) return 1;                     // item spells: no botch, no special success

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
        $min *= $special * self::weaving($c);
        $max *= $special * self::weaving($c);
        return $min + rnd(max(0, $max - $min));
    }

    /**
     * select_field + CheckLineOfSight: the target must lie in a straight line at most 5 tiles away,
     * nothing between may block the sight and the target itself must not be impassable (unless $wall:
     * LOS_IMPASSABLE_TILE).
     */
    public static function inSight(Level $level, int $x, int $y, int $tx, int $ty, bool $wall = false): bool
    {
        if ($x !== $tx && $y !== $ty) return false;
        if (abs($tx - $x) > 5 || abs($ty - $y) > 5 || ($tx === $x && $ty === $y)) return false;
        if (!$level->inBounds($tx, $ty) || (!$wall && $level->isImpassable($tx, $ty))) return false;
        $dx = $tx <=> $x;
        $dy = $ty <=> $y;
        for ($cx = $x + $dx, $cy = $y + $dy; $cx !== $tx || $cy !== $ty; $cx += $dx, $cy += $dy) {
            $i = $level->idx($cx, $cy);
            if (Fields::prop($level->bg[$i], 'blockLos') || Fields::prop($level->fg[$i], 'blockLos')) return false;
        }
        return true;
    }

    /** For chaos: the nearest monster in a straight line the caster could aim at */
    private static function nearestMonster(array $me, Level $level, array $monsters): ?array
    {
        for ($i = 1; $i <= 5; $i++) {
            foreach ([[0, -1], [1, 0], [0, 1], [-1, 0]] as [$dx, $dy]) {
                [$x, $y] = [$me['x'] + $i * $dx, $me['y'] + $i * $dy];
                if (isset($monsters["$x,$y"]) && empty($monsters["$x,$y"]['dead']) && self::inSight($level, $me['x'], $me['y'], $x, $y)) return [$x, $y];
            }
        }
        return null;
    }

    /**
     * PlayerCastSpell.
     * @param array $me       player row with 'character', 'name', 'x', 'y', 'depth' (character is changed)
     * @param ?array $target  [x, y] for spells with a target
     * @param array $monsters monster rows of the level keyed "x,y" (changed: hp, status; 'killed' results are returned)
     * @param array $effects  this game's potion and mushroom effects (for identify, reagent values)
     * @param ?int $reagent   backpack slot of the item to sacrifice, for spells that need one
     * @return array{events: array, cast: bool, endsTurn: bool, hits: array}
     *         hits: [monster key, Combat result] of every monster that was damaged
     */
    public static function cast(array &$me, string $key, ?array $target, Level $level, array &$monsters, array $effects, ?int $reagent = null,
                                int $itemSpell = 0): array
    {
        self::$itemSpell = $itemSpell;
        try {
            return self::castNow($me, $key, $target, $level, $monsters, $effects, $reagent);
        } finally {
            self::$itemSpell = 0;
        }
    }

    /**
     * Cast a spell from a scroll (UseItem #OBJECT_SCHRIFTROLLE) with the scroll's own spell level (its power,
     * 5-14 when found), no reagents. The original took Max(-power, PlayerGetSpellPower), which is practically
     * always the reader's power; here the scroll's level counts, as wished.
     * The result has 'special' > 0 when the scroll is used up.
     */
    public static function castScroll(array &$me, array $scroll, ?array $target, Level $level, array &$monsters, array $effects, ?int $reagent = null): array
    {
        $key = Items::scrollKey($scroll);
        if ($key === null) throw new GameError('Diese Schriftrolle ist leer');
        return self::cast($me, $key, $target, $level, $monsters, $effects, $reagent, self::scrollLevel($scroll));
    }

    /** The built-in spell level of a scroll (its power, at least 1) */
    public static function scrollLevel(array $scroll): int
    {
        return max(1, $scroll['power'] & 255);
    }

    private static function castNow(array &$me, string $key, ?array $target, Level $level, array &$monsters, array $effects, ?int $reagent): array
    {
        $c = &$me['character'];
        $s = self::spell($key);
        $depth = (int)$me['depth'];
        $item = self::$itemSpell !== 0;
        $out = ['events' => [], 'cast' => false, 'endsTurn' => false, 'hits' => [], 'special' => -1];
        $say = function (string $msg, $arg = null, string $color = 'WHITE') use (&$out, $me, $depth) {
            if (is_array($arg) && isset($arg['atSelf'])) {
                $arg['at'] = [$me['x'], $me['y'], $depth, $arg['atSelf']];
                unset($arg['atSelf']);
            }
            $out['events'][] = [$msg, is_array($arg) ? Combat::args($arg) : $arg, $color];
        };

        if (!$item && !self::canCast($c, $key)) throw new GameError('Diesen Zauber beherrschst du nicht');
        if (!self::implemented($key)) throw new GameError('Dieser Zauber ist in der Web-Version noch nicht verfügbar');
        if (!$item && $c['mana'] < self::cost($c, $key)) {
            $say('MESSAGE_0194', null, 'BLUE');
            return $out;
        }
        if (self::castLimitReached($c, $key, $depth)) {
            $say('MESSAGE_0049', ['' => (string)abs($s['maxCast'])], 'RED');   // "Nur # Mal pro Ebene!"
            return $out;
        }

        self::$sacrifice = null;
        if (self::reagent($key) && self::$itemSpell <= 0) {     // a scroll cast with the caster's power needs none
            $problem = self::reagentProblem($me, $key, $reagent, $effects);
            if ($problem) {
                $say($problem, null, 'RED');
                return $out;
            }
            $offer = $c['inventory'][$reagent];
            self::$sacrifice = [$reagent, $offer, Merchants::value($offer, true, $effects)];
        }

        $special = self::effect($me, $key, $target, $level, $monsters, $effects, $say, $out);
        $out['special'] = $special;
        if ($special < 0) return $out;                     // aborted: no target
        if ($key !== 'INVISIBILITY') self::disruptInvisibility($c);   // invisibility shall not start disrupted
        if ($special > 0 && self::$sacrifice) {             // the reagent is gone (the money bag pays with gold)
            [$slot, $offer] = self::$sacrifice;
            if (Items::get($offer['id'])['key'] === 'BEUTEL') {
                $me['gold'] -= self::reagent($key)[1];
                $out['events'][] = ['−' . self::reagent($key)[1] . ' +MESSAGE_0156', null, 'YELLOW'];
            } else {
                Inventory::removeOne($c, $slot);
                $out['events'][] = [Items::get($offer['id'])['hash'] . '_name+MESSAGE_0257', null, 'BLUE'];
            }
        }

        $out['cast'] = true;
        if (!$item) $c['mana'] -= self::cost($c, $key);
        // weaving back to 1 after a weavable spell, if so chosen (#WEAVING_RESET_AFTER_USE)
        if (!$item && ($s['weavable'] ?? 0) && ($c['weaveReset'] ?? 'OFF') === 'USE') $c['spellweaving'] = 1;
        if ($special > 0) {
            $c['spellsCast'] = ($c['spellsCast'] ?? 0) + 1;
            if ($s['maxCast'] ?? 0) $c['castCount']["$key:$depth"] = ($c['castCount']["$key:$depth"] ?? 0) + 1;
            if (($s['school'] ?? null) === 'FIRE' || $key === 'STARFIRE' || $key === 'METEOR') {
                if (self::enchantment($c, 'SOUL_OF_FIRE')) $c['life'] = min(Character::maxLife($c), $c['life'] + 2);
                if (self::has($c, 'ELEMENTARMAGIE') || self::has($c, 'FEUERMAGIE')) $c['mana'] += rnd(1);   // 1 mana back half of the time
            }
        }
        $c['mana'] = min($c['mana'], Character::maxMana($c));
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
        $fx = fn(int $x, int $y) => isset(self::ANIM[$key]) ? ['anim' => [$x, $y, $depth, self::ANIM[$key]]]
            : ['fx' => [$x, $y, $depth, $s['icon'] ?? 0]];
        // a bolt flies with its picture from projektile.png where the original has one
        $named = function (array $more = []) use ($s, $key): array {
            if (isset($more['bolt']) && isset(self::PROJECTILE[$key])) array_push($more['bolt'], ...self::PROJECTILE[$key]);
            return ['s' => '@' . $s['hash'] . '_name'] + $more;
        };

        // ---- bard songs: no cast roll, the new song replaces the one that plays (stop_songs)
        if (in_array($key, self::SONGS, true)) {
            if ($key === 'SONG_OF_LIFE' && self::has($c, 'VAMPIRISM')) {
                $say('MESSAGE_0127', null, 'RED');          // only works on the living
                return -1;
            }
            $c['enchantments'] = array_values(array_filter($c['enchantments'] ?? [],
                fn($e) => !in_array($e['spell'], self::SONGS, true)));
            self::addEnchantment($c, $key, $key === 'SONG_OF_TRAVELS' ? 2 : 1, self::ENDLESS, self::META_MAGIC);
            $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            return 1;
        }

        $more = self::exploration($me, $key, $target, $level, $monsters, $say, $out, $named, $fx);
        if ($more !== null) return $more;

        // ---- enchantments on the caster: light, protection, strength, shield, ...
        if ($key === 'REGENERATION' && self::has($c, 'VAMPIRISM')) {
            $say('MESSAGE_0127', null, 'RED');                  // only works on the living
            return -1;
        }
        if (self::isEnchantment($key)) {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                self::enchant($c, $key, $special, self::power($c, $key));
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            }
            return $special;
        }

        // ---- cure poison (white mages: all of it), true healing, refresh (a drink)
        if ($key === 'CURE_POISON' || $key === 'TRUE_HEALING' || $key === 'REFRESH' || $key === 'HEAL_DISEASE') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                if ($key === 'HEAL_DISEASE') {                     // the disease is gone
                    [$c['disease'], $c['diseaseTurns']] = [0, 0];
                } elseif ($key === 'CURE_POISON') {
                    $c['poison'] = self::hasSchool($c, 'WHITE') ? 0 : max(0, ($c['poison'] ?? 0) - $special * self::power($c, $key) * 2);
                } elseif ($key === 'TRUE_HEALING') {
                    $c['life'] = max($c['life'], Character::maxLife($c));
                } else {
                    Inventory::drink($c, 60);
                }
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            }
            return $special;
        }

        // ---- banish fire: puts out fires around the caster (2 tiles per spell power)
        if ($key === 'BANISH_FIRE') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $r = self::power($c, $key) * $special * 2 * self::weaving($c);
                $say('#s', $named(['area' => [$me['x'], $me['y'], $depth, $s['icon'] ?? 0, min(5, $r)]]), 'CYAN');
                for ($x = max(0, $me['x'] - $r); $x <= min($level->size, $me['x'] + $r); $x++) {
                    for ($y = max(0, $me['y'] - $r); $y <= min($level->size, $me['y'] + $r); $y++) {
                        if (in_array($level->fg[$level->idx($x, $y)], [F('FIRE1'), F('FIRE2'), F('CAMPFIRE')], true)) $level->clearTile($x, $y);
                    }
                }
            }
            return $special;
        }

        // ---- magic apple: a green apple in the backpack
        // ---- warlock: a weapon, shield, armour, bow or quiver of magic that vanishes after a while
        //      (no enchantments on the weapons yet: EnchantWeaponSpell)
        if (isset(self::CONJURE[$key])) {
            if ($key === 'MAGIC_ARROWS' && count($c['inventory'] ?? []) >= Inventory::size($c)) {
                $say('MESSAGE_0428', null, 'WHITE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $p = self::power($c, $key) * $special * self::weaving($c);
            $item = Items::spawn(Items::id(self::CONJURE[$key]));
            if ($key === 'MAGIC_ARROWS') $item['amount'] = Items::get($item['id'])['a1'] + $p;
            $item['duration'] = max(1, (int)($s['duration'] * $p * self::durationFactor($c)));
            $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            $slot = Inventory::add($c, $item);
            if ($slot === null) $say('MESSAGE_0428', null, 'RED');
            else foreach (Inventory::toggleEquip($c, $slot) as $e) $out['events'][] = $e;
            return $special;
        }

        // remove traps: every trap in a circle of 144 + 48 x power tiles
        if ($key === 'REMOVE_TRAPS') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named(['area' => [$me['x'], $me['y'], $depth, $s['icon'] ?? 0]]), 'CYAN');
                foreach (self::circle(144 + $special * self::power($c, $key) * self::weaving($c) * 48) as [$dx, $dy]) {
                    [$x, $y] = [$me['x'] + $dx, $me['y'] + $dy];
                    if ($level->inBounds($x, $y) && Traps::isTrap($level->fg[$level->idx($x, $y)])) $level->clearTile($x, $y);
                }
            }
            return $special;
        }

        // energy of stones: an emerald becomes full mana (the cost is paid afterwards)
        if ($key === 'ENERGY_OF_STONES') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('MESSAGE_0043', null, 'BLUE');
                $c['mana'] = Character::maxMana($c) + self::cost($c, $key);
            }
            return $special;
        }

        // swords to ploughshares: a weapon becomes food, the better the weapon the more nourishing
        if ($key === 'SWORD_TO_PLOUGHSHARE') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $value = self::$sacrifice[2] ?? 0;
            $p = $special * self::power($c, $key) + ($value >= 20) + ($value >= 40) + ($value >= 60) + ($value >= 300 ? 3 : 0);
            $p = max(2, min($p, $c['powerLimit'])) * 10;
            $food = array_values(array_filter(Items::$data['items'], fn($i) => $i['type'] === 'FOOD' && $i['a1'] > 0 && !$i['magic'] && !$i['unique']));
            usort($food, fn($a, $b) => $b['a1'] <=> $a['a1']);
            $fits = array_values(array_filter($food, fn($i) => $i['a1'] < $p && $i['a1'] > intdiv($p, 3)));
            $id = $fits ? $fits[rnd(count($fits) - 1)]['id'] : $food[0]['id'];
            $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            if (Inventory::add($c, Items::spawn($id)) === null) $say('MESSAGE_0428', null, 'RED');
            return $special;
        }

        // transmigration: life and mana change places (current, maximum and gain per level)
        if ($key === 'TRANSMIGRATION') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
                $c['life'] = min($c['maxLife'], $c['life']);
                [$c['life'], $c['mana']] = [max(1, $c['mana']), $c['life']];
                [$c['maxLife'], $c['maxMana']] = [$c['maxMana'], $c['maxLife']];
                [$c['lifeGain'], $c['manaGain']] = [$c['manaGain'], $c['lifeGain']];
            }
            return $special;
        }

        // cheat death: a black emerald becomes a heart stone (brings its owner back from death)
        if ($key === 'CHEAT_DEATH') {
            if (Items::get(self::$sacrifice[1]['id'])['key'] !== 'EDELSTEIN_SCHWARZ') {
                $say('MESSAGE_0638', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
                if (Inventory::add($c, Items::spawn(Items::id('HERZ1'))) === null) $say('MESSAGE_0428', null, 'RED');
            }
            return $special;
        }

        if ($key === 'MAGIC_APPLE') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
                if (Inventory::add($c, Items::spawn(Items::id('APFEL_GRUEN'))) === null) $say('MESSAGE_0428', null, 'RED');
            }
            return $special;
        }

        // ---- chaos: a random spell of the first circle (any school but basic magic), free and sure to work
        if ($key === 'CHAOS') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            $pool = array_keys(array_filter(self::all(), fn($sp, $k) => $sp['level'] === 1 && $k !== 'CHAOS'
                && ($sp['school'] ?? '') !== '' && $sp['school'] !== 'BASIC' && $sp['duration'] !== self::ENDLESS
                && self::implemented($k), ARRAY_FILTER_USE_BOTH));
            if (!$pool) return $special;
            $other = $pool[rnd(count($pool) - 1)];
            $say('#s', ['s' => '@' . self::spell($other)['hash'] . '_name'], 'BLUE');
            $aim = self::targetKind($other) ? self::nearestMonster($me, $level, $monsters) : null;
            if (self::targetKind($other) && !$aim) {
                $say('MESSAGE_0600', null, 'BLUE');
                return $special;
            }
            self::$forced = self::power($c, $key);
            try {
                self::effect($me, $other, $aim, $level, $monsters, $effects, $say, $out);
            } finally {
                self::$forced = null;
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

        // ---- dark mana: the bones under the caster turn into mana (up to the maximum plus the cost of the spell)
        if ($key === 'DARK_MANA') {
            $i = $level->idx($me['x'], $me['y']);
            if (!Fields::prop($level->fg[$i], 'hasBones')) {
                $say('MESSAGE_0182', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                if ($level->fg[$i] === F('WATER_SKELETON')) $level->setTile($me['x'], $me['y'], F('WATER'));
                else $level->clearTile($me['x'], $me['y']);
                $cost = $s['cost'];
                $c['mana'] = min(Character::maxMana($c) + $cost, $c['mana'] + $cost + $special * (1 + intdiv(self::power($c, $key), 11)));
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            }
            return $special;
        }

        // ---- calm: alert monsters around the caster calm down (unless they resist)
        if ($key === 'CALM') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named(['area' => [$me['x'], $me['y'], $depth, $s['icon'] ?? 0, 3]]), 'CYAN');
            foreach (self::circle(12 + $special * self::power($c, $key) * self::weaving($c) * 12) as [$dx, $dy]) {
                $k = ($me['x'] + $dx) . ',' . ($me['y'] + $dy);
                if (!isset($monsters[$k]) || !empty($monsters[$k]['dead']) || $monsters[$k]['status'] !== Monsters::STATUS_ALERT) continue;
                if (Combat::resistsMagic($monsters[$k])) continue;
                $monsters[$k]['status'] = Monsters::STATUS_NORMAL;
                $out['hits'][] = [$k, ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
            }
            return $special;
        }

        // ---- the skills: first aid heals fully, the leylines refill the mana and end all enchantments
        //      (both no turn: "no normal spell procedure"), the vampire becomes a bat (always works)
        if ($key === 'FIRST_AID' || $key === 'LEYLINES') {
            $full = $key === 'FIRST_AID' ? $c['life'] >= Character::maxLife($c) : $c['mana'] >= Character::maxMana($c);
            if ($full) return -1;
            if ($key === 'FIRST_AID') {
                $c['life'] = Character::maxLife($c);
                $say('#s', $named($fx($me['x'], $me['y'])), 'GREEN');
            } else {
                self::terminate($c, fn() => true);
                $c['mana'] = Character::maxMana($c);
                $say('MESSAGE_0043', $fx($me['x'], $me['y']), 'GREEN');
            }
            $c['castCount']["$key:$depth"] = ($c['castCount']["$key:$depth"] ?? 0) + 1;
            return -1;
        }
        if ($key === 'BATSHAPE_VAMPIRE') {
            self::addEnchantment($c, 'BATSHAPE', 1, $s['duration'] * self::power($c, $key));
            $c['life'] = max(1, min(Character::maxLife($c), $c['life']));
            $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            return 1;
        }

        // ---- the call of the siren: monsters around the caster become friends for a while (not the deaf,
        //      nor who is immune to charms or resists)
        if ($key === 'CALL_OF_THE_SIREN') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $count = 12 + $special * self::power($c, $key) * self::weaving($c) * 8;
            $say('#s', $named(['area' => [$me['x'], $me['y'], $depth, $s['icon'] ?? 0, 3]]), 'CYAN');
            foreach (self::circle($count) as [$dx, $dy]) {
                $k = ($me['x'] + $dx) . ',' . ($me['y'] + $dy);
                if (!isset($monsters[$k]) || !empty($monsters[$k]['dead'])) continue;
                $def = Monsters::get($monsters[$k]['kind']);
                if (Monsters::hasTrait($def, 'CHARMIMMUNE') || Monsters::hasTrait($def, 'DEAF') || self::resisted($monsters[$k], $say)) continue;
                $monsters[$k]['status'] = Monsters::STATUS_FRIEND;
                $monsters[$k]['duration'] = count(self::circle($count));     // NeighbourRoundUp(12 + power) turns, sic
                $out['hits'][] = [$k, ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
            }
            return $special;
        }

        // ---- break curse: white mages break all of them, the others shorten the first one
        // ---- remove runes: every rune in the square of 2 x success x power x weaving around the caster
        if ($key === 'REMOVE_RUNES') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $r = $special * self::power($c, $key) * 2 * self::weaving($c);
            $say('#s', $named(['area' => [$me['x'], $me['y'], $depth, $s['icon'] ?? 0, 3]]), 'CYAN');
            for ($x = max(0, $me['x'] - $r); $x <= min($level->size, $me['x'] + $r); $x++) {
                for ($y = max(0, $me['y'] - $r); $y <= min($level->size, $me['y'] + $r); $y++) {
                    if (in_array($level->fg[$level->idx($x, $y)], [F('RUNE1'), F('RUNE2'), F('RUNE3')], true)) $level->clearTile($x, $y);
                }
            }
            return $special;
        }

        // ---- feather fall: on a mine shaft the caster floats down to the next level (check_spells.pbi)
        // ---- create broomstick (check_spells.pbi): a broom in the backpack (the witches' mount)
        if ($key === 'CREATE_BROOMSTICK') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            if (Inventory::add($c, Items::spawn(Items::id('BESEN'))) === null) $say('MESSAGE_0428', null, 'RED');
            return $special;
        }

        if ($key === 'FEATHERFALL') {
            $special = self::castSuccess($c, $key, $say);
            if ($special && $level->getFg($me['x'], $me['y']) === F('SHAFT') && empty($me['creature'])) {
                $say('MESSAGE_0193', null, 'BLUE');
                $out['descend'] = true;
            }
            return $special;
        }

        if ($key === 'BREAK_CURSE') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                if (self::hasSchool($c, 'WHITE')) Curses::remove($c);
                else Curses::reduce($c, $special * self::power($c, $key));
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            }
            return $special;
        }

        // ---- spells on another living player in sight (select_field with #SELECT_PLAYER)
        if (in_array($key, ['HEAL_OTHERS', 'REMOVE_OTHERS_POISON', 'BREAK_OTHERS_CURSES', 'HEAL_CREATURE', 'CURE_CREATURE_POISON'], true)) {
            [$tx, $ty] = $target;
            $onlyCreatures = $key === 'HEAL_CREATURE' || $key === 'CURE_CREATURE_POISON';   // #SELECT_CREATURE
            if (!self::inSight($level, $me['x'], $me['y'], $tx, $ty)) {
                $say('MESSAGE_0233', null, 'BLUE');
                return -1;
            }
            $id = null;
            foreach (self::$players as $pid => $p) {
                if ((int)$p['depth'] === $depth && $p['x'] === $tx && $p['y'] === $ty && empty($p['character']['dead'])
                    && (!$onlyCreatures || !empty($p['character']['creature']))) $id = $pid;
            }
            if ($id === null) {
                $say('MESSAGE_0246', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $t = &self::$players[$id]['character'];
            $power = $special * self::power($c, $key);
            $what = '';
            if ($key === 'HEAL_OTHERS' || $key === 'HEAL_CREATURE') {   // HealPlayer
                $before = $t['life'];
                $t['life'] = max($t['life'], min(Character::maxLife($t), $t['life'] + rnd(3) + $power * 2 * self::weaving($c)));
                $what = ': +' . ($t['life'] - $before);
            } elseif ($key === 'CURE_CREATURE_POISON') {
                $t['poison'] = 0;
            } elseif ($key === 'REMOVE_OTHERS_POISON') {
                $t['poison'] = self::hasSchool($c, 'WHITE') ? 0 : max(0, ($t['poison'] ?? 0) - $power);
            } elseif (self::hasSchool($c, 'WHITE')) {
                Curses::remove($t);
            } else {
                Curses::reduce($t, $power);
            }
            $say('#s → #p#w', $named($fx($tx, $ty) + ['p' => self::$players[$id]['name'], 'w' => $what]), 'GREEN');
            return $special;
        }

        // ---- resurrection: every dead character comes back with half the max life (for good) and full life
        if ($key === 'RESURRECTION') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
            foreach (self::$players as $pid => $p) {
                if (empty($p['character']['dead'])) continue;
                $t = &self::$players[$pid]['character'];
                $t['dead'] = false;
                $t['maxLife'] = intdiv($t['maxLife'], 2);
                $t['life'] = Character::maxLife($t);
                unset($t);
                $say('#p+: +MESSAGE_0176', ['p' => $p['name']], 'GREEN');
            }
            return $special;
        }

        // ---- healing
        if ($key === 'HEAL' || $key === 'EASE_PAIN') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $gain = rnd(3) + $special * self::power($c, $key) * self::weaving($c) * ($key === 'HEAL' ? 2 : 3);
                $before = $c['life'];
                if ($c['life'] < Character::maxLife($c)) $c['life'] = min(Character::maxLife($c), $c['life'] + $gain);
                $say('#s: +#x', $named($fx($me['x'], $me['y']) + ['x' => (string)($c['life'] - $before)]), 'GREEN');
            }
            return $special;
        }

        // ---- show traps: every trap in a circle that grows with the spell power is found
        if ($key === 'SHOW_TRAPS') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $found = 0;
                foreach (self::circle(12 + $special * self::power($c, $key) * self::weaving($c) * 12) as [$dx, $dy]) {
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
                    if ($type === 'SCROLL' && !Inventory::identified($c, $item) && Items::scrollKey($item) && !self::has($c, 'ILLITERATE')) {
                        Inventory::learnScroll($c, $item);           // the scroll's spell is known from now on
                        $say('#s: +MESSAGE_0658+ (+' . Items::spellName(Items::scrollKey($item)) . '+)', $named(), 'PURPLE');
                        continue;
                    }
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
            [$type, $whole] = self::AREA[$key];
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named(['area' => [$me['x'], $me['y'], $depth, $s['icon'] ?? 0]]), 'CYAN');
            $power = $special * self::power($c, $key) * self::weaving($c);
            $min = $power * match ($s['minDamage'] ?? 0) { 2 => 2, 3 => 3, default => 1 };
            $max = $power * match ($s['maxDamage'] ?? 0) { 2 => 3, 3 => 4, default => 2 };
            $r = $whole ? $level->size : 5;                 // armageddon: the whole level
            for ($x = max(0, $me['x'] - $r); $x <= min($level->size, $me['x'] + $r); $x++) {
                for ($y = max(0, $me['y'] - $r); $y <= min($level->size, $me['y'] + $r); $y++) {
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

        // the level modifier "no teleporting" (TELEPORTSPERRE): these spells do nothing
        if (in_array($key, ['TELEPORT', 'VANISH', 'DIMENSIONAL_SWAP', 'CREATE_ANCHOR'], true) && LevelMods::has($level, LevelMods::NO_TELEPORT)) {
            $say('MESSAGE_0815+: +MESSAGE_0816+ +MESSAGE_0817', null, 'BLUE');
            return -1;
        }

        // teleport: to any tile up to 5 steps away, or the first passable one around it
        if ($key === 'TELEPORT') {
            if (abs($tx - $me['x']) > 5 || abs($ty - $me['y']) > 5 || !$level->inBounds($tx, $ty)) return -1;
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                foreach (NEIGHBOUR as [$ox, $oy]) {
                    if (!$level->inBounds($tx + $ox, $ty + $oy) || $level->isImpassable($tx + $ox, $ty + $oy)) continue;
                    $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
                    [$me['x'], $me['y']] = [$tx + $ox, $ty + $oy];
                    $out['moved'] = true;
                    break;
                }
            }
            return $special;
        }

        // hurricane: wind damage on a square of 1 + 2 x (2 + power) / 4 tiles (at most 9 x 9) around any tile
        //            (the original also shuffles what lies on the floor there; not yet)
        if ($key === 'HURRICANE') {
            if (abs($tx - $me['x']) > 5 || abs($ty - $me['y']) > 5 || !$level->inBounds($tx, $ty)) return -1;
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $size = min(4, intdiv(2 * self::weaving($c) + self::power($c, $key), 4));
                $say('#s', $named(['area' => [$tx, $ty, $depth, $s['icon'] ?? 0, $size]]), 'CYAN');
                for ($ox = -$size; $ox <= $size; $ox++) for ($oy = -$size; $oy <= $size; $oy++) {
                    self::damageTile($me, $level, $monsters, $tx + $ox, $ty + $oy, self::boltDamage($c, $key, $special), 'AIR', true, $out);
                }
            }
            return $special;
        }

        // walls as targets: disintegration (with the 8 tiles around), breaking a boulder
        if (self::targetKind($key) === 'wall') {
            if (!self::inSight($level, $me['x'], $me['y'], $tx, $ty, true)) {
                $say('MESSAGE_0233', null, 'BLUE');
                return -1;
            }
            if ($key === 'OPEN') {                              // locked doors, blue chests, portcullis
                $i = $level->idx($tx, $ty);
                $fg = $level->fg[$i];
                if ($fg !== F('DOOR2') && $fg !== F('BLUECHEST1') && $fg !== F('PORTCULIS2')) {
                    $say('MESSAGE_1049', null, 'BLUE');
                    return -1;
                }
                $special = self::castSuccess($c, $key, $say);
                if (!$special) return 0;
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                if ($fg === F('DOOR2')) {
                    if ($level->stat1[$i] === 1) $say('MESSAGE_0524', null, 'BLUE');     // reinforced
                    else $level->stat1[$i] = 2;                                         // unlocked
                } elseif ($fg === F('BLUECHEST1')) {
                    $level->fg[$i] = F('BLUECHEST2');
                } else {
                    $level->fg[$i] = F('PORTCULIS1');
                }
                return $special;
            }
            if ($key === 'BREAK_BOWLDER') {
                if ($level->fg[$level->idx($tx, $ty)] !== F('ROCK')) {
                    $say('MESSAGE_1049', null, 'BLUE');
                    return -1;
                }
                $special = self::castSuccess($c, $key, $say);
                if ($special) {
                    $say('#s', $named($fx($tx, $ty)), 'CYAN');
                    $level->clearTile($tx, $ty);
                    $out['items'][] = [$tx, $ty, self::boulderLoot($depth)];
                    $say('MESSAGE_0247', null, 'WHITE');
                }
                return $special;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named($key === 'DISINTEGRATION' ? $fx($tx, $ty) : ['area' => [$tx, $ty, $depth, $s['icon'] ?? 0, 1]]), 'CYAN');
            $r = $key === 'DISINTEGRATION' ? 0 : 1;
            for ($ox = -$r; $ox <= $r; $ox++) for ($oy = -$r; $oy <= $r; $oy++) {
                [$x, $y] = [$tx + $ox, $ty + $oy];
                if (!$level->inBounds($x, $y)) continue;
                $k = "$x,$y";
                if (isset($monsters[$k]) && empty($monsters[$k]['dead'])) {
                    if (self::resisted($monsters[$k], $say)) continue;     // dispelled: the tile stays too
                    self::hitMonster($me, $monsters, $k, self::boltDamage($c, $key, $special), 'LIGHTNING', $out);
                }
                $i = $level->idx($x, $y);
                $out['clearItems'][] = [$x, $y];
                $outer = $x <= 0 || $y <= 0 || $x >= $level->size || $y >= $level->size || $level->stat1[$i] === 1;
                if ($outer || Fields::prop($level->fg[$i] ?: $level->bg[$i], 'indestructible')) continue;
                if ($level->fg[$i]) $level->clearTile($x, $y);
                elseif ($level->isImpassable($x, $y)) $level->setTile($x, $y, F('EMPTY'));
            }
            return $special;
        }

        // future sight: what is in an unexplored room (any tile, no line of sight needed)
        if ($key === 'FUTURESIGHT') {
            if (!$level->inBounds($tx, $ty) || $level->fg[$level->idx($tx, $ty)] !== F('QUESTIONMARK') || !($room = Rooms::at($level, $tx, $ty))) {
                $say('MESSAGE_1049', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $tpl = Rooms::$rooms[$room['type']];
                $say('#s+: +' . $tpl['path'] . '/name', $named($fx($me['x'], $me['y']) + [
                    'pic' => $tpl['picture'] ? '../pb/' . $tpl['path'] . '/' . $tpl['picture'] : '', 'text' => '@' . $tpl['path'] . '/text']), 'CYAN');
            }
            return $special;
        }

        // portal: a wall in a straight line turns into floor (not the outer walls, not hard stone)
        if ($key === 'PORTAL') {
            $free = ($tx === $me['x']) !== ($ty === $me['y']) && abs($tx - $me['x']) <= 5 && abs($ty - $me['y']) <= 5
                && $level->inBounds($tx, $ty);
            [$dx, $dy] = [$tx <=> $me['x'], $ty <=> $me['y']];
            $steps = max(abs($tx - $me['x']), abs($ty - $me['y']));
            for ($i = 1; $free && $i < $steps; $i++) {
                if ($level->isImpassable($me['x'] + $i * $dx, $me['y'] + $i * $dy)) $free = false;
            }
            if (!$free) {
                $say('MESSAGE_0233', null, 'BLUE');
                return -1;
            }
            $i = $level->idx($tx, $ty);
            if ($tx <= 0 || $ty <= 0 || $tx >= $level->size || $ty >= $level->size || $level->stat1[$i] === 1
                || LevelMods::has($level, LevelMods::SOLID_WALLS)) {                 // indestructible walls (level modifier)
                $say('MESSAGE_0334', null, 'BLUE');
                return -1;
            }
            if ($level->bg[$i] !== $level->wallType && $level->fg[$i] !== F('SECRET_DOOR')) {
                $say('MESSAGE_0264', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $level->setTile($tx, $ty, $level->floorType);
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
            }
            return $special;
        }

        if (!self::inSight($level, $me['x'], $me['y'], $tx, $ty)) {
            $say('MESSAGE_0233', null, 'BLUE');
            return -1;
        }
        $mon = $monsters["$tx,$ty"] ?? null;
        $visible = $mon && (!Monsters::hasTrait(Monsters::get($mon['kind']), 'INVISIBLE') || self::seesInvisible($c));

        // ---- the summonings (SummonCreature): on a free tile, on bones (they are used up), a nexus or a sanctum;
        //      the creature's strength grows with success x power
        if (isset(Creatures::SUMMONS[$key])) {
            [$creature, $where] = Creatures::SUMMONS[$key];
            $i = $level->idx($tx, $ty);
            $taken = $mon || array_filter(self::$players, fn($p) => $p['depth'] === $depth && $p['x'] === $tx && $p['y'] === $ty
                && empty($p['character']['dead']));
            $ok = match ($where) {
                'BONES' => (bool)Fields::prop($level->fg[$i], 'hasBones'),
                'NEXUS' => $level->fg[$i] === F('NEXUS'),
                'SANKTUM' => $level->fg[$i] === F('SANKTUM'),
                default => Monsters::tileIsFree($level, $tx, $ty, []),
            };
            if (!$ok || $taken) {
                $say(match ($where) { 'BONES' => 'MESSAGE_0182', 'NEXUS', 'SANKTUM' => 'MESSAGE_0183', default => 'MESSAGE_0233' }, null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            if ($where === 'BONES') {
                if ($level->fg[$i] === F('WATER_SKELETON')) $level->setTile($tx, $ty, F('WATER'));
                else $level->clearTile($tx, $ty);
            }
            $out['summon'] = [$creature, $tx, $ty, $special * self::power($c, $key)];
            return $special;
        }

        if (isset(self::BOLT[$key])) {
            $type = self::BOLT[$key];
            if ($type === 'MAGIC' && !$visible) {               // SELECT_MONSTER_DIRECT
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                // the whirlwind blows on the target (attackspell: no projectile for air)
                $say('#s', $named($key === 'WHIRLWIND' ? $fx($tx, $ty) : ['bolt' => [$me['x'], $me['y'], $tx, $ty, $depth, $s['icon'] ?? 0]]), 'CYAN');
                self::damageTile($me, $level, $monsters, $tx, $ty, self::boltDamage($c, $key, $special), $type, true, $out);
            }
            return $special;
        }

        // ---- charm: the monster becomes a friend for ever (not who is immune or resists)
        // ---- talk to animals: a calm animal may become a friend and show the way out (not the alert ones)
        if ($key === 'CHARM' || $key === 'TALK_TO_ANIMALS') {
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $k = "$tx,$ty";
            $m = &$monsters[$k];
            $def = Monsters::get($m['kind']);
            if ($key === 'TALK_TO_ANIMALS' && !Monsters::hasType($def, 'ANIMAL')) {
                $say('MESSAGE_0189', null, 'BLUE');
                return $special;
            }
            if (self::resisted($m, $say)) return $special;
            if ($key === 'CHARM') {
                if (Monsters::hasTrait($def, 'CHARMIMMUNE')) {
                    $say('MESSAGE_0200', null, 'BLUE');
                    return $special;
                }
                $m['status'] = Monsters::STATUS_FRIEND;
                $m['duration'] = 0;
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
            } elseif ($m['status'] !== Monsters::STATUS_ALERT && rnd(99) + 1 + 3 * $special * self::power($c, $key) > 45 + $depth) {
                $m['status'] = Monsters::STATUS_FRIEND;
                $m['duration'] = 0;
                $say('MESSAGE_0603', $fx($tx, $ty) + ['map' => 7], 'BLUE');
            } else {
                $m['status'] = Monsters::STATUS_ALERT;
                $say('MESSAGE_0599', null, 'BLUE');
            }
            $out['hits'][] = [$k, ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
            return $special;
        }

        // ---- sleep powder (check_spells.pbi): flies at the monster and puts it to sleep, no cast roll and no resistance;
        // not the sleepless, not the bosses
        if ($key === 'SLEEP_POWDER') {
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $def = Monsters::get($mon['kind']);
            if (Monsters::hasTrait($def, 'SLEEPIMMUNE')) $say('MESSAGE_0480', null, 'BLUE');
            elseif (Monsters::hasTrait($def, 'BOSSMONSTER')) $say('MESSAGE_1105', null, 'BLUE');
            else {
                $monsters["$tx,$ty"]['status'] = Monsters::STATUS_ASLEEP;
                $say('#s', $named(['bolt' => [$me['x'], $me['y'], $tx, $ty, $depth, $s['icon'] ?? 0]]), 'CYAN');
                $out['hits'][] = ["$tx,$ty", ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
            }
            return 1;
        }

        // ---- nightmare: a sleeping monster dies of it (sog(), KillMonster); awake ones are no target
        if ($key === 'NIGHTMARE') {
            if (!$visible) {
                $say('MESSAGE_0600', null, 'RED');
                return -1;
            }
            if ($mon['status'] !== Monsters::STATUS_ASLEEP) {
                $say('MESSAGE_1049', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $k = "$tx,$ty";
            if (self::resisted($monsters[$k], $say)) return $special;
            $say('#s', $named($fx($tx, $ty)), 'CYAN');
            $r = Combat::slay($c, $monsters[$k], $depth);
            foreach ($r['events'] as $e) $out['events'][] = $e;
            $monsters[$k]['dead'] = true;
            $out['hits'][] = [$k, $r];
            return $special;
        }

        // ---- swarm: insects buzz around the monster for special x power x weaving turns (at most 99): it defends
        // itself only half as well (#MONSTERSTATUS_SCHWARM)
        if ($key === 'SWARM') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named($fx($tx, $ty)), 'CYAN');
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return $special;
            }
            $k = "$tx,$ty";
            if (self::resisted($monsters[$k], $say)) return $special;
            $monsters[$k]['status'] = Monsters::STATUS_SWARM;
            $monsters[$k]['duration'] = min(99, $special * self::power($c, $key) * self::weaving($c));
            $out['hits'][] = [$k, ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
            return $special;
        }

        // ---- toad: a living monster with at most power x 10 life left becomes a toad (no ghosts, constructs,
        // undead or plants)
        if ($key === 'TOAD') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return $special;
            }
            $k = "$tx,$ty";
            $def = Monsters::get($mon['kind']);
            foreach (['GHOST', 'CONSTRUCT', 'UNDEAD', 'PLANT'] as $type) {
                if (Monsters::hasType($def, $type)) {
                    $say('MESSAGE_0200', null, 'BLUE');
                    return $special;
                }
            }
            if (self::resisted($monsters[$k], $say)) return $special;
            if (self::power($c, $key) * 10 < $mon['hp']) {
                $say('MESSAGE_0312', null, 'BLUE');
                return $special;
            }
            $say('#s', $named($fx($tx, $ty)), 'CYAN');
            $toad = 'monsters/toad/';
            $monsters[$k] = ['kind' => $toad, 'hp' => Monsters::get($toad)['life'], 'status' => Monsters::STATUS_NORMAL, 'duration' => 0,
                'fear' => 0, 'poison' => 0, 'skilldrop' => 0] + $monsters[$k];
            $out['hits'][] = [$k, ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
            return $special;
        }

        // ---- telekinesis: gold, a chest (also under water) or an item on the floor comes from afar (the game picks it up)
        if ($key === 'TELEKINESIS') {
            $i = $level->idx($tx, $ty);
            $collectable = in_array($level->fg[$i], [F('GOLD'), F('CHEST'), F('BLUECHEST2'), F('GREENCHEST2')], true)
                || in_array($level->bg[$i], [F('WATER_GOLD'), F('WATER_CHEST'), F('WATER_GREEN_CHEST')], true)
                || isset(self::$floorItems["$tx,$ty"]);
            if (!$collectable || !self::inSight($level, $me['x'], $me['y'], $tx, $ty)) {
                $say('MESSAGE_1049', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $say('#s', $named(['bolt' => [$tx, $ty, $me['x'], $me['y'], $depth, $s['icon'] ?? 0]]), 'CYAN');
            $out['telekinesis'] = [$tx, $ty];
            return $special;
        }

        // ---- stone to flesh: a petrified fellow (PetrifyPlayer) lives again, with the life he had
        if ($key === 'STONE_TO_FLESH') {
            $id = null;
            foreach (self::$players as $pid => $p) {
                if ((int)$p['depth'] === $depth && $p['x'] === $tx && $p['y'] === $ty && isset($p['character']['petrified'])) $id = $pid;
            }
            if ($id === null || !self::inSight($level, $me['x'], $me['y'], $tx, $ty)) {
                $say('MESSAGE_1049', null, 'RED');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $t = &self::$players[$id]['character'];
            $t['life'] = max(1, (int)$t['petrified']);
            $t['dead'] = false;
            unset($t['petrified']);
            unset($t);
            $say('#s', $named($fx($tx, $ty)), 'CYAN');
            $say('#p+: +MESSAGE_0176', ['p' => self::$players[$id]['name']], 'GREEN');
            return $special;
        }

        // ---- spells on one monster: banish, sleep, blindness, fear
        if (isset(self::BANISH[$key]) || in_array($key, ['SLEEP', 'BLIND', 'FEAR'], true)) {
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $def = Monsters::get($mon['kind']);
            $k = "$tx,$ty";
            $m = &$monsters[$k];
            if (isset(self::BANISH[$key])) {
                [$type, $wrong] = self::BANISH[$key];
                if (!Monsters::hasType($def, $type)) {
                    $say($wrong, null, 'BLUE');
                    return $special;
                }
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                $r = Combat::banish($c, $m, $depth);
                foreach ($r['events'] as $e) $out['events'][] = $e;
                if ($r['killed']) $m['dead'] = true;
                $out['hits'][] = [$k, $r];
                return $special;
            }
            if ($key === 'BLIND' && (Monsters::hasTrait($def, 'BLINDIMMUNE') || Monsters::hasType($def, 'PLANT'))) {
                $say('MESSAGE_TARGET_IS_IMMUNE+ (+' . $s['hash'] . '_name+)', null, 'RED');
                return $special;
            }
            if (self::resisted($m, $say)) return $special;
            if ($key === 'SLEEP') {
                if (Monsters::hasTrait($def, 'SLEEPIMMUNE')) $say('MESSAGE_0480', null, 'BLUE');
                elseif (Monsters::hasTrait($def, 'BOSSMONSTER')) $say('MESSAGE_1105', null, 'BLUE');
                else $m['status'] = Monsters::STATUS_ASLEEP;
            } elseif ($key === 'BLIND') {
                $m['status'] = Monsters::STATUS_BLIND;
                $m['duration'] = min(100, $special * self::power($c, $key) * self::weaving($c) * $s['duration']);
            } elseif (Monsters::hasTrait($def, 'FEARIMMUNE')) {
                $say('MESSAGE_0269', null, 'BLUE');
            } else {
                $m['fear'] = 2 + self::power($c, $key) * $special * self::weaving($c);
            }
            // blind flies at the monster as a purple ball (animate_projectile(2))
            $say('#s', $named($key === 'BLIND' ? ['bolt' => [$me['x'], $me['y'], $tx, $ty, $depth, $s['icon'] ?? 0]] : $fx($tx, $ty)), 'CYAN');
            $out['hits'][] = [$k, ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
            return $special;
        }

        // dead man's gold: bones turn into gold
        if ($key === 'DEAD_MANS_GOLD') {
            $i = $level->idx($tx, $ty);
            if (!Fields::prop($level->fg[$i], 'hasBones')) {
                $say('MESSAGE_1049', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                if ($level->fg[$i] === F('WATER_SKELETON')) $level->setTile($tx, $ty, F('WATER_GOLD'));
                else $level->setTile($tx, $ty, $level->floorType, F('GOLD'));
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
            }
            return $special;
        }

        // ---- wither (half the life, a monster with 1 left dies), poison bolt, steal water (plants only)
        if ($key === 'WITHER' || $key === 'POISON_BOLT' || $key === 'STEAL_WATER') {
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $k = "$tx,$ty";
            $def = Monsters::get($mon['kind']);
            if ($key === 'STEAL_WATER' && !Monsters::hasType($def, 'PLANT')) {
                $say('MESSAGE_0601', null, 'BLUE');
                return $special;
            }
            $say('#s', $named($key === 'POISON_BOLT' ? ['bolt' => [$me['x'], $me['y'], $tx, $ty, $depth, $s['icon'] ?? 0]] : $fx($tx, $ty)), 'CYAN');
            if (self::resisted($monsters[$k], $say)) return $special;
            $m = &$monsters[$k];
            if ($key === 'WITHER') {
                if (intdiv($m['hp'], 2) > 0) {
                    $m['hp'] = intdiv($m['hp'], 2);
                    $out['hits'][] = [$k, ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
                } else {
                    $r = Combat::slay($c, $m, $depth);
                    foreach ($r['events'] as $e) $out['events'][] = $e;
                    $m['dead'] = true;
                    $out['hits'][] = [$k, $r];
                }
            } elseif ($key === 'POISON_BOLT') {                   // MonsterAddPoison
                $amount = $special * self::power($c, $key) * $s['duration'] * self::weaving($c) + 5;
                $resist = $def['resist']['poison'];
                if ($resist >= 100) {
                    $say('MESSAGE_0456', null, 'GREEN');
                } else {
                    $exact = $amount * (100 - $resist);         // in hundredths: the fraction makes one more in so many percent
                    $m['poison'] = ($m['poison'] ?? 0) + intdiv($exact, 100) + (rnd(99) < $exact % 100 ? 1 : 0);
                    $out['hits'][] = [$k, ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
                }
            } else {                                            // steal water: true damage, twice as much to drink
                $damage = (rnd($special * self::power($c, $key) + 1) + 1) * self::weaving($c);
                $hp = $m['hp'];
                unset($m);
                self::hitMonster($me, $monsters, $k, $damage, 'TRUE', $out);
                if (!empty($monsters[$k]['dead']) || $monsters[$k]['hp'] !== $hp) Inventory::drink($c, $damage * 2);
            }
            return $special;
        }

        // ---- cloud of death: monsters on the target and the 8 tiles around with less than 3 x power life die
        if ($key === 'CLOUD_OF_DEATH') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $limit = $special * self::power($c, $key) * 3 * self::weaving($c);
            $say('#s', $named(['area' => [$tx, $ty, $depth, $s['icon'] ?? 0, 1]]), 'CYAN');
            for ($ox = -1; $ox <= 1; $ox++) for ($oy = -1; $oy <= 1; $oy++) {
                $k = ($tx + $ox) . ',' . ($ty + $oy);
                if (!isset($monsters[$k]) || !empty($monsters[$k]['dead']) || Combat::resistsMagic($monsters[$k])) continue;
                if ($monsters[$k]['hp'] >= $limit) continue;
                $r = Combat::slay($c, $monsters[$k], $depth);
                foreach ($r['events'] as $e) $out['events'][] = $e;
                $monsters[$k]['dead'] = true;
                $out['hits'][] = [$k, $r];
            }
            return $special;
        }

        // ---- neutralize poison: poison clouds around the target are gone (5 + 2 x power of them)
        if ($key === 'NEUTRALIZE_POISON') {
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $count = 5 + self::power($c, $key) * $special * 2 * self::weaving($c);
            $say('#s', $named(['area' => [$tx, $ty, $depth, $s['icon'] ?? 0, 2]]), 'CYAN');
            foreach (self::circle(12 * $count) as [$dx, $dy]) {
                [$x, $y] = [$tx + $dx, $ty + $dy];
                if (!$level->inBounds($x, $y) || $level->fg[$level->idx($x, $y)] !== F('POISONEOUS')) continue;
                $level->setTile($x, $y, $level->bg[$level->idx($x, $y)]);
                if (--$count === 0) break;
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
                $damage = (rnd($p) + $p) * self::weaving($c);
                $def = Monsters::get($mon['kind']);
                $say('#s', $named($fx($tx, $ty)), 'CYAN');         // sog(): the dark pull on the target
                if (!Monsters::hasType($def, 'UNDEAD') && !Monsters::hasType($def, 'CONSTRUCT') && !Monsters::hasType($def, 'GHOST')) {
                    if (!Combat::resistsMagic($mon)) {
                        $damage = min($damage, $mon['hp']);
                        self::hitMonster($me, $monsters, "$tx,$ty", $damage, 'MAGIC', $out);
                        $c['life'] = min(Character::maxLife($c), $c['life'] + $damage);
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

        // mental bolt: power .. 3 x power magic damage (x special)
        if ($key === 'MENTAL_BOLT') {
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $p = $special * self::power($c, $key);
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                if (!self::resisted($mon, $say)) self::hitMonster($me, $monsters, "$tx,$ty", (rnd($p * 2) + $p) * self::weaving($c), 'MAGIC', $out);
            }
            return $special;
        }

        // balance: twice the caster's lost life as true damage
        if ($key === 'BALANCE') {
            if (!$visible) {
                $say('MESSAGE_1049', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named(['bolt' => [$me['x'], $me['y'], $tx, $ty, $depth, $s['icon'] ?? 0]]), 'CYAN');
                $lost = Character::maxLife($c) - $c['life'];
                if (!self::resisted($mon, $say) && $lost > 0) self::hitMonster($me, $monsters, "$tx,$ty", 2 * $lost, 'TRUE', $out);
            }
            return $special;
        }

        // dimensional swap: caster and monster change places
        if ($key === 'DIMENSIONAL_SWAP') {
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special && !self::resisted($mon, $say)) {
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                $m = $monsters["$tx,$ty"];
                unset($monsters["$tx,$ty"]);
                [$m['x'], $m['y']] = [$me['x'], $me['y']];
                $monsters["{$m['x']},{$m['y']}"] = $m;
                [$me['x'], $me['y']] = [$tx, $ty];
                $out['hits'][] = ["{$m['x']},{$m['y']}", ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
                $out['moved'] = true;
            }
            return $special;
        }

        // nexus: a pentagram with 2 charges on an empty tile
        if ($key === 'NEXUS') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                if ($level->isEmpty($tx, $ty) && !$mon) $level->setTile($tx, $ty, $level->bg[$level->idx($tx, $ty)], F('NEXUS'), 2);
            }
            return $special;
        }

        // genocide: this kind of monster vanishes from every level of the game and never comes back
        if ($key === 'GENOCIDE') {
            $def = $mon ? Monsters::get($mon['kind']) : null;
            if (!$visible || Monsters::hasTrait($def, 'UNIQUE') || Monsters::hasTrait($def, 'BOSSMONSTER')
                || array_filter(['UNDEAD', 'ANGEL', 'DEMON', 'CONSTRUCT'], fn($t) => Monsters::hasType($def, $t))) {
                $say('MESSAGE_0840', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special && !self::resisted($mon, $say)) {
                $say('#m+MESSAGE_0838', Combat::args(['m' => '@' . $def['hash']] + $fx($tx, $ty)), 'RED');
                foreach ($monsters as $k => $m) if ($m['kind'] === $mon['kind']) $monsters[$k]['dead'] = true;
                $out['genocide'] = $mon['kind'];
            }
            return $special;
        }

        // petrify, vacuum, eternal winter: kill a monster outright (not bosses; each has its immune kinds)
        if (in_array($key, ['PETRIFY', 'VACUUM', 'ETERNAL_WINTER'], true)) {
            if (!$visible) {
                $say($key === 'ETERNAL_WINTER' ? 'MESSAGE_1049' : 'MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $def = Monsters::get($mon['kind']);
            $k = "$tx,$ty";
            if (self::resisted($mon, $say)) return $special;
            $immune = match ($key) {
                'PETRIFY' => Monsters::hasTrait($def, 'PETRIFYRESIST') ? 'MESSAGE_0266' : null,
                'VACUUM' => array_filter(['UNDEAD', 'DEMON', 'CONSTRUCT', 'GHOST'], fn($t) => Monsters::hasType($def, $t)) ? 'MESSAGE_0503' : null,
                default => rnd(99) + 1 > 100 - ($def['resist']['cold'] ?? 0) ? 'MESSAGE_0267' : null,
            };
            if (Monsters::hasTrait($def, 'BOSSMONSTER')) $immune = $key === 'ETERNAL_WINTER' ? null : 'MESSAGE_1105';
            if ($key === 'ETERNAL_WINTER' && Monsters::hasTrait($def, 'BOSSMONSTER')) return $special;   // silently
            if ($immune) {
                $say($immune, null, 'BLUE');
                return $special;
            }
            $say('#s', $named($fx($tx, $ty)), 'CYAN');
            $r = Combat::slay($c, $monsters[$k], $depth);
            if ($key !== 'VACUUM') $r['noExplode'] = true;      // KillMonster(*Monster, #True): stone and ice do not explode
            foreach ($r['events'] as $e) $out['events'][] = $e;
            $monsters[$k]['dead'] = true;
            $out['hits'][] = [$k, $r];
            if ($key === 'ETERNAL_WINTER' && $level->isEmpty($tx, $ty)) $level->setTile($tx, $ty, $level->bg[$level->idx($tx, $ty)], F('ICE'));
            return $special;
        }

        // blow away: the wind carries a monster 4 + power / 4 tiles in a random direction
        if ($key === 'BLOW_AWAY') {
            if (!$visible) {
                $say('MESSAGE_0600', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if (!$special) return 0;
            $def = Monsters::get($mon['kind']);
            if (array_filter(['PLANT', 'DEMON', 'GHOST'], fn($t) => Monsters::hasType($def, $t)) || Monsters::hasTrait($def, 'BOSSMONSTER')) {
                $say('MESSAGE_0611', null, 'BLUE');
                return $special;
            }
            if (Monsters::hasTrait($def, 'AIRRESIST')) {
                $say('MESSAGE_0834', null, 'BLUE');
                return $special;
            }
            if (self::resisted($mon, $say)) return $special;
            $dist = (intdiv(self::power($c, $key), 4) + 4 * self::weaving($c)) * $special;
            $angle = deg2rad(rnd(359));
            [$cx, $cy] = [$tx + (int)($dist * cos($angle)), $ty + (int)($dist * sin($angle))];
            foreach (self::circle(200) as [$ox, $oy]) {
                [$x, $y] = [$cx + $ox, $cy + $oy];
                if (!$level->inBounds($x, $y) || $level->isImpassable($x, $y) || isset($monsters["$x,$y"]) || ($x === $me['x'] && $y === $me['y'])) continue;
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                $m = $monsters["$tx,$ty"];
                unset($monsters["$tx,$ty"]);
                [$m['x'], $m['y']] = [$x, $y];
                $monsters["$x,$y"] = $m;
                $out['hits'][] = ["$x,$y", ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
                $out['blown'] = true;
                break;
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
                    elseif (!self::resisted($mon, $say)) self::hitMonster($me, $monsters, "$tx,$ty", (rnd($p) + $p * 2) * self::weaving($c), 'TRUE', $out);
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
        // a giant's body (not its main tile): each further hit this turn does less (AlreadyDamaged)
        if ($k !== "{$monsters[$k]['x']},{$monsters[$k]['y']}") {
            $amount = intdiv($amount, 1 + ($monsters[$k]['bodyHits'] ?? 0));
            $monsters[$k]['bodyHits'] = ($monsters[$k]['bodyHits'] ?? 0) + 1;
        }
        $r = Combat::damageMonster($me['character'], $me['name'], $monsters[$k], $amount, $type, (int)$me['depth']);
        foreach ($r['events'] as $e) $out['events'][] = $e;
        if ($r['killed']) $monsters[$k]['dead'] = true;
        $out['hits'][] = [$k, $r];
    }

    /**
     * DamageTile: hurts the monster on the tile (unless it resists the magic) and burns, freezes
     * or blows away what the damage destroys.
     */
    public static function damageTile(array &$me, Level $level, array &$monsters, int $x, int $y, int $amount, string $type, bool $magic, array &$out): void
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
     * Spells of sight and of the level itself: the automap spells, vanish, star money, rain, aurora,
     * exorcism, midas touch; with a target: freeze water, lava to rock, dig treasure.
     * @return ?int null if the spell is none of them, else as effect()
     */
    private static function exploration(array &$me, string $key, ?array $target, Level $level, array &$monsters, callable $say,
                                        array &$out, callable $named, callable $fx): ?int
    {
        $c = &$me['character'];
        $s = self::spell($key);
        $depth = (int)$me['depth'];

        // DisplayAutomap: the browser shows the map in that mode; star sight explores the whole level
        if (isset(self::MAP[$key])) {
            $special = self::castSuccess($c, $key, $say);
            if ($special) $say('#s', $named($fx($me['x'], $me['y']) + ['map' => self::MAP[$key]]), 'CYAN');
            return $special;
        }

        // vanish: to a random free tile of the level
        if ($key === 'VANISH') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                do {
                    $x = rnd($level->size - 3) + 2;
                    $y = rnd($level->size - 3) + 2;
                } while ($level->isImpassable($x, $y));
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
                [$me['x'], $me['y']] = [$x, $y];
                $out['moved'] = true;
            }
            return $special;
        }

        // star money: gold falls on (1 + power / 2 + 1) x special free tiles around the caster
        if ($key === 'STAR_MONEY') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($me['x'], $me['y'])), 'YELLOW');
                $power = $special * (1 + intdiv(self::power($c, $key), 2) + self::weaving($c));
                $gain = 4;
                for ($i = 1; $i <= $power; $i++) {
                    $found = null;
                    for ($count = 1; $count <= 1000; $count++) {
                        [$dx, $dy] = self::neighbour(rnd($power * $gain));
                        $x = $me['x'] + $dx;
                        $y = $me['y'] + $dy;
                        if (!$level->inBounds($x, $y)) $gain++;   // too close to the border: a wider circle
                        elseif ($level->isEmpty($x, $y)) { $found = [$x, $y]; break; }
                    }
                    if (!$found) break;
                    if ($level->getBg(...$found) !== F('LAVA')) $level->setTile($found[0], $found[1], $level->getBg(...$found), F('GOLD'));
                }
            }
            return $special;
        }

        // rain: every fire of the level goes out, trickles to drink from appear (power x 5 x special)
        if ($key === 'RAIN') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($me['x'], $me['y'])), 'CYAN');
                $fires = [F('FIRE1'), F('FIRE2'), F('CAMPFIRE')];
                for ($i = 0, $n = count($level->fg); $i < $n; $i++) {
                    if (in_array($level->fg[$i], $fires, true)) $level->fg[$i] = 0;
                }
                $count = $special * self::power($c, $key) * 5 * self::weaving($c);
                for ($i = 0; $i < $count; $i++) {
                    for ($try = 1; $try <= 1000; $try++) {
                        $x = rnd($level->size - 3) + 2;
                        $y = rnd($level->size - 3) + 2;
                        if ($level->isEmpty($x, $y)) break;
                    }
                    $bg = $level->getBg($x, $y);
                    if ($try <= 1000 && !Fields::prop($bg, 'water') && $bg !== F('LAVA') && $bg !== F('LAVA_FLOOR')) {
                        $level->setTile($x, $y, $bg, F('TRICKLE'));
                    }
                }
            }
            return $special;
        }

        // aurora: the monsters around go blind (not those resisting magic, immune to blindness, plants)
        if ($key === 'AURORA') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named(['area' => [$me['x'], $me['y'], $depth, $s['icon'] ?? 0, 7]]), 'CYAN');
                $duration = (int)($special * $s['duration'] * self::durationFactor($c));
                foreach ($monsters as $k => &$m) {
                    if (abs($m['x'] - $me['x']) > 7 || abs($m['y'] - $me['y']) > 7) continue;
                    $def = Monsters::get($m['kind']);
                    if (Combat::resistsMagic($m) || Monsters::hasTrait($def, 'BLINDIMMUNE') || Monsters::hasType($def, 'PLANT')) continue;
                    $m['status'] = Monsters::STATUS_BLIND;
                    $m['duration'] = $duration;
                    $out['hits'][] = [$k, ['events' => [], 'killed' => false, 'gold' => 0, 'dropGold' => false, 'hit' => true]];
                }
                unset($m);
            }
            return $special;
        }

        // exorcism: every undead among the 20 + special x power x 8 nearest tiles is destroyed
        if ($key === 'EXORCISM') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named(['area' => [$me['x'], $me['y'], $depth, $s['icon'] ?? 0, 3]]), 'CYAN');
                foreach (self::circle(20 + $special * self::power($c, $key) * self::weaving($c) * 8) as [$dx, $dy]) {
                    $k = ($me['x'] + $dx) . ',' . ($me['y'] + $dy);
                    if (!isset($monsters[$k]) || !Monsters::hasType(Monsters::get($monsters[$k]['kind']), 'UNDEAD')) continue;
                    $r = Combat::slay($c, $monsters[$k], $depth);
                    foreach ($r['events'] as $e) $out['events'][] = $e;
                    $monsters[$k]['dead'] = true;
                    $out['hits'][] = [$k, $r];
                }
            }
            return $special;
        }

        // midas touch (vergolden): the sacrificed item turns into gold (PlayerFindGold)
        if ($key === 'MIDAS_TOUCH') {
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                if (Curses::has($c, 'DES_LEPRECHAUN')) {
                    $say('MESSAGE_0007', null, 'GREY');
                } else {
                    $amount = 1 + intdiv(rnd(255) * (50 + Character::luck($c)), 512);
                    $me['gold'] += $amount;
                    $say('#s: +MESSAGE_0006+#x+MESSAGE_0008', $named($fx($me['x'], $me['y']) + ['x' => (string)$amount]), 'YELLOW');
                }
            }
            return $special;
        }

        if (!in_array($key, ['FREEZE_WATER', 'LAVA_TO_ROCK', 'DIG_TREASURE'], true)) return null;
        if (!$target) throw new GameError('Ziel fehlt');
        [$tx, $ty] = [(int)$target[0], (int)$target[1]];
        if (!self::inSight($level, $me['x'], $me['y'], $tx, $ty)) {
            $say('MESSAGE_0233', null, 'BLUE');
            return -1;
        }

        // freeze water: the water there and around it (power x 4 x special tiles) turns into ice to walk on
        if ($key === 'FREEZE_WATER') {
            if (!in_array($level->getBg($tx, $ty), [F('WATER'), F('WATERMONSTER')], true)) {
                $say('MESSAGE_0952', null, 'BLUE');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                foreach (self::circle(self::power($c, $key) * 4 * self::weaving($c) * $special) as [$dx, $dy]) {
                    if ($level->inBounds($tx + $dx, $ty + $dy) && $level->getBg($tx + $dx, $ty + $dy) === F('WATER')) {
                        $level->setTile($tx + $dx, $ty + $dy, F('FROZEN_WATER'), $level->getFg($tx + $dx, $ty + $dy));
                    }
                }
            }
            return $special;
        }

        // lava to rock: the lava there and around it ((power x 2 + 4) x special tiles) cools down
        if ($key === 'LAVA_TO_ROCK') {
            if ($level->getBg($tx, $ty) !== F('LAVA')) {
                $say('MESSAGE_1049', null, 'RED');
                return -1;
            }
            $special = self::castSuccess($c, $key, $say);
            if ($special) {
                $say('#s', $named($fx($tx, $ty)), 'CYAN');
                foreach (self::circle((self::power($c, $key) * 2 + 4 * self::weaving($c)) * $special) as [$dx, $dy]) {
                    if ($level->inBounds($tx + $dx, $ty + $dy) && $level->getBg($tx + $dx, $ty + $dy) === F('LAVA')) {
                        $level->setTile($tx + $dx, $ty + $dy, F('CAVE2_EMPTY'), $level->getFg($tx + $dx, $ty + $dy));
                    }
                }
            }
            return $special;
        }

        // dig treasure: a found hidden treasure (or an unmarked grave) is dug up from afar (Dig_Treasure)
        $fg = $level->getFg($tx, $ty);
        if ($fg !== F('HIDDEN_TREASURE2') && $fg !== F('UNMARKED_GRAVE')) {
            $say('MESSAGE_1049', null, 'RED');
            return -1;
        }
        $special = self::castSuccess($c, $key, $say);
        if ($special) {
            $i = $level->idx($tx, $ty);
            $level->setTile($tx, $ty, $level->floorType, $level->stat1[$i], $level->stat2[$i]);
            $say('#s: +MESSAGE_0248', $named($fx($tx, $ty)), 'YELLOW');
        }
        return $special;
    }

    /** Destroy_Boulder (itemtest.pbi): what a broken boulder leaves - stones, steel balls or an emerald */
    public static function boulderLoot(int $depth): array
    {
        $roll = rnd(99);
        $id = $roll <= 6 ? Items::randomOfType('EMERALD', true, $depth) : Items::id($roll <= 26 ? 'STAHLKUGELN' : 'STEINE');
        return Items::spawn($id);
    }

    /** neighbour(j): the j-th nearest tile offset (0 = the centre) */
    private static function neighbour(int $j): array
    {
        self::circle(0);
        return self::$ring[min($j, count(self::$ring) - 1)];
    }

    /**
     * neighbour() + NeighbourRoundUp: the $count nearest tiles (the caster's own first),
     * rounded up so that a ring of equal distance is never cut.
     * @return array [dx, dy] offsets
     */
    private static ?array $ring = null;

    private static function circle(int $count): array
    {
        if (self::$ring === null) {
            $list = [];
            for ($dx = -10; $dx <= 10; $dx++) for ($dy = -10; $dy <= 10; $dy++) $list[] = [$dx, $dy];
            usort($list, fn($a, $b) => ($a[0] ** 2 + $a[1] ** 2) <=> ($b[0] ** 2 + $b[1] ** 2));
            self::$ring = $list;
        }
        $list = self::$ring;
        $n = min($count, count($list) - 1);
        $r2 = $list[$n][0] ** 2 + $list[$n][1] ** 2;
        return array_values(array_filter($list, fn($o) => $o[0] ** 2 + $o[1] ** 2 <= $r2));
    }
}
