-- =====================================================================
--  RENTAL PROPERTY MANAGEMENT SYSTEM
--  DBMS mini-project | Dept. of ECE | Siddaganga Institute of Technology
--  Bhavani M (1SI24EC022), Bhumika M (1SI24EC023),
--  Chandan Vasishta G (1SI24EC024), Channabasav Kittur (1SI24EC025)
--
--  Works on MySQL 8.0.16+ and MariaDB 10.2+.
--  Run the whole file once, top to bottom:
--     mysql -u root -p -t < rental_property_management.sql
--  or open it in MySQL Workbench and press the lightning-bolt button.
--
--  Contents
--    PART 1  Schema (tables and constraints)
--    PART 2  Sample data
--    PART 3  Queries Q1-Q10 and bonus RANK() query
--    PART 4  Integrity tests (commented out - each one is meant to fail)
-- =====================================================================

-- =====================================================================
-- PART 1 : SCHEMA (DDL)
-- =====================================================================
DROP DATABASE IF EXISTS rental_db;
CREATE DATABASE rental_db;
USE rental_db;

CREATE TABLE Property (
    property_id  INT          PRIMARY KEY,
    name         VARCHAR(60)  NOT NULL,
    city         VARCHAR(40)  NOT NULL,
    owner_name   VARCHAR(50)  NOT NULL
);

CREATE TABLE Unit (
    unit_id      INT           PRIMARY KEY,
    property_id  INT           NOT NULL,
    unit_type    VARCHAR(10)   NOT NULL,
    monthly_rent DECIMAL(10,2) NOT NULL,
    status       VARCHAR(10)   NOT NULL DEFAULT 'Vacant',
    CONSTRAINT fk_unit_property FOREIGN KEY (property_id)
        REFERENCES Property(property_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_rent   CHECK (monthly_rent > 0),
    CONSTRAINT chk_type   CHECK (unit_type IN ('1RK','1BHK','2BHK','3BHK')),
    CONSTRAINT chk_status CHECK (status IN ('Vacant','Occupied'))
);

CREATE TABLE Tenant (
    tenant_id    INT          PRIMARY KEY,
    name         VARCHAR(50)  NOT NULL,
    phone        CHAR(10)     NOT NULL,
    unit_id      INT          NULL,
    move_in_date DATE         NOT NULL,
    CONSTRAINT uq_tenant_phone UNIQUE (phone),
    CONSTRAINT uq_tenant_unit  UNIQUE (unit_id),
    CONSTRAINT fk_tenant_unit FOREIGN KEY (unit_id)
        REFERENCES Unit(unit_id) ON DELETE SET NULL
);

CREATE TABLE RentPayment (
    payment_id   INT           PRIMARY KEY AUTO_INCREMENT,
    tenant_id    INT           NOT NULL,
    pay_month    CHAR(7)       NOT NULL,            -- format 'YYYY-MM'
    amount       DECIMAL(10,2) NOT NULL DEFAULT 0,
    status       VARCHAR(10)   NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_pay_tenant FOREIGN KEY (tenant_id)
        REFERENCES Tenant(tenant_id) ON DELETE CASCADE,
    CONSTRAINT uq_tenant_month UNIQUE (tenant_id, pay_month),
    CONSTRAINT chk_amount     CHECK (amount >= 0),
    CONSTRAINT chk_pay_status CHECK (status IN ('Paid','Late','Pending'))
);

-- =====================================================================
-- PART 2 : SAMPLE DATA (DML)
-- 5 properties, 20 units, 11 tenants, 33 payments (Oct-Dec 2026)
-- =====================================================================
INSERT INTO Property VALUES
 (1,'Sri Sai Residency','Tumakuru','Ramesh Kumar'),
 (2,'Green Valley Apartments','Bengaluru','Lakshmi Devi'),
 (3,'Lakeview Homes','Mysuru','Prakash Rao'),
 (4,'Shanthi Nilaya','Tumakuru','Suresh Gowda'),
 (5,'Royal Enclave','Bengaluru','Anitha Sharma');

INSERT INTO Unit VALUES
 (101,1,'1BHK', 9000,'Occupied'),(102,1,'2BHK',14000,'Occupied'),
 (103,1,'2BHK',13500,'Vacant'),  (104,1,'2BHK',15000,'Vacant'),
 (105,1,'3BHK',21000,'Vacant'),
 (201,2,'2BHK',22000,'Occupied'),(202,2,'2BHK',24000,'Occupied'),
 (203,2,'3BHK',32000,'Occupied'),(204,2,'1BHK',15000,'Vacant'),
 (301,3,'1RK', 6000,'Occupied'), (302,3,'1BHK', 9500,'Occupied'),
 (303,3,'2BHK',12500,'Vacant'),  (304,3,'2BHK',12000,'Vacant'),
 (305,3,'2BHK',16000,'Vacant'),
 (401,4,'2BHK',12000,'Occupied'),(402,4,'1BHK', 8000,'Occupied'),
 (403,4,'2BHK',11000,'Vacant'),
 (501,5,'3BHK',35000,'Occupied'),(502,5,'2BHK',25000,'Occupied'),
 (503,5,'2BHK',26000,'Vacant');

INSERT INTO Tenant VALUES
 (1,'Arjun Patil',  '9845012301',101,'2024-06-01'),
 (2,'Kavya Reddy',  '9845012302',102,'2025-01-10'),
 (3,'Rahul Nair',   '9886023403',201,'2024-11-05'),
 (4,'Sneha Iyer',   '9886023404',202,'2025-03-01'),
 (5,'Vikram Shetty','9900134505',203,'2023-08-15'),
 (6,'Pooja Bhat',   '9900134506',301,'2025-07-01'),
 (7,'Manoj Kumar',  '9741245607',302,'2024-02-20'),
 (8,'Divya Gowda',  '9741245608',401,'2025-05-12'),
 (9,'Naveen Joshi', '9008356709',402,'2026-01-03'),
 (10,'Ananya Rao',  '9008356710',501,'2022-12-01'),
 (11,'Kiran Desai', '9611467811',502,'2025-09-18');

INSERT INTO RentPayment (tenant_id,pay_month,amount,status) VALUES
 (1,'2026-10', 9000,'Paid'),(1,'2026-11', 9000,'Paid'),(1,'2026-12', 9000,'Paid'),
 (2,'2026-10',14000,'Paid'),(2,'2026-11',14000,'Late'),(2,'2026-12',14000,'Paid'),
 (3,'2026-10',22000,'Paid'),(3,'2026-11',22000,'Paid'),(3,'2026-12',    0,'Pending'),
 (4,'2026-10',24000,'Paid'),(4,'2026-11',24000,'Paid'),(4,'2026-12',24000,'Paid'),
 (5,'2026-10',32000,'Paid'),(5,'2026-11',32000,'Paid'),(5,'2026-12',32000,'Paid'),
 (6,'2026-10', 6000,'Late'),(6,'2026-11', 6000,'Paid'),(6,'2026-12', 6000,'Late'),
 (7,'2026-10', 9500,'Paid'),(7,'2026-11', 9500,'Paid'),(7,'2026-12',    0,'Pending'),
 (8,'2026-10',12000,'Paid'),(8,'2026-11',12000,'Paid'),(8,'2026-12',12000,'Paid'),
 (9,'2026-10', 8000,'Paid'),(9,'2026-11', 8000,'Late'),(9,'2026-12',    0,'Pending'),
 (10,'2026-10',35000,'Paid'),(10,'2026-11',35000,'Paid'),(10,'2026-12',35000,'Paid'),
 (11,'2026-10',25000,'Late'),(11,'2026-11',25000,'Paid'),(11,'2026-12',25000,'Paid');

-- =====================================================================
-- PART 3 : QUERIES
-- Q9 changes data (tenant move-in), so Q10 and the bonus query show the
-- state after it. To run again, run the whole file from the top.
-- =====================================================================

-- Q1. Vacant 2BHK units under a given rent, sorted by rent
SET @max_rent = 15000;
SELECT u.unit_id, p.name AS property, u.unit_type, u.monthly_rent
FROM Unit u
JOIN Property p ON p.property_id = u.property_id
WHERE u.status = 'Vacant'
  AND u.unit_type = '2BHK'
  AND u.monthly_rent < @max_rent
ORDER BY u.monthly_rent;

-- Q2. Total rent collected per property per month (GROUP BY)
SELECT p.name AS property, r.pay_month,
       SUM(r.amount) AS total_collected
FROM RentPayment r
JOIN Tenant t   ON t.tenant_id   = r.tenant_id
JOIN Unit u     ON u.unit_id     = t.unit_id
JOIN Property p ON p.property_id = u.property_id
WHERE r.status IN ('Paid','Late')
GROUP BY p.property_id, p.name, r.pay_month
ORDER BY p.property_id, r.pay_month;

-- Q3. Properties with more than 2 vacant units (HAVING)
SELECT p.name AS property, COUNT(*) AS vacant_units
FROM Property p
JOIN Unit u ON u.property_id = p.property_id
WHERE u.status = 'Vacant'
GROUP BY p.property_id, p.name
HAVING COUNT(*) > 2;

-- Q4. Tenant + unit + property details (JOIN)
SELECT t.tenant_id, t.name AS tenant, t.phone, u.unit_id,
       u.unit_type, u.monthly_rent, p.name AS property, p.city
FROM Tenant t
JOIN Unit u     ON u.unit_id     = t.unit_id
JOIN Property p ON p.property_id = u.property_id
ORDER BY t.tenant_id;

-- Q5. Units with no tenant (LEFT JOIN ... IS NULL)
SELECT u.unit_id, p.name AS property, u.unit_type, u.monthly_rent
FROM Unit u
JOIN Property p    ON p.property_id = u.property_id
LEFT JOIN Tenant t ON t.unit_id     = u.unit_id
WHERE t.tenant_id IS NULL
ORDER BY u.unit_id;

-- Q6. Pending / late rent payments for the current month
SELECT t.name AS tenant, t.phone, u.unit_id, r.pay_month,
       u.monthly_rent AS rent_due, r.status
FROM RentPayment r
JOIN Tenant t ON t.tenant_id = r.tenant_id
JOIN Unit u   ON u.unit_id   = t.unit_id
WHERE r.pay_month = DATE_FORMAT(CURDATE(), '%Y-%m')
  AND r.status IN ('Pending','Late')
ORDER BY r.status DESC, t.name;

-- Q7. Tenants paying rent above the average rent (subquery)
SELECT t.name AS tenant, u.unit_id, u.monthly_rent
FROM Tenant t
JOIN Unit u ON u.unit_id = t.unit_id
WHERE u.monthly_rent > (SELECT AVG(u2.monthly_rent)
                        FROM Tenant t2
                        JOIN Unit u2 ON u2.unit_id = t2.unit_id)
ORDER BY u.monthly_rent DESC;

-- Q8. Tenants who never made a late payment (NOT EXISTS)
SELECT t.tenant_id, t.name AS tenant
FROM Tenant t
WHERE NOT EXISTS (SELECT 1 FROM RentPayment r
                  WHERE r.tenant_id = t.tenant_id
                    AND r.status = 'Late')
ORDER BY t.tenant_id;

-- Q9. Update a unit status to 'Occupied' when a tenant moves in (UPDATE)
INSERT INTO Tenant VALUES (12,'Meghana S','9611467812',403,'2026-12-15');
UPDATE Unit
SET status = 'Occupied'
WHERE unit_id = (SELECT unit_id FROM Tenant WHERE tenant_id = 12);
SELECT unit_id, unit_type, monthly_rent, status FROM Unit WHERE unit_id = 403;

-- Q10. CREATE VIEW vw_vacant_units
CREATE OR REPLACE VIEW vw_vacant_units AS
SELECT u.unit_id, p.name AS property, p.city,
       u.unit_type, u.monthly_rent
FROM Unit u
JOIN Property p ON p.property_id = u.property_id
WHERE u.status = 'Vacant';

SELECT * FROM vw_vacant_units ORDER BY city, monthly_rent;

-- Bonus. RANK() properties by total income
SELECT p.name AS property,
       SUM(r.amount) AS total_income,
       RANK() OVER (ORDER BY SUM(r.amount) DESC) AS income_rank
FROM Property p
JOIN Unit u        ON u.property_id = p.property_id
JOIN Tenant t      ON t.unit_id     = u.unit_id
JOIN RentPayment r ON r.tenant_id   = t.tenant_id
WHERE r.status IN ('Paid','Late')
GROUP BY p.property_id, p.name
ORDER BY income_rank;

-- =====================================================================
-- PART 4 : INTEGRITY TESTS
-- Every statement below is INVALID on purpose and must be rejected.
-- They are commented out so the script above runs without stopping.
-- To test: remove the "-- " in front of ONE statement, run that line,
-- and check the error shown in the comment.
-- =====================================================================

-- T12: CHECK (monthly_rent > 0)            -> ERROR 4025 / 3819: CONSTRAINT chk_rent failed
-- INSERT INTO Unit VALUES (601, 1, '2BHK', 0, 'Vacant');

-- T13: UNIQUE tenant phone                 -> ERROR 1062: Duplicate entry '9845012301'
-- INSERT INTO Tenant VALUES (13, 'Test User', '9845012301', NULL, '2026-12-17');

-- T14: FOREIGN KEY Unit -> Property        -> ERROR 1452: foreign key constraint fails
-- INSERT INTO Unit VALUES (602, 99, '1BHK', 7000, 'Vacant');

-- T15: CHECK status IN ('Vacant','Occupied') -> ERROR 4025 / 3819: CONSTRAINT chk_status failed
-- UPDATE Unit SET status = 'Rented' WHERE unit_id = 104;

-- T16: UNIQUE (tenant_id, pay_month)       -> ERROR 1062: Duplicate entry '1-2026-12'
-- INSERT INTO RentPayment (tenant_id, pay_month, amount, status) VALUES (1, '2026-12', 9000, 'Paid');

-- T17: ON DELETE RESTRICT                  -> ERROR 1451: cannot delete a parent row
-- DELETE FROM Property WHERE property_id = 1;

-- ============================ END OF FILE ============================
