<?php
// Port of levelgeneration/labyrinth.pbi (maze algorithm, corridor-end features, doors).
// Not yet ported: rooms, rivers, traders, monsters, traps, level modifiers.

require_once __DIR__ . '/level.php';
require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/astar.php';
require_once __DIR__ . '/monsters.php';
require_once __DIR__ . '/items.php';
require_once __DIR__ . '/traps.php';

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

    for ($i = 1; $i <= 4; $i++) {
        if (rnd(5) === 5) place_door($x + NEIGHBOUR[$i][0], $y + NEIGHBOUR[$i][1], $level);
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
        $fieldType = rnd(1) ? F('ROCK') : F('NET');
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
 * Simplified GenerateLabyrinth: entrance corner, maze, stairs.
 * Size: "The Labyrinth" starts at 10 (laby.pb) and grows by 1 per level (levels.pbi).
 */
function generate_labyrinth(int $depth, int $seed): Level
{
    rng_seed($seed);
    $size = 9 + $depth;
    $level = new Level($size, $depth);

    $level->entrance = match (rnd(3)) {
        0 => ['x' => 1, 'y' => 1],
        1 => ['x' => $size, 'y' => 1],
        2 => ['x' => 1, 'y' => $size],
        default => ['x' => $size, 'y' => $size],
    };

    generate_maze($level);

    $level->setTile($level->entrance['x'], $level->entrance['y'], $level->floorType, F('STAIRS_UP'));
    $level->setTile($level->exit['x'], $level->exit['y'], $level->floorType, F('STAIRS_DOWN'));

    Traps::place($level);
    place_monsters($level);
    return $level;
}

/**
 * GenerateLabyrinth, "Place Monsters": one monster per 12 tiles (size^2 / 12, loop 0..count inclusive),
 * none within 4 steps of the entrance.
 */
function place_monsters(Level $level): void
{
    $count = intdiv($level->size * $level->size, 12);
    $occupied = [];
    $noSpawn = [[$level->entrance['x'], $level->entrance['y']]];
    for ($i = 0; $i <= $count; $i++) {
        $m = Monsters::spawnRandom($level, Monsters::random($level->depth), $occupied, [], $noSpawn);
        if (!$m) continue;
        $occupied[$level->idx($m['x'], $m['y'])] = true;
        $level->monsters[] = $m;
    }
}
