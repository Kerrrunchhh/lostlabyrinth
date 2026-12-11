<?php
// Run: php web/server/tests/ui_text_test.php   (no database needed)
// Every German text of the web interface has its English translation in web/src/ui.js: the static page
// (index.html), the strings of the browser code and the server's error messages (GameError).

$fail = 0;
function check(string $name, callable $fn): void
{
    global $fail;
    try {
        $fn();
        echo "PASS $name\n";
    } catch (Throwable $e) {
        $fail++;
        echo "FAIL $name: {$e->getMessage()}\n";
    }
}
function ok(bool $c, string $msg): void
{
    if (!$c) throw new RuntimeException($msg);
}

$web = dirname(__DIR__, 2);
$uiJs = file_get_contents("$web/src/ui.js");
$unquote = fn(string $s): string => json_decode('"' . $s . '"');
$lit = '"((?:[^"\\\\]|\\\\.)*)"';

/** The keys of the English table */
$block = substr($uiJs, strpos($uiJs, 'export const ENGLISH = {'));
$block = substr($block, 0, strpos($block, "\n};"));
preg_match_all("/(?:^|[{,])\\s*$lit:\\s/mu", $block, $m);
$english = array_flip(array_map($unquote, $m[1]));
$missing = fn(array $texts): array => array_values(array_unique(array_filter($texts, fn($t) => !isset($english[$t]))));

check('the English table is there', fn() => ok(count($english) > 300, count($english) . ' entries'));

check('index.html: every text and title has a translation', function () use ($web, $missing) {
    $html = file_get_contents("$web/index.html");
    $html = preg_replace(['/<!--.*?-->/s', '/<script.*?<\/script>/s', '/<head>.*?<\/head>/s'], '', $html);
    $texts = [];
    foreach (preg_split('/<[^>]*>/', $html) as $piece) {
        $t = trim(preg_replace('/\s+/u', ' ', html_entity_decode($piece, ENT_QUOTES | ENT_HTML5, 'UTF-8')));
        if (preg_match('/\pL{2}/u', $t)) $texts[] = $t;
    }
    preg_match_all('/(?:title|placeholder|aria-label)="([^"]*)"/', $html, $a);
    foreach ($a[1] as $t) $texts[] = trim(preg_replace('/\s+/u', ' ', html_entity_decode($t, ENT_QUOTES | ENT_HTML5, 'UTF-8')));
    $texts = array_diff($texts, ['Lost Labyrinth', 'CODE', 'OK']);
    ok(count($texts) > 60, 'texts found: ' . count($texts));
    $miss = $missing($texts);
    ok(!$miss, 'missing: ' . json_encode($miss, JSON_UNESCAPED_UNICODE));
});

check('browser code: every German string and every ui("...") has a translation', function () use ($web, $missing, $unquote, $lit) {
    $german = '/[äöüÄÖÜß]|\b(der|die|das|und|nicht|ein|eine|einen|mit|noch|kein|keine|zu|für|ist|auf|von|Zug|Leben|Spiel|Ebene|Runde|Punkte|Gold|Karte|Rucksack|wählen|Taste|Fertigkeiten|Zaubern|Schleichen|Speichern|Laden|Lernen|Werfen|Ablegen|Anlegen|Hinlegen|Essen|Trinken|Lesen|Benutzen|Angeln|Graben|Hacken|Abschreiben|Hinabklettern|Maske|Helm|Ring|Schild|Bogen|Munition|Handschuhe|Stiefel|Waffe|Rüstung|Mana|Hunger|Durst|Schritte|Menü|Vollbild|Arkan|Charakter|Alle|Sieg|Tiefe|Spieler|Name|Opfer|Chance|Zirkel)\b/u';
    $texts = [];
    foreach (glob("$web/src/*.js") as $f) {
        if (basename($f) === 'ui.js') continue;
        foreach (file($f) as $line) {
            if (preg_match('#^\s*(//|\*|/\*|import)#', $line)) continue;
            $code = preg_split('# // #', $line)[0];
            preg_match_all("/ui\\(\\s*$lit/u", $code, $u);
            foreach ($u[1] as $s) $texts[] = $unquote($s);
            preg_match_all("/$lit/u", $code, $q);
            foreach ($q[1] as $s) {
                $s = $unquote($s);
                if (preg_match('/\pL{3}/u', $s) && preg_match($german, $s) && !preg_match('/^[A-Z_0-9]+$|^MESSAGE|\.(png|js|ogg)$/', $s)) $texts[] = $s;
            }
        }
    }
    ok(count($texts) > 150, 'texts found: ' . count($texts));
    $miss = $missing($texts);
    ok(!$miss, 'missing: ' . json_encode($miss, JSON_UNESCAPED_UNICODE));
});

check('server: every error message (GameError, skill selection) has a translation', function () use ($web, $missing) {
    $texts = [];
    foreach (glob("$web/server/lib/*.php") as $f) {
        $php = file_get_contents($f);
        preg_match_all("/GameError\\('((?:[^'\\\\]|\\\\.)*)'/u", $php, $g);
        preg_match_all("/return \\['((?:[^'\\\\]|\\\\.)*)', \\[/u", $php, $r);
        foreach ([...$g[1], ...$r[1]] as $t) $texts[] = stripslashes($t);
    }
    $texts = array_diff($texts, ['invalid direction', 'not your turn', 'unknown player']);   // internal, never shown
    ok(count($texts) > 60, 'texts found: ' . count($texts));
    $miss = $missing($texts);
    ok(!$miss, 'missing: ' . json_encode($miss, JSON_UNESCAPED_UNICODE));
});

check('server: German pieces of messages in the log have a translation (the rest are keys of the original)', function () use ($web, $missing) {
    $texts = [];
    foreach (glob("$web/server/lib/*.php") as $f) {
        foreach (file($f) as $line) {
            if (!preg_match('/(event\(|say\(|\$say\b)/', $line) || str_contains($line, 'GameError')) continue;
            preg_match_all("/'((?:[^'\\\\]|\\\\.)*)'/u", $line, $q);
            foreach ($q[1] as $s) {
                foreach (explode('+', stripslashes($s)) as $piece) {
                    if (preg_match('/^[A-Z][A-Za-z0-9_\/\-]*$|^#\w*$|^\W*$|^_name$|^_text$/u', $piece)) continue;   // keys, #values, punctuation
                    if (!preg_match('/\p{L}\s+\p{L}|\s\(|\p{L}!$/u', $piece) || str_contains($piece, '/') || str_starts_with($piece, '@')) continue;
                    $texts[] = $piece;
                }
            }
        }
    }
    ok(count($texts) >= 8, 'pieces found: ' . json_encode($texts, JSON_UNESCAPED_UNICODE));
    $miss = $missing($texts);
    ok(!$miss, 'missing: ' . json_encode($miss, JSON_UNESCAPED_UNICODE));
});

check('the other languages: every text translated, with the same placeholders, nothing extra', function () use ($web, $english) {
    $languages = ['french', 'spanish', 'norwegian', 'polish', 'hungarian', 'russian', 'chinese', 'japanese'];
    $ph = function (string $s): array { preg_match_all('/\{\w+\}/', $s, $m); sort($m[0]); return $m[0]; };
    foreach ($languages as $lang) {
        $file = "$web/src/lang/$lang.json";
        ok(is_file($file), "$lang: no file");
        $table = json_decode(file_get_contents($file), true, 512, JSON_THROW_ON_ERROR);
        $missing = array_diff(array_keys($english), array_keys($table));
        $extra = array_diff(array_keys($table), array_keys($english));
        ok(!$missing && !$extra, "$lang: missing " . json_encode(array_values($missing), JSON_UNESCAPED_UNICODE) . ', extra ' . json_encode(array_values($extra), JSON_UNESCAPED_UNICODE));
        foreach ($table as $de => $text) {
            ok(trim($text) !== '' && $ph($text) === $ph($de), "$lang: " . json_encode([$de, $text], JSON_UNESCAPED_UNICODE));
        }
    }
    ok(is_dir("$web/../pb/languages/french"), 'the languages of the original');
});

check('GameError: the text with its values, and apart for the browser', function () use ($web) {
    require_once "$web/server/lib/errors.php";
    $e = new GameError('Nicht genug Gold ({price} nötig)', ['price' => 40]);
    ok($e->getMessage() === 'Nicht genug Gold (40 nötig)' && $e->text === 'Nicht genug Gold ({price} nötig)' && $e->args === ['price' => 40], $e->getMessage());
    ok((new GameError('Kein Ziel'))->getMessage() === 'Kein Ziel', 'plain');
});

echo $fail ? "\n$fail FAILED\n" : "\nall passed\n";
exit($fail ? 1 : 0);
