CREATE DATABASE CMS;
USE CMS;

CREATE TABLE clinics (
    cid VARCHAR(50) PRIMARY KEY,
    clinic_name VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100)
);

INSERT INTO clinics (cid, clinic_name, city, state, country) VALUES
('cnc-0100001', 'XYZ Clinic', 'lorem', 'ipsum', 'dolor'),
('cnc-0100002', 'MediPlus Center', 'Delhi', 'Delhi', 'India'),
('cnc-0100003', 'HealthCare Hub', 'Mumbai', 'Maharashtra', 'India');


CREATE TABLE customer (
    uid VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    mobile VARCHAR(20)
);

INSERT INTO customer (uid, name, mobile) VALUES
('bk-09f3e-95hj', 'John Doe', '97XXXXXXXX'),
('cu-8890-ab12', 'Maria Singh', '98XXXXXXXX'),
('cu-8821-xy88', 'Rohit Sharma', '90XXXXXXXX');


CREATE TABLE clinic_sales (
    oid VARCHAR(50) PRIMARY KEY,
    uid VARCHAR(50),
    cid VARCHAR(50),
    amount DECIMAL(10,2),
    datetime DATETIME,
    sales_channel VARCHAR(50),
    FOREIGN KEY (uid) REFERENCES customer(uid),
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

INSERT INTO clinic_sales 
(oid, uid, cid, amount, datetime, sales_channel) 
VALUES
('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001', 24999, '2021-09-23 12:03:22', 'sodatr'),
('ord-00100-00101', 'cu-8890-ab12', 'cnc-0100002', 18000, '2021-10-05 14:22:11', 'online'),
('ord-00100-00102', 'cu-8821-xy88', 'cnc-0100003', 30000, '2021-11-10 10:45:54', 'walkin');

CREATE TABLE expenses (
    eid VARCHAR(50) PRIMARY KEY,
    cid VARCHAR(50),
    description VARCHAR(255),
    amount DECIMAL(10,2),
    datetime DATETIME,
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

INSERT INTO expenses (eid, cid, description, amount, datetime) VALUES
('exp-0100-00100', 'cnc-0100001', 'first-aid supplies', 557, '2021-09-23 07:36:48'),
('exp-0100-00101', 'cnc-0100002', 'equipment repair', 3200, '2021-10-11 15:20:30'),
('exp-0100-00102', 'cnc-0100003', 'staff meal expense', 1250, '2021-11-02 18:10:19');


-- ********************************************************************** ANSWER *******************************************************************************

-- 1. *****

SELECT 
    sales_channel,
    SUM(amount) AS total_revenue
FROM 
    clinic_sales
WHERE 
    YEAR(datetime) = 2021
GROUP BY 
    sales_channel;

-- 2. *****

SELECT 
    cs.uid AS customer_id,
    c.name AS customer_name,
    SUM(cs.amount) AS total_spent
FROM 
    clinic_sales cs
JOIN 
    customer c ON cs.uid = c.uid
WHERE 
    YEAR(cs.datetime) = 2021
GROUP BY 
    cs.uid, c.name
ORDER BY 
    total_spent DESC
LIMIT 10;

-- 3. ******

SELECT
    DATE_FORMAT(cs.datetime, '%Y-%m') AS month,
    COALESCE(SUM(cs.amount), 0) AS revenue,
    COALESCE(SUM(e.amount), 0) AS expense,
    COALESCE(SUM(cs.amount), 0) - COALESCE(SUM(e.amount), 0) AS profit,
    CASE 
        WHEN COALESCE(SUM(cs.amount), 0) - COALESCE(SUM(e.amount), 0) > 0 THEN 'profitable'
        ELSE 'not-profitable'
    END AS status
FROM
    (SELECT * FROM clinic_sales WHERE YEAR(datetime) = 2021) cs
LEFT JOIN
    (SELECT * FROM expenses WHERE YEAR(datetime) = 2021) e
    ON DATE_FORMAT(cs.datetime, '%Y-%m') = DATE_FORMAT(e.datetime, '%Y-%m')
GROUP BY
    DATE_FORMAT(cs.datetime, '%Y-%m')
ORDER BY
    month;

-- 4. *****

WITH monthly_sales AS (
    SELECT 
        cid, 
        SUM(amount) AS total_sales
    FROM clinic_sales
    WHERE MONTH(datetime) = 9 AND YEAR(datetime) = 2021  -- Replace month/year
    GROUP BY cid
),
monthly_expenses AS (
    SELECT 
        cid, 
        SUM(amount) AS total_expense
    FROM expenses
    WHERE MONTH(datetime) = 9 AND YEAR(datetime) = 2021  -- Replace month/year
    GROUP BY cid
),
clinic_profit AS (
    SELECT 
        c.cid,
        c.clinic_name,
        c.city,
        COALESCE(s.total_sales, 0) - COALESCE(e.total_expense, 0) AS profit
    FROM clinics c
    LEFT JOIN monthly_sales s ON c.cid = s.cid
    LEFT JOIN monthly_expenses e ON c.cid = e.cid
)
SELECT cp.city, cp.clinic_name, cp.profit
FROM clinic_profit cp
JOIN (
    SELECT city, MAX(profit) AS max_profit
    FROM clinic_profit
    GROUP BY city
) AS mp
ON cp.city = mp.city AND cp.profit = mp.max_profit
ORDER BY cp.city;

-- 5. ******

