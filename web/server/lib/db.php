<?php

function db(): PDO
{
    static $pdo = null;
    if ($pdo) return $pdo;

    // LOSTLABY_CONFIG lets tests point at another database without touching config.php
    $configFile = getenv('LOSTLABY_CONFIG') ?: __DIR__ . '/../config.php';
    if (!is_file($configFile)) {
        throw new RuntimeException('web/server/config.php missing: copy config.example.php and enter the MySQL credentials');
    }
    $cfg = require $configFile;
    $pdo = new PDO($cfg['dsn'], $cfg['user'], $cfg['password'], [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
    return $pdo;
}

/** Run a query with parameters and return the statement. */
function q(string $sql, array $params = []): PDOStatement
{
    $st = db()->prepare($sql);
    $st->execute($params);
    return $st;
}
