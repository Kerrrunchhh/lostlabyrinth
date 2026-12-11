<?php
// JSON API. All requests: POST application/json {"action": "...", ...}
// The player token comes in the X-Player-Token header.
//
//   create   {name, mode: single | multi}              -> {code, token}   (multi: a waiting room first)
//   room     {}                                        -> {code, mode, waiting, host, players}   (the waiting room)
//   start    {}                                        -> {ok}   (the host starts the waiting game)
//   leave    {}                                        -> {ok}   (a guest leaves the waiting room)
//   join     {code, name}                              -> {code, token}
//   state    {since, levelId, levelVersion, eventAfter} -> game state (or {unchanged})
//   character {appearance: 0..27, skills: [skill ids]} -> {ok}
//   move     {dir: 1 up | 2 right | 3 down | 4 left}   -> {ok}
//   activate {}                                        -> {ok}
//   skip     {}                                        -> {ok}   (end the turn, steps left are lost)
//   equip    {slot: backpack index}                    -> {ok}   (put on / take off)
//   use      {slot}                                    -> {ok}   (eat, drink, light, key, ...)
//   drop     {slot}                                    -> {ok}   (whole stack onto the own tile)
//   buy      {slot: merchant slot}                     -> {ok}   (standing on a trader)
//   sell     {slot: backpack index}                    -> {ok}
//   advance  {stat: 1..10}                             -> {ok}   (level up: attack, dexterity, ... circle; no turn needed)
//   cast     {spell: key, x?, y?, reagent?}            -> {ok}   (x, y: target tile of bolts and other aimed spells;
//                                                                 reagent: backpack slot of the item to sacrifice)
//   skill    {skill, x?, y?, confirm?}                 -> {ok, cost?}   (ActivateSkill; a bribe without confirm: its price)
//   assemble {}                                        -> {ok}   (all nine staff pieces: the game is won)
//   hire     {}                                        -> {ok}   (hire the companion one stands on, one turn)
//   train    {}                                        -> {ok}   (be trained by the teacher one stands on, one turn)
//   choose   {option}                                  -> {ok}   (the dialog of the tile one stands on: a wish of the
//                                                                  magic lamp, helping the wounded hero, the helpful
//                                                                  wizard, an inventory slot to sacrifice; one turn)
//   repair   {slot}                                    -> {ok}   (crafting: mend a weapon or armour for gold, one turn)
//   craft    {skill, slot?, with?, spell?}             -> {ok}   (alchemy, thaumaturgy, arcane writings, enchanting)
//   weave    {level?: 1..9, reset?: OFF|TURN|USE}       -> {ok}   (spell weaving, no turn needed)
//   style    {style: NORMAL, OFFENSIVE, ...}           -> {ok}   (fighting technique, no turn needed)
//   sneak    {}                                        -> {ok}   (sneaking on / off, no turn needed)
//   games    {tokens: {code: token}}                   -> {games: [...]}   (lobby: games to continue)
//   saves    {}                                        -> {slots, saves: [...]}
//   save     {slot: 1..10, name}                       -> {ok}   (no turn needed)
//   load     {slot}                                    -> {ok}   (the whole game, for all players)

declare(strict_types=1);

require_once __DIR__ . '/lib/game.php';

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

function reply(array $data, int $status = 200): never
{
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') reply(['error' => 'POST only'], 405);
    $in = json_decode(file_get_contents('php://input') ?: '{}', true, 16, JSON_THROW_ON_ERROR);
    $token = (string)($_SERVER['HTTP_X_PLAYER_TOKEN'] ?? '');
    $int = fn(string $k): int => (int)($in[$k] ?? 0);

    switch ($in['action'] ?? '') {
        case 'create':
            reply(GameService::create((string)($in['name'] ?? ''), (string)($in['mode'] ?? 'single')));
        case 'room':
            reply(GameService::room($token));
        case 'start':
            GameService::startGame($token);
            reply(['ok' => true]);
        case 'leave':
            GameService::leaveRoom($token);
            reply(['ok' => true]);
        case 'join':
            reply(GameService::join((string)($in['code'] ?? ''), (string)($in['name'] ?? '')));
        case 'state':
            reply(GameService::state($token, $int('since'), $int('levelId'), $int('levelVersion'), $int('eventAfter')));
        case 'character':
            GameService::createCharacter($token, $int('appearance'), array_map('intval', (array)($in['skills'] ?? [])));
            reply(['ok' => true]);
        case 'move':
            GameService::move($token, $int('dir'));
            reply(['ok' => true]);
        case 'activate':
            GameService::activate($token);
            reply(['ok' => true]);
        case 'skip':
            GameService::skip($token);
            reply(['ok' => true]);
        case 'equip':
            GameService::equip($token, $int('slot'));
            reply(['ok' => true]);
        case 'use':
            GameService::useItem($token, $int('slot'), isset($in['x']) ? $int('x') : null, isset($in['y']) ? $int('y') : null,
                isset($in['with']) ? $int('with') : null);
            reply(['ok' => true]);
        case 'drop':
            GameService::drop($token, $int('slot'));
            reply(['ok' => true]);
        case 'buy':
            GameService::buy($token, $int('slot'));
            reply(['ok' => true]);
        case 'advance':
            GameService::advance($token, $int('stat'));
            reply(['ok' => true]);
        case 'cast':
            GameService::cast($token, (string)($in['spell'] ?? ''), isset($in['x']) ? $int('x') : null, isset($in['y']) ? $int('y') : null,
                isset($in['reagent']) ? $int('reagent') : null);
            reply(['ok' => true]);
        case 'shoot':
            GameService::shoot($token, isset($in['x']) ? $int('x') : null, isset($in['y']) ? $int('y') : null, !empty($in['arcane']));
            reply(['ok' => true]);
        case 'throw':
            GameService::throwItem($token, $int('slot'), $int('x'), $int('y'));
            reply(['ok' => true]);
        case 'read':
            GameService::readScroll($token, $int('slot'), isset($in['x']) ? $int('x') : null, isset($in['y']) ? $int('y') : null,
                isset($in['reagent']) ? $int('reagent') : null);
            reply(['ok' => true]);
        case 'learn':
            GameService::learnScroll($token, $int('slot'));
            reply(['ok' => true]);
        case 'skill':
            reply(['ok' => true] + GameService::skill($token, (string)($in['skill'] ?? ''), isset($in['x']) ? $int('x') : null,
                isset($in['y']) ? $int('y') : null, !empty($in['confirm'])));
        case 'assemble':
            GameService::assemble($token);
            reply(['ok' => true]);
        case 'hire':
            GameService::hire($token);
            reply(['ok' => true]);
        case 'train':
            GameService::train($token);
            reply(['ok' => true]);
        case 'choose':
            GameService::choose($token, $int('option'));
            reply(['ok' => true]);
        case 'repair':
            GameService::repair($token, $int('slot'));
            reply(['ok' => true]);
        case 'craft':
            GameService::craft($token, (string)($in['skill'] ?? ''), isset($in['slot']) ? $int('slot') : null,
                isset($in['with']) ? $int('with') : null, isset($in['spell']) ? (string)$in['spell'] : null);
            reply(['ok' => true]);
        case 'weave':
            GameService::setWeaving($token, isset($in['level']) ? $int('level') : null, isset($in['reset']) ? (string)$in['reset'] : null);
            reply(['ok' => true]);
        case 'style':
            GameService::setStyle($token, (string)($in['style'] ?? ''));
            reply(['ok' => true]);
        case 'sneak':
            GameService::sneak($token);
            reply(['ok' => true]);
        case 'quickbar':
            GameService::setQuickbar($token, $int('slot'), isset($in['spell']) && $in['spell'] !== null ? (string)$in['spell'] : null);
            reply(['ok' => true]);
        case 'freemagic':
            GameService::freeMagic($token, (string)($in['spell'] ?? ''));
            reply(['ok' => true]);
        case 'highscores':
            reply(['highscores' => GameService::highscores(isset($in['party']) ? $int('party') : null)]);
        case 'games':
            reply(['games' => GameService::myGames((array)($in['tokens'] ?? []))]);
        case 'saves':
            reply(GameService::saves($token));
        case 'save':
            GameService::saveGame($token, $int('slot'), (string)($in['name'] ?? ''));
            reply(['ok' => true]);
        case 'load':
            GameService::loadGame($token, $int('slot'));
            reply(['ok' => true]);
        case 'sell':
            GameService::sell($token, $int('slot'));
            reply(['ok' => true]);
        default:
            reply(['error' => 'unknown action'], 400);
    }
} catch (GameError $e) {
    reply(['error' => $e->getMessage(), 'text' => $e->text, 'args' => (object)$e->args], 409);
} catch (JsonException $e) {
    reply(['error' => 'invalid JSON'], 400);
} catch (Throwable $e) {
    error_log('lostlaby api: ' . $e);
    reply(['error' => 'server error'], 500);
}
