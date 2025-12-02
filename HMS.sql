CREATE DATABASE HMS;
DROP DATABASE HMS;
USE HMS;
CREATE TABLE users (
    user_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    phone_number VARCHAR(20),
    mail_id VARCHAR(100),
    billing_address VARCHAR(200)
);

INSERT INTO users (user_id, name, phone_number, mail_id, billing_address) VALUES
('21wrcxuy-67erfn', 'John Doe', '9785641230', 'john.doe@example.com', '221B Baker Street'),
('98qwsx-12qazp', 'Maria Smith', '9876543210', 'maria.smith@mail.com', 'Sunshine Apartments, Block 4'),
('78plmok-89ijnb', 'Amit Kumar', '9090909090', 'amit.kumar@mail.com', 'MG Road, Delhi'),
('55nhytg-33rfvb', 'Sara Wilson', '9001234567', 'sara.wilson@mail.com', 'City Centre Complex');


CREATE TABLE bookings (
    booking_id VARCHAR(50) PRIMARY KEY,
    booking_date DATETIME,
    room_no VARCHAR(50),
    user_id VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

INSERT INTO bookings (booking_id, booking_date, room_no, user_id) VALUES
('bk-09f3e-95hj', '2021-09-23 07:36:48', 'rm-bhf9-aerjn', '21wrcxuy-67erfn'),
('bk-77pl-45mn', '2021-10-12 10:15:20', 'rm-44lp-ks09', '98qwsx-12qazp'),
('bk-88za-77qa', '2021-11-05 18:30:55', 'rm-99as-po56', '78plmok-89ijnb'),
('bk-q034-q4o', '2021-09-23 07:55:10', 'rm-223k-lop9', '55nhytg-33rfvb');


CREATE TABLE booking_commercials (
    id VARCHAR(50) PRIMARY KEY,
    booking_id VARCHAR(50),
    bill_id VARCHAR(50),
    bill_date DATETIME,
    item_id VARCHAR(50),
    item_quantity DECIMAL(10,2),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

INSERT INTO booking_commercials
(id, booking_id, bill_id, bill_date, item_id, item_quantity) VALUES
-- For John Doe
('q34r-3q4o8-q34u', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a9e8-q8fu', 3),
('q3o4-ahf32-o2u4', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-55tg-bn87', 1),

-- For Maria Smith
('yu77-kl98-po32', 'bk-77pl-45mn', 'bl-45pl-90mn', '2021-10-12 12:20:40', 'itm-qwer-987h', 2),
('ty88-op90-ji21', 'bk-77pl-45mn', 'bl-45pl-90mn', '2021-10-12 12:20:40', 'itm-a9e8-q8fu', 1),

-- For Amit Kumar (November)
('pl22-mk67-za90', 'bk-88za-77qa', 'bl-77za-33xx', '2021-11-05 20:10:00', 'itm-12df-ty89', 4),
('bm55-nh33-rr88', 'bk-88za-77qa', 'bl-77za-33xx', '2021-11-05 20:10:00', 'itm-55tg-bn87', 2),

-- For Sara Wilson
('134lr-oyfo8-3qk4', 'bk-q034-q4o', 'bl-34qhd-r7h8', '2021-09-23 12:05:37', 'itm-a9e8-q8fu', 0.5),
('34qj-k3q4h-q34k', 'bk-q034-q4o', 'bl-34qhd-r7h8', '2021-09-23 12:05:37', 'itm-qwer-987h', 1);


CREATE TABLE items (
    item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10,2)
);

INSERT INTO items (item_id, item_name, item_rate) VALUES
('itm-a9e8-q8fu', 'Tea', 20.00),
('itm-qwer-987h', 'Breakfast', 150.00),
('itm-55tg-bn87', 'Lunch', 250.00),
('itm-12df-ty89', 'Mineral Water', 30.00);

Drop table items;

-- ********************************************************************** ANSWERS **************************************************************************

-- 1. ********

SELECT u.user_id, b.room_no
FROM users u
JOIN bookings b ON b.user_id = u.user_id
WHERE b.booking_date = ( SELECT MAX(b2.booking_date) FROM bookings b2 WHERE b2.user_id = u.user_id);

-- 2. ********
SELECT b.booking_id, SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM bookings b
JOIN booking_commercials bc ON bc.booking_id = b.booking_id
JOIN items i ON i.item_id = bc.item_id
WHERE b.booking_date >= '2021-11-01'
AND b.booking_date <  '2021-12-01'
GROUP BY b.booking_id;

-- 3. ********

SELECT bc.bill_id, SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON i.item_id = bc.item_id
WHERE bc.bill_date >= '2021-10-01'
AND bc.bill_date <  '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;

-- 5. ********

WITH monthly_bills AS (SELECT u.user_id, u.name, bc.bill_id, DATE_FORMAT(bc.bill_date, '%Y-%m') AS month, SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN bookings b ON b.booking_id = bc.booking_id
JOIN users u ON u.user_id = b.user_id
JOIN items i ON i.item_id = bc.item_id
WHERE YEAR(bc.bill_date) = 2021
GROUP BY u.user_id, u.name, bc.bill_id, DATE_FORMAT(bc.bill_date, '%Y-%m')
), ranked_bills AS (SELECT*, DENSE_RANK() OVER (PARTITION BY month ORDER BY bill_amount DESC) AS bill_rank FROM monthly_bills)
SELECT user_id, name, bill_id, month, bill_amount
FROM ranked_bills
WHERE bill_rank = 2
ORDER BY month;







