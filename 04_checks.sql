-- =====================================================================
-- 04_checks.sql -- data operations, transactions and constraint checks.
-- Run after 03_queries.sql, on mint_hotel.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Part 1. INSERT, UPDATE and DELETE on a TEST record inside BEGIN ... ROLLBACK
-- ---------------------------------------------------------------------

-- 1.1 State BEFORE the transaction
SELECT room_id, room_number, floor_number, is_active
FROM rooms
WHERE room_number = '999';                              -- expected: 0 rows
SELECT COUNT(*) AS rooms_total FROM rooms;              -- expected: 12

BEGIN;

-- INSERT: create the test room (room type 5 = Penthouse)
INSERT INTO rooms (room_number, floor_number, room_type_id, is_active)
VALUES ('999', 9, 5, true);
SELECT room_id, room_number, floor_number, is_active
FROM rooms
WHERE room_number = '999';                              -- inside the transaction: 1 row

-- UPDATE: change the test record
UPDATE rooms
SET floor_number = 10, is_active = false
WHERE room_number = '999';
SELECT room_id, room_number, floor_number, is_active
FROM rooms
WHERE room_number = '999';                              -- inside the transaction: floor 10, not active

-- DELETE: remove the test record
DELETE FROM rooms
WHERE room_number = '999';
SELECT COUNT(*) AS rooms_total FROM rooms;              -- inside the transaction: 12 rooms again

ROLLBACK;                                               -- undo the INSERT, the UPDATE and the DELETE

-- 1.2 State AFTER the ROLLBACK: the same as before the transaction
SELECT room_id, room_number, floor_number, is_active
FROM rooms
WHERE room_number = '999';                              -- expected: 0 rows
SELECT COUNT(*) AS rooms_total FROM rooms;              -- expected: 12

-- ---------------------------------------------------------------------
-- Part 2. Transaction with COMMIT: an allowed change of data
-- Booking 22 is checked in on 2026-12-05, so its balance (payment 23)
-- is received at the front desk and marked as paid.
-- ---------------------------------------------------------------------
SELECT payment_id, booking_id, amount, paid_at
FROM payments
WHERE payment_id = 23;                                  -- before: paid_at IS NULL

BEGIN;
UPDATE payments
SET paid_at = TIMESTAMP '2026-12-05 14:20:00'
WHERE payment_id = 23
  AND paid_at IS NULL;
SELECT payment_id, booking_id, amount, paid_at
FROM payments
WHERE payment_id = 23;                                  -- inside the transaction: paid
COMMIT;

SELECT payment_id, booking_id, amount, paid_at
FROM payments
WHERE payment_id = 23;                                  -- after COMMIT: the change is permanent

-- COMMIT vs ROLLBACK:
--   COMMIT   makes all changes made since BEGIN permanent and visible to other sessions.
--   ROLLBACK cancels all changes made since BEGIN; the data returns to the state
--            it had at BEGIN (see Part 1). Both statements end the transaction.

-- ---------------------------------------------------------------------
-- Part 3. Constraint checks.
-- The two statements below are COMMENTED OUT so that this script runs without errors.
-- To see the errors, uncomment ONE statement at a time and run it on its own.
-- The PostgreSQL messages are saved in evidence/04_constraint_errors.txt.
-- ---------------------------------------------------------------------

-- 3.1 CHECK constraint: a negative price must be rejected
-- INSERT INTO room_types (type_name, max_guests, base_price, description)
-- VALUES ('Broken Type', 2, -100.00, 'negative price test');

-- 3.2 FOREIGN KEY constraint: guest 9999 does not exist
-- INSERT INTO bookings (guest_id, room_id, check_in_date, check_out_date, nightly_rate, guests_count)
-- VALUES (9999, 1, DATE '2027-01-10', DATE '2027-01-12', 3500.00, 1);
