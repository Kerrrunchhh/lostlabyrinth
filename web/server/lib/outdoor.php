<?php
// The outdoor special levels: the desert (levelgeneration/desert.pbi GenerateDesert) and the archipelago
// (levelgeneration/archpielgo.pbi GenerateArchpielgo). No maze: open sand with palms and cacti, or islands in
// the sea. Both are "Outdoor" (World\Outdoor): daylight, everything in view is seen, vampires are weakened.
// Called by generate_labyrinth, which then places the stairs up and the way down.

require_once __DIR__ . '/level.php';
require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/astar.php';
require_once __DIR__ . '/monsters.php';
require_once __DIR__ . '/items.php';
require_once __DIR__ . '/leveltypes.php';

/** TileIsEmpty: inside the level, no foreground, the background does not block walking */
function tile_is_empty(Level $level, int $x, int $y): bool
{
    if (!$level->inBounds($x, $y)) return false;
    $i = $level->idx($x, $y);
    return !$level->fg[$i] && !Fields::prop($level->bg[$i], 'blockWalk');
}

/** One of the four corners (the entrance and exit of the desert, the archipelago's last resort) */
function outdoor_corner(int $size): array
{
    return match (rnd(3)) {
        0 => ['x' => $size, 'y' => $size],
        1 => ['x' => $size, 'y' => 1],
        2 => ['x' => 1, 'y' => $size],
        default => ['x' => 1, 'y' => 1],
    };
}

/** A bone lurker for a quarter of the skeletons (GenerateRandomMonster(..., #RANDOM_BONE_LURKER_MONSTER)): its number, or 0 */
function bone_lurker(int $depth): int
{
    if (rnd(99) < 75) return 0;
    $m = Monsters::random($depth, false, false, true);
    return $m ? Monsters::number($m['hash']) : 0;
}

/**
 * GenerateDesert: sand everywhere, size/3 palms (2x2 tiles), then every empty tile is one of four sands or
 * (one in seven) a cactus; (level + 1) bones, a quarter of them bone lurkers; a desert monster per 12 tiles.
 * Entrance and exit in two different corners; if the way between them is blocked, the desert is made again.
 */
function generate_desert(Level $level): void
{
    $size = $level->size;
    for ($attempt = 0; ; $attempt++) {
        $level->monsters = [];
        for ($i = 0; $i < count($level->bg); $i++) {
            $level->bg[$i] = $level->floorType;
            $level->fg[$i] = $level->stat1[$i] = $level->stat2[$i] = 0;
        }
        // palms
        for ($p = 0; $p <= intdiv($size, 3); $p++) {
            for ($tries = 0; $tries < 200; $tries++) {
                $x = 2 + rnd($size - 4);
                $y = 2 + rnd($size - 4);
                if (tile_is_empty($level, $x, $y) && tile_is_empty($level, $x + 1, $y) && tile_is_empty($level, $x, $y + 1)
                    && tile_is_empty($level, $x + 1, $y + 1)) break;
            }
            if ($tries === 200) continue;
            $level->setTile($x, $y, $level->floorType, F('PALMTREE1'));
            $level->setTile($x + 1, $y, $level->floorType, F('PALMTREE2'));
            $level->setTile($x, $y + 1, $level->floorType, F('PALMTREE3'));
            $level->setTile($x + 1, $y + 1, $level->floorType, F('PALMTREE4'));
        }
        // sand and cacti
        for ($x = 0; $x <= $size; $x++) {
            for ($y = 0; $y <= $size; $y++) {
                if (!tile_is_empty($level, $x, $y)) continue;
                $r = rnd(13);
                if ($r <= 11) $level->setTile($x, $y, F(['SAND1', 'SAND2', 'SAND3', 'SAND4'][intdiv($r, 3)]));
                else $level->setTile($x, $y, $level->floorType, F($r === 12 ? 'KAKTUS1' : 'KAKTUS2'));
            }
        }
        // skeletons
        for ($b = 0; $b <= $level->depth; $b++) {
            for ($tries = 0; $tries < 500; $tries++) {
                $x = rnd($size);
                $y = rnd($size);
                if (tile_is_empty($level, $x, $y)) break;
            }
            if ($tries === 500) continue;
            $level->setTile($x, $y, $level->bg[$level->idx($x, $y)], random_bones(), bone_lurker($level->depth));
        }
        $level->entrance = outdoor_corner($size);
        do {
            $level->exit = outdoor_corner($size);
        } while ($level->exit === $level->entrance);
        // the corners must be free (a cactus or palm there is cleared, like the stairs replace what was there)
        foreach ([$level->entrance, $level->exit] as $c) $level->setTile($c['x'], $c['y'], $level->floorType);
        if (astar($level->entrance['x'], $level->entrance['y'], $level->exit['x'], $level->exit['y'], $level) !== null || $attempt >= 20) break;
    }
    // a monster on every 12 tiles (GenerateSpecialMonster: the desert's own; none near the entrance)
    place_monsters($level);
}

/**
 * GenerateArchpielgo: the sea with islands. The level is cut into cells of 8x8 tiles; 60-80 % of them get an
 * island of 3..6 x 3..6 tiles of grass (corner tiles ISLAND1-4) with 0-4 things on it: a chest (mundane,
 * uncommon or magic treasure), a rock pile, an unmarked grave, bones, a bush, a campfire, gold, a hut or a mimic.
 * Under water (level times): chests, skeletons and gold. 5/6 of the monsters are water monsters (nine of ten
 * lurking under the surface), the rest land monsters. Entrance and exit on grass, the exit at least half the
 * level away (500 tries each, then anywhere / a corner).
 */
function generate_archipelago(Level $level): void
{
    $size = $level->size;
    $depth = $level->depth;
    $cell = 8;
    for ($i = 0; $i < count($level->bg); $i++) {
        $level->bg[$i] = F('WATER');
        $level->fg[$i] = $level->stat1[$i] = $level->stat2[$i] = 0;
    }
    $grid = intdiv($size, $cell);
    $ratio = 60 + rnd(20);
    // island_array: the first (100 - ratio) % of the cells (from index 1) are sea, then shuffled (RandomizeArray)
    $sea = array_fill(0, $grid * $grid, false);
    for ($k = 1; $k <= intdiv($grid * $grid * (100 - $ratio), 100); $k++) if ($k < count($sea)) $sea[$k] = true;
    for ($k = count($sea) - 1; $k > 0; $k--) {
        $j = rnd($k);
        [$sea[$k], $sea[$j]] = [$sea[$j], $sea[$k]];
    }
    // CheckMimic: the mimics not wiped out and deep enough
    $mimics = [];
    foreach (['monsters/mimic/', 'monsters/mimic_blue/', 'monsters/mimic_green/'] as $hash) {
        $m = Monsters::find($hash);
        if ($m && !isset(Monsters::$extinct[$hash]) && $depth >= $m['minlevel']) $mimics[] = $m;
    }
    $occupied = [];
    for ($i = 0; $i < $grid; $i++) {
        for ($j = 0; $j < $grid; $j++) {
            if ($sea[$i + $j * $grid]) continue;
            $w = 3 + rnd($cell - 5);
            $h = 3 + rnd($cell - 5);
            $xPos = 1 + rnd($cell - $w - 2);
            $yPos = 1 + rnd($cell - $h - 2);
            for ($ox = 0; $ox <= $w; $ox++) {
                for ($oy = 0; $oy <= $h; $oy++) {
                    $tile = match (true) {
                        $ox === 0 && $oy === 0 => F('ISLAND1'),
                        $ox === $w && $oy === 0 => F('ISLAND2'),
                        $ox === 0 && $oy === $h => F('ISLAND3'),
                        $ox === $w && $oy === $h => F('ISLAND4'),
                        default => F('GRASS'),
                    };
                    $level->setTile($cell * $i + $ox + $xPos, $cell * $j + $oy + $yPos, $tile);
                }
            }
            // 0-4 things on the island
            for ($n = 1; $n <= rnd(4); $n++) {
                $x = $cell * $i + $xPos + rnd($w);
                $y = $cell * $j + $yPos + rnd($h);
                $k = $level->idx($x, $y);
                switch (rnd(11)) {
                    case 0:                                       // a chest
                        $r = rnd(99);
                        [$fg, $treasure] = match (true) {
                            $r <= 39 => [F('CHEST'), Items::mundaneTreasure($depth)],
                            $r <= 69 => [F('BLUECHEST1'), Items::uncommonTreasure($depth)],
                            $r <= 84 => [F('BLUECHEST2'), Items::uncommonTreasure($depth)],
                            $r <= 94 => [F('GREENCHEST1'), Items::magicTreasure($depth)],
                            default => [F('GREENCHEST2'), Items::magicTreasure($depth)],
                        };
                        $level->fg[$k] = $fg;
                        $level->stat1[$k] = $treasure;
                        break;
                    case 1: $level->fg[$k] = F('ROCK_PILE'); break;
                    case 2: grave_at($level, $x, $y); break;
                    case 3: case 4:
                        $level->fg[$k] = random_bones();
                        $level->stat1[$k] = rnd(99) < 25 ? (($m = Monsters::random($depth, false, false, true)) ? Monsters::number($m['hash']) : 0) : 0;
                        break;
                    case 5: case 6: case 7: $level->fg[$k] = F('PLANT'); break;
                    case 8: $level->fg[$k] = F('CAMPFIRE'); break;
                    case 9: $level->fg[$k] = F('GOLD'); break;
                    case 10: $level->fg[$k] = F('HUT'); break;
                    case 11:
                        // a mimic (the original puts the monster's number in the foreground; here it is the monster)
                        if (!$mimics || isset($occupied[$k]) || $level->fg[$k]) break;
                        $m = $mimics[rnd(count($mimics) - 1)];
                        [$container, $item] = Monsters::treasure($m);
                        $level->monsters[] = ['kind' => $m['hash'], 'x' => $x, 'y' => $y, 'hp' => $m['life'],
                            'status' => Monsters::randomStatus($m), 'skilldrop' => rnd(999), 'container' => $container, 'item' => $item];
                        $occupied[$k] = true;
                        break;
                }
            }
        }
    }
    // under water
    for ($n = 1; $n <= $depth; $n++) {
        for ($tries = 1; $tries <= 500; $tries++) {
            $x = rnd($size - 3) + 2;
            $y = rnd($size - 3) + 2;
            $k = $level->idx($x, $y);
            if ($level->bg[$k] === F('WATER') && !$level->fg[$k]) break;
        }
        if ($tries > 500) continue;
        switch (rnd(4)) {
            case 0:
                if (rnd(100) < 80) $level->setTile($x, $y, F('WATER_CHEST'), 0, Items::mundaneTreasure($depth));
                else $level->setTile($x, $y, F('WATER_GREEN_CHEST'), 0, Items::magicTreasure($depth));
                break;
            case 1: case 2: $level->setTile($x, $y, F('WATER'), F('WATER_SKELETON')); break;
            default: $level->setTile($x, $y, F('WATER_GOLD'));
        }
    }
    // entrance and exit on free grass, the exit far away
    for ($tries = 1; $tries <= 500; $tries++) {
        $level->entrance = ['x' => 1 + rnd($size - 2), 'y' => 1 + rnd($size - 2)];
        $k = $level->idx($level->entrance['x'], $level->entrance['y']);
        if ($level->bg[$k] === F('GRASS') && !$level->fg[$k] && !isset($occupied[$k])) break;
    }
    for ($tries = 1; ; $tries++) {
        if ($tries > 500) {
            $level->exit = outdoor_corner($size);
            break;
        }
        $level->exit = ['x' => 1 + rnd($size - 2), 'y' => 1 + rnd($size - 2)];
        $k = $level->idx($level->exit['x'], $level->exit['y']);
        if ($level->bg[$k] === F('GRASS') && !$level->fg[$k] && !isset($occupied[$k])
            && abs($level->exit['x'] - $level->entrance['x']) + abs($level->exit['y'] - $level->entrance['y']) > intdiv($size, 2)) break;
    }
    foreach ([$level->entrance, $level->exit] as $c) {
        $k = $level->idx($c['x'], $c['y']);
        $level->monsters = array_values(array_filter($level->monsters, fn($m) => $m['x'] !== $c['x'] || $m['y'] !== $c['y']));
        unset($occupied[$k]);
    }
    // the monsters: 5/6 from the water (nine of ten lurking), the rest from the land; none near the entrance
    $noSpawn = [[$level->entrance['x'], $level->entrance['y']]];
    $occupied[$level->idx($level->exit['x'], $level->exit['y'])] = true;
    for ($n = 0; $n <= intdiv($size * $size, 12); $n++) {
        $water = rnd(5) > 0;
        $lurker = $water && rnd(9) > 0;
        $m = Monsters::spawnRandom($level, Monsters::random($depth, false, $water), $occupied, [], $noSpawn);
        if (!$m) continue;
        if ($lurker) {
            $level->setTile($m['x'], $m['y'], F('WATER'), F('WATERMONSTER'), Monsters::number($m['kind']), $m['status']);
            continue;
        }
        $occupied[$level->idx($m['x'], $m['y'])] = true;
        $level->monsters[] = $m;
    }
}
