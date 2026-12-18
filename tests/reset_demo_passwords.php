<?php
if (PHP_SAPI !== 'cli') exit;
$pdo=require __DIR__.'/../config/database.php';
$q=$pdo->prepare('UPDATE users SET password_hash=? WHERE email=? AND role=?');
foreach (['ADMIN'=>'admin@example.test','STUDENT'=>'student@example.test'] as $role=>$email) {
 $password=bin2hex(random_bytes(12)); $q->execute([password_hash($password,PASSWORD_DEFAULT),$email,$role]);
 if ($q->rowCount()===1) echo "$email : $password\n"; else echo "Demo account not found: $email\n";
}
