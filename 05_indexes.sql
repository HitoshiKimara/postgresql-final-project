-- =====================================================================
-- 05_indexes.sql -- indexes and query-plan experiment.
-- RUN THIS FILE ONLY IN THE TEST COPY mint_hotel_test, NEVER in mint_hotel.
-- Create the copy first:  CREATE DATABASE mint_hotel_test TEMPLATE mint_hotel;
-- Run the file once in a fresh copy (the indexes are created inside it).
-- =====================================================================

-- Step 1. Enlarge the bookings table to more than 10 000 rows (generate_series).
-- Generated rows reference existing guests (1..10) and rooms (1..12).
-- Check-out is 1..5 nights after check-in, so all CHECK constraints hold.
INSERT INTO bookings (guest_id, room_id, check_in_date, check_out_date, nightly_rate, guests_count, status)
SELECT (g % 10) + 1,                                    -- guest_id 1..10
       (g % 12) + 1,                                    -- room_id 1..12
       DATE '2024-01-01' + (g % 900),                   -- check-in spread over 900 days
       DATE '2024-01-01' + (g % 900) + 1 + (g % 5),     -- 1..5 nights
       3500.00 + (g % 8) * 500.00,                      -- nightly rate 3500..7000
       1 + (g % 2),                                     -- 1 or 2 guests
       'checked_out'
FROM generate_series(1, 10000) AS g;

SELECT COUNT(*) AS bookings_total FROM bookings;        -- expected: 10026

-- Step 2. The experiment query: stays that start in one week (about 1% of the rows).
-- Statistics are updated first. The plan is measured 3 times BEFORE the indexes exist.
ANALYZE bookings;

-- 2a. BEFORE the indexes, run 1 of 3
EXPLAIN (ANALYZE, BUFFERS)
SELECT booking_id, guest_id, room_id, check_in_date, check_out_date
FROM bookings
WHERE check_in_date BETWEEN DATE '2024-06-01' AND DATE '2024-06-07';

-- 2b. BEFORE the indexes, run 2 of 3
EXPLAIN (ANALYZE, BUFFERS)
SELECT booking_id, guest_id, room_id, check_in_date, check_out_date
FROM bookings
WHERE check_in_date BETWEEN DATE '2024-06-01' AND DATE '2024-06-07';

-- 2c. BEFORE the indexes, run 3 of 3
EXPLAIN (ANALYZE, BUFFERS)
SELECT booking_id, guest_id, room_id, check_in_date, check_out_date
FROM bookings
WHERE check_in_date BETWEEN DATE '2024-06-01' AND DATE '2024-06-07';

-- Step 3. Two B-tree indexes on columns that are often used for filtering or joining:
--   idx_bookings_check_in_date : filtering by period (WHERE ... BETWEEN ...);
--   idx_bookings_guest_id      : joins with guests and "stays of one guest"
--                                (PostgreSQL does NOT index foreign keys automatically).
-- Neither column has a PRIMARY KEY or UNIQUE index, so no index is duplicated.
CREATE INDEX idx_bookings_check_in_date ON bookings (check_in_date);
CREATE INDEX idx_bookings_guest_id ON bookings (guest_id);
ANALYZE bookings;

-- Step 4. The same query on the same data AFTER the indexes were created.

-- 4a. AFTER the indexes, run 1 of 3
EXPLAIN (ANALYZE, BUFFERS)
SELECT booking_id, guest_id, room_id, check_in_date, check_out_date
FROM bookings
WHERE check_in_date BETWEEN DATE '2024-06-01' AND DATE '2024-06-07';

-- 4b. AFTER the indexes, run 2 of 3
EXPLAIN (ANALYZE, BUFFERS)
SELECT booking_id, guest_id, room_id, check_in_date, check_out_date
FROM bookings
WHERE check_in_date BETWEEN DATE '2024-06-01' AND DATE '2024-06-07';

-- 4c. AFTER the indexes, run 3 of 3
EXPLAIN (ANALYZE, BUFFERS)
SELECT booking_id, guest_id, room_id, check_in_date, check_out_date
FROM bookings
WHERE check_in_date BETWEEN DATE '2024-06-01' AND DATE '2024-06-07';
