<?php
// Port of astar.pbi: 4-directional A* with uniform step cost 10.

require_once __DIR__ . '/rng.php';

/**
 * @param ?callable $routable fn(int $x, int $y): bool (TileIsRoutable); default: not impassable
 * @return ?array list of ['x'=>..,'y'=>..] excluding start, including target; null if no path
 */
function astar(int $sx, int $sy, int $tx, int $ty, Level $level, ?callable $routable = null): ?array
{
    if ($sx === $tx && $sy === $ty) return [];
    $routable ??= fn(int $x, int $y): bool => !$level->isImpassable($x, $y);
    if (!$routable($tx, $ty)) return null;

    $key = fn(int $x, int $y): int => $x * 65536 + $y;
    $open = [['x' => $sx, 'y' => $sy, 'cost' => 0, 'px' => $sx, 'py' => $sy]];
    $closed = [];
    $detected = [];

    while ($open) {
        $node = array_shift($open);
        $k = $key($node['x'], $node['y']);
        if (!isset($closed[$k]) || $closed[$k]['cost'] > $node['cost']) $closed[$k] = $node;

        if ($node['x'] === $tx && $node['y'] === $ty) {
            $path = [];
            $n = $closed[$k];
            while ($n['x'] !== $sx || $n['y'] !== $sy) {
                array_unshift($path, ['x' => $n['x'], 'y' => $n['y']]);
                $n = $closed[$key($n['px'], $n['py'])];
            }
            return $path;
        }

        for ($i = 1; $i <= 4; $i++) {
            $x = $node['x'] + NEIGHBOUR[$i][0];
            $y = $node['y'] + NEIGHBOUR[$i][1];
            $nk = $key($x, $y);
            if (isset($closed[$nk]) || isset($detected[$nk])) continue;
            $detected[$nk] = true;
            if (!$level->inBounds($x, $y)) continue;
            if ($routable($x, $y)) {
                $cost = $node['cost'] + 10;
                $at = count($open);
                while ($at > 0 && $open[$at - 1]['cost'] > $cost) $at--;
                array_splice($open, $at, 0, [['x' => $x, 'y' => $y, 'cost' => $cost, 'px' => $node['x'], 'py' => $node['y']]]);
            }
        }
    }
    return null;
}
