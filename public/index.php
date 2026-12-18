<?php
header('Content-Type: text/plain; charset=utf-8');
$config = dirname(__DIR__) . '/config/database.php';
if (!is_file($config)) exit('Create config/database.php from config/database.example.php first.');
try {
    $pdo = require $config;
    $row = $pdo->query('SELECT DATABASE() AS db, CURRENT_USER() AS account')->fetch();
    if ($row['db'] !== 'ojt_directory' || $row['account'] !== 'ojt_app@127.0.0.1') {
        throw new RuntimeException();
    }
    echo 'Connection OK - ojt_directory / ojt_app';
} catch (Throwable $e) {
    http_response_code(500);
    echo 'Check the MySQL service, PDO driver, account and local password.';
}
