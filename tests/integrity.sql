USE ojt_directory;
SET time_zone='+08:00';
DELIMITER //
CREATE PROCEDURE phase5_test()
BEGIN
 DECLARE caught INT DEFAULT 0;
 DECLARE rev INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT revision_no INTO rev FROM openings WHERE opening_id=1;
 IF (SELECT COUNT(*) FROM opportunity_status WHERE availability='OPEN' AND opening_id=1)<>2
 OR (SELECT COUNT(*) FROM opportunity_status WHERE (opening_id=2 AND availability='FULL')
 OR (opening_id=3 AND availability='OVERDUE') OR (opening_id=4 AND availability='CLOSED')
 OR (opening_id=5 AND availability='UNVERIFIED'))<>4 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Seed status failure'; END IF;
 BEGIN DECLARE CONTINUE HANDLER FOR 1062 SET caught=caught+1;
 INSERT INTO moa_scopes VALUES(1,1,1); END;
 BEGIN DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET caught=caught+1;
 INSERT INTO moa_scopes VALUES(1,2,2); END;
 BEGIN DECLARE CONTINUE HANDLER FOR 3819 SET caught=caught+1;
 INSERT INTO opening_verifications VALUES(NULL,1,1,rev,'FULL',5,NULL,NOW(),NOW()+INTERVAL 1 DAY,NULL);
 INSERT INTO opening_verifications VALUES(NULL,1,1,rev,'OPEN',5,0,NOW(),NOW()+INTERVAL 1 DAY,NULL);
 INSERT INTO opening_verifications VALUES(NULL,1,1,rev,'OPEN',5,6,NOW(),NOW()+INTERVAL 1 DAY,NULL);
 END;
 IF caught<>5 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Constraint failure'; END IF;
 UPDATE moas SET valid_until=CURDATE()-INTERVAL 1 DAY WHERE moa_id=1;
 IF EXISTS(SELECT 1 FROM opportunity_status WHERE opening_id=1 AND availability='OPEN') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Expired MOA failure'; END IF;
 UPDATE openings SET role_title='Changed',publication_status='DRAFT' WHERE opening_id=1;
 IF EXISTS(SELECT 1 FROM current_verification WHERE opening_id=1) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Old verification reused'; END IF;
 ROLLBACK;
 SELECT 'PASS' AS phase5_integrity;
END//
DELIMITER ;
CALL phase5_test();
DROP PROCEDURE phase5_test;
