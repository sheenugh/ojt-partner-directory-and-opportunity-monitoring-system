<?php
require __DIR__.'/../app/includes/bootstrap.php';
if ($u=current_user()) home($u);
redirect('/login.php');
