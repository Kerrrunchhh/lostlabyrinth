<?php
// Special rooms: port of rooms.pbi (LoadMaps, PlaceRoom, ExploreRoom), roomeditor.pbi (InsertMap)
// and trigger.pbi (ResolveTrigger). Room templates come from pb/maps/rooms, converted by
// web/tools/extract_rooms.py into server/data/rooms.json.
//
// A room is placed as an 8x8 block of question mark tiles (stat2 = room number). The first
// character to walk into it explores it: the template is copied into the level with its
// monsters, items, chests, traps and merchants.

require_once __DIR__ . '/level.php';
require_once __DIR__ . '/rng.php';
require_once __DIR__ . '/items.php';
require_once __DIR__ . '/monsters.php';
require_once __DIR__ . '/traps.php';
require_once __DIR__ . '/merchants.php';

final class Rooms
{
    public const ROOM_SIZE = 8;               // #DEFAULT_ROOM_SIZE
    private const TWO_ROOMS_BORDER = 50;
    private const THREE_ROOMS_BORDER = 100;

    public const SIGNAL_MONSTER_DIES = 1;
    public const SIGNAL_ON_ENTER = 2;
    public const ACTION_PLACE_EXIT = 1;
    public const ACTION_TELEPORT_HERE = 2;
    /** #TRIGGER_ACTION_PLACE_STAFF_PIECE (+ the piece's number, set when the room is laid out) */
    public const ACTION_PLACE_STAFF_PIECE = 3;

    private const SPECIAL_RANDOM_MONSTER = 1;
    private const SPECIAL_RANDOM_TRAP = 2;
    private const SPECIAL_RANDOM_TRAINER = 3;
    private const SPECIAL_RANDOM_COMPANION = 4;
    private const SPECIAL_RANDOM_MERCHANT = 5;

    /** @var array<string,array> room templates by name */
    public static array $rooms = [];
    /** @var string[] RandomRoomTable: names, each as often as its chance multiplier, sorted */
    public static array $table = [];

    public static function load(): void
    {
        if (self::$rooms) return;
        self::$rooms = json_decode(file_get_contents(__DIR__ . '/../data/rooms.json'), true, 512, JSON_THROW_ON_ERROR);
        foreach (self::$rooms as $name => $room) {
            if ($room['staffPiece']) continue;            // staff piece rooms are placed on purpose (not yet)
            if (!self::supported($room)) continue;
            for ($i = 0; $i < $room['multiplier']; $i++) self::$table[] = $name;
        }
        sort(self::$table, SORT_STRING);
    }

    /** Rooms with monsters bigger than one tile (dragon, hydra, greater demon) are left out for now */
    private static function supported(array $room): bool
    {
        foreach ($room['tiles'] as $t) {
            if (!isset($t['monster'])) continue;
            $m = Monsters::find($t['monster']);
            if (!$m || $m['size'] !== [1, 1]) return false;
        }
        return true;
    }

    /**
     * GenerateLabyrinth, "Now generate the rooms": from level 4 on, 1 room (2 from size 50, 3 from size 100),
     * each a random type allowed on this level.
     */
    public static function place(Level $level, ?string $staffRoom = null): void
    {
        if ($level->depth <= 3 || !self::$table) return;
        $count = $level->size < self::TWO_ROOMS_BORDER ? 1 : ($level->size < self::THREE_ROOMS_BORDER ? 2 : 3);
        for ($nr = 1; $nr <= $count; $nr++) {
            $room = self::placeRoom($level, $nr);
            if (!$room) break;
            if ($nr === 1 && $staffRoom) {                  // the next staff piece room (placed on purpose)
                $room['type'] = $staffRoom;
                $level->rooms[] = $room;
                continue;
            }
            do {
                $name = self::$table[rnd(count(self::$table) - 1)];
            } while (self::$rooms[$name]['minlevel'] > $level->depth);
            $room['type'] = $name;
            $level->rooms[] = $room;
        }
    }

    /** PlaceRoom: a free 8x8 area (even coordinates) with at least one floor tile, up to 50 tries */
    private static function placeRoom(Level $level, int $nr): ?array
    {
        $S = self::ROOM_SIZE;
        // at least one walkable tile, and nothing in the way (stairs, indestructible tiles, water)
        $fits = function (int $x, int $y) use ($level, $S): bool {
            $free = false;
            for ($i = 1; $i <= $S; $i++) {
                for ($j = 1; $j <= $S; $j++) {
                    $fg = $level->getFg($x + $i, $y + $j);
                    $bg = $level->getBg($x + $i, $y + $j);
                    if (!Fields::prop($bg, 'blockWalk') && (!$fg || Fields::prop($fg, 'blockWalk'))) $free = true;
                    if (($level->exit['x'] === $x + $i && $level->exit['y'] === $y + $j)
                        || ($level->entrance['x'] === $x + $i && $level->entrance['y'] === $y + $j)) return false;
                    if (($fg && Fields::prop($fg, 'indestructible')) || Fields::prop($bg, 'water')) return false;
                }
            }
            return $free;
        };
        for ($counter = 0; ; $counter++) {
            $x = 3 + rnd($level->size - 12);
            if ($x & 1) $x--;
            $y = 3 + rnd($level->size - 12);
            if ($y & 1) $y--;
            $free = $fits($x, $y);
            if ($counter >= 50) return null;
            if ($free) break;
        }

        for ($i = 1; $i <= $S; $i++) {
            for ($j = 1; $j <= $S; $j++) $level->setTile($x + $i, $y + $j, $level->floorType, F('QUESTIONMARK'), 0, $nr);
        }
        // no items inside (TileRemoveItem)
        $level->items = array_values(array_filter($level->items,
            fn($it) => $it['x'] <= $x || $it['x'] > $x + $S || $it['y'] <= $y || $it['y'] > $y + $S));
        return ['nr' => $nr, 'type' => '', 'x' => $x + 1, 'y' => $y + 1, 'visions' => true];
    }

    /** The room holding staff piece number n (map.txt: staff_piece = n) */
    public static function staffRoom(int $n): ?string
    {
        foreach (self::$rooms as $name => $room) if ($room['staffPiece'] === $n) return $name;
        return null;
    }

    /** The room a question mark tile belongs to (stat2 = room number) */
    public static function at(Level $level, int $x, int $y): ?array
    {
        $nr = $level->getStat2($x, $y);
        foreach ($level->rooms as $room) if ($room['nr'] === $nr) return $room;
        return null;
    }

    /**
     * ExploreRoom + InsertMap: copy the room template into the level.
     * @param int $treasureLevel dungeon level + luck of the explorer (chest contents)
     * @return array{monsters: array[], items: array[], enter: ?array{x:int,y:int}}
     *         monsters (rows as Monsters::spawnRandom) and floor items to store; where the explorer is put
     */
    public static function explore(Level $level, array $room, int $treasureLevel): array
    {
        $tpl = self::$rooms[$room['type']];
        $rx = $room['x'];
        $ry = $room['y'];
        $depth = $level->depth;
        $out = ['monsters' => [], 'items' => [], 'enter' => null];

        $tiles = [];
        foreach ($tpl['tiles'] as $t) $tiles[$t['x'] . ',' . $t['y']] = $t;

        for ($i = 0; $i < $tpl['size']; $i++) {
            for ($j = 0; $j < $tpl['size']; $j++) {
                $t = $tiles["$i,$j"] ?? ['bg' => 0, 'fg' => 0, 's1' => 0, 's2' => 0];
                [$bg, $fg, $s1, $s2] = [$t['bg'], $t['fg'], $t['s1'], $t['s2']];

                // randomize water tiles: chests, gold, bones; a water monster on every 12th, nine of ten lurking
                $water = false;
                if ($bg === F('WATER') && !$fg) {
                    $water = true;
                    switch (rnd(31)) {
                        case 31: $bg = F('WATER_GREEN_CHEST'); break;
                        case 29: case 30: $bg = F('WATER_CHEST'); break;
                        case 27: case 28: $bg = F('WATER_GOLD'); break;
                        case 25: case 26: $fg = F('WATER_SKELETON'); break;
                        default:
                            if (!isset($t['monster']) && rnd(11) === 0 && ($m = Monsters::random($depth, false, true))) {
                                $status = Monsters::randomStatus($m);
                                if (rnd(9) === 9) {
                                    $out['monsters'][] = ['status' => $status] + self::monster($m, $rx + $i, $ry + $j);
                                } else {
                                    [$fg, $s1, $s2] = [F('WATERMONSTER'), Monsters::number($m['hash']), $status];
                                }
                            }
                    }
                }

                if ($fg === F('GAMBLER')) $s1 = $depth * 7 + rnd($depth * 6);
                if ($fg === F('STAFFPIECE')) $s1 = $tpl['staffPiece'];       // InsertMap: the piece's number

                // chests hold their item in stat1
                if ($fg && Fields::prop($fg, 'hasTreasure')) {
                    $s1 = match ($fg) {
                        F('CHEST'), F('MEADOW_CHEST') => Items::mundaneTreasure($treasureLevel - 1),
                        F('BLUECHEST1'), F('BLUECHEST2') => Items::uncommonTreasure($treasureLevel - 1),
                        F('MEADOW_GREENCHEST1'), F('GREENCHEST1'), F('MEADOW_GREENCHEST2'), F('GREENCHEST2') => Items::magicTreasure($treasureLevel - 1),
                        default => $s1,
                    };
                }
                if ($bg === F('WATER_CHEST')) $s1 = Items::mundaneTreasure($treasureLevel);
                if ($bg === F('WATER_GREEN_CHEST')) $s1 = Items::magicTreasure($treasureLevel);

                if ($fg && Traps::isTrap($fg)) {
                    $s1 = rnd(99);   // difficulty
                    $s2 = rnd(99);   // detect chance
                }
                if ($fg && Fields::prop($fg, 'hasBones')) {          // a quarter of the bones (not in the water) are bone lurkers
                    $s1 = 0;
                    if (!$water && rnd(99) < 25 && ($m = Monsters::random($depth, false, false, true))) $s1 = Monsters::number($m['hash']);
                }

                // SetTile: background 0 keeps the floor underneath
                $level->setTile($rx + $i, $ry + $j, $bg ?: $level->getBg($rx + $i, $ry + $j), $fg, $s1, $s2);

                if (isset($t['monster'])) {
                    $m = Monsters::find($t['monster']);
                    if ($m) $out['monsters'][] = self::monster($m, $rx + $i, $ry + $j);
                }
                if (isset($t['item']) && $t['item']['id'] > 0) {
                    $it = $t['item'];
                    $item = Items::spawn($it['id'], max(1, $it['amount']));
                    foreach (['status', 'power', 'durability'] as $k) if ($it[$k]) $item[$k] = $it[$k];
                    $out['items'][] = ['x' => $rx + $i, 'y' => $ry + $j, 'item' => $item];
                }
            }
        }

        foreach ($tpl['triggers'] as $tr) {
            if ($tr['signal'] === self::SIGNAL_ON_ENTER) {
                $out['enter'] = ['x' => $rx + $tr['tx'], 'y' => $ry + $tr['ty']];
            } elseif ($tr['signal'] === self::SIGNAL_MONSTER_DIES) {
                $action = $tr['action'] === self::ACTION_PLACE_STAFF_PIECE ? $tr['action'] + $tpl['staffPiece'] : $tr['action'];
                $level->triggers[] = ['x' => $rx + $tr['x'], 'y' => $ry + $tr['y'], 'tx' => $rx + $tr['tx'], 'ty' => $ry + $tr['ty'],
                                      'signal' => $tr['signal'], 'action' => $action, 'once' => $tr['once']];
            }
        }

        foreach ($tpl['specials'] as $sp) {
            $x = $rx + $sp['x'];
            $y = $ry + $sp['y'];
            switch ($sp['field']) {
                case self::SPECIAL_RANDOM_MONSTER:
                    $m = Monsters::random($depth);
                    if ($m) {
                        $row = self::monster($m, $x, $y);
                        $row['status'] = Monsters::STATUS_NORMAL;
                        $out['monsters'][] = $row;
                    }
                    break;
                case self::SPECIAL_RANDOM_TRAP:
                    $trap = Traps::random($depth);
                    if ($trap) $level->setTile($x, $y, $level->getBg($x, $y), $trap, rnd(99), rnd(99));
                    break;
                case self::SPECIAL_RANDOM_TRAINER:
                    $level->setTile($x, $y, $level->getBg($x, $y), F('TRAINER1') + rnd(9), 0);
                    break;
                case self::SPECIAL_RANDOM_COMPANION:
                    $level->setTile($x, $y, $level->getBg($x, $y), F('TRAINER1') + rnd(9), -1);
                    break;
                case self::SPECIAL_RANDOM_MERCHANT:
                    $merchant = Merchants::create(null, $depth, false);
                    $level->setTile($x, $y, $level->getBg($x, $y), $merchant['face'], $level->addMerchant($merchant));
                    break;
            }
        }

        foreach ($level->rooms as $n => $r) {
            if ($r['nr'] === $room['nr']) $level->rooms[$n]['explored'] = true;
        }
        // remove monsters standing on tiles that are now walls
        $out['monsters'] = array_values(array_filter($out['monsters'], fn($m) => !$level->isImpassable($m['x'], $m['y'])));
        return $out;
    }

    /** SpawnMonster with item drop, as rooms place them */
    private static function monster(array $m, int $x, int $y): array
    {
        $row = ['kind' => $m['hash'], 'x' => $x, 'y' => $y, 'hp' => $m['life'], 'status' => Monsters::randomStatus($m),
                'skilldrop' => rnd(999), 'container' => 0, 'item' => 0];
        [$row['container'], $row['item']] = Monsters::treasure($m);
        return $row;
    }

    /**
     * ResolveTrigger: a monster died at x,y. Opens the way out of boss rooms, places their staff piece.
     * @return string[] what happened, for the message log
     */
    public static function resolve(Level $level, int $signal, int $x, int $y): array
    {
        $hit = [];
        foreach ($level->triggers as $n => $tr) {
            if ($tr['x'] !== $x || $tr['y'] !== $y || $tr['signal'] !== $signal) continue;
            if ($tr['action'] === self::ACTION_PLACE_EXIT) {
                $level->setTile($tr['tx'], $tr['ty'], $level->floorType, F('OPEN_DOOR'));
                $hit[] = 'Ein Ausgang öffnet sich!';
            } elseif ($tr['action'] > self::ACTION_PLACE_STAFF_PIECE && $tr['action'] <= self::ACTION_PLACE_STAFF_PIECE + 9) {
                $level->setTile($tr['tx'], $tr['ty'], $level->getBg($tr['tx'], $tr['ty']), F('STAFFPIECE'), $tr['action'] - self::ACTION_PLACE_STAFF_PIECE);
                $hit[] = 'Ein Teil des Stabes erscheint!';
            }
            if ($tr['once']) unset($level->triggers[$n]);
        }
        $level->triggers = array_values($level->triggers);
        return $hit;
    }
}

Rooms::load();
