<?php
// Level modifiers (constants.pbi #LEVELMOD_*, levels.pbi SetLevelMods / HasLevelMod, event_screen.pbi
// levelmodtext): from level 26 on a labyrinth level may have up to three of them - magical darkness, fierce traps,
// many monsters, no nexus, no sanctum, ambushes, poison fog, extreme heat or cold, alert monsters, secret doors,
// mana drain, indestructible walls, no teleporting. Kept in the level's meta as a list.

require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/leveltypes.php';

final class LevelMods
{
    public const MAGICAL_DARKNESS = 1;
    public const FIERCE_TRAPS = 2;
    public const MONSTERS = 3;
    public const NO_NEXUS = 4;          // KEIN_NEXUS
    public const NO_SANCTUM = 5;        // KEIN_SANKTUM
    public const AMBUSHES = 6;          // HINTERHALTE
    public const POISON_FOG = 7;        // GIFTIGER_NEBEL
    public const EXTREME_HOT = 8;
    public const EXTREME_COLD = 9;
    public const ALERTED_MONSTERS = 10;
    public const SECRET_DOORS = 11;     // GEHEIMTUEREN
    public const MANA_DRAIN = 12;       // MANASCHWUND
    public const SOLID_WALLS = 13;      // UNZERSTOERBARE_WAENDE
    public const NO_TELEPORT = 14;      // TELEPORTSPERRE
    public const BLOCKED_EXIT = 15;     // never chosen ("does nothing right now")
    private const COUNT = 15;

    /** For tests: the modifiers every new level gets (null: chosen at random) */
    public static ?array $force = null;

    /** Poison fog, heat, cold and secret doors exclude each other (DeleteEnvironmentMods) */
    private const ENVIRONMENT = [self::POISON_FOG, self::EXTREME_HOT, self::EXTREME_COLD, self::SECRET_DOORS];

    /** levelmodtext: the language keys of each modifier's text on the arrival screen */
    public const TEXT = [
        self::MAGICAL_DARKNESS => ['MESSAGE_0377', 'MESSAGE_0378', 'MESSAGE_0379'],
        self::FIERCE_TRAPS => ['MESSAGE_0380', 'MESSAGE_0381', 'MESSAGE_0382'],
        self::MONSTERS => ['MESSAGE_0383', 'MESSAGE_0384', 'MESSAGE_0385'],
        self::NO_NEXUS => ['MESSAGE_0390', 'MESSAGE_0391'],
        self::NO_SANCTUM => ['MESSAGE_0392', 'MESSAGE_0393'],
        self::AMBUSHES => ['MESSAGE_0394', 'MESSAGE_0395', 'MESSAGE_0396'],
        self::POISON_FOG => ['MESSAGE_0397', 'MESSAGE_0398', 'MESSAGE_0399'],
        self::EXTREME_HOT => ['MESSAGE_0420', 'MESSAGE_0421', 'MESSAGE_0422'],
        self::EXTREME_COLD => ['MESSAGE_0423', 'MESSAGE_0424', 'MESSAGE_0425'],
        self::ALERTED_MONSTERS => ['MESSAGE_0607', 'MESSAGE_0608', 'MESSAGE_0609'],
        self::SECRET_DOORS => ['MESSAGE_0651', 'MESSAGE_0652', 'MESSAGE_0653'],
        self::MANA_DRAIN => ['MESSAGE_0809', 'MESSAGE_0810', 'MESSAGE_0811'],
        self::SOLID_WALLS => ['MESSAGE_0812', 'MESSAGE_0813', 'MESSAGE_0814'],
        self::NO_TELEPORT => ['MESSAGE_0815', 'MESSAGE_0816', 'MESSAGE_0817'],
    ];

    /**
     * GenerateLabyrinth, "Level modifier?": below level 100 one modifier with 1 + (level - 25) x 40 / 75 %;
     * from 100 on Random(100 + (level - 100) x 3) / 60 of them (at most 3). Uses the level's random stream.
     * @param int $type the level type: the special levels have no environment modifiers (and the swamp has no
     *                  indestructible walls; the wild ones no fierce traps)
     */
    public static function choose(int $depth, int $type): array
    {
        if (self::$force !== null) return self::$force;
        if ($depth <= 25) return [];
        if ($depth > 100) $n = min(3, intdiv(rnd(100 + ($depth - 100) * 3), 60));
        else $n = rnd(99) < 1 + intdiv(($depth - 25) * 40, 75) ? 1 : 0;
        if (!$n) return [];
        $pool = range(1, self::COUNT);
        $drop = [self::BLOCKED_EXIT];
        if ($type !== LevelTypes::LABYRINTH) $drop = [...$drop, ...self::ENVIRONMENT];
        if ($type === LevelTypes::SWAMP) $drop[] = self::SOLID_WALLS;
        if (in_array($type, [LevelTypes::SWAMP, LevelTypes::FOREST, LevelTypes::SPIDERLAIR, LevelTypes::ICE_CAVERN,
            LevelTypes::HALL_OF_ILLUSIONS], true)) $drop[] = self::FIERCE_TRAPS;
        $pool = array_values(array_diff($pool, $drop));
        $mods = [];
        for ($i = 0; $i < $n && $pool; $i++) {
            $mod = $pool[rnd(count($pool) - 1)];
            $mods[] = $mod;
            $pool = array_values(array_diff($pool, in_array($mod, self::ENVIRONMENT, true) ? [$mod, ...self::ENVIRONMENT] : [$mod]));
        }
        return $mods;
    }

    /** HasLevelMod */
    public static function has(object $level, int $mod): bool
    {
        return in_array($mod, $level->mods ?? [], true);
    }

    /** levelmodtext: the arrival text of a level's modifiers (language keys), empty without any */
    public static function text(array $mods): array
    {
        $keys = [];
        foreach ($mods as $mod) foreach (self::TEXT[$mod] ?? [] as $k) $keys[] = $k;
        return $keys;
    }
}
