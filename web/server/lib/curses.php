<?php
// Curses, ported from init_curses.pbi (PlayerHasCurse, PlayerAddCurse, PlayerRemoveCurse, PlayerReduceCurse)
// and the curse part of PlayerEndTurn (after_turn.pbi). A character keeps its curses in 'curses':
// a list of ['curse' => key, 'duration' => turns], the oldest first.
//
// Where the curses work: Character (luck, dexterity, strength, vision, max life and mana), Combat (attack,
// armour, monster hit chance, double damage), Magic (spell power, duration), GameService (speed, ambushes,
// sanctum, nexus, chests, gold, merchants, level ups), Inventory (hunger, thirst, poison, weight).
// Not yet: Hades (bones rise; there are no bones yet), Poseidon (no water yet), Gaia (no wear yet).

require_once __DIR__ . '/combat.php';

final class Curses
{
    /** The curses in the order of their CurseID (constants.pbi): key => [hash, icon in negative_effect.png] */
    public const ALL = [
        'NAMENLOS' => ['CURSE_Nameless_Curse', 10],          // no level ups
        'DER_TIAMAT' => ['CURSE_Curse_of_Tiamat', 11],       // one damage every turn
        'DER_HEKATE' => ['CURSE_Curse_of_Hekate', 12],       // spell power 1
        'DES_ARES' => ['CURSE_Curse_of_Ares', 13],           // attack 10 %
        'PARALYSE' => ['CURSE_Paralysis', 14],               // speed 1
        'DER_ARTEMIS' => ['CURSE_Curse_of_Artemis', 15],     // dexterity 1
        'DES_ACHILLES' => ['CURSE_Curse_of_Achilles', 16],   // double damage
        'BLINDHEIT' => ['CURSE_Curse_of_Blindness', 9],      // sight 20 px
        'DES_HEPHAISTOS' => ['CURSE_Curse_of_Hephaistos', 17], // armour does not work
        'DES_HADES' => ['CURSE_Curse_of_Hades', 18],         // all skeletons rise
        'DES_SETH' => ['CURSE_Curse_of_Seth', 19],           // the nexus does not work
        'DES_APOPHIS' => ['CURSE_Curse_of_Apophis', 20],     // poison lasts forever
        'DES_DAGDA' => ['CURSE_Curse_of_Dagda', 21],         // double hunger
        'DER_NAIADEN' => ['CURSE_Curse_of_Naiaden', 22],     // double thirst
        'DES_OSIRIS' => ['CURSE_Curse_of_Osiris', 23],       // the sanctum does not work
        'DES_LEPRECHAUN' => ['CURSE_Curse_of_the_Leprechaun', 24], // no gold
        'DES_MARDUK' => ['CURSE_Curse_of_Marduk', 25],       // twice as many ambushes
        'DER_ASTARTE' => ['CURSE_Curse_of_Astarte', 26],     // chests cannot be looted
        'DES_POSEIDON' => ['CURSE_Curse_of_Poseidon', 27],   // double drowning damage
        'DER_TANIS' => ['CURSE_Curse_of_Tanis', 28],         // half spell duration
        'DER_ATHENE' => ['CURSE_Curse_of_Athene', 29],       // monsters hit 90 % in melee
        'DER_MORRIGU' => ['CURSE_Curse_of_Morrigu', 30],     // monsters hit better from afar
        'CHICKEN' => ['CURSE_Curse_of_the_Chicken', 31],     // a chicken: everything 1
        'MAGNETO' => ['CURSE_Curse_of_Magneto', 32],         // double weight
        'GAIA' => ['CURSE_Curse_of_Gaia', 33],               // equipment breaks twice as often
        'NOSFERATU' => ['CURSE_Curse_of_Nosferatu', 34],     // merchants and teachers flee
        'FORTUNA' => ['CURSE_Curse_of_Fortuna', 35],         // luck -10
        'VEXX' => ['CURSE_Curse_of_Vexx', 36],               // no mana regained
        'WEAKNESS' => ['CURSE_Weakness', 37],                // strength 1
        'MANABURN' => ['CURSE_Mana_Burn', 41],               // mana burns and hurts
        'HEX' => ['CURSE_Curse_of_Hex', 54],                 // no life regained
    ];

    /** PlayerHasCurse: the turns left, 0 if not cursed */
    public static function has(array $c, string $key): int
    {
        foreach ($c['curses'] ?? [] as $k) if ($k['curse'] === $key) return $k['duration'];
        return 0;
    }

    /**
     * PlayerAddCurse: a random curse for null; cursed characters suffer twice as long, the favoured of the
     * gods half as long (at least 1); the same curse again adds its duration. @return string the curse
     */
    public static function add(array &$c, ?string $key, int $duration): string
    {
        $key ??= array_keys(self::ALL)[rnd(count(self::ALL) - 1)];
        if (Combat::has($c, 'VERFLUCHT')) $duration *= 2;
        if (Combat::has($c, 'FAVOURED_OF_THE_GODS')) $duration = max(1, intdiv($duration, 2));
        foreach ($c['curses'] ?? [] as $n => $k) {
            if ($k['curse'] !== $key) continue;
            $c['curses'][$n]['duration'] += $duration;
            return $key;
        }
        $c['curses'][] = ['curse' => $key, 'duration' => $duration];
        return $key;
    }

    /** PlayerRemoveCurse: one curse or all of them. @return bool something was removed */
    public static function remove(array &$c, ?string $key = null): bool
    {
        $before = count($c['curses'] ?? []);
        $c['curses'] = $key === null ? [] : array_values(array_filter($c['curses'] ?? [], fn($k) => $k['curse'] !== $key));
        return count($c['curses']) < $before;
    }

    /** PlayerReduceCurse: the first curse loses some turns and is gone below 1. @return bool there was a curse */
    public static function reduce(array &$c, int $by): bool
    {
        if (empty($c['curses'])) return false;
        $c['curses'][0]['duration'] -= $by;
        if ($c['curses'][0]['duration'] < 1) array_shift($c['curses']);
        return true;
    }

    /** Message key of a curse's name */
    public static function name(string $key): string
    {
        return self::ALL[$key][0] . '_name';
    }

    /**
     * PlayerEndTurn, the curses: Tiamat hurts 1 (true damage), the mana burn burns 1/20 of the mana (+1) and
     * hurts as much (magic damage; it ends when the mana is gone); then every curse loses a turn.
     * @return array events; life may drop below 1, the caller handles death
     */
    public static function endTurn(array &$c, string $name): array
    {
        $events = [];
        $hurt = function (int $amount, string $type, string $curse) use (&$c, &$events, $name) {
            $done = Combat::damagePlayer($c, $amount, $type);
            $events[] = ['MESSAGE_DAMAGE_SUFFERED+ (+MESSAGE_DAMAGE_TYPE_' . ($type === 'TRUE' ? 'TRUE' : 'ARCANE') . '+)',
                Combat::args(['m' => '@' . self::name($curse), 'p' => $name, 'd' => (string)$done]), 'RED'];
        };
        if (self::has($c, 'DER_TIAMAT')) $hurt(1, 'TRUE', 'DER_TIAMAT');
        if (self::has($c, 'MANABURN')) {
            if ($c['mana'] > 0) {
                $burn = intdiv($c['mana'], 20) + 1;       // #POISON_DAMAGE_FACTOR
                $c['mana'] -= $burn;
                $hurt($burn, 'MAGIC', 'MANABURN');
            } else {
                self::remove($c, 'MANABURN');
            }
        }
        $list = [];
        foreach ($c['curses'] ?? [] as $k) {
            if (--$k['duration'] >= 1) $list[] = $k;
        }
        $c['curses'] = $list;
        return $events;
    }
}
