<?php
require __DIR__.'/../app/includes/bootstrap.php';
if ($u=current_user()) home($u);
$error='';
if ($_SERVER['REQUEST_METHOD']==='POST') {
 check_csrf();
 $email=is_string($_POST['email']??null)?trim($_POST['email']):'';
 $password=is_string($_POST['password']??null)?$_POST['password']:'';
 $q=db()->prepare('SELECT user_id,password_hash,role FROM users WHERE email=? AND is_active=1');
 $q->execute([$email]); $u=$q->fetch();
 if ($u && password_verify($password,$u['password_hash'])) { session_regenerate_id(true); $_SESSION=['uid'=>$u['user_id']]; home($u); }
 $error='Invalid email or password.';
}
?>
<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>OJT Directory | Login</title><link rel="stylesheet" href="/assets/css/auth.css"><main><h1>OJT Partner Directory</h1><p>Sign in to your account.</p><?php if ($error): ?><p role="alert"><?=e($error)?></p><?php endif; ?><form method="post"><input type="hidden" name="csrf" value="<?=e(csrf())?>"><label>Email<input name="email" type="email" required maxlength="254" autocomplete="username"></label><label>Password<input name="password" type="password" required autocomplete="current-password"></label><button>Sign in</button></form></main></html>
