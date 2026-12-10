<?php
// Port of levelgeneration/labyrinth.pbi (maze algorithm, corridor-end features, doors).
// Not yet ported: rivers, level modifiers, most special features.

require_once __DIR__ . '/level.php';
require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/astar.php';
require_once __DIR__ . '/monsters.php';
require_once __DIR__ . '/items.php';
require_once __DIR__ . '/traps.php';
require_once __DIR__ . '/rooms.php';
require_once __DIR__ . '/merchants.php';
require_once __DIR__ . '/leveltypes.php';
require_once __DIR__ . '/outdoor.php';
require_once __DIR__ . '/levelmods.php';

/** PlaceDoor: tries to place a door/secret door/boulder at x,y */
function place_door(int $x, int $y, Level $level, bool $blockerMode = false): bool
{
    if (!$level->inBounds($x, $y) || $level->getFg($x, $y)) return false;

    $W = $level->wallType;
    $F = $level->floorType;
    $bg = fn(int $dx, int $dy): int => $level->getBg($x + $dx, $y + $dy);

    if ($blockerMode) {
        if ($level->getBg($x, $y) !== $F || $level->getStat2($x, $y)) return false;
        $range = 89;
    } else {
        if ($level->getBg($x, $y) !== $W) return false;
        $range = 99;
    }

    // only inside a wall section with walls on both sides, leading somewhere
    if ($bg(1, 0) !== $W || $bg(-1, 0) !== $W) {
        if ($bg(0, 1) !== $W || $bg(0, -1) !== $W) return false;
        if ($bg(1, 0) !== $F || $bg(-1, 0) !== $F) return false;
    } elseif ($bg(0, 1) !== $F || $bg(0, -1) !== $F) {
        return false;
    }

    // no passages next to another passage
    for ($i = 1; $i <= 4; $i++) {
        $fg = $level->getFg($x + NEIGHBOUR[$i][0], $y + NEIGHBOUR[$i][1]);
        if ($fg === F('SECRET_DOOR') || $fg === F('ROCK') || $fg === F('DOOR2')) return false;
    }

    $r = rnd($range);
    if ($r <= 34) $level->setTile($x, $y, $F, F('SECRET_DOOR'), rnd(99));
    elseif ($r <= 49) $level->setTile($x, $y, $F, F('ROCK'));
    elseif ($r <= 89) $level->setTile($x, $y, $F, F('DOOR2'), 0);   // locked
    else $level->setTile($x, $y, $F, F('DOOR2'), 2);                // unlocked
    return true;
}

/** PlaceCorridorEndFeature: gold, chests, hidden treasure, boulders, webs (+ doors nearby) */
function place_corridor_end_feature(int $x, int $y, Level $level): void
{
    if ($level->getFg($x, $y)) return;

    if ($level->type !== LevelTypes::SWAMP && $level->type !== LevelTypes::FOREST) {
        for ($i = 1; $i <= 4; $i++) {
            if (rnd(5) === 5) place_door($x + NEIGHBOUR[$i][0], $y + NEIGHBOUR[$i][1], $level);
        }
    }

    $fieldType = 0;
    $r = rnd(99);
    if ($r <= 24) {
        $fieldType = F('GOLD');
    } elseif ($r <= 49) {
        $fieldType = F('CHEST');
        if (rnd(99) < 10) {
            $fieldType = rnd(99) < 50 ? F('BLUECHEST1') : F('BLUECHEST2');   // TODO: blue mimics
        }
        if ($fieldType === F('CHEST') && rnd(99) < intdiv($level->depth, 3)) {
            $fieldType = rnd(99) < 50 ? F('GREENCHEST1') : F('GREENCHEST2'); // TODO: green mimics
        }
        // TODO: regular mimics (needs monsters)
    } elseif ($r <= 84) {
        if (rnd(99) < 50) {
            $fieldType = F('HIDDEN_TREASURE');
        } else {
            $level->items[] = ['x' => $x, 'y' => $y, 'item' => Items::spawn(Items::randomOfType('MUSHROOM', true, $level->depth))];
        }
    } else {
        if (rnd(1)) $fieldType = F('ROCK');
        elseif ($level->type !== LevelTypes::LAVA_CAVERN) $fieldType = F('NET');
    }

    // what is inside: chests hold an item id in stat1, hidden treasure the container in stat1
    // and the item in stat2 (unlocked green chests are filled when opened)
    $contains = 0;
    $treasure = 0;
    if ($fieldType === F('CHEST')) $contains = Items::mundaneTreasure($level->depth);
    elseif ($fieldType === F('GREENCHEST1')) $contains = Items::magicTreasure($level->depth);
    elseif ($fieldType === F('BLUECHEST1') || $fieldType === F('BLUECHEST2')) $contains = Items::uncommonTreasure($level->depth);
    elseif ($fieldType === F('HIDDEN_TREASURE')) {
        if (rnd(100) > 50) {
            if (rnd(100) > 80) {
                $treasure = Items::magicTreasure($level->depth);
                $contains = rnd(100) > 80 ? F('GREENCHEST2') : F('GREENCHEST1');
            } else {
                $contains = F('CHEST');
                $treasure = Items::mundaneTreasure($level->depth);
            }
        } else {
            $contains = F('GOLD');
        }
    }

    $level->setTile($x, $y, $level->floorType, $fieldType, $contains, $treasure);
}

/** GenerateMaze: randomized depth-first digging from the entrance */
function generate_maze(Level $level): void
{
    $W = $level->wallType;
    $F = $level->floorType;
    $S = $level->size;
    $dist = array_fill(0, ($S + 1) ** 2, 0);
    $key = fn(int $x, int $y): int => ($x + 1) * 65536 + ($y + 1);
    $isF = fn(int $x, int $y): bool => $level->getBg($x, $y) === $F;

    $level->bg = array_fill(0, ($S + 1) ** 2, $W);

    // PureBasic walks its map in hash order; picking a random open node gives the same character.
    $open = [$key($level->entrance['x'], $level->entrance['y']) => $level->entrance];
    $closed = [];

    while ($open) {
        $keys = array_keys($open);
        $k0 = $keys[rnd(count($keys) - 1)];
        ['x' => $x, 'y' => $y] = $open[$k0];
        unset($open[$k0]);
        $closed[$k0] = true;

        do {
            // prevent adjacent edges
            if ($isF($x + 1, $y) && ($isF($x - 1, $y - 1) || $isF($x - 1, $y + 1))) break;
            if ($isF($x - 1, $y) && ($isF($x + 1, $y - 1) || $isF($x + 1, $y + 1))) break;
            if ($isF($x, $y + 1) && ($isF($x - 1, $y - 1) || $isF($x + 1, $y - 1))) break;
            if ($isF($x, $y - 1) && ($isF($x - 1, $y + 1) || $isF($x + 1, $y + 1))) break;

            $level->bg[$level->idx($x, $y)] = $F;
            $next = 0;

            $j = rnd(3);
            for ($i = 1; $i <= 4; $i++) {
                $j = $j + 1 > 4 ? 1 : $j + 1;
                $nx = $x + NEIGHBOUR[$j][0];
                $ny = $y + NEIGHBOUR[$j][1];
                $k = $key($nx, $ny);

                if (isset($closed[$k])) continue;
                if (isset($open[$k])) {
                    $closed[$k] = true;
                    unset($open[$k]);
                    continue;
                }
                if ($level->getBg($nx, $ny) !== $W || !$level->inBounds($nx, $ny)) {
                    $closed[$k] = true;
                    continue;
                }
                $dist[$level->idx($nx, $ny)] = $dist[$level->idx($x, $y)] + 1;
                if (!$next) $next = $j;
                else $open[$k] = ['x' => $nx, 'y' => $ny];
            }

            if ($next) {
                $x += NEIGHBOUR[$next][0];
                $y += NEIGHBOUR[$next][1];
            } else {
                place_corridor_end_feature($x, $y, $level);
            }
        } while ($next);
    }

    // exit = empty tile farthest from the entrance
    $ex = $level->entrance['x'];
    $ey = $level->entrance['y'];
    for ($x = 1; $x <= $S - 1; $x++) {
        for ($y = 1; $y <= $S - 1; $y++) {
            if ($level->isEmpty($x, $y) && $dist[$level->idx($x, $y)] > $dist[$level->idx($ex, $ey)]) {
                $ex = $x;
                $ey = $y;
            }
        }
    }
    $level->exit = ['x' => $ex, 'y' => $ey];

    // mark the main corridor (not where stat2 already holds hidden treasure)
    foreach (astar($level->entrance['x'], $level->entrance['y'], $ex, $ey, $level) ?? [] as $p) {
        $i = $level->idx($p['x'], $p['y']);
        if (!$level->fg[$i]) $level->stat2[$i] = 1;
    }
}

/**
 * Simplified GenerateLabyrinth: entrance corner, maze, rooms or a river, stairs, traps, small trader, monsters.
 * Size: "The Labyrinth" starts at 10 (laby.pb) and grows by 1 per level (levels.pbi).
 * @param int $gameSeed decides on which of the first nine levels the small traders stand
 */
/** @param ?string $staffRoom the staff piece room to place on this level (no river then) */
/**
 * @param int $type the level type (LevelTypes), decided by the exit of the level above
 * @param ?array $staff the staff of the last covenant {number, next}: decides with the seed whether the level below
 *                      is a special one (shown by the exit tile); null: always a labyrinth below
 */
function generate_labyrinth(int $depth, int $seed, int $gameSeed = 0, ?string $staffRoom = null, int $type = LevelTypes::LABYRINTH,
                            ?array $staff = null): Level
{
    $smallTraders = small_traders_code($gameSeed);
    [$floor, $wall] = LevelTypes::labyrinthTiles($depth, $gameSeed);
    [$typeFloor, $typeWall] = LevelTypes::tiles($type);
    rng_seed($seed);
    $size = 9 + $depth;
    $level = new Level($size, $depth, $typeFloor ?? $floor, $typeWall ?? $wall);
    $level->type = $type;
    $level->music = LevelTypes::music($type);
    $labyrinth = $type === LevelTypes::LABYRINTH;

    // the desert and the archipelago have generators of their own (CreateNewLevel), without traders or mazes
    if (LevelTypes::outdoor($type)) {
        if ($type === LevelTypes::DESERT) generate_desert($level);
        else generate_archipelago($level);
        $level->setTile($level->entrance['x'], $level->entrance['y'], $level->floorType, F('STAIRS_UP'));
        return place_exit($level, $depth, $staff);
    }

    // a small trader on this level? (CreateMerchant(..., #True) before the maze is dug; none in the lava cavern)
    $trader = null;
    if ($depth > 9 && $type !== LevelTypes::LAVA_CAVERN && rnd(99) < 33 - intdiv(($depth - 10) * 33, 90)) {
        $trader = Merchants::create(rnd(1) ? F('TRADER9') : F('TRADER10'), $depth, true);
    }
    if ($depth < 10 && ($depth - 1) % 3 === intdiv($smallTraders, 3 ** intdiv($depth - 1, 3)) % 3) {
        $trader = Merchants::create(rnd(1) ? F('TRADER9') : F('TRADER10'), $depth, true);
    }

    // level modifiers from level 26 on (GenerateLabyrinth, "Level modifier?")
    $level->mods = LevelMods::choose($depth, $type);

    $level->entrance = match (rnd(3)) {
        0 => ['x' => 1, 'y' => 1],
        1 => ['x' => $size, 'y' => 1],
        2 => ['x' => 1, 'y' => $size],
        default => ['x' => $size, 'y' => $size],
    };

    // a river from level 10 on (25 %), of lava below level 100 in two of three cases and always in the lava
    // cavern; only in the labyrinth and the lava cavern; no rooms then
    $river = 0;
    if ($depth >= 10 && rnd(3) === 0 && !$staffRoom && ($labyrinth || $type === LevelTypes::LAVA_CAVERN)) {
        $river = ($depth > 100 && rnd(2)) || $type === LevelTypes::LAVA_CAVERN ? 2 : 1;
    }

    generate_maze($level);
    if (!$river && $labyrinth) Rooms::place($level, $staffRoom);
    elseif ($river) generate_river($level, $river === 2);

    $level->setTile($level->entrance['x'], $level->entrance['y'], $level->floorType, F('STAIRS_UP'));
    $level->setTile($level->exit['x'], $level->exit['y'], $level->floorType, F('STAIRS_DOWN'));

    // traps and mine shafts: not in the swamp, the forest, the spider lair, the ice cavern, the hall of illusions
    $wild = in_array($type, [LevelTypes::SWAMP, LevelTypes::FOREST, LevelTypes::SPIDERLAIR, LevelTypes::ICE_CAVERN,
        LevelTypes::HALL_OF_ILLUSIONS], true);
    if (!$wild) Traps::place($level);
    place_bones($level, $river === 1, $type === LevelTypes::HALL_OF_THE_DEAD ? 3 : 1);
    place_specials($level, in_array($type, [LevelTypes::LABYRINTH, LevelTypes::THIEVES_NEST, LevelTypes::FOREST,
        LevelTypes::HALL_OF_ILLUSIONS], true));
    place_type_features($level);
    if (!$wild && !LevelMods::has($level, LevelMods::SECRET_DOORS)) place_shafts($level);
    place_graves($level);
    place_gates_and_pits($level);
    place_teleporters($level);
    place_trickles_and_mods($level);
    // a wounded hero (5 %, from level 8 on) who asks for help (wounded_hero)
    if ($depth >= 8 && rnd(100) > 95 && ($spot = free_tile($level))) $level->setTile($spot[0], $spot[1], $level->floorType, F('WOUNDED_HERO1'));
    if ($trader) {
        $spot = free_tile($level);
        if ($spot) $level->setTile($spot[0], $spot[1], $level->floorType, $trader['face'], $level->addMerchant($trader));
    }
    place_blockers($level);
    place_monsters($level, $river === 1);

    return place_exit($level, $depth, $staff);
}

/** The way down shows what the next level will be like (stat1: its type) */
function place_exit(Level $level, int $depth, ?array $staff): Level
{
    $next = $staff === null ? LevelTypes::LABYRINTH : LevelTypes::next($depth, (int)$staff['next'], (int)$staff['number']);
    $level->setTile($level->exit['x'], $level->exit['y'], $level->floorType, LevelTypes::exitTile($next), $next);
    return $level;
}

/**
 * GenerateLabyrinth, "Place special features around the level": the swamp has plants, poison clouds (strength
 * level / 7) and pools; in the lava cavern 15 % of the free floor burns (a third) or is lava; the spider lair is
 * full of webs (one per tile of the level's size) and has its queen, the goblin lair its king, the hall of the
 * dead its lord (each in the lower right quarter, with loot); the ice cavern has ice blocks.
 */
function place_type_features(Level $level): void
{
    $size = $level->size;
    $depth = $level->depth;
    $put = function (int $count, int $fg, int $stat1 = 0, ?int $bg = null) use ($level) {
        for ($i = 0; $i < $count; $i++) {
            $spot = free_tile($level);
            if ($spot) $level->setTile($spot[0], $spot[1], $bg ?? $level->floorType, $fg, $stat1);
        }
    };
    switch ($level->type) {
        case LevelTypes::SWAMP:
            $put(intdiv($size * $size, 12), F('PLANT'));
            $put(intdiv($size * $size, 12), F('POISONEOUS'), intdiv($depth, 7));
            $put(intdiv($size * $size, 24), 0, 0, F('WATER'));
            break;
        case LevelTypes::LAVA_CAVERN:
            for ($x = 1; $x <= $size; $x++) {
                for ($y = 1; $y <= $size; $y++) {
                    $i = $level->idx($x, $y);
                    if (rnd(99) < 15 && $level->bg[$i] === $level->floorType && !$level->fg[$i]) {
                        if (rnd(99) < 33) $level->setTile($x, $y, $level->floorType, F('FIRE2'));
                        else $level->setTile($x, $y, F('LAVA'));
                    }
                }
            }
            break;
        case LevelTypes::SPIDERLAIR:
            $put($size, F('NET'), intdiv($depth, 7));
            break;
        case LevelTypes::ICE_CAVERN:
            $put(intdiv($size * $size, 12) + 1, F('ICE'));
            break;
    }
    $boss = LevelTypes::BOSS[$level->type] ?? null;
    $m = $boss ? Monsters::find($boss) : null;
    if ($m && !isset(Monsters::$extinct[$boss])) {
        for ($tries = 2; $tries <= 500; $tries++) {
            $x = rnd($size - 3) + 2;
            $y = rnd($size - 3) + 2;
            $i = $level->idx($x, $y);
            if ($level->bg[$i] !== $level->floorType || $level->fg[$i] || $x <= intdiv($size, 2) || $y <= intdiv($size, 2)) continue;
            $row = ['kind' => $boss, 'x' => $x, 'y' => $y, 'hp' => $m['life'], 'status' => Monsters::STATUS_NORMAL,
                    'skilldrop' => rnd(999), 'container' => 0, 'item' => 0];
            [$row['container'], $row['item']] = Monsters::treasure($m);
            $level->monsters[] = $row;
            break;
        }
    }
}

/**
 * GenerateLabyrinth, "Place Teleporters": from level 4 on in 60 % of the levels one pair (one more each from
 * level 10 and 20 with 50 %), in the hall of illusions one pair per 12 tiles. Each teleporter sends to its
 * partner (stat1, stat2). A teleporter with nothing walkable around it would trap who arrives there: the original
 * moves it elsewhere, here the pair is taken away.
 */
function place_teleporters(Level $level): void
{
    $depth = $level->depth;
    $illusions = $level->type === LevelTypes::HALL_OF_ILLUSIONS;
    if (!$illusions && !($depth > 3 && rnd(99) < 60)) return;
    $count = 1;
    if ($depth > 10 && rnd(100) > 50) $count++;
    if ($depth > 20 && rnd(100) > 50) $count++;
    if ($illusions) $count = intdiv($level->size * $level->size, 12);
    $pairs = [];
    for ($i = 0; $i < $count; $i++) {
        $a = free_tile($level);
        if (!$a) break;
        $level->setTile($a[0], $a[1], $level->floorType, F('TELEPORTER'));     // taken while the partner is chosen
        $b = free_tile($level);
        if (!$b) {
            $level->clearTile($a[0], $a[1]);
            break;
        }
        $level->setTile($a[0], $a[1], $level->floorType, F('TELEPORTER'), $b[0], $b[1]);
        $level->setTile($b[0], $b[1], $level->floorType, F('TELEPORTER'), $a[0], $a[1]);
        $pairs[] = [$a, $b];
    }
    $exit = function (array $t) use ($level): bool {
        for ($k = 1; $k <= 4; $k++) {
            [$x, $y] = [$t[0] + NEIGHBOUR[$k][0], $t[1] + NEIGHBOUR[$k][1]];
            if ($level->inBounds($x, $y) && !$level->isImpassable($x, $y) && $level->getFg($x, $y) !== F('TELEPORTER')) return true;
        }
        return false;
    };
    foreach ($pairs as [$a, $b]) {
        if ($exit($a) && $exit($b)) continue;
        $level->clearTile($a[0], $a[1]);
        $level->clearTile($b[0], $b[1]);
    }
}

/**
 * GenerateLabyrinth, "Generate the river": a band a third of the level wide across the whole level, vertical
 * or horizontal, on the side of the level away from the exit; it washes away walls and all. Water has a
 * lurking water monster under every tenth tile; a lava river is only lava.
 */
function generate_river(Level $level, bool $lava): void
{
    $size = $level->size;
    $width = intdiv($size, 3);
    $exit = $level->exit;
    $vertical = (bool)rnd(1);
    $pos = $vertical ? $exit['x'] : $exit['y'];
    $offset = $pos > intdiv($size, 2)
        ? rnd(max(0, $pos - $width - 2)) + 1
        : rnd(max(0, $size - $pos - $width - 3)) + 1 + $pos;
    for ($i = 0; $i <= $size; $i++) {
        for ($j = 0; $j <= $width; $j++) {
            [$x, $y] = $vertical ? [$offset + $j, $i] : [$i, $offset + $j];
            if (!$level->inBounds($x, $y)) continue;
            if ($lava) {
                $level->setTile($x, $y, F('LAVA'));
            } elseif (rnd(99) < 90) {
                $level->setTile($x, $y, F('WATER'));
            } else {
                $m = Monsters::random($level->depth, false, true);
                $level->setTile($x, $y, F('WATER'), $m ? F('WATERMONSTER') : 0, $m ? Monsters::number($m['hash']) : 0,
                    $m ? Monsters::randomStatus($m) : 0);
            }
        }
    }
}

/** RandomBones: one of the three skeletons or nine piles of bones */
function random_bones(): int
{
    return [F('SKELETON'), F('SKELETON2'), F('SKELETON3'), F('BONES1'), F('BONES2'), F('BONES3'), F('BONES4'), F('BONES5'),
            F('BONES6'), F('BONES7'), F('BONES8'), F('BONES9')][rnd(11)];
}

/**
 * GenerateLabyrinth, the skeletons: (level + 1) bones on free floor tiles (thrice as many in the hall of the dead),
 * a quarter of them bone lurkers
 * (the monster number in stat1); on a river level every third is a skeleton in the water instead.
 */
function place_bones(Level $level, bool $river, int $factor = 1): void
{
    for ($i = 0; $i <= $level->depth * $factor; $i++) {
        if ($river && $i % 3 === 1) {
            $water = [];
            foreach ($level->bg as $k => $b) if ($b === F('WATER') && !$level->fg[$k]) $water[] = $k;
            if (!$water) continue;
            $k = $water[rnd(count($water) - 1)];
            $level->fg[$k] = F('WATER_SKELETON');
            $level->stat1[$k] = $level->stat2[$k] = 0;
            continue;
        }
        $spot = free_tile($level);
        if (!$spot) continue;
        $undead = 0;
        if (rnd(99) >= 75) {
            $m = Monsters::random($level->depth, false, false, true);
            if ($m) $undead = Monsters::number($m['hash']);
        }
        $level->setTile($spot[0], $spot[1], $level->floorType, random_bones(), $undead);
    }
}

/**
 * GenerateLabyrinth: the Nexus (refills mana, 3 charges) and the Sanctum (heals, 3 charges) on every level,
 * then herbs and crysolites, scrolls, sometimes a holy altar (from level 5, 30 %) and a fountain
 * (from level 3, 40 %; its stat1 is the roll that decides what drinking does).
 */
function place_specials(Level $level, bool $furnished = true): void
{
    $depth = $level->depth;
    foreach (['NEXUS' => LevelMods::NO_NEXUS, 'SANKTUM' => LevelMods::NO_SANCTUM] as $field => $without) {
        if (LevelMods::has($level, $without)) continue;     // the level modifiers "no nexus", "no sanctum"
        $spot = free_tile($level);
        if ($spot) $level->setTile($spot[0], $spot[1], $level->bg[$level->idx($spot[0], $spot[1])], F($field), 3);
    }
    if (!$furnished) return;              // the special levels with features of their own have none of the rest
    $item = function (int $id) use ($level) {
        $spot = free_tile($level);
        if ($spot) $level->items[] = ['x' => $spot[0], 'y' => $spot[1], 'item' => Items::spawn($id)];
    };
    $herbs = rnd(intdiv($depth, 2)) + 1;
    for ($i = 1; $i <= $herbs; $i++) $item(Items::id(rnd(100) > 80 ? 'CRYSOLIT' : 'KRAEUTER'));
    $scrolls = rnd(intdiv($depth, 4)) + 1;
    for ($i = 1; $i <= $scrolls; $i++) $item(Items::id('SCHRIFTROLLE'));
    if ($depth >= 5 && rnd(100) >= 70) {
        $spot = free_tile($level);
        if ($spot) $level->setTile($spot[0], $spot[1], $level->floorType, F('ALTAR'));
    }
    if ($depth >= 3 && rnd(100) >= 60) {
        $spot = free_tile($level);
        if ($spot) $level->setTile($spot[0], $spot[1], $level->floorType, F(rnd(1) ? 'FOUNTAIN_BLUE' : 'FOUNTAIN_RED'), rnd(100));
    }
}

/**
 * GenerateLabyrinth, "place mine shafts": from level 3 (with the traps) 0..2 shafts, below level 99 0..1. Each
 * takes the place of the gold nearest to a random point (neighbour(j), up to 10 tiles away); without gold
 * near it there is none. A shaft leads to the next level like the stairs (rope, climbing, feather fall).
 */
function place_shafts(Level $level): void
{
    if ($level->depth <= 2) return;
    static $ring = null;
    if ($ring === null) {
        $ring = [];
        for ($dx = -10; $dx <= 10; $dx++) for ($dy = -10; $dy <= 10; $dy++) $ring[] = [$dx, $dy];
        usort($ring, fn($a, $b) => ($a[0] ** 2 + $a[1] ** 2) <=> ($b[0] ** 2 + $b[1] ** 2));
    }
    $count = $level->depth > 99 ? rnd(1) : rnd(2);
    for ($i = 1; $i <= $count; $i++) {
        $px = rnd($level->size);
        $py = rnd($level->size);
        foreach ($ring as [$dx, $dy]) {
            if ($level->inBounds($px + $dx, $py + $dy) && $level->getFg($px + $dx, $py + $dy) === F('GOLD')) {
                $level->setTile($px + $dx, $py + $dy, $level->floorType, F('SHAFT'));
                break;
            }
        }
    }
}

/**
 * GenerateLabyrinth, "Place unmarked graves": 20 % for one; dug up with a shovel (or Dig Treasure) it holds a
 * green chest (half the time, a magic treasure; 20 % of these already open), a chest (mundane treasure) or gold.
 */
function place_graves(Level $level): void
{
    $graves = rnd(99) < 20 && $level->type !== LevelTypes::SWAMP ? 1 : 0;
    if ($level->type === LevelTypes::HALL_OF_THE_DEAD) $graves = intdiv($level->depth, 5);   // many in the hall of the dead
    for ($g = 0; $g < $graves; $g++) place_grave($level);
}

function place_grave(Level $level): void
{
    $spot = free_tile($level);
    if ($spot) grave_at($level, $spot[0], $spot[1]);
}

/** An unmarked grave on a tile: green chest (magic), chest (mundane) or gold; the ground stays */
function grave_at(Level $level, int $x, int $y): void
{
    if (rnd(99) < 50) {
        $treasure = Items::magicTreasure($level->depth);
        $container = rnd(99) < 20 ? F('GREENCHEST2') : F('GREENCHEST1');
    } elseif (rnd(99) < 50) {
        $container = F('CHEST');
        $treasure = Items::mundaneTreasure($level->depth);
    } else {
        $container = F('GOLD');
        $treasure = 0;
    }
    $level->setTile($x, $y, $level->bg[$level->idx($x, $y)], F('UNMARKED_GRAVE'), $container, $treasure);
}

/**
 * New game (laby.pb): one small trader in each of the levels 1-3, 4-6 and 7-9, never two in a row.
 * Digit n (base 3) says which level of group n has the trader.
 */
function small_traders_code(int $gameSeed): int
{
    rng_seed($gameSeed ^ 0x7AADE5);
    $code = rnd(2);
    $i = $code === 2 ? rnd(1) + 1 : rnd(2);
    $code += $i * 3;
    $code += $i === 2 ? 9 * (rnd(1) + 1) : 9 * rnd(2);
    return $code;
}

/** GetFreeTile: a random empty floor tile (not the stairs, no item on it) */
/**
 * GenerateLabyrinth, "Place those prison gates" and "Place pit traps" (not in the swamp): from level 6 on size / 10
 * raised portcullises (they drop behind who walks through), from level 8 on up to free tiles / 20 nail pits (seen
 * from the start: stat2 -1).
 */
function place_gates_and_pits(Level $level): void
{
    if ($level->type === LevelTypes::SWAMP) return;
    if ($level->depth > 5) {
        for ($n = 1; $n <= intdiv($level->size, 10); $n++) {
            if (!($spot = free_tile($level))) break;
            $level->setTile($spot[0], $spot[1], $level->floorType, F('PORTCULIS1'));
        }
    }
    if ($level->depth > 7) {
        $pits = rnd(intdiv(count_free_tiles($level), 20));
        for ($n = 1; $n <= $pits; $n++) {
            if (!($spot = free_tile($level))) break;
            $level->setTile($spot[0], $spot[1], $level->floorType, F('NAILPIT'), 999, -1);
        }
    }
}

/**
 * GenerateLabyrinth, "Place some passage blockers (boulders, doors) on side passages": in the labyrinth from level 4
 * on, level / 4 tries of 30 % each; a free corridor tile between two walls, not on the main corridor (stat2),
 * becomes a secret door, a boulder or a locked door (PlaceDoor in blocker mode: no open doors).
 */
function place_blockers(Level $level): void
{
    if ($level->depth <= 3 || $level->type !== LevelTypes::LABYRINTH) return;
    $free = null;
    for ($n = 1; $n <= intdiv($level->depth, 4); $n++) {
        if (rnd(99) >= 30) continue;
        $free ??= free_tiles($level);
        do {                                               // GetFreeTile: each tile tried is used up
            if (!$free) return;
            $k = rnd(count($free) - 1);
            [$x, $y] = $free[$k];
            array_splice($free, $k, 1);
        } while (!place_door($x, $y, $level, true));
    }
}

function count_free_tiles(Level $level): int
{
    return count(free_tiles($level));
}

function free_tile(Level $level): ?array
{
    $free = free_tiles($level);
    return $free ? $free[rnd(count($free) - 1)] : null;
}

/** The free floor tiles (no foreground, no item) */
function free_tiles(Level $level): array
{
    $taken = [];
    foreach ($level->items as $it) $taken[$level->idx($it['x'], $it['y'])] = true;
    $free = [];
    for ($x = 0; $x <= $level->size; $x++) {
        for ($y = 0; $y <= $level->size; $y++) {
            $i = $level->idx($x, $y);
            if ($level->bg[$i] === $level->floorType && !$level->fg[$i] && !isset($taken[$i])) $free[] = [$x, $y];
        }
    }
    return $free;
}

/**
 * GenerateLabyrinth, "Place Monsters": one monster per 12 tiles (size^2 / 12, loop 0..count inclusive),
 * none within 4 steps of the entrance. On a river level a quarter are water monsters; nine of ten of
 * them lurk under the water (SpawnRandomMonster with water_lurker) until someone walks into them.
 */
/**
 * GenerateLabyrinth, "Place water trickles": size / 10 trickles (not in the lava cavern, the hall of illusions, nor
 * with extreme heat or cold); then the modifiers of the level: heat sets free tiles on fire (strength
 * 1 + level / 15), cold covers them with ice, poison fog with clouds (1 + level / 10) - one in
 * (5 - 3.5 x level / 150) free tiles; secret doors put a secret door (one in ten an illusion wall) on every fourth.
 */
function place_trickles_and_mods(Level $level): void
{
    $depth = $level->depth;
    $taken = [];
    foreach ($level->items as $it) $taken[$level->idx($it['x'], $it['y'])] = true;
    $free = [];
    for ($x = 0; $x <= $level->size; $x++) for ($y = 0; $y <= $level->size; $y++) {
        $i = $level->idx($x, $y);
        if ($level->bg[$i] === $level->floorType && !$level->fg[$i] && !isset($taken[$i])) $free[] = $i;
    }
    $next = function () use (&$free): ?int {               // GetFreeTile: a random free tile, used up
        if (!$free) return null;
        $k = rnd(count($free) - 1);
        $i = $free[$k];
        $free[$k] = $free[count($free) - 1];
        array_pop($free);
        return $i;
    };
    $hot = LevelMods::has($level, LevelMods::EXTREME_HOT);
    $cold = LevelMods::has($level, LevelMods::EXTREME_COLD);
    if (!in_array($level->type, [LevelTypes::LAVA_CAVERN, LevelTypes::HALL_OF_ILLUSIONS], true) && !$hot && !$cold) {
        for ($n = 1; $n <= intdiv($level->size, 10); $n++) if (($i = $next()) !== null) $level->fg[$i] = F('TRICKLE');
    }
    $ratio = 5 - (3.5 * $depth) / 150;
    $cover = function (int $fg, int $stat1) use ($level, $next, &$free, $ratio) {
        $n = (int)(count($free) / $ratio);
        for ($k = 1; $k <= $n; $k++) {
            if (($i = $next()) === null) return;
            $level->fg[$i] = $fg;
            $level->stat1[$i] = $stat1;
        }
    };
    if ($hot) $cover(F('FIRE2'), 1 + intdiv($depth, 15));
    if ($cold) $cover(F('ICE'), 0);
    if (LevelMods::has($level, LevelMods::POISON_FOG)) $cover(F('POISONEOUS'), 1 + intdiv($depth, 10));
    if (LevelMods::has($level, LevelMods::SECRET_DOORS)) {
        $n = intdiv(count($free), 4);
        for ($k = 1; $k <= $n; $k++) {
            if (($i = $next()) === null) break;
            $level->fg[$i] = rnd(9) === 0 ? F('ILLU_WALL_UNDETECTED') : F('SECRET_DOOR');
            $level->stat1[$i] = rnd(99);
        }
    }
}

function place_monsters(Level $level, bool $river = false): void
{
    $count = intdiv($level->size * $level->size, 12);
    if (LevelMods::has($level, LevelMods::MONSTERS)) $count *= 2;                    // "many monsters": twice as many
    $occupied = [];
    foreach ($level->monsters as $m) $occupied[$level->idx($m['x'], $m['y'])] = true;   // the boss
    $noSpawn = [[$level->entrance['x'], $level->entrance['y']]];
    $special = $level->type !== LevelTypes::LABYRINTH;
    for ($i = 0; $i <= $count; $i++) {
        $water = $river && rnd(3) === 0;
        $lurker = $water && rnd(9) > 0;
        // the special levels have their own monsters (GenerateSpecialMonster; none if that kind is extinct)
        $kind = $special && !$water ? LevelTypes::monster($level->type, $level->depth) : Monsters::random($level->depth, false, $water);
        $m = Monsters::spawnRandom($level, $kind, $occupied, [], $noSpawn);
        if (!$m) continue;
        if (LevelMods::has($level, LevelMods::ALERTED_MONSTERS)) $m['status'] = Monsters::STATUS_ALERT;   // GenerateMonsterStatus
        if ($lurker) {
            $level->setTile($m['x'], $m['y'], F('WATER'), F('WATERMONSTER'), Monsters::number($m['kind']), $m['status']);
            continue;
        }
        $occupied[$level->idx($m['x'], $m['y'])] = true;
        $level->monsters[] = $m;
    }
}
