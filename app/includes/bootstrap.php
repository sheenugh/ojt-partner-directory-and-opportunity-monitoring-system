<?php
declare(strict_types=1);
session_set_cookie_params(['path'=>'/','httponly'=>true,'samesite'=>'Lax','secure'=>!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off']);
ini_set('session.use_strict_mode','1');
session_start();
header('Cache-Control: no-store');
function db(): PDO { static $pdo; if (!$pdo) { $pdo = require __DIR__.'/../../config/database.php'; $pdo->exec("SET time_zone = '+08:00'"); } return $pdo; }
function e(string $s): string { return htmlspecialchars($s, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }
function redirect(string $path): never { header('Location: '.$path, true, 303); exit; }
function csrf(): string { return $_SESSION['csrf'] ??= bin2hex(random_bytes(32)); }
function check_csrf(): void { if (!is_string($_POST['csrf'] ?? null) || !hash_equals(csrf(), $_POST['csrf'])) { http_response_code(403); exit('Invalid request token. Reload the page.'); } }
function current_user(): ?array { if (!isset($_SESSION['uid'])) return null; $q=db()->prepare('SELECT user_id,full_name,email,role FROM users WHERE user_id=? AND is_active=1'); $q->execute([$_SESSION['uid']]); return $q->fetch() ?: null; }
function require_role(string $role): array { $u=current_user(); if (!$u) redirect('/login.php'); if ($u['role']!==$role) { http_response_code(403); exit('Access denied'); } return $u; }
function home(array $u): never { redirect($u['role']==='ADMIN' ? '/admin/' : '/student/'); }
set_exception_handler(function(Throwable $ex): void { error_log($ex->getMessage()); http_response_code(500); echo 'Application error. Check the local server log.'; });
