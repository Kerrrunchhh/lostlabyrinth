<?php
// Points and the high score list (attributes.pbi ScoreEvent, PlayerGetHighScore; highscore.pbi, death.pbi
// highscore_entry). The points live in the character ('score': level, adventure and combat points, 'stats':
// counters for the statistics); the list is the table highscores, one entry per character and game.

final class Score
{
    /** ScoreEvent: event => [kind of points, points, statistics counter or null] */
    public const EVENTS = [
        'NEW_LEVEL' => ['level', 10, 'levelsExplored'],
        'MONSTER_KILL' => ['combat', 0.2, 'monstersKilled'],
        'MONSTER_SNEAK' => ['combat', 0.2, null],
        'MONSTER_CHARM' => ['combat', 0.2, null],
        'TRAP_DETECT' => ['adventure', 0.2, null],
        'TRAP_TRIGGERED' => ['adventure', 0.1, null],
        'TRAP_DODGED' => ['adventure', 0.2, null],
        'TRAP_DISARMED' => ['adventure', 0.5, 'trapsDisarmed'],
        'FOUND_SECRET_DOOR' => ['adventure', 0.2, 'secretDoorsFound'],
        'FOUND_HIDDEN_TREASURE' => ['adventure', 0.2, null],
        'OPEN_DOOR' => ['adventure', 0.05, 'doorsOpened'],
        'UNLOCK_DOOR' => ['adventure', 0.1, null],
        'UNLOCK_CHEST' => ['adventure', 0.2, null],
        'LOOT_CHEST' => ['adventure', 0.1, null],
        'DIG_TREASURE' => ['adventure', 0.2, null],
        'ROOM_EXPLORED' => ['adventure', 1, 'roomsExplored'],
    ];

    /** How many entries the list shows (highscore.pbi: 30 per number of players) */
    public const LIST = 30;

    public static function event(array &$c, string $event): void
    {
        [$kind, $points, $counter] = self::EVENTS[$event];
        $c['score'][$kind] = round(($c['score'][$kind] ?? 0) + $points, 2);
        if ($counter) $c['stats'][$counter] = ($c['stats'][$counter] ?? 0) + 1;
    }

    /**
     * PlayerGetHighScore: the level points, plus gold / 50, combat and adventure points (each no more than the
     * level points), plus 100 per staff piece the group found.
     * @return array{level: int, gold: int, combat: int, adventure: int, staff: int, total: int}
     */
    public static function breakdown(array $c, int $gold, int $staffPieces): array
    {
        $level = (int)($c['score']['level'] ?? 0);
        $out = [
            'level' => $level,
            'gold' => min(intdiv($gold, 50), $level),
            'combat' => min((int)($c['score']['combat'] ?? 0), $level),
            'adventure' => min((int)($c['score']['adventure'] ?? 0), $level),
            'staff' => $staffPieces * 100,
        ];
        $out['total'] = array_sum($out);
        return $out;
    }
}
