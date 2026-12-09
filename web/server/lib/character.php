<?php
// Character creation: skill selection rules (skills.pbi AddSkill/locken) and starting
// attributes (SpawnPlayer in laby.pb + InitializePlayer in advance.pbi).
// and starting equipment (InitializePlayer).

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
    /** SelectApperance: pieces 0..27 */
    public const APPEARANCES = 28;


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

    /** Power of an active enchantment (0 if none, or before magic.php is loaded) */
    private static function ench(array $c, string $spell): int
    {
        return class_exists('Magic') ? Magic::enchantment($c, $spell) : 0;
    }

    /** PlayerHasCurse (init_curses.pbi): turns left, 0 if not cursed */
    private static function curse(array $c, string $key): int
    {
        return class_exists('Curses') ? Curses::has($c, $key) : 0;
    }

    /** PlayerGetLuck: luck spell and blessings of the stars on top, the curse of Fortuna takes 10 */
    public static function luck(array $c): int
    {
        return $c['luck'] + self::ench($c, 'LUCK_SPELL') + self::ench($c, 'BLESSINGS_OF_THE_STARS')
            - (self::curse($c, 'FORTUNA') ? 10 : 0);
    }

    /** PlayerGetDexterity: concentration and blessings of the stars on top; 1 under the curse of Artemis or as a chicken */
    public static function dexterity(array $c): int
    {
        if (self::curse($c, 'DER_ARTEMIS') || self::curse($c, 'CHICKEN')) return 1;
        return $c['dexterity'] + self::ench($c, 'CONCENTRATION') + self::ench($c, 'BLESSINGS_OF_THE_STARS');
    }

    /** PlayerGetStrength: earthen strength on top; 1 when weakened or a chicken */
    public static function strength(array $c): int
    {
        if (self::curse($c, 'WEAKNESS') || self::curse($c, 'CHICKEN')) return 1;
        return $c['strength'] + self::ench($c, 'EARTHEN_STRENGTH') + self::ench($c, 'BLESSINGS_OF_THE_STARS');
    }

    /** PlayerGetMaxLife: the curse of Hex keeps the life where it is (no healing), a chicken has 1 */
    public static function maxLife(array $c): int
    {
        if (self::curse($c, 'HEX')) return $c['life'];
        if (self::curse($c, 'CHICKEN')) return 1;
        return $c['maxLife'];
    }

    /** PlayerGetMaxMana: the curse of Vexx keeps the mana where it is (none regained) */
    public static function maxMana(array $c): int
    {
        return self::curse($c, 'VEXX') ? $c['mana'] : $c['maxMana'];
    }

    /** PlayerGetPerception: witch sight and blessings of the stars on top */
    public static function perception(array $c): int
    {
        return $c['perception'] + self::ench($c, 'WITCH_SIGHT') + self::ench($c, 'BLESSINGS_OF_THE_STARS');
    }

    /**
     * fire_resistance, cold_resistance, ...: the protection spells add their power, at most 100.
     * @param string $type FIRE, COLD (or ICE), LIGHTNING, POISON, MAGIC
     */
    public static function resist(array $c, string $type): int
    {
        [$base, $spell] = match ($type) {
            'FIRE' => [$c['resistFire'], 'FIRESHIELD'], 'COLD', 'ICE' => [$c['resistCold'], 'ICESHIELD'],
            'LIGHTNING' => [$c['resistLightning'] ?? 0, 'PROTECTION_LIGHTNING'], 'POISON' => [$c['resistPoison'], 'POISON_PROTECTION'],
            'MAGIC' => [$c['resistMagic'], 'WARD_AGAINST_MAGIC'], default => [0, null],
        };
        return min(100, $base + ($spell ? self::ench($c, $spell) : 0));
    }

    /**
     * PlayerGetVision (base case) in pixels: area = sqrt(light) + 0.8 (+ song of hope), 24 px per point + 4 px per perception.
     * Same as Game.vision() in the browser.
     */
    public static function vision(array $c): int
    {
        if (self::curse($c, 'BLINDHEIT')) return 20;
        // light spells add the square of their light (PlayerGetVision)
        $light = Inventory::light($c) + (class_exists('Magic') ? Magic::light($c) ** 2 : 0);
        $hope = class_exists('Magic') ? Magic::enchantment($c, 'SONG_OF_HOPE') : 0;     // the song of hope: +1 area
        $sight = (int)floor((sqrt($light) + 0.8 + $hope) * 24 + self::perception($c) * 4);
        if (in_array(Skills::id('NACHTSICHT'), $c['skills'], true)) $sight = (int)floor(32 * sqrt(2 * 5.5 ** 2)) + 1;
        if (in_array(Skills::id('KURZSICHTIG'), $c['skills'], true)) $sight = intdiv($sight, 2);
        return max(20, $sight);
    }

    /**
     * Starting attributes and equipment for a validated skill list.
     * @param array $effects this game's potion and mushroom effects (Items::effects)
     */
    public static function build(array $skillIds, array $effects = []): array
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

        // monster lore (goblinlehre, spinnenlehre, ...), raised by killing monsters
        $c['lore'] = ['GOBLINOID' => 0, 'SPIDER' => 0, 'UNDEAD' => 0, 'ANIMAL' => 0, 'PLANT' => 0, 'DEMON' => 0];
        $c['misses'] = 0;     // ConsecutiveMisses
        $c['dead'] = false;
        $c['hunger'] = 0;
        $c['thirst'] = 0;
        $c['poison'] = 0;

        $c['skills'] = $skillIds;
        // free magic: one spell of every circle reached (SelectFreeMagic for circle 1 .. circle)
        if ($has('FREIE_MAGIE')) $c['freeMagic'] = range(1, $c['circle']);
        self::startingItems($c, $has, $effects);
        $c['pointsLeft'] = Skills::$data['startingPoints'] - array_sum(array_map(fn($id) => Skills::$byId[$id]['cost'], $skillIds));
        return $c;
    }

    /** InitializePlayer: default equipment and the items that skills bring, in the original order */
    private static function startingItems(array &$c, callable $has, array $effects): void
    {
        $c['inventory'] = [];
        $c['known'] = [];
        $give = function (string $key, int $amount = -1, bool $equip = false) use (&$c): void {
            $slot = Inventory::add($c, Items::spawn(Items::id($key), $amount));
            if ($equip && $slot !== null && !$c['inventory'][$slot]['equipped']) Inventory::toggleEquip($c, $slot);
        };
        $potion = fn(string $spell) => array_search($spell, array_filter($effects, fn($s, $id) => Items::get($id)['type'] === 'POTION', ARRAY_FILTER_USE_BOTH), true);

        if (!$has('ARM')) {
            $give('FACKEL1', 5);
            $give($has('VEGETARIAN') ? 'TOFU' : 'HUEHNCHEN', 3);
            $give('WASSERSCHLAUCH');
            $give('WASSERSCHLAUCH');
            $give('DAGGER', -1, !$has('WAFFENLOSER_KAMPF') && !$has('SCHWACHE_ARME'));
            if (!$has('CLUMSY')) {
                $give('SCHLEUDER', -1, !$has('BOGENSCHIESSEN'));
                $give('STEINE', 20, !$has('BOGENSCHIESSEN'));
            }
            $id = $potion('TRUE_HEALING');
            if ($id !== false) {
                Inventory::add($c, Items::spawn($id, 3));
                $c['known'][] = $id;
            }
        } else {
            $give('CANDLE', 2);   // Poverty: candles to survive on
        }
        if ($has('SCHATZJAEGER')) {
            $give('SCHAUFEL');
            if (!$has('ARM')) {
                $give('GOLDENER_SCHLUESSEL', 3);
                $give('WHIP', -1, true);
            }
        }
        if ($has('VETERAN')) {
            foreach (['HELM1', 'LEDERRUESTUNG1', 'SCHILD1', 'MORNINGSTAR1', 'HANDSCHUHE1', 'STIEFEL1'] as $key) $give($key, -1, true);
            foreach ($c['lore'] as $type => $v) $c['lore'][$type] = $v + 2;
            $c['trapLore'] = ($c['trapLore'] ?? 0) + 2;
            $c['poisonLore'] = ($c['poisonLore'] ?? 0) + 2;
        }
        if ($has('PFEILMACHER')) foreach (['PFEIL1', 'PFEIL2', 'PFEILE_SCHWARZ'] as $key) $give($key);
        if ($has('GIFTKENNTNIS')) {
            $c['poisonLore'] = ($c['poisonLore'] ?? 0) + 2;
            foreach ($effects as $id => $spell) {
                if ($spell === 'WEAK_POISON' || $spell === 'STRONG_POISON') $c['known'][] = $id;
            }
            $id = $potion('STRONG_POISON');
            if ($id !== false) Inventory::add($c, Items::spawn($id, 5));
        }
        if ($has('DRUNKEN_MASTER')) foreach (['BIER', 'BRANDY', 'WEIN', 'CIDER', 'MEAD'] as $key) $give($key);
        if ($has('BOGENSCHIESSEN')) {
            $give('BOGEN', -1, true);
            $give('PFEIL', -1, true);
        }
        if ($has('VAMPIRISM')) $give('BLOOD', 3);
        if ($has('SPELUNKER')) {
            $give('LAMPE1');
            $give('OEL', 5);
            $give('SEIL_MAGISCH');
            $give('SPITZHACKE');
            $give('SCHAUFEL');
        }
        $master = $has('WEAPONS_GRANDMASTERY');
        if ($has('SCHWERTKAMPF') || $master) $give('LONGSWORD', -1, true);
        if ($has('AXTKAMPF') || $master) $give('AXE3', -1, true);
        if ($has('SPEERKAMPF') || $master) $give('SPEAR1', -1, true);
        if ($has('HAMMERKAMPF') || $master) $give('HAMMER', -1, true);
        if ($master) $give('SENSE2');
        if ($has('KAMPF_IN_RUESTUNG')) $give('PLATTENPANZER1', -1, true);
        if ($has('WURFWAFFEN')) $give('DAGGER', 5);
        if ($has('SCHLEICHEN')) $give('SLEEPING_POWDER', 12);
        if ($has('UEBERLEBEN')) {
            $give('FALLENWERKZEUG');
            $give('ANGEL');
            $give('HUEHNCHEN');
            $give('KRAEUTER', 5);
        }
        if ($has('RINGMEISTERUNG')) {
            $rings = ['RING2', 'RING_BLAU', 'RING_ROT', 'RING_GRUEN', 'RING1', 'TOTENKOPFRING',
                      'RING_KLEIN1', 'RING_KLEIN2', 'RING_KLEIN3', 'RING_KLEIN4', 'RING_KLEIN5', 'RING_KLEIN6'];
            $give($rings[rnd(11)], -1, true);
        }
        $c['known'] = array_values(array_unique($c['known']));
    }
}

require_once __DIR__ . '/inventory.php';
