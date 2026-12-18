# Phase 6A — Authentication (local development)
Merge files into repository root on feature/backend. Existing public/index.php is replaced. Keep config/database.php private and unchanged. Do not rerun schema or seed.
Run C:\php\php.exe tests/reset_demo_passwords.php once to generate new random passwords for the two seeded demo accounts. This changes only those demo password hashes. Keep output private.
Run C:\php\php.exe -S 127.0.0.1:8000 -t public from repository root.
Test: admin and student login, incorrect password, cross-role URL (403), logout, direct dashboard access after logout (redirect), GET /logout.php (405). Do not expose this development server publicly. Production needs HTTPS and login rate limiting. No CRUD or registration in this phase.
