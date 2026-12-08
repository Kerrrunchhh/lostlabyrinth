<?php
// Character creation: skill selection rules (skills.pbi AddSkill/locken) and starting
// attributes (SpawnPlayer in laby.pb + InitializePlayer in advance.pbi).
// Effects that hand out items are not ported yet (no item system); they only affect stats here.

final class Skills
{
    public static array $data = [];
    /** @var array<int,array> */ public static array $byId = [];
    /** @var array<string,int> */ public static array $ID = [];

    public static function load(): void
    {
        if (self::$data) return;
        self::$data = json_decode(file_get_contents(__DIR__ . '/../data/skills.json'), true, 512, JSON_THROW_ON_ERROR);
        foreach (self::$data['skills'] as $s) self::$byId[$s['id']] = $s;
        self::$ID = self::$data['id'];
    }

    public static function id(string $key): int
    {
        return self::$ID[$key];
    }

    /** Only skills of a real group (1..9) can be picked; group -1 are internal actions. */
    public static function selectable(int $id): bool
    {
        return isset(self::$byId[$id]) && self::$byId[$id]['group'] > 0;
    }
}
Skills::load();

final class Character
{
    public const APPEARANCES = 28;

    /** Starting weapons from init_items.pbi: attri1 attack, attri2 damage, attri3 critical, klasse */
    public const WEAPONS = [
        'DAGGER'       => ['name' => 'ITEM_Dagger', 'class' => 'DAGGER', 'attack' => 0, 'damage' => 1, 'crit' => 5],
        'LONGSWORD'    => ['name' => 'ITEM_Longsword', 'class' => 'LONGBLADE', 'attack' => 1, 'damage' => 4, 'crit' => 5],
        'AXE3'         => ['name' => 'ITEM_Axe_(2H)', 'class' => 'AXE', 'attack' => 1, 'damage' => 8, 'crit' => 6],
        'SPEAR1'       => ['name' => 'ITEM_Spear', 'class' => 'POLEARM', 'attack' => 2, 'damage' => 6, 'crit' => 10],
        'HAMMER'       => ['name' => 'ITEM_War_Hammer_(2H)', 'class' => 'HAMMER', 'attack' => -1, 'damage' => 10, 'crit' => 10],
        'MORNINGSTAR1' => ['name' => 'ITEM_Morning_Star_(1H)', 'class' => 'HAMMER', 'attack' => 0, 'damage' => 7, 'crit' => 15],
    ]; // SelectApperance: pieces 0..27

    /**
     * Validate a skill selection like the original selection screen would allow it.
     * @param int[] $skillIds
     * @return string|null error text, null if valid
     */
    public static function validate(array $skillIds): ?string
    {
        $skillIds = array_values(array_unique(array_map('intval', $skillIds)));
        $known = array_flip($skillIds);
        $points = Skills::$data['startingPoints'];

        foreach ($skillIds as $id) {
            if (!Skills::selectable($id)) return "Fertigkeit $id gibt es nicht";
            $points -= Skills::$byId[$id]['cost'];
        }
        if ($points < 0) return 'Zu wenig Fertigkeitspunkte';

        foreach (Skills::$data['exclusive'] as [$a, $b]) {
            if (isset($known[$a], $known[$b])) return 'Fertigkeiten schließen sich aus: ' . Skills::$byId[$a]['hash'] . ' / ' . Skills::$byId[$b]['hash'];
        }

        // Cannibal and Vampirism require Outcast, Vampirism also Forsaken (AddSkill)
        $outcast = isset($known[Skills::id('AUSGESTOSSEN')]);
        if (isset($known[Skills::id('CANNIBAL')]) && !$outcast) return 'Kannibale braucht Ausgestoßen';
        if (isset($known[Skills::id('VAMPIRISM')]) && (!$outcast || !isset($known[Skills::id('GOTTLOS')]))) {
            return 'Vampirismus braucht Ausgestoßen und Gottlos';
        }
        return null;
    }

    /**
     * PlayerGetVision (base case) in pixels: area = sqrt(light) + 0.8, 24 px per point + 4 px per perception.
     * Same as Game.vision() in the browser.
     */
    public static function vision(array $c): int
    {
        $sight = (int)floor((sqrt($c['light']) + 0.8) * 24 + $c['perception'] * 4);
        if (in_array(Skills::id('NACHTSICHT'), $c['skills'], true)) $sight = (int)floor(32 * sqrt(2 * 5.5 ** 2)) + 1;
        if (in_array(Skills::id('KURZSICHTIG'), $c['skills'], true)) $sight = intdiv($sight, 2);
        return max(20, $sight);
    }

    /** Starting attributes for a validated skill list. */
    public static function build(array $skillIds): array
    {
        $skillIds = array_values(array_unique(array_map('intval', $skillIds)));
        sort($skillIds);
        $has = fn(string $key): bool => in_array(Skills::id($key), $skillIds, true);

        // SpawnPlayer (laby.pb)
        $c = [
            'life' => 12, 'maxLife' => 12, 'lifeLimit' => 150, 'lifeGain' => 3,
            'mana' => 12, 'maxMana' => 12, 'manaGain' => 3, 'manaLimit' => 150,
            'attack' => 1,
            'dexterity' => 1, 'dexterityLimit' => 15,
            'strength' => 1, 'strengthLimit' => 15,
            'speed' => 7, 'maxSpeed' => 7, 'speedLimit' => 25,
            'perception' => 1, 'perceptionLimit' => 15,
            'luck' => 1, 'luckLimit' => 15,
            'power' => 1, 'powerLimit' => 15,
            'circle' => 1,
            'resistMagic' => 0, 'resistPoison' => 0, 'resistFire' => 0, 'resistCold' => 0, 'resistLightning' => 0,
        ];

        // InitializePlayer (advance.pbi), stat effects in the original order
        if ($has('COMBAT_TRAINING')) $c['attack'] += 3;
        if ($has('CONSTITUTION')) {
            $c['life'] += 9; $c['maxLife'] += 9; $c['lifeGain'] = 4; $c['lifeLimit'] += 50;
        }
        if ($has('STRENGTH')) { $c['strength'] += 3; $c['strengthLimit'] += 5; }
        if ($has('PATHFINDING')) $c['maxSpeed'] += 2;
        if ($has('ZAUBERFUERST')) $c['power'] += 2;
        if ($has('ANFUEHRER')) $c['attack'] += 2;
        if ($has('GEWANDTHEIT')) { $c['dexterity'] += 3; $c['dexterityLimit'] += 5; }
        if ($has('CLUMSY')) $c['dexterityLimit'] -= 5;
        if ($has('MAGIELEHRE')) $c['circle'] += 3;
        if ($has('NATIVE_MAGIE')) $c['circle'] += 1;
        if ($has('ZAUBERMACHT')) { $c['power'] += 3; $c['powerLimit'] += 5; }
        if ($has('MAGIERESISTENZ')) $c['resistMagic'] += 70;
        if ($has('MAGIESCHWAECHE')) $c['resistMagic'] = -100;
        if ($has('GIFTRESISTENZ')) $c['resistPoison'] += 70;
        if ($has('GIFTSCHWAECHE')) $c['resistPoison'] = -100;
        if ($has('RESIST_FIRE')) $c['resistFire'] += 50;
        if ($has('RESIST_COLD')) $c['resistCold'] += 50;
        if ($has('RESIST_LIGHTNING')) $c['resistLightning'] += 50;
        if ($has('VAMPIRISM')) { $c['resistPoison'] += 30; $c['resistCold'] += 50; $c['resistFire'] -= 100; }
        if ($has('MANA')) { $c['mana'] = 21; $c['maxMana'] = 21; $c['manaGain'] = 4; $c['manaLimit'] = 200; }
        if ($has('NATURAL_MANA')) { $c['mana'] += 2; $c['maxMana'] += 2; }
        if ($has('WAHRNEHMUNG')) { $c['perception'] += 3; $c['perceptionLimit'] += 5; }
        if ($has('KURZSICHTIG')) $c['perceptionLimit'] -= 5;
        if ($has('SWIFT')) { $c['speed'] += 4; $c['maxSpeed'] += 4; $c['speedLimit'] += 5; }
        if ($has('GLUECK')) { $c['luck'] += 3; $c['luckLimit'] += 5; }
        if ($has('ELFENBLUT')) {
            $c['attack']++; $c['strength']++; $c['dexterity']++; $c['perception']++; $c['luck']++;
            if (!$has('NO_MAGIC')) $c['power']++;
            $c['resistMagic'] += 20;
        }
        if ($has('SCHWACH')) { $c['life'] = 10; $c['maxLife'] = 10; $c['lifeGain'] = 2; $c['lifeLimit'] = 50; }
        if ($has('GERINGES_MANA')) { $c['mana'] = 3; $c['maxMana'] = 3; $c['manaGain'] = 2; $c['manaLimit'] = 50; }
        if ($has('NO_MAGIC')) { $c['mana'] = 0; $c['maxMana'] = 0; $c['manaLimit'] = 0; $c['manaGain'] = 0; $c['power'] = 0; }
        if ($has('UNLUCKY')) { $c['luck'] -= 3; $c['luckLimit'] -= 10; }

        // speed/life/mana start at their maximum (end of InitializePlayer)
        $c['speed'] = $c['maxSpeed'];
        $c['life'] = $c['maxLife'];
        $c['mana'] = $c['maxMana'];

        // Starting light source: a torch (3*3), with Poverty only candles (2*2).
        // TODO: becomes an inventory item once items are ported.
        $c['light'] = $has('ARM') ? 2 * 2 : 3 * 3;

        // Starting weapon (InitializePlayer: default equipment, Veteran, weapon skills; the last equipped wins).
        // TODO: becomes an inventory item once items are ported.
        $c['weapon'] = null;
        if (!$has('ARM') && !$has('WAFFENLOSER_KAMPF') && !$has('SCHWACHE_ARME')) $c['weapon'] = self::WEAPONS['DAGGER'];
        if ($has('VETERAN')) $c['weapon'] = self::WEAPONS['MORNINGSTAR1'];
        $master = $has('WEAPONS_GRANDMASTERY');
        if ($has('SCHWERTKAMPF') || $master) $c['weapon'] = self::WEAPONS['LONGSWORD'];
        if ($has('AXTKAMPF') || $master) $c['weapon'] = self::WEAPONS['AXE3'];
        if ($has('SPEERKAMPF') || $master) $c['weapon'] = self::WEAPONS['SPEAR1'];
        if ($has('HAMMERKAMPF') || $master) $c['weapon'] = self::WEAPONS['HAMMER'];

        // monster lore (goblinlehre, spinnenlehre, ...), raised by killing monsters
        $c['lore'] = ['GOBLINOID' => 0, 'SPIDER' => 0, 'UNDEAD' => 0, 'ANIMAL' => 0, 'PLANT' => 0, 'DEMON' => 0];
        $c['misses'] = 0;     // ConsecutiveMisses
        $c['dead'] = false;

        $c['skills'] = $skillIds;
        $c['pointsLeft'] = Skills::$data['startingPoints'] - array_sum(array_map(fn($id) => Skills::$byId[$id]['cost'], $skillIds));
        return $c;
    }
}
