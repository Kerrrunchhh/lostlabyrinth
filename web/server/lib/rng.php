<?php
// Seedable RNG. rnd($max, $min) mirrors PureBasic's Random(max[, min]): integer in [min, max].
// mt_rand is deterministic after mt_srand(), so a level seed always yields the same level.

function rng_seed(int $seed): void
{
    mt_srand($seed, MT_RAND_MT19937);
}

function rnd(int $max, int $min = 0): int
{
    return mt_rand($min, $max);
}

/** PureBasic RandomizeArray() */
function rnd_shuffle(array $a): array
{
    for ($i = count($a) - 1; $i > 0; $i--) {
        $j = rnd($i);
        [$a[$i], $a[$j]] = [$a[$j], $a[$i]];
    }
    return $a;
}

/** Neighbour table, first 9 entries (structures.pbi): 0 centre, 1..4 up/right/down/left, 5..8 diagonals */
const NEIGHBOUR = [
    [0, 0],
    [0, -1], [1, 0], [0, 1], [-1, 0],
    [1, -1], [1, 1], [-1, 1], [-1, -1],
];
