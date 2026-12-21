-- =====================================================================
-- 03_queries.sql -- ten analytical SELECT queries for the hotel "Mint".
-- Run after 01_schema.sql and 02_seed.sql.
-- Each query is preceded by its number, the required constructs and its goal.
-- =====================================================================

-- Query 1. Constructs: WHERE, BETWEEN, ORDER BY, LIMIT
-- Goal: the five most expensive nightly rates (from 4000 to 12000) for stays
--       that start in the first half of 2026. Cancelled bookings are excluded.
SELECT b.booking_id,
       b.check_in_date,
       b.nightly_rate
FROM bookings AS b
WHERE b.nightly_rate BETWEEN 4000.00 AND 12000.00
  AND b.check_in_date BETWEEN DATE '2026-01-01' AND DATE '2026-06-30'
  AND b.status <> 'cancelled'
ORDER BY b.nightly_rate DESC, b.booking_id
LIMIT 5;

-- Query 2. Constructs: ILIKE, IN, DISTINCT (with JOIN)
-- Goal: distinct names of guests whose surname ends with "ova" (case-insensitive)
--       and who have booked a Deluxe or a Suite room.
SELECT DISTINCT g.full_name
FROM guests AS g
JOIN bookings AS b ON b.guest_id = g.guest_id
JOIN rooms AS r ON r.room_id = b.room_id
JOIN room_types AS rt ON rt.room_type_id = r.room_type_id
WHERE g.full_name ILIKE '%ova'
  AND rt.type_name IN ('Deluxe', 'Suite')
ORDER BY g.full_name;

-- Query 3. Constructs: IS NULL, CASE
-- Goal: every payment with a readable status: 'pending' if paid_at IS NULL,
--       otherwise 'paid'.
SELECT p.payment_id,
       p.booking_id,
       p.amount,
       CASE
           WHEN p.paid_at IS NULL THEN 'pending'
           ELSE 'paid'
       END AS payment_status
FROM payments AS p
ORDER BY payment_status, p.payment_id;

-- Query 4. Constructs: INNER JOIN (four tables)
-- Goal: every booking with the guest's name, the room number, the room category
--       and the dates of the stay.
SELECT b.booking_id,
       g.full_name AS guest_name,
       r.room_number,
       rt.type_name AS room_type,
       b.check_in_date,
       b.check_out_date,
       b.status
FROM bookings AS b
INNER JOIN guests AS g ON g.guest_id = b.guest_id
INNER JOIN rooms AS r ON r.room_id = b.room_id
INNER JOIN room_types AS rt ON rt.room_type_id = r.room_type_id
ORDER BY b.check_in_date, b.booking_id;

-- Query 5. Constructs: LEFT JOIN with IS NULL
-- Goal: guests who have never made a booking. LEFT JOIN keeps them in the result.
SELECT g.guest_id,
       g.full_name AS guest_name,
       g.email
FROM guests AS g
LEFT JOIN bookings AS b ON b.guest_id = g.guest_id
WHERE b.booking_id IS NULL
ORDER BY g.guest_id;

-- Query 6. Constructs: GROUP BY, COUNT, SUM, AVG
-- Goal: for each guest: number of stays, total amount of the stays and average
--       nightly rate. Only non-cancelled bookings are counted. The amount of a stay
--       is the number of nights multiplied by the nightly rate. The payments table
--       is not joined here, so nothing is counted twice.
SELECT g.full_name AS guest_name,
       COUNT(*) AS stays_count,
       SUM((b.check_out_date - b.check_in_date) * b.nightly_rate) AS total_stay_amount,
       ROUND(AVG(b.nightly_rate), 2) AS avg_nightly_rate
FROM guests AS g
JOIN bookings AS b ON b.guest_id = g.guest_id
WHERE b.status <> 'cancelled'
GROUP BY g.guest_id, g.full_name
ORDER BY total_stay_amount DESC;

-- Query 7. Constructs: GROUP BY, HAVING
-- Goal: regular guests, that is guests with two or more non-cancelled bookings.
SELECT g.guest_id,
       g.full_name AS guest_name,
       COUNT(*) AS stays_count
FROM guests AS g
JOIN bookings AS b ON b.guest_id = g.guest_id
WHERE b.status <> 'cancelled'
GROUP BY g.guest_id, g.full_name
HAVING COUNT(*) >= 2
ORDER BY stays_count DESC, guest_name;

-- Query 8. Constructs: subquery (scalar subquery in WHERE)
-- Goal: room categories whose base price is higher than the average base price
--       of all categories.
SELECT rt.room_type_id,
       rt.type_name,
       rt.base_price
FROM room_types AS rt
WHERE rt.base_price > (SELECT AVG(base_price) FROM room_types)
ORDER BY rt.base_price DESC;

-- Query 9. Constructs: CTE (WITH)
-- Goal: revenue of each room category (non-cancelled stays). Keep only the
--       categories whose revenue is above the average revenue of all categories.
WITH revenue_by_type AS (
    SELECT rt.type_name,
           SUM((b.check_out_date - b.check_in_date) * b.nightly_rate) AS revenue
    FROM bookings AS b
    JOIN rooms AS r ON r.room_id = b.room_id
    JOIN room_types AS rt ON rt.room_type_id = r.room_type_id
    WHERE b.status <> 'cancelled'
    GROUP BY rt.type_name
),
average_revenue AS (
    SELECT AVG(revenue) AS avg_revenue
    FROM revenue_by_type
)
SELECT rbt.type_name,
       rbt.revenue
FROM revenue_by_type AS rbt
CROSS JOIN average_revenue AS ar
WHERE rbt.revenue > ar.avg_revenue
ORDER BY rbt.revenue DESC;

-- Query 10. Constructs: window function ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...)
-- Goal: number the stays of each guest in chronological order (1 = the first stay).
SELECT g.full_name AS guest_name,
       b.booking_id,
       b.check_in_date,
       ROW_NUMBER() OVER (PARTITION BY b.guest_id ORDER BY b.check_in_date, b.booking_id) AS stay_number
FROM bookings AS b
JOIN guests AS g ON g.guest_id = b.guest_id
WHERE b.status <> 'cancelled'
ORDER BY guest_name, stay_number;
