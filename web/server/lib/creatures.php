<?php
// Summoned creatures and companions (init_creatures.pbi, SummonCreature in magic.pbi). A creature is an extra
// player in the turn order that its owner steers; its character is built here from the creature's values.

final class Creatures
{
    private static ?array $data = null;

    /** The spells that summon, and where (check_spells.pbi): spell => [creature, FREE_TILE | BONES | NEXUS | SANKTUM] */
    public const SUMMONS = [
        'SUMMON_HOMUNKULUS' => ['HOMUNKULUS', 'FREE_TILE'], 'SUMMON_BIRD' => ['BIRD', 'FREE_TILE'],
        'SUMMON_SKELETT' => ['SKELETON', 'BONES'], 'SUMMON_TODESRITTER' => ['DEATH_KNIGHT', 'BONES'],
        'SUMMON_STARFAERIE' => ['STARFEARIE', 'NEXUS'], 'SUMMON_TIGER' => ['TIGRE', 'NEXUS'],
        'SUMMON_MUMMY' => ['MUMMY', 'BONES'], 'SUMMON_GOLEM' => ['GOLEM', 'NEXUS'], 'SUMMON_SATYR' => ['SATYR', 'NEXUS'],
        'FIREELEMENTAL' => ['FIREELEMENTAL', 'NEXUS'], 'WATERELEMENTAL' => ['WATERELEMENTAL', 'NEXUS'],
        'SUMMON_DEMON' => ['DEMON', 'NEXUS'], 'SUMMON_ANGEL' => ['ANGEL', 'SANKTUM'], 'SUMMON_DRAGON' => ['DRAGON', 'FREE_TILE'],
        'SUMMON_ELDER_FAY' => ['ELDER_FAY', 'NEXUS'], 'SUMMON_DJINNI' => ['DJINNI', 'FREE_TILE'],
        'DOPPELGANGER' => ['DOPPELGANGER', 'NEXUS'],
    ];

    /** gefaehrte: the companion each teacher tile offers and his price */
    public const COMPANIONS = [1 => ['COMPANION1', 200], 2 => ['COMPANION2', 20], 3 => ['COMPANION3', 200], 4 => ['COMPANION4', 300],
        5 => ['COMPANION5', 300], 6 => ['COMPANION6', 40], 7 => ['COMPANION7', 45], 8 => ['COMPANION8', 400], 9 => ['COMPANION9', 400],
        10 => ['COMPANION10', 80]];

    private static function data(): array
    {
        return self::$data ??= json_decode(file_get_contents(__DIR__ . '/../data/creatures.json'), true, 512, JSON_THROW_ON_ERROR);
    }

    public static function get(string $key): array
    {
        return self::data()['creatures'][$key] ?? throw new RuntimeException("unknown creature $key");
    }

    /**
     * The character of a creature (SummonCreature): its own values; the spell power adds 20 % life, mana and
     * damage per point and 1 to attack, dexterity, strength, speed, perception, luck and power per 2 points.
     * It knows its own skills, those every creature inherits and - from a summoner with the skill - the
     * transferable ones; its spells it casts at 100 %, its duration effects last for ever.
     */
    public static function character(string $key, int $power, array $owner): array
    {
        $d = self::get($key);
        $skills = array_map(fn($k) => Skills::id($k), $d['skills']);
        $summoner = in_array(Skills::id('BESCHWOERER'), $owner['skills'] ?? [], true);
        foreach (self::data()['transferable'] as $skill => $how) {
            $id = Skills::id($skill);
            if (in_array($id, $owner['skills'] ?? [], true) && ($how === 2 || ($summoner && !$d['companion']))) $skills[] = $id;
        }
        $skills = array_values(array_unique($skills));
        $c = Character::build($skills);
        $c['inventory'] = [];
        $c['known'] = $summoner && !$d['companion'] ? ($owner['known'] ?? []) : [];
        $bonus = $power ? 1.0 + $power / 5.0 : 1.0;
        $life = (int)($d['life'] * $bonus);
        $mana = (int)($d['mana'] * $bonus);
        $add = intdiv($power, 2);
        $c = array_merge($c, [
            'creature' => $key,
            'life' => $life, 'maxLife' => $life, 'lifeLimit' => max($life, $c['lifeLimit'] ?? $life),
            'mana' => $mana, 'maxMana' => $mana,
            'attack' => $d['attack'] + $add, 'strength' => $d['strength'] + $add, 'dexterity' => $d['dexterity'] + $add,
            'perception' => $d['perception'] + $add, 'luck' => $d['luck'] + $add, 'power' => $d['power'] + $add,
            'circle' => $d['circle'], 'speed' => $d['speed'] + $add, 'maxSpeed' => $d['speed'] + $add,
            'creatureDamage' => [(int)($d['min'] * $bonus), (int)($d['max'] * $bonus)],
            'creatureLight' => $d['light'],
            'resistMagic' => $d['resistMagic'], 'resistPoison' => $d['resistPoison'], 'resistFire' => $d['resistFire'],
            'resistCold' => $d['resistCold'], 'resistLightning' => $d['resistLightning'],
            'hunger' => 0, 'thirst' => 0, 'poison' => 0, 'curses' => [], 'levelUps' => 0,
            'explored' => $owner['explored'] ?? [1],
        ]);
        if ($key === 'DOPPELGANGER') {                     // the summoner's own life and body, no spell power bonus
            foreach (['dexterity', 'strength', 'perception', 'luck'] as $stat) $c[$stat] = $owner[$stat];
            [$c['maxLife'], $c['life']] = [$owner['maxLife'], $owner['maxLife']];
            [$c['maxSpeed'], $c['speed']] = [$owner['maxSpeed'], $owner['maxSpeed']];
            $c['lifeLimit'] = max($c['lifeLimit'], $owner['maxLife']);
        }
        foreach (['strength', 'dexterity', 'perception', 'luck', 'power'] as $stat) {
            $c[$stat . 'Limit'] = max($c[$stat . 'Limit'] ?? 0, $c[$stat]);
        }
        $c['enchantments'] = array_map(fn($k) => ['spell' => $k, 'power' => 1, 'duration' => Magic::ENDLESS, 'source' => 999], $d['effects']);
        $c['spellsKnown'] = Magic::initialKnown($c);
        $c['learned'] = [];
        $c['quickbar'] = array_pad([], 10, null);                  // GameService::QUICKBAR
        foreach ($d['spells'] as $n => $spell) {
            $c['spellsKnown'][$spell] = 100;
            $c['learned'][$spell] = 'FREE';
            $c['quickbar'][$n] = $spell;
        }
        return $c;
    }

    /** The row in monsteranim.png (summoned creatures) or characters.png (companions) */
    public static function graphic(string $key): int
    {
        return self::get($key)['graphic'];
    }

    public static function isCompanion(string $key): bool
    {
        return (bool)self::get($key)['companion'];
    }

    /** Drawn like a person (characters.png): companions and the doppelganger */
    public static function looksHuman(string $key): bool
    {
        return self::isCompanion($key) || $key === 'DOPPELGANGER';
    }

    /** get_enchant_creature: the level of the owner's enchant creature spell (1..4), 0 if none */
    public static function enhancement(array $owner): int
    {
        foreach ($owner['enchantments'] ?? [] as $e) {
            if (preg_match('/^ENHANCE_CREATURE_(\d)$/', $e['spell'], $m)) return (int)$m[1];
        }
        return 0;
    }
}
