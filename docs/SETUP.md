# OJT Directory | Phase 4
Extract the contents into the cloned repository root. Keep any existing README.
In PowerShell at the repository root, run:
```
git check-ignore config/database.php
Copy-Item config/database.example.php config/database.php
```
The first command must print config/database.php. Skip copying if the local file exists. Edit the placeholder in the local copy only. In a PHP single-quoted string escape a single quote as \' and a backslash as \\. Never commit local credentials.
Use your local MySQL database ojt_directory and the restricted ojt_app account on 127.0.0.1:3306.
```
C:\php\php.exe -S 127.0.0.1:8000 -t public
```
Visit http://127.0.0.1:8000/ and expect Connection OK. Stop with Ctrl+C.
Review git status before committing. Each member needs a local database and local configuration.
Phase 5 will supply SQL scripts. Login and application pages follow in Phase 6.
