<?php
// A rule was broken: the API answers 409 with the message for the player.
// The message is German with {name} placeholders; the browser gets the text and the values apart as well and
// shows it in the player's language (web/src/ui.js), the German text being the key there.

final class GameError extends RuntimeException
{
    public function __construct(public readonly string $text, public readonly array $args = [])
    {
        parent::__construct(self::fill($text, $args));
    }

    /** The text with its {name} placeholders filled in */
    public static function fill(string $text, array $args = []): string
    {
        return preg_replace_callback('/\{(\w+)\}/', fn($m) => array_key_exists($m[1], $args) ? (string)$args[$m[1]] : $m[0], $text);
    }
}
