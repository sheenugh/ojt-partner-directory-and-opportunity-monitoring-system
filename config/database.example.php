<?php
return new PDO(
    'mysql:host=127.0.0.1;port=3306;dbname=ojt_directory;charset=utf8mb4',
    'ojt_app',
    'REPLACE_WITH_LOCAL_PASSWORD',
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
     PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
     PDO::ATTR_EMULATE_PREPARES => false]
);
