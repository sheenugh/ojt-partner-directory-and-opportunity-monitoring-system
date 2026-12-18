# Phase 5 | Local MySQL 8.0.43
From project root open mysql.exe as local schema owner (root). Check SHOW FULL TABLES FROM ojt_directory first. Use an empty database only. Run each separately, stop on errors. If an insert fails during seed, issue ROLLBACK before continuing. Do not rerun schema or seed on populated tables.
 
    SOURCE database/schema.sql
    SOURCE database/seed.sql
    SOURCE tests/integrity.sql
    SOURCE database/queries.sql

Expect 10 base tables, 3 views, PASS and one distinct open role (two program mappings). Save actual output for evidence. Test immediately after seed. Tests roll back row changes, auto-increment gaps are normal. If a failed test leaves phase5_test, remove that test procedure before retesting.
 
Demo only, synthetic accounts. admin@example.test / DemoOnly!2026-1 and student@example.test / DemoOnly!2026-2. These are website fixtures, separate from MySQL credentials. Replace before sharing any live deployment.
 
Phase 6 contract
- Set session time_zone to +08:00 on every connection. Use ojt_app for runtime only. PHP must enforce active role checks, validate fields and bind parameters. Guard management routes and check live availability on details too.
- For material changes start a transaction, SELECT opening FOR UPDATE, reject stale submitted revision, move to DRAFT, edit fields and child rows, restore publication if valid and commit. Roll back errors. Triggers increment revision per changed row so read back the final number. Insert a fresh verification against that number. Keep transactions short. Archive instead of deleting history.
- Site and MOA ownership are fixed. Unknown counts are NULL. CLOSED permits undisclosed counts. Reports count one row per opening/program pair. Do not add slots across programs.
