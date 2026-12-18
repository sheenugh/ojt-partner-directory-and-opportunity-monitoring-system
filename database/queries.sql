USE ojt_directory;
SET time_zone='+08:00';
-- Student search. Bind filters as parameters in PHP.
SELECT * FROM opportunity_status WHERE availability='OPEN' AND program_code='BSCpE'
 AND city='Manila' AND role_title LIKE '%Firmware%';
-- Count distinct opportunities, not program mappings.
SELECT availability,COUNT(DISTINCT opening_id) AS openings_count
FROM opportunity_status GROUP BY availability;
SELECT program_code,COUNT(*) AS open_roles,SUM(remaining_slots) AS disclosed_slots,
 SUM(remaining_slots IS NULL) AS unknown_capacity
FROM opportunity_status WHERE availability='OPEN' GROUP BY program_code;
SELECT DISTINCT opening_id,role_title,verify_due_at FROM opportunity_status
 WHERE availability IN ('UNVERIFIED','OVERDUE') ORDER BY verify_due_at;
SELECT c.company_name,m.reference_no,m.agreement_status,m.valid_until,
 DATEDIFF(m.valid_until,CURDATE()) AS days_left FROM companies c JOIN moas m USING(company_id)
 ORDER BY m.valid_until;
-- CRUD demonstration with no permanent record changes.
START TRANSACTION;
INSERT INTO companies(company_name) VALUES ('Temporary demo');
SET @demo=LAST_INSERT_ID();
UPDATE companies SET industry='Software' WHERE company_id=@demo;
SELECT * FROM companies WHERE company_id=@demo;
DELETE FROM companies WHERE company_id=@demo;
ROLLBACK;
