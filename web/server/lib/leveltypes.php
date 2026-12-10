<?php
// The special level types of the dungeon (constants.pbi "special Level Types", labyrinth.pbi GenerateLabyrinth,
// monster_random.pbi GenerateSpecialMonster, tiles.pbi GetExitTileID, event_screen.pbi DisplaySpecialLevelText).
//
// From level 10 on every fifth level or so is a special one: the exit of the level above is a teleporter that
// shows what comes. Most are labyrinths with their own floor, walls, music, monsters and furnishing.

require_once __DIR__ . '/fields.php';
require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/monsters.php';

final class LevelTypes
{
    public const ICE_CAVERN = 1;
    public const LAVA_CAVERN = 2;
    public const HALL_OF_THE_DEAD = 3;
    public const GOBLIN_LAIR = 4;
    public const THIEVES_NEST = 5;
    public const FOREST = 6;
    public const HALL_OF_ILLUSIONS = 7;
    public const SPIDERLAIR = 8;
    public const DESERT = 9;
    public const ARCHIPEL = 10;
    public const SWAMP = 11;
    public const CAVES = 12;
    public const LABYRINTH = 13;

    /** The special types that occur (all but the caves, "they are broken") */
    public const BUILT = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];

    /**
     * floor, wall, music (web/music), exit tile of the level above (GetExitTileID), arrival picture (pb/tiles)
     * and text (the language keys of DisplaySpecialLevelText)
     */
    private const STYLE = [
        self::ICE_CAVERN => ['SNOW', 'WALL_WHITE', 'cold', 'TELEPORTER_ICECAVERN', 'fsi5', ['MESSAGE_0157', 'MESSAGE_0158', 'MESSAGE_0159', 'MESSAGE_0160']],
        self::LAVA_CAVERN => ['LAVA_FLOOR', 'CAVE2_WALL', 'darkstar', 'TELEPORTER_LAVACAVERN', 'fsi6', ['MESSAGE_0161', 'MESSAGE_0162', 'MESSAGE_0163', 'MESSAGE_0164']],
        self::HALL_OF_THE_DEAD => [null, 'TOMBSTONE', 'hallsoftheundead', 'TELEPORTER_HALL_UNDEAD', 'fsi4', ['MESSAGE_0165', 'MESSAGE_0166', 'MESSAGE_0167']],
        self::GOBLIN_LAIR => ['CAVE2_EMPTY', 'WALL', 'firesong', 'TELEPORTER_GOBLINCAVE', 'fsi7', ['MESSAGE_0168', 'MESSAGE_0169', 'MESSAGE_0170', 'MESSAGE_0171']],
        self::THIEVES_NEST => ['WOOD_FLOOR', 'WALL5', 'dungeontheme', 'STAIRS_DOWN', 'fsi14', ['MESSAGE_0172', 'MESSAGE_0173', 'MESSAGE_0174']],
        self::FOREST => ['GRASS', 'FOREST_WALL', 'forest', 'TELEPORTER_FOREST', 'fsi8', ['MESSAGE_0201', 'MESSAGE_0202']],
        self::HALL_OF_ILLUSIONS => ['STARS2', 'MOON', 'illusions', 'TELEPORTER_HALL_ILLUSIONS', 'fsi13', ['MESSAGE_0292', 'MESSAGE_0293', 'MESSAGE_0294']],
        self::SPIDERLAIR => ['CAVE2_EMPTY', 'CAVE2_WALL', 'nerves', 'TELEPORTER_SPIDERLAIR', 'fsi11', ['MESSAGE_0295', 'MESSAGE_0296', 'MESSAGE_0297']],
        self::DESERT => ['SAND1', 'SAND_HILL', 'anglozulu', 'TELEPORTER_DESERT', 'fsi20', ['MESSAGE_0488', 'MESSAGE_0489', 'MESSAGE_0490']],
        self::ARCHIPEL => ['GRASS', 'WATER', 'ancientstories', 'TELEPORTER_ARCHIPELAGO', 'fsi19', ['MESSAGE_0491', 'MESSAGE_0492', 'MESSAGE_0493']],
        self::SWAMP => ['SWAMP1', 'SWAMP2', 'ominousintro', 'TELEPORTER_SWAMP', 'fsi18', ['MESSAGE_0504', 'MESSAGE_0505', 'MESSAGE_0506']],
        self::CAVES => ['CAVE2_EMPTY', 'CAVE2_WALL', 'dungeontheme', 'TELEPORTER_CAVES', null, []],
    ];

    /** GenerateSpecialMonster: the monsters of a type, each equally likely (whatever the dungeon level) */
    private const MONSTERS = [
        self::ICE_CAVERN => ['stonegolem', 'frostdemon', 'bluedragon', 'icegrapplevines', 'icegiant', 'mammoth'],
        self::LAVA_CAVERN => ['magmalizard', 'purpleworm', 'stonegolem', 'phoenix', 'firedemon', 'reddragon', 'firegrapplevines', 'djinn', 'youngreddragon'],
        self::THIEVES_NEST => ['thief', 'ninja', 'evilhero', 'brigand', 'masterthief', 'orcthief', 'goblinassassin'],
        self::FOREST => ['darkwolf', 'grapplevines', 'giantsnake', 'giantmosquito', 'sabertoothtiger', 'unicorn', 'centaur', 'mammoth', 'fox'],
        self::HALL_OF_ILLUSIONS => ['apprenticewizard', 'will-o-the-whisp', 'invisiblestalker', 'witch', 'shadow', 'phantom', 'masterillusionist', 'kobold', 'djinn'],
        self::SPIDERLAIR => ['giantspider', 'jumpingspider', 'tarantula', 'giantbirdspider', 'giantcrossspider'],
        self::DESERT => ['vulture', 'giantsnake', 'giantant', 'giantscorpion', 'hornedlizard', 'sandman', 'djinn'],
        self::SWAMP => ['grapplevines', 'giantsnake', 'giantmaggot', 'monstrousturtle', 'giantlizard', 'zombie', 'will-o-the-whisp',
                        'giantmosquito', 'mummy', 'hornedtoad', 'poisonousgrapplevines', 'poisonoussuffocator', 'poisonousbeetle'],
    ];

    /** The boss of a type, placed in the lower right quarter (labyrinth.pbi "Place Spider Queen" etc.) */
    public const BOSS = [
        self::SPIDERLAIR => 'monsters/spiderqueen/',
        self::GOBLIN_LAIR => 'monsters/goblinking/',
        self::HALL_OF_THE_DEAD => 'monsters/lordoftheundead/',
    ];

    public static function isSpecial(int $type): bool
    {
        return $type !== self::LABYRINTH && isset(self::STYLE[$type]);
    }

    /** [floor, wall] tile ids; null keeps the labyrinth's */
    public static function tiles(int $type): array
    {
        $s = self::STYLE[$type] ?? null;
        return [$s && $s[0] ? F($s[0]) : null, $s && $s[1] ? F($s[1]) : null];
    }

    public static function music(int $type): ?string
    {
        return self::STYLE[$type][2] ?? null;
    }

    /** GetExitTileID: what the way down looks like when it leads to a level of this type */
    public static function exitTile(int $type): int
    {
        return isset(self::STYLE[$type]) ? F(self::STYLE[$type][3]) : F('STAIRS_DOWN');
    }

    /** The arrival screen (DisplaySpecialLevelText): picture and the language keys of its text */
    public static function arrival(int $type): ?array
    {
        $s = self::STYLE[$type] ?? null;
        if (!$s || !$s[4]) return null;
        return ['pic' => "../pb/tiles/{$s[4]}.jpg", 'text' => $s[5]];
    }

    /** Whether a tile is a way down: the stairs or one of the level teleporters */
    public static function isExit(int $fg): bool
    {
        if ($fg === F('STAIRS_DOWN')) return true;
        foreach (self::STYLE as $s) if (F($s[3]) === $fg) return true;
        return false;
    }

    /**
     * CreateNewLevel, "Determine what the next level will be like": from level 10 on 20 % a special level
     * (1 + Random(#NR_OF_LEVELTYPES - 2): all but the caves, "they are broken"), unless the next staff piece is due
     * here or above.
     */
    public static function next(int $depth, int $staffNext, int $staffNumber): int
    {
        if ($depth < 10 || !($depth < $staffNext || $staffNumber > 8) || rnd(99) >= 20) return self::LABYRINTH;
        return 1 + rnd(10);
    }

    /** World\Outdoor: the desert and the archipelago lie under the open sky (daylight) */
    public static function outdoor(int $type): bool
    {
        return $type === self::DESERT || $type === self::ARCHIPEL;
    }

    /** Does GenerateSpecialMonster have a case of its own for the type (else it is any land monster)? */
    public static function hasOwnMonsters(int $type): bool
    {
        return isset(self::MONSTERS[$type]) || in_array($type, [self::HALL_OF_THE_DEAD, self::GOBLIN_LAIR, self::ARCHIPEL], true);
    }

    /**
     * GenerateSpecialMonster for the types with their own monsters; the hall of the dead and the goblin lair
     * take any undead or goblinoid up to the level (RandomUndeadMonsters, RandomGoblinoidMonsters: no leaders).
     * Monsters wiped out by genocide are not spawned. null: the usual random monster.
     */
    public static function monster(int $type, int $depth): ?array
    {
        if ($type === self::ARCHIPEL) return Monsters::random($depth, false, true);   // GenerateSpecialMonster: a water monster
        if ($type === self::HALL_OF_THE_DEAD) return Monsters::random($depth, false, false, false, 'UNDEAD');
        if ($type === self::GOBLIN_LAIR) return Monsters::random($depth, false, false, false, 'GOBLINOID');
        if (!isset(self::MONSTERS[$type])) return null;
        $list = self::MONSTERS[$type];
        $m = Monsters::find('monsters/' . $list[rnd(count($list) - 1)] . '/');
        return $m && !isset(Monsters::$extinct[$m['hash']]) ? $m : null;
    }

    /**
     * The labyrinth's own floor and walls (Game\LabyrinthWallID, LabyrinthFloorID): plain walls and floor at first,
     * from level 5 on a new look every five levels: one in six the plain wall, else one of four others; one in
     * seven the plain floor, else one of five others. Decided by the game seed, so all levels of a block match.
     */
    public static function labyrinthTiles(int $depth, int $gameSeed): array
    {
        $block = intdiv($depth, 5);
        if ($block === 0) return [F('EMPTY'), F('WALL')];
        rng_seed($gameSeed + $block * 104729);
        $wall = rnd(5) > 4 ? F('WALL') : F('WALL2') + rnd(3);
        $floor = rnd(6) > 5 ? F('EMPTY') : F('FLOOR1') + rnd(4);
        return [$floor, $wall];
    }
}
