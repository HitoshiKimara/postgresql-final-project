-- =====================================================================
-- 02_seed.sql
-- Fictional test data for the hotel "Mint". Run after 01_schema.sql,
-- on the same database. All names, e-mails and phone numbers are invented.
-- Explicit IDs are used, so every foreign key is easy to follow.
-- =====================================================================

-- room_types: 5 rows. Penthouse has no rooms (a parent record without children).
INSERT INTO room_types (room_type_id, type_name, max_guests, base_price, description) VALUES
(1, 'Standard',   2,  3500.00, 'Compact room with a double bed and a shower'),
(2, 'Comfort',    2,  4800.00, 'Larger room with a city view'),
(3, 'Deluxe',     3,  7200.00, 'Spacious room with a sofa bed and a bathtub'),
(4, 'Suite',      4, 11500.00, 'Separate living room and bedroom'),
(5, 'Penthouse',  4, 22000.00, 'Top-floor suite with a private terrace');

-- rooms: 12 rows. Room 8 (204) is closed for renovation and has no bookings.
INSERT INTO rooms (room_id, room_number, floor_number, room_type_id, is_active) VALUES
(1,  '101', 1, 1, true),
(2,  '102', 1, 1, true),
(3,  '103', 1, 2, true),
(4,  '104', 1, 2, true),
(5,  '201', 2, 1, true),
(6,  '202', 2, 2, true),
(7,  '203', 2, 3, true),
(8,  '204', 2, 3, false),
(9,  '301', 3, 3, true),
(10, '302', 3, 4, true),
(11, '303', 3, 4, true),
(12, '304', 3, 4, true);

-- guests: 10 rows. Guest 4 has no phone (NULL). Guest 10 has no bookings.
INSERT INTO guests (guest_id, full_name, email, phone, registered_on) VALUES
(1,  'Anna Petrova',     'anna.petrova@example.com',     '+7 900 000-00-01', DATE '2025-01-10'),
(2,  'Ivan Sokolov',     'ivan.sokolov@example.com',     '+7 900 000-00-02', DATE '2025-02-14'),
(3,  'Maria Volkova',    'maria.volkova@example.com',    '+7 900 000-00-03', DATE '2025-03-01'),
(4,  'Dmitry Orlov',     'dmitry.orlov@example.com',     NULL,               DATE '2025-03-22'),
(5,  'Elena Smirnova',   'elena.smirnova@example.com',   '+7 900 000-00-05', DATE '2025-05-09'),
(6,  'Sergey Kuznetsov', 'sergey.kuznetsov@example.com', '+7 900 000-00-06', DATE '2025-06-18'),
(7,  'Olga Ivanova',     'olga.ivanova@example.com',     '+7 900 000-00-07', DATE '2025-07-30'),
(8,  'Pavel Morozov',    'pavel.morozov@example.com',    '+7 900 000-00-08', DATE '2025-09-12'),
(9,  'Natalia Fedorova', 'natalia.fedorova@example.com', '+7 900 000-00-09', DATE '2025-10-02'),
(10, 'Alexey Nikitin',   'alexey.nikitin@example.com',   '+7 900 000-00-10', DATE '2026-01-15');

-- bookings: 26 rows (the main operations table). Statuses are mixed.
-- Bookings 7, 16 and 26 are cancelled and have no payments.
INSERT INTO bookings (booking_id, guest_id, room_id, check_in_date, check_out_date, nightly_rate, guests_count, status) VALUES
(1,  1,  1, DATE '2026-01-10', DATE '2026-01-13',  3500.00, 1, 'checked_out'),
(2,  2,  3, DATE '2026-01-20', DATE '2026-01-24',  4800.00, 2, 'checked_out'),
(3,  3,  7, DATE '2026-02-05', DATE '2026-02-08',  7200.00, 2, 'checked_out'),
(4,  4, 10, DATE '2026-02-14', DATE '2026-02-16', 11500.00, 2, 'checked_out'),
(5,  5,  2, DATE '2026-03-01', DATE '2026-03-05',  3500.00, 1, 'checked_out'),
(6,  1,  4, DATE '2026-03-10', DATE '2026-03-12',  4800.00, 2, 'checked_out'),
(7,  6,  5, DATE '2026-03-20', DATE '2026-03-22',  3500.00, 1, 'cancelled'),
(8,  7,  9, DATE '2026-04-02', DATE '2026-04-09',  6480.00, 3, 'checked_out'),
(9,  8, 11, DATE '2026-05-01', DATE '2026-05-04', 12500.00, 2, 'checked_out'),
(10, 2,  6, DATE '2026-05-15', DATE '2026-05-18',  5200.00, 2, 'checked_out'),
(11, 3,  1, DATE '2026-06-01', DATE '2026-06-03',  3800.00, 2, 'checked_out'),
(12, 9, 12, DATE '2026-06-10', DATE '2026-06-14', 11500.00, 4, 'checked_out'),
(13, 7,  3, DATE '2026-07-05', DATE '2026-07-07',  5200.00, 2, 'checked_out'),
(14, 5,  7, DATE '2026-07-20', DATE '2026-07-25',  7200.00, 3, 'checked_out'),
(15, 1,  2, DATE '2026-08-08', DATE '2026-08-10',  3800.00, 1, 'checked_out'),
(16, 8,  4, DATE '2026-08-15', DATE '2026-08-16',  4800.00, 2, 'cancelled'),
(17, 2, 10, DATE '2026-09-01', DATE '2026-09-04', 11500.00, 2, 'checked_out'),
(18, 3,  9, DATE '2026-09-18', DATE '2026-09-21',  7200.00, 2, 'checked_out'),
(19, 5, 11, DATE '2026-10-02', DATE '2026-10-05', 10350.00, 3, 'checked_out'),
(20, 9,  5, DATE '2026-10-12', DATE '2026-10-14',  3500.00, 1, 'checked_out'),
(21, 7,  6, DATE '2026-11-03', DATE '2026-11-06',  4800.00, 2, 'checked_out'),
(22, 1,  9, DATE '2026-12-05', DATE '2026-12-09',  7200.00, 2, 'checked_in'),
(23, 8, 10, DATE '2026-12-20', DATE '2026-12-24', 11500.00, 4, 'confirmed'),
(24, 4,  3, DATE '2026-12-28', DATE '2026-12-31',  4800.00, 2, 'confirmed'),
(25, 2,  1, DATE '2026-12-12', DATE '2026-12-15',  3500.00, 2, 'confirmed'),
(26, 6, 12, DATE '2026-02-25', DATE '2026-02-28', 11500.00, 2, 'cancelled');

-- payments: 27 rows. Some bookings have several payments (1:N).
-- Payments 23, 25 and 26 are not received yet (paid_at IS NULL).
INSERT INTO payments (payment_id, booking_id, amount, payment_method, paid_at) VALUES
(1,  1, 10500.00, 'card',   TIMESTAMP '2026-01-10 14:00:00'),
(2,  2, 10000.00, 'card',   TIMESTAMP '2026-01-20 12:00:00'),
(3,  2,  9200.00, 'cash',   TIMESTAMP '2026-01-24 11:00:00'),
(4,  3, 21600.00, 'online', TIMESTAMP '2026-02-05 15:30:00'),
(5,  4, 23000.00, 'card',   TIMESTAMP '2026-02-14 16:00:00'),
(6,  5, 14000.00, 'cash',   TIMESTAMP '2026-03-01 10:00:00'),
(7,  6,  9600.00, 'card',   TIMESTAMP '2026-03-10 13:00:00'),
(8,  8, 20000.00, 'online', TIMESTAMP '2026-03-25 09:00:00'),
(9,  8, 25360.00, 'card',   TIMESTAMP '2026-04-09 12:00:00'),
(10, 9, 37500.00, 'card',   TIMESTAMP '2026-05-01 14:00:00'),
(11, 10, 15600.00, 'online', TIMESTAMP '2026-05-15 17:00:00'),
(12, 11,  7600.00, 'cash',  TIMESTAMP '2026-06-01 11:30:00'),
(13, 12, 46000.00, 'card',  TIMESTAMP '2026-06-10 15:00:00'),
(14, 13, 10400.00, 'card',  TIMESTAMP '2026-07-05 12:00:00'),
(15, 14, 36000.00, 'online', TIMESTAMP '2026-07-20 18:00:00'),
(16, 15,  7600.00, 'cash',  TIMESTAMP '2026-08-08 10:30:00'),
(17, 17, 34500.00, 'card',  TIMESTAMP '2026-09-01 13:00:00'),
(18, 18, 21600.00, 'online', TIMESTAMP '2026-09-18 16:00:00'),
(19, 19, 31050.00, 'card',  TIMESTAMP '2026-10-02 14:00:00'),
(20, 20,  7000.00, 'cash',  TIMESTAMP '2026-10-12 11:00:00'),
(21, 21, 14400.00, 'online', TIMESTAMP '2026-11-03 19:00:00'),
(22, 22, 10000.00, 'card',  TIMESTAMP '2026-11-28 12:00:00'),
(23, 22, 18800.00, 'card',  NULL),
(24, 23, 15000.00, 'online', TIMESTAMP '2026-11-25 10:00:00'),
(25, 23, 31000.00, 'card',  NULL),
(26, 24, 14400.00, 'online', NULL),
(27, 25,  3000.00, 'online', TIMESTAMP '2026-12-01 10:00:00');

-- Align the identity sequences with the explicit IDs above. Without this,
-- INSERTs without an explicit ID (for example in 04_checks.sql) would clash with existing rows.
DO $$
BEGIN
    PERFORM setval(pg_get_serial_sequence('room_types', 'room_type_id'), (SELECT MAX(room_type_id) FROM room_types));
    PERFORM setval(pg_get_serial_sequence('rooms', 'room_id'),           (SELECT MAX(room_id) FROM rooms));
    PERFORM setval(pg_get_serial_sequence('guests', 'guest_id'),         (SELECT MAX(guest_id) FROM guests));
    PERFORM setval(pg_get_serial_sequence('bookings', 'booking_id'),     (SELECT MAX(booking_id) FROM bookings));
    PERFORM setval(pg_get_serial_sequence('payments', 'payment_id'),     (SELECT MAX(payment_id) FROM payments));
END $$;
