<?php
require __DIR__.'/../../app/includes/bootstrap.php';
$u=require_role('STUDENT');
?>
<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Dashboard</title><link rel="stylesheet" href="/assets/css/auth.css"><main><h1>Student dashboard</h1><p>Welcome, <?=e($u['full_name'])?>.</p><p>Authentication successful. Features will be added in the next phase.</p><form method="post" action="/logout.php"><input type="hidden" name="csrf" value="<?=e(csrf())?>"><button>Sign out</button></form></main></html>
