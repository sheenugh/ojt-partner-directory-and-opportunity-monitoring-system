USE ojt_directory;
SET time_zone='+08:00';
START TRANSACTION;
INSERT INTO users(user_id,full_name,email,password_hash,role) VALUES
(1,'Demo Coordinator','admin@example.test','$2y$12$UNQ5xnVR6XNQFiStxeXWU.LPKPI/yfEjLPEtghZGeCHU5dDPK4PtO','ADMIN'),
(2,'Demo Student','student@example.test','$2y$12$Q4jneuiR7AX3Q3FeB/shJOPAnZVEQwheusrsTreDRuIai65Gjqdcy','STUDENT');
INSERT INTO companies(company_id,company_name,industry,contact_email) VALUES
(1,'Demo Circuit Lab','Electronics','lab@example.test'),
(2,'Demo Signal Works','Networks','signal@example.test');
INSERT INTO company_sites(site_id,company_id,site_name,address,city) VALUES
(1,1,'Main Lab','1 Sample Street','Manila'),(2,2,'Network Lab','2 Sample Avenue','Quezon City');
INSERT INTO engineering_programs(program_id,program_code,program_name) VALUES
(1,'BSCpE','Computer Engineering'),(2,'BSECE','Electronics Engineering');
INSERT INTO moas VALUES
(1,1,'LAB-01',CURDATE()-INTERVAL 90 DAY,CURDATE()+INTERVAL 180 DAY,'EXECUTED'),
(2,2,'NET-01',CURDATE()-INTERVAL 90 DAY,CURDATE()+INTERVAL 90 DAY,'EXECUTED');
INSERT INTO moa_scopes VALUES (1,1,1),(1,1,2),(2,2,1);
INSERT INTO openings(opening_id,site_id,created_by,role_title,description,application_instructions,application_deadline) VALUES
(1,1,1,'Firmware Intern','Test prototype boards','Send CV to lab@example.test',CURDATE()+INTERVAL 30 DAY),
(2,1,1,'QA Intern','Document test results','Send CV to lab@example.test',NULL),
(3,2,1,'Network Intern','Maintain lab diagrams','Send CV to signal@example.test',NULL),
(4,2,1,'Support Intern','Review tickets','Send CV to signal@example.test',NULL),
(5,1,1,'Design Intern','Draw schematics','Send CV to lab@example.test',NULL);
INSERT INTO opening_programs VALUES (1,1),(1,2),(2,2),(3,1),(4,1),(5,2);
INSERT INTO opening_requirements(opening_id,requirement_text) VALUES (1,'CV'),(1,'Endorsement letter'),(2,'CV'),(3,'CV'),(4,'CV'),(5,'CV');
UPDATE openings SET publication_status='PUBLISHED' WHERE opening_id BETWEEN 1 AND 5;
INSERT INTO opening_verifications(opening_id,verified_by,verified_revision,reported_status,total_slots,remaining_slots,verified_at,verify_due_at)
SELECT opening_id,1,revision_no,'FULL',5,0,NOW()-INTERVAL 2 DAY,NOW()+INTERVAL 5 DAY FROM openings WHERE opening_id=1;
INSERT INTO opening_verifications(opening_id,verified_by,verified_revision,reported_status,total_slots,remaining_slots,verified_at,verify_due_at)
SELECT opening_id,1,revision_no,CASE opening_id WHEN 2 THEN 'FULL' WHEN 4 THEN 'CLOSED' ELSE 'OPEN' END,
CASE WHEN opening_id<>3 THEN 5 END,CASE opening_id WHEN 1 THEN 3 WHEN 2 THEN 0 WHEN 4 THEN 1 END,
NOW()-INTERVAL 2 DAY,IF(opening_id=3,NOW()-INTERVAL 1 DAY,NOW()+INTERVAL 5 DAY)
FROM openings WHERE opening_id BETWEEN 1 AND 4;
COMMIT;
