<?php
// Merchants: port of trader.pbi (CreateMerchant, DisplayMerchantScreen buy/sell rules)
// and inventory.pbi (ItemGetValue).
//
// A merchant is ['face' => tile id, 'inventory' => [0..50 => item instance or null]].
// It lives in the level's meta data; the trader tile holds the merchant number in stat1.

require_once __DIR__ . '/items.php';
require_once __DIR__ . '/fields.php';
require_once __DIR__ . '/rng.php';

final class Merchants
{
    /** #BACKPACK_LIMIT: merchant slots 0..50 */
    public const SLOTS = 51;
    private const MAXLEVELS = 150;

    /** Trader faces (tile ids) as chosen by CreateMerchant(#PB_Any) */
    public static function faces(): array
    {
        return [F('TRADER1'), F('TRADER5'), F('TRADER2'), F('TRADER2_2'), F('TRADER3'),
                F('TRADER6'), F('TRADER9'), F('TRADER10'), F('TRADER4'), F('TRADER4_4')];
    }

    public static function isTrader(int $fg): bool
    {
        return $fg !== 0 && in_array($fg, self::faces(), true);
    }

    /** CreateMerchant: a new merchant with wares for this dungeon level. $face null = random */
    public static function create(?int $face, int $level, bool $small): array
    {
        $faces = self::faces();
        $face ??= $faces[rnd(9)];
        $inv = array_fill(0, self::SLOTS, null);
        $id = fn(string $key) => Items::id($key);
        $type = fn(string $t, bool $magic, int $lvl) => Items::randomOfType($t, $magic, $lvl);
        $list = fn(string $l, int $lvl, bool $magic) => Items::randomItem($l, $lvl, $magic);
        $max = self::MAXLEVELS;
        $put = function (int $slot, int $itemId) use (&$inv) {
            if ($itemId > 0) $inv[$slot] = Items::spawn($itemId);
        };

        if ($small) {
            [$a, $b] = match (rnd(13)) {
                0 => [$id('WASSERSCHLAUCH'), $type('FOOD', false, $level)],
                1 => [$id('FACKEL1'), $id('FACKEL1')],
                2 => [$id('SCHRIFTROLLE'), $id('SCHRIFTROLLE')],
                3 => [$id('SILBERNER_SCHLUESSEL'), $id('GOLDENER_SCHLUESSEL')],
                4 => [$type('TOOL', true, $level), $type('TOOL', true, $level)],
                5 => [$type('POTION', true, 1), $type('POTION', true, 1)],
                6 => [$type('EMERALD', true, $max), $type('EMERALD', true, $max)],
                7 => [$id('LEDERRUESTUNG1'), $id('LEDERRUESTUNG2')],
                8 => [$id('STIEFEL1'), $id('STIEFEL2')],
                9 => [$id('APFEL'), $id('APFEL')],
                10 => [$type('FOOD', false, $max), $type('FOOD', false, $max)],
                11 => [$id('STEINE'), $id('SCHLEUDER')],
                12 => [$id('ARMBRUST'), $id('PFEIL')],
                default => [$id('CANDLE'), $id('CANDLE')],
            };
            $put(0, $a);
            $put(1, $b);
        } else {
            // every big merchant starts with food, light and oil
            $basics = function (bool $chicken = false, bool $ham = false) use ($put, $type, $id, $list, $level) {
                $put(0, $type('FOOD', false, $level));
                $put(1, $chicken ? $id('HUEHNCHEN') : ($ham ? $id('SCHINKEN') : $type('FOOD', false, $level)));
                $put(2, $id('FACKEL1'));
                $put(3, $id('LAMPE1'));
                $put(4, $id('OEL'));
                $put(5, $list('MISC', $level, false));
            };
            switch ($face) {
                case F('TRADER1'):
                    $basics();
                    $put(6, $id('PFEIL'));
                    for ($i = 7; $i <= 28; $i++) $put($i, $type('WEAPON', false, $level));
                    for ($i = 29; $i <= 39; $i++) $put($i, $type('ARMOR', false, $level));
                    break;

                case F('TRADER2'):
                case F('TRADER2_2'):
                    $basics();
                    $put(6, $list('AMMO', $level, true));
                    $put(7, $list('AMMO', $level, true));
                    $put(8, $list('TOOL', $level, true));
                    $put(9, $list('MISC', $level, true));
                    $put(10, $list('MISC', $level, true));
                    $put(11, $list('ARMOR', $level, true));
                    $put(12, $list('ARMOR', $level, true));
                    $put(13, $list('MISC', $level, true));
                    $put(14, $list('ARMOR', $level, true));
                    $put(15, $list('WEAPON', $level, true));
                    $put(16, $list('WEAPON', $level, true));
                    for ($i = 17; $i <= 20; $i++) $put($i, $list('STAFF', $level, true));
                    for ($i = 21; $i <= 24; $i++) $put($i, $type('EMERALD', true, $max));
                    $put(25, $list('MISC', $level, true));
                    $put(26, $list('RING', $level, true));
                    $put(27, $list('RING', $level, true));
                    $put(28, $list('MISC', $level, true));
                    $put(29, $list('ARMOR', $level, true));
                    $put(30, $list('AMMO', $level, true));
                    for ($i = 31; $i <= 39; $i++) $put($i, $type('POTION', true, 1));
                    break;

                case F('TRADER3'):
                    $basics();
                    $put(6, $id('PFEIL'));
                    $put(7, $list('TOOL', $level, true));
                    $put(8, $list('MISC', $level, true));
                    for ($i = 9; $i <= 12; $i++) $put($i, $list('NECKLACE', $level + 2, true));
                    for ($i = 13; $i <= 20; $i++) $put($i, $type('EMERALD', true, $max));
                    $put(21, $list('ARMOR', $level, true));
                    $put(22, $list('ARMOR', $level, true));
                    for ($i = 23; $i <= 39; $i++) $put($i, $type('POTION', true, 1));
                    break;

                case F('TRADER4'):
                case F('TRADER9'):
                    $basics(chicken: true);
                    $put(6, $id('PFEIL'));
                    $put(7, $list('WEAPON', $level, true));
                    $put(8, $id('SEIL'));
                    $put(9, $list('MISC', $level, true));
                    $put(10, Items::magicTreasure($level));
                    $put(11, Items::magicTreasure($level));
                    $put(12, $id('STAHLKUGELN'));
                    $put(13, $id('STEINE'));
                    for ($i = 14; $i <= 19; $i++) $put($i, $list('RING', $level, true));
                    $put(20, $list('WEAPON', $level, true));
                    $put(21, $list('ARMOR', $level, true));
                    $put(22, $list('BOW', $level, true));
                    $put(23, $type('AMMUNITION', false, $level));
                    $put(24, $list('ARMOR', $level, true));
                    $put(25, $list('WEAPON', $level, true));
                    $put(26, $list('WEAPON', $level, true));
                    $put(27, $id('SCHINKEN'));
                    $put(28, $list('ARMOR', $level, true));
                    $put(29, $list('WEAPON', $level, true));
                    $put(30, $list('WEAPON', $level, true));
                    for ($i = 31; $i <= 39; $i++) $put($i, $id('SCHRIFTROLLE'));
                    break;

                case F('TRADER4_4'):
                case F('TRADER10'):
                    $basics(ham: true);
                    $put(6, $id('PFEIL'));
                    $put(7, $list('NECKLACE', $level, true));
                    $put(8, $list('NECKLACE', $level, true));
                    $fixed = ['ANGEL', 'ZAUBEREI', 'FALLENWERKZEUG', 'GOLDENE_AXT', 'GOLDENER_HAMMER', 'ROTER_SPEER',
                              'GOLDENER_DREIZACK', 'BLUTIGE_AXT', 'GOLDENER_MORGENSTERN', 'STAHLHELM1', 'STAHLHELM2',
                              'DAGGER2', 'FLORETTE', 'DAGGER3', 'DAGGER4', 'KURZSCHWERT', 'FALCHION', 'DAGGER5',
                              'FALCHION2', 'BREITSCHWERT', 'BREITSCHWERT2', 'ZWEIHAENDER', 'ZWEIHAENDER2',
                              'STABAXT3', 'STABAXT4', 'SENSE1', 'SENSE2'];
                    foreach ($fixed as $n => $key) $put(9 + $n, $id($key));
                    for ($i = 36; $i <= 39; $i++) $put($i, $id('SCHRIFTROLLE'));
                    break;

                case F('TRADER5'):
                    for ($i = 0; $i <= 10; $i++) $put($i, $type('POTION', true, 1));
                    for ($i = 11; $i <= 15; $i++) $put($i, $type('RING', true, $max));
                    for ($i = 16; $i <= 20; $i++) $put($i, $type('NECKLACE', true, $max));
                    for ($i = 21; $i <= 30; $i++) $put($i, $type('SCROLL', false, $max));
                    for ($i = 31; $i <= 35; $i++) $put($i, $type('EMERALD', false, $max));
                    $put(36, Items::magicTreasure($level));
                    $put(37, $list('MISC', $level, true));
                    break;

                case F('TRADER6'):
                    for ($i = 0; $i <= 4; $i++) $put($i, $type('FOOD', false, $max));
                    $put(5, $type('LIGHT', false, $max));
                    $put(6, $type('LIGHT', false, $max));
                    $put(7, $type('TOOL', false, $max));
                    $put(8, $type('TOOL', false, $max));
                    for ($i = 9; $i <= 11; $i++) $put($i, $type('POTION', false, $max));
                    for ($i = 12; $i <= 26; $i++) $put($i, $type('WEAPON', false, $max));
                    $put(27, $type('WEAPON', true, $max));
                    $put(28, $type('WEAPON', true, $max));
                    for ($i = 29; $i <= 37; $i++) $put($i, $type('ARMOR', false, $max));
                    $put(38, $type('ARMOR', true, $max));
                    $put(39, $type('ARMOR', true, $max));
                    $put(40, Items::magicTreasure($level));
                    break;
            }
        }

        // waterskins are rare before level 20
        foreach ($inv as $n => $item) {
            if ($item && $level < 20 && Items::get($item['id'])['key'] === 'WASSERSCHLAUCH') {
                $inv[$n] = Items::spawn(Items::mundaneTreasure($level));
            }
        }
        return ['face' => $face, 'inventory' => $inv];
    }

    /**
     * ItemGetValue: the full buy price of an item.
     * @param bool $identified potions and mushrooms: is their effect known
     * @param array $effects   Items::effects() of the game (which spell a potion casts)
     */
    /** The price of repairing an item (itemmenue: a third of what the damage takes off its value, at least 1) */
    public static function repairCost(array $item, array $effects): int
    {
        return max(1, intdiv(self::value($item, true, $effects, false) - self::value($item, true, $effects), 3));
    }

    public static function value(array $item, bool $identified, array $effects, bool $withDurability = true): int
    {
        $p = Items::get($item['id']);
        $value = $p['value'];
        if ($p['type'] === 'WEAPON' || $p['type'] === 'BOW') {
            $value = $p['a2'] * ($p['type'] === 'BOW' ? 35 : 20);   // by damage (no enchantments yet)
        }
        if (in_array($p['quality'], ['LOW', 'HIGH'], true) && $p['type'] !== 'BASTON') $value *= $item['power'];
        if ($p['durability'] && $withDurability) $value -= intdiv($value * ($p['durability'] - $item['durability']), $p['durability']);
        if (in_array($p['quality'], ['CHARGED', 'DURATION'], true) && $p['a1'] > 0) $value = intdiv($value * $item['status'], $p['a1']);
        if ($p['key'] === 'UDJAT' && $item['status'] === 0) $value = 50;

        switch ($p['type']) {
            case 'BASTON':
                if ($item['power'] === 2) $value = (int)($value * 1.2);
                if ($item['power'] === 3) $value = (int)($value * 1.5);
                break;
            case 'POTION':
                $spell = $effects[$item['id']] ?? null;
                $level = $spell ? (Items::$data['spells'][$spell]['level'] ?? 0) : 0;
                $value = $identified ? 15 + $level * 5 : 15;
                break;
            case 'MUSHROOM':
                if (!$identified) $value = 0;
                break;
            case 'SCROLL':                                  // by the spell inside: level * 2 + power * 5
                $spell = Items::scrollKey($item);
                if ($identified && $spell) $value = Items::$data['spells'][$spell]['level'] * 2 + ($item['power'] & 255) * 5;
                break;
            case 'AMMUNITION':
                if ($item['amount'] < $p['a1']) $value = 0;
                break;
        }
        return max(0, $value);
    }

    /** What the player pays: haggling (FEILSCHEN) takes a quarter off */
    public static function buyPrice(array $c, array $item, array $effects): int
    {
        $price = self::value($item, true, $effects);
        if (Inventory::has($c, 'FEILSCHEN')) $price = max(1, intdiv($price * 3, 4));
        return $price;
    }

    /** What the merchant pays: half the value */
    public static function sellPrice(array $c, array $item, array $effects): int
    {
        return intdiv(self::value($item, Inventory::identified($c, $item), $effects), 2);
    }
}
