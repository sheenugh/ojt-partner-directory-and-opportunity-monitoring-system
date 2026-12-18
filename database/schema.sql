-- MySQL 8.0.43. Run once on an empty ojt_directory as schema owner.
USE ojt_directory;
SET NAMES utf8mb4;
SET time_zone='+08:00';
SET default_storage_engine=InnoDB;
CREATE TABLE users (
 user_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 full_name VARCHAR(150) NOT NULL, email VARCHAR(254) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL,
 role VARCHAR(20) NOT NULL CHECK(role IN ('ADMIN','STUDENT')),
 is_active BOOLEAN NOT NULL DEFAULT TRUE CHECK(is_active IN (0,1)),
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE companies (
 company_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 company_name VARCHAR(200) NOT NULL, industry VARCHAR(100), description TEXT,
 contact_email VARCHAR(254), website_url VARCHAR(255),
 is_active BOOLEAN NOT NULL DEFAULT TRUE CHECK(is_active IN (0,1))
);
CREATE TABLE company_sites (
 site_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 company_id INT UNSIGNED NOT NULL,
 site_name VARCHAR(150) NOT NULL, address VARCHAR(255) NOT NULL, city VARCHAR(100) NOT NULL,
 is_active BOOLEAN NOT NULL DEFAULT TRUE CHECK(is_active IN (0,1)),
 FOREIGN KEY(company_id) REFERENCES companies(company_id)
);
CREATE TABLE engineering_programs (
 program_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 program_code VARCHAR(20) NOT NULL UNIQUE, program_name VARCHAR(150) NOT NULL,
 is_active BOOLEAN NOT NULL DEFAULT TRUE CHECK(is_active IN (0,1))
);
CREATE TABLE moas (
 moa_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 company_id INT UNSIGNED NOT NULL, reference_no VARCHAR(100) NOT NULL,
 valid_from DATE NOT NULL, valid_until DATE NOT NULL,
 agreement_status VARCHAR(20) NOT NULL DEFAULT 'DRAFT'
 CHECK(agreement_status IN ('DRAFT','EXECUTED','SUSPENDED','TERMINATED','SUPERSEDED')),
 CHECK(valid_until>=valid_from), UNIQUE(company_id,reference_no),
 FOREIGN KEY(company_id) REFERENCES companies(company_id)
);
CREATE TABLE moa_scopes (
 moa_id INT UNSIGNED NOT NULL, site_id INT UNSIGNED NOT NULL, program_id INT UNSIGNED NOT NULL,
 PRIMARY KEY(moa_id,site_id,program_id),
 FOREIGN KEY(moa_id) REFERENCES moas(moa_id),
 FOREIGN KEY(site_id) REFERENCES company_sites(site_id),
 FOREIGN KEY(program_id) REFERENCES engineering_programs(program_id)
);
CREATE TABLE openings (
 opening_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 site_id INT UNSIGNED NOT NULL, created_by INT UNSIGNED NOT NULL,
 role_title VARCHAR(150) NOT NULL, description TEXT NOT NULL,
 application_instructions TEXT NOT NULL, application_deadline DATE,
 publication_status VARCHAR(20) NOT NULL DEFAULT 'DRAFT'
 CHECK(publication_status IN ('DRAFT','PUBLISHED','ARCHIVED')),
 revision_no INT UNSIGNED NOT NULL DEFAULT 1 CHECK(revision_no>0),
 created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(site_id) REFERENCES company_sites(site_id),
 FOREIGN KEY(created_by) REFERENCES users(user_id)
);
CREATE TABLE opening_programs (
 opening_id INT UNSIGNED NOT NULL, program_id INT UNSIGNED NOT NULL,
 PRIMARY KEY(opening_id,program_id),
 FOREIGN KEY(opening_id) REFERENCES openings(opening_id),
 FOREIGN KEY(program_id) REFERENCES engineering_programs(program_id)
);
CREATE TABLE opening_requirements (
 requirement_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 opening_id INT UNSIGNED NOT NULL, requirement_text VARCHAR(255) NOT NULL,
 UNIQUE(opening_id,requirement_text),
 FOREIGN KEY(opening_id) REFERENCES openings(opening_id)
);
CREATE TABLE opening_verifications (
 verification_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 opening_id INT UNSIGNED NOT NULL, verified_by INT UNSIGNED NOT NULL,
 verified_revision INT UNSIGNED NOT NULL CHECK(verified_revision>0),
 reported_status VARCHAR(15) NOT NULL,
 total_slots INT UNSIGNED, remaining_slots INT UNSIGNED,
 verified_at DATETIME NOT NULL, verify_due_at DATETIME NOT NULL, remarks TEXT,
 CHECK(verify_due_at>verified_at),
 CHECK(total_slots IS NULL OR remaining_slots IS NULL OR remaining_slots<=total_slots),
 CHECK((reported_status='OPEN' AND (total_slots IS NULL OR total_slots>0)
 AND (remaining_slots IS NULL OR remaining_slots>0))
 OR (reported_status='FULL' AND remaining_slots IS NOT NULL AND remaining_slots=0)
 OR reported_status='CLOSED'),
 INDEX latest(opening_id,verified_revision,verified_at DESC,verification_id DESC),
 FOREIGN KEY(opening_id) REFERENCES openings(opening_id),
 FOREIGN KEY(verified_by) REFERENCES users(user_id)
);
CREATE VIEW valid_coverage AS
 SELECT DISTINCT s.site_id,s.program_id FROM moa_scopes s
 JOIN moas m ON m.moa_id=s.moa_id
 JOIN company_sites t ON t.site_id=s.site_id AND t.company_id=m.company_id
 JOIN companies c ON c.company_id=t.company_id
 JOIN engineering_programs p ON p.program_id=s.program_id
 WHERE c.is_active AND t.is_active AND p.is_active AND m.agreement_status='EXECUTED'
 AND CURRENT_DATE BETWEEN m.valid_from AND m.valid_until;

CREATE VIEW current_verification AS
 SELECT v.* FROM opening_verifications v JOIN openings o ON o.opening_id=v.opening_id
 WHERE v.verification_id=(SELECT x.verification_id FROM opening_verifications x
 WHERE x.opening_id=o.opening_id AND x.verified_revision=o.revision_no
 ORDER BY x.verified_at DESC,x.verification_id DESC LIMIT 1);

CREATE VIEW opportunity_status AS
 SELECT o.opening_id,o.role_title,c.company_name,t.city,t.site_id,p.program_id,p.program_code,
 o.application_deadline,v.reported_status,v.remaining_slots,v.verified_at,v.verify_due_at,
 CASE WHEN a.site_id IS NULL THEN 'NO_VALID_MOA' ELSE 'VALID' END AS moa_status,
 CASE WHEN o.application_deadline<CURRENT_DATE THEN 'DEADLINE_PASSED'
 WHEN a.site_id IS NULL THEN 'NO_VALID_MOA'
 WHEN v.verification_id IS NULL THEN 'UNVERIFIED'
 WHEN v.verify_due_at<=NOW() THEN 'OVERDUE'
 ELSE v.reported_status END AS availability
 FROM openings o JOIN company_sites t ON t.site_id=o.site_id
 JOIN companies c ON c.company_id=t.company_id
 JOIN opening_programs b ON b.opening_id=o.opening_id
 JOIN engineering_programs p ON p.program_id=b.program_id
 LEFT JOIN valid_coverage a ON a.site_id=t.site_id AND a.program_id=p.program_id
 LEFT JOIN current_verification v ON v.opening_id=o.opening_id
 WHERE o.publication_status='PUBLISHED' AND c.is_active AND t.is_active AND p.is_active;

DELIMITER //
CREATE TRIGGER verify_insert BEFORE INSERT ON opening_verifications FOR EACH ROW
BEGIN
 IF NEW.verified_at>NOW() OR NEW.verified_revision<>(SELECT revision_no FROM openings WHERE opening_id=NEW.opening_id)
 OR NOT EXISTS(SELECT 1 FROM users WHERE user_id=NEW.verified_by AND role='ADMIN' AND is_active)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid verification timestamp, revision or administrator'; END IF;
END//
CREATE TRIGGER opening_insert BEFORE INSERT ON openings FOR EACH ROW
BEGIN
 IF NEW.publication_status<>'DRAFT' OR NOT EXISTS(SELECT 1 FROM users WHERE user_id=NEW.created_by AND role='ADMIN' AND is_active)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Create drafts using an active administrator'; END IF;
END//
CREATE TRIGGER opening_update BEFORE UPDATE ON openings FOR EACH ROW
BEGIN
 IF NEW.site_id<>OLD.site_id OR BINARY NEW.role_title<>BINARY OLD.role_title
 OR BINARY NEW.description<>BINARY OLD.description OR BINARY NEW.application_instructions<>BINARY OLD.application_instructions
 OR NOT(NEW.application_deadline<=>OLD.application_deadline)
 THEN SET NEW.revision_no=OLD.revision_no+1; END IF;
 IF NEW.revision_no<OLD.revision_no OR NEW.revision_no>OLD.revision_no+1
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid revision'; END IF;
 IF NEW.publication_status='PUBLISHED' THEN IF
 (NOT EXISTS(SELECT 1 FROM opening_programs WHERE opening_id=OLD.opening_id)
 OR EXISTS(SELECT 1 FROM opening_programs b LEFT JOIN valid_coverage a
 ON a.site_id=NEW.site_id AND a.program_id=b.program_id
 WHERE b.opening_id=OLD.opening_id AND a.program_id IS NULL))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Every program requires active site and valid MOA'; END IF; END IF;
END//
CREATE TRIGGER scope_INSERT BEFORE INSERT ON moa_scopes FOR EACH ROW
BEGIN
 IF (SELECT company_id FROM moas WHERE moa_id=NEW.moa_id)<>(SELECT company_id FROM company_sites WHERE site_id=NEW.site_id)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='MOA and site company mismatch'; END IF;
END//
CREATE TRIGGER scope_UPDATE BEFORE UPDATE ON moa_scopes FOR EACH ROW
BEGIN
 IF (SELECT company_id FROM moas WHERE moa_id=NEW.moa_id)<>(SELECT company_id FROM company_sites WHERE site_id=NEW.site_id)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='MOA and site company mismatch'; END IF;
END//
CREATE TRIGGER owner_company_sites BEFORE UPDATE ON company_sites FOR EACH ROW
BEGIN
 IF NEW.company_id<>OLD.company_id THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Company ownership is fixed'; END IF;
END//
CREATE TRIGGER owner_moas BEFORE UPDATE ON moas FOR EACH ROW
BEGIN
 IF NEW.company_id<>OLD.company_id THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Company ownership is fixed'; END IF;
END//
CREATE TRIGGER history_UPDATE BEFORE UPDATE ON opening_verifications FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Append a new verification instead'//
CREATE TRIGGER history_DELETE BEFORE DELETE ON opening_verifications FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Append a new verification instead'//
CREATE TRIGGER edit_opening_programs_INSERT BEFORE INSERT ON opening_programs FOR EACH ROW
BEGIN
 IF (SELECT publication_status FROM openings WHERE opening_id=NEW.opening_id)<>'DRAFT'
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Edit related rows in draft only'; END IF;
END//
CREATE TRIGGER revise_opening_programs_INSERT AFTER INSERT ON opening_programs FOR EACH ROW
 UPDATE openings SET revision_no=revision_no+1 WHERE opening_id=NEW.opening_id//
CREATE TRIGGER edit_opening_programs_DELETE BEFORE DELETE ON opening_programs FOR EACH ROW
BEGIN
 IF (SELECT publication_status FROM openings WHERE opening_id=OLD.opening_id)<>'DRAFT'
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Edit related rows in draft only'; END IF;
END//
CREATE TRIGGER revise_opening_programs_DELETE AFTER DELETE ON opening_programs FOR EACH ROW
 UPDATE openings SET revision_no=revision_no+1 WHERE opening_id=OLD.opening_id//
CREATE TRIGGER edit_opening_programs_UPDATE BEFORE UPDATE ON opening_programs FOR EACH ROW
BEGIN
 IF NEW.opening_id<>OLD.opening_id OR (SELECT publication_status FROM openings WHERE opening_id=NEW.opening_id)<>'DRAFT'
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Edit related rows in draft only'; END IF;
END//
CREATE TRIGGER revise_opening_programs_UPDATE AFTER UPDATE ON opening_programs FOR EACH ROW
 UPDATE openings SET revision_no=revision_no+1 WHERE opening_id=NEW.opening_id//
CREATE TRIGGER edit_opening_requirements_INSERT BEFORE INSERT ON opening_requirements FOR EACH ROW
BEGIN
 IF (SELECT publication_status FROM openings WHERE opening_id=NEW.opening_id)<>'DRAFT'
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Edit related rows in draft only'; END IF;
END//
CREATE TRIGGER revise_opening_requirements_INSERT AFTER INSERT ON opening_requirements FOR EACH ROW
 UPDATE openings SET revision_no=revision_no+1 WHERE opening_id=NEW.opening_id//
CREATE TRIGGER edit_opening_requirements_DELETE BEFORE DELETE ON opening_requirements FOR EACH ROW
BEGIN
 IF (SELECT publication_status FROM openings WHERE opening_id=OLD.opening_id)<>'DRAFT'
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Edit related rows in draft only'; END IF;
END//
CREATE TRIGGER revise_opening_requirements_DELETE AFTER DELETE ON opening_requirements FOR EACH ROW
 UPDATE openings SET revision_no=revision_no+1 WHERE opening_id=OLD.opening_id//
CREATE TRIGGER edit_opening_requirements_UPDATE BEFORE UPDATE ON opening_requirements FOR EACH ROW
BEGIN
 IF NEW.opening_id<>OLD.opening_id OR (SELECT publication_status FROM openings WHERE opening_id=NEW.opening_id)<>'DRAFT'
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Edit related rows in draft only'; END IF;
END//
CREATE TRIGGER revise_opening_requirements_UPDATE AFTER UPDATE ON opening_requirements FOR EACH ROW
 UPDATE openings SET revision_no=revision_no+1 WHERE opening_id=NEW.opening_id//
DELIMITER ;
