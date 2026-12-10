<?php
// Level data: port of the World structure and the tile helpers in tiles.pbi.
// Tiles are addressed 0..size inclusive on both axes; index = x * (size+1) + y (GetTile macro).

require_once __DIR__ . '/fields.php';

final class Level
{
    public int $id = 0;          // levels.id once stored
    public int $version = 0;
    public int $depth;
    public int $size;
    public int $floorType;
    public int $wallType;
    public array $entrance = ['x' => 1, 'y' => 1];
    public array $exit = ['x' => 1, 'y' => 1];

    /** @var int[] */ public array $bg;
    /** @var int[] */ public array $fg;
    /** @var int[] */ public array $stat1;
    /** @var int[] */ public array $stat2;
    /** @var array[] monsters placed by the generator (kind, x, y, hp, status, skilldrop); stored in their own table */
    public array $monsters = [];
    /** @var array[] items lying on the floor placed by the generator (x, y, item); stored in floor_items */
    public array $items = [];
    /** @var array[] special rooms: nr, type (room name), x, y (top left), visions (not yet seen with Visions) */
    public array $rooms = [];
    /** @var array[] triggers left by explored rooms: x, y, tx, ty, signal, action, once (trigger.pbi) */
    public array $triggers = [];
    /** @var array<int,array> merchants by number (tile stat1): face, inventory (40 slots, null = empty) */
    public array $merchants = [];

    public function __construct(int $size, int $depth, ?int $floorType = null, ?int $wallType = null)
    {
        $this->size = $size;
        $this->depth = $depth;
        $this->floorType = $floorType ?? F('EMPTY');
        $this->wallType = $wallType ?? F('WALL');
        $n = ($size + 1) ** 2;
        $this->bg = array_fill(0, $n, 0);
        $this->fg = array_fill(0, $n, 0);
        $this->stat1 = array_fill(0, $n, 0);
        $this->stat2 = array_fill(0, $n, 0);
    }

    public function idx(int $x, int $y): int
    {
        return $x * ($this->size + 1) + $y;
    }

    public function inBounds(int $x, int $y): bool
    {
        return $x >= 0 && $y >= 0 && $x <= $this->size && $y <= $this->size;
    }

    public function getBg(int $x, int $y): int
    {
        return $this->inBounds($x, $y) ? $this->bg[$this->idx($x, $y)] : 0;
    }

    public function getFg(int $x, int $y): int
    {
        return $this->inBounds($x, $y) ? $this->fg[$this->idx($x, $y)] : 0;
    }

    public function getStat1(int $x, int $y): int
    {
        return $this->inBounds($x, $y) ? $this->stat1[$this->idx($x, $y)] : 0;
    }

    public function getStat2(int $x, int $y): int
    {
        return $this->inBounds($x, $y) ? $this->stat2[$this->idx($x, $y)] : 0;
    }

    public function setTile(int $x, int $y, int $bg, int $fg = 0, int $a1 = 0, int $a2 = 0): void
    {
        if (!$this->inBounds($x, $y)) return;
        $i = $this->idx($x, $y);
        $this->bg[$i] = $bg;
        $this->fg[$i] = $fg;
        $this->stat1[$i] = $a1;
        $this->stat2[$i] = $a2;
    }

    public function clearTile(int $x, int $y): void
    {
        $this->setTile($x, $y, $this->floorType);
    }

    /** TileIsImpassable */
    public function isImpassable(int $x, int $y): bool
    {
        if (!$this->inBounds($x, $y)) return true;
        $i = $this->idx($x, $y);
        return (bool)(Fields::prop($this->bg[$i], 'blockWalk') || Fields::prop($this->fg[$i], 'blockWalk'));
    }

    /** TileIsEmpty: walkable and no foreground */
    public function isEmpty(int $x, int $y): bool
    {
        return $this->inBounds($x, $y) && $this->fg[$this->idx($x, $y)] === 0 && !$this->isImpassable($x, $y);
    }

    // ---- storage -------------------------------------------------------------------------

    /** Rooms, triggers and merchants as stored in levels.meta */
    public function packMeta(): string
    {
        return json_encode(['rooms' => $this->rooms, 'triggers' => $this->triggers, 'merchants' => (object)$this->merchants,
            'music' => $this->music, 'charges' => $this->charges, 'type' => $this->type, 'mods' => $this->mods]);
    }

    public function unpackMeta(?string $json): void
    {
        $m = $json ? json_decode($json, true) : [];
        $this->rooms = $m['rooms'] ?? [];
        $this->triggers = $m['triggers'] ?? [];
        $this->music = $m['music'] ?? null;
        $this->type = (int)($m['type'] ?? 13);
        $this->mods = array_map('intval', $m['mods'] ?? []);
        $this->charges = ($m['charges'] ?? []) + self::CHARGES;
        $this->merchants = [];
        foreach ($m['merchants'] ?? [] as $nr => $merchant) $this->merchants[(int)$nr] = $merchant;
    }

    /** Merchant number for a new merchant on this level */
    public function addMerchant(array $merchant): int
    {
        $nr = $this->merchants ? max(array_keys($this->merchants)) + 1 : 0;
        $this->merchants[$nr] = $merchant;
        return $nr;
    }

    /** Pack all tile layers into one compressed binary string for the BLOB column. */
    public function packTiles(): string
    {
        return gzcompress(
            pack('C*', ...$this->bg) . pack('C*', ...$this->fg) .
            pack('v*', ...$this->stat1) . pack('v*', ...$this->stat2),
            6
        );
    }

    public function unpackTiles(string $blob): void
    {
        $raw = gzuncompress($blob);
        $n = ($this->size + 1) ** 2;
        $this->bg = array_values(unpack('C*', substr($raw, 0, $n)));
        $this->fg = array_values(unpack('C*', substr($raw, $n, $n)));
        $toSigned = fn(int $v): int => $v >= 0x8000 ? $v - 0x10000 : $v;
        $this->stat1 = array_map($toSigned, array_values(unpack('v*', substr($raw, 2 * $n, 2 * $n))));
        $this->stat2 = array_map($toSigned, array_values(unpack('v*', substr($raw, 4 * $n, 2 * $n))));
    }

    /**
     * What a client may see: hidden things are masked (DrawTile hides them too),
     * so they cannot be found by reading the network traffic.
     */
    /**
     * The labyrinth's music (GenerateLabyrinth: Min(130, Random(depth x 10)): ballada up to 30, greatness up to
     * 70, last sun up to 110, else creature). Levels from before music get one by their depth.
     */
    public ?string $music = null;

    /** The level type (LevelTypes: 13 = the labyrinth, 1..12 the special levels) */
    public int $type = 13;

    /** The level modifiers (LevelMods), at most three */
    public array $mods = [];

    /** How often the special items work on this level (GenerateLevel: \Spellbook = 1, \Cauldron = 1) */
    public const CHARGES = ['spellbook' => 1, 'cauldron' => 1];
    public array $charges = self::CHARGES;

    public static function pickMusic(int $depth, int $roll): string
    {
        $n = min(130, $roll);
        return $n <= 30 ? 'ballada' : ($n <= 70 ? 'greatness' : ($n <= 110 ? 'lastsun' : 'creature'));
    }

    public function clientTiles(): array
    {
        $fg = $this->fg;
        $hidden = F('HIDDEN_TREASURE');
        $lurker = F('WATERMONSTER');
        $secret = [F('SECRET_DOOR'), F('ILLU_WALL_UNDETECTED')];
        foreach ($fg as $i => $f) {
            if ($f === $hidden || $f === $lurker) $fg[$i] = 0;      // the lurker looks like any water
            elseif ($f && (Fields::prop($f, 'isTrap') & 1) && $this->stat2[$i] > -1) $fg[$i] = 0;   // trap not found yet
            elseif (in_array($f, $secret, true)) $fg[$i] = $this->wallType;
        }
        return [
            'bg' => base64_encode(pack('C*', ...$this->bg)),
            'fg' => base64_encode(pack('C*', ...$fg)),
        ];
    }
}
