USE beauty_salon_booking;

INSERT INTO staff_availability (staff_id, date, start_time, end_time, is_available) VALUES
-- Week 1: September 15–20, 2025
(1, '2025-09-15', '09:00:00', '17:00:00', TRUE), -- Monday
(1, '2025-09-16', '09:00:00', '17:00:00', TRUE), -- Tuesday
(1, '2025-09-17', '09:00:00', '17:00:00', TRUE), -- Wednesday
(1, '2025-09-18', '09:00:00', '17:00:00', TRUE), -- Thursday
(1, '2025-09-19', '09:00:00', '17:00:00', TRUE), -- Friday
(1, '2025-09-20', '09:00:00', '15:00:00', TRUE), -- Saturday

-- Emma (Senior Stylist) - Tuesday to Saturday
(2, '2025-09-16', '09:00:00', '17:00:00', TRUE), -- Tuesday
(2, '2025-09-17', '09:00:00', '17:00:00', TRUE), -- Wednesday
(2, '2025-09-18', '09:00:00', '17:00:00', TRUE), -- Thursday
(2, '2025-09-19', '09:00:00', '17:00:00', TRUE), -- Friday
(2, '2025-09-20', '09:00:00', '15:00:00', TRUE); -- Saturday