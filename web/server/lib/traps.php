<?php
// Traps: placement in the labyrinth, finding and dodging them.
// Ported from levelgeneration/labyrinth.pbi (trap placement), init_fields.pbi (RandomTrap),
// attributes.pbi (PlayerGetSearchSkill, PlayerGetFindTrapSkill) and traps.pbi (PlayerGetTrapDodgeChance, Traplore).
// What a trap does when it goes off is in GameService::triggerTrap (it changes the level and the monsters).
//
// A trap tile keeps: stat1 = how hard it is to dodge (0..99), stat2 = how hard it is to find (0..99);
// stat2 < 0: found (-1), -2: a persistent trap the player already learned from.

require_once __DIR__ . '/level.php';
require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/inventory.php';
require_once __DIR__ . '/combat.php';
require_once __DIR__ . '/levelmods.php';

final class Traps
{
    /** #TILE_IS_TRAP and friends (constants.pbi) */
    public const IS_TRAP = 1;
    public const RUNETRAP = 2;
    public const DODGABLE = 4;
    public const PERSISTS = 8;
    public const FLYOVER = 16;

    public static function flags(int $fg): int
    {
        return (int)Fields::prop($fg, 'isTrap');
    }

    public static function isTrap(int $fg): bool
    {
        return (self::flags($fg) & self::IS_TRAP) !== 0;
    }

    /** RandomTrap: any trap allowed on this dungeon level (minlevel .. maxlevel) */
    public static function random(int $depth): int
    {
        $allowed = [];
        foreach (Fields::$PROPS as $id => $f) {
            if (!(($f['isTrap'] ?? 0) & self::IS_TRAP) || ($f['minLevel'] ?? 0) <= 0) continue;
            if ($f['minLevel'] > $depth || ($f['maxLevel'] ?? 255) < $depth) continue;
            $allowed[] = $id;
        }
        return $allowed ? $allowed[rnd(count($allowed) - 1)] : 0;
    }

    /**
     * GenerateLabyrinth, "Place Traps": from level 3 on, one trap per 30 free floor tiles
     * (loop 0..count inclusive), on free tiles that are not entrance or exit.
     */
    public static function place(Level $level): void
    {
        if ($level->depth <= 2) return;
        $taken = [];
        foreach ($level->items as $it) $taken[$level->idx($it['x'], $it['y'])] = true;
        $free = [];
        for ($x = 0; $x <= $level->size; $x++) {
            for ($y = 0; $y <= $level->size; $y++) {
                if (($x === $level->entrance['x'] && $y === $level->entrance['y']) || ($x === $level->exit['x'] && $y === $level->exit['y'])) continue;
                $i = $level->idx($x, $y);
                if ($level->bg[$i] === $level->floorType && !$level->fg[$i] && !isset($taken[$i])) $free[] = [$x, $y];
            }
        }
        $count = intdiv(count($free), 30);
        if (LevelMods::has($level, LevelMods::FIERCE_TRAPS)) $count *= 3;      // fierce traps: three times as many
        for ($n = 0; $n <= $count && $free; $n++) {
            $k = rnd(count($free) - 1);                       // GetFreeTile: a random free tile, used up
            [$x, $y] = $free[$k];
            array_splice($free, $k, 1);
            $trap = self::random($level->depth);
            if (!$trap) break;
            $level->setTile($x, $y, $level->floorType, $trap, rnd(99), rnd(99));
        }
    }

    /** PlayerGetFindTrapSkill: perception * 10 - depth + 20, up to 90 % (100 % with trap lore skill) */
    public static function findSkill(array $c, int $depth): int
    {
        $has = fn(string $s) => Inventory::has($c, $s);
        $find = Character::perception($c) * 10 - $depth;
        if (Magic::enchantment($c, 'SENSE_TRAPS')) $find = intdiv($find * 3, 2);   // trap sense: + 50 % of the search skill
        $find += 20;
        $max = 90;
        if ($has('VISIONEN')) $find += 30;
        if ($has('GEFAHREN_SPUEREN')) $find += 90;              // #DangerSenseBonus
        $find += ($c['trapLore'] ?? 0) * 2;
        $find += Magic::enchantment($c, 'TRAP_ALERT') * 10;          // trap alert spell
        if ($has('FALLENKUNDE')) {
            $find += 30;
            $max = 100;
        }
        if ($has('UNAUFMERKSAM')) $max = 0;
        return max(0, min($max, $find));
    }

    /** PlayerGetTrapDodgeChance: dodge, -1 % per two dungeon levels, +2 % per trap lore */
    public static function dodgeChance(array $c, int $depth): int
    {
        return Combat::dodge($c, false) - intdiv($depth - 1, 2) + ($c['trapLore'] ?? 0) * 2;
    }

    /** Traplore: chance (5 - lore) % to learn, doubled for fast learners. @return bool learned */
    public static function learn(array &$c): bool
    {
        $chance = 5 - ($c['trapLore'] ?? 0);
        if ($chance <= 0) return false;
        $factor = Inventory::has($c, 'FAST_LEARNER') ? 2 : 1;
        if (rnd(99) + 1 < $chance * $factor) {
            $c['trapLore'] = ($c['trapLore'] ?? 0) + 1;
            return true;
        }
        return false;
    }
}
