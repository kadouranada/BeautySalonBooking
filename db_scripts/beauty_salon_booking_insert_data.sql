USE beauty_salon_booking;

-- Insert sample customers and staff users
INSERT INTO users (email, password_hash, first_name, last_name, phone, is_active) VALUES
-- Staff users
('sarah.manager@beautysalon.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Sarah', 'Johnson', '+1-555-0101', TRUE),
('emma.stylist@beautysalon.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Emma', 'Davis', '+1-555-0102', TRUE),
('mike.stylist@beautysalon.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Mike', 'Wilson', '+1-555-0103', TRUE),
('lisa.receptionist@beautysalon.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Lisa', 'Brown', '+1-555-0104', TRUE),

-- Customer users
('alice.smith@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Alice', 'Smith', '+1-555-1001', TRUE),
('bob.jones@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Bob', 'Jones', '+1-555-1002', TRUE),
('carol.white@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Carol', 'White', '+1-555-1003', TRUE),
('david.miller@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'David', 'Miller', '+1-555-1004', TRUE),
('eva.garcia@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Eva', 'Garcia', '+1-555-1005', TRUE),
('frank.taylor@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Frank', 'Taylor', '+1-555-1006', TRUE),
('grace.anderson@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Grace', 'Anderson', '+1-555-1007', TRUE),
('henry.thomas@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Henry', 'Thomas', '+1-555-1008', TRUE),
('iris.jackson@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Iris', 'Jackson', '+1-555-1009', TRUE),
('jack.harris@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Jack', 'Harris', '+1-555-1010', TRUE),
('kate.clark@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Kate', 'Clark', '+1-555-1011', TRUE),
('leo.lewis@email.com', '$2b$12$LQv3c1yqBwlV2zUH9tq3C.RQHQSOohJ9H9A9.Nk6J7.8YoC9yN8Oe', 'Leo', 'Lewis', '+1-555-1012', TRUE);

INSERT INTO staff (user_id, role, hire_date, is_active) VALUES
(1, 'admin', '2023-01-15', TRUE),      -- Sarah Johnson - Manager
(2, 'stylist', '2023-02-01', TRUE),    -- Emma Davis - Senior Stylist
(3, 'stylist', '2023-03-15', TRUE),    -- Mike Wilson - Stylist
(4, 'receptionist', '2023-04-01', TRUE); -- Lisa Brown - Receptionist

-- =====================================
-- POPULATE STAFF AVAILABILITY
-- =====================================

-- Generate availability for the next 30 days for all staff
-- Sarah (Manager) - Available Monday-Friday 9AM-5PM
INSERT INTO staff_availability (staff_id, date, start_time, end_time, is_available) VALUES
-- Week 1
(1, '2024-12-16', '09:00:00', '17:00:00', TRUE), -- Monday
(1, '2024-12-17', '09:00:00', '17:00:00', TRUE), -- Tuesday
(1, '2024-12-18', '09:00:00', '17:00:00', TRUE), -- Wednesday
(1, '2024-12-19', '09:00:00', '17:00:00', TRUE), -- Thursday
(1, '2024-12-20', '09:00:00', '17:00:00', TRUE), -- Friday
(1, '2024-12-21', '09:00:00', '15:00:00', TRUE), -- Saturday

-- Emma (Senior Stylist) - Available Tuesday-Saturday
(2, '2024-12-17', '09:00:00', '17:00:00', TRUE), -- Tuesday
(2, '2024-12-18', '09:00:00', '17:00:00', TRUE), -- Wednesday
(2, '2024-12-19', '09:00:00', '17:00:00', TRUE), -- Thursday
(2, '2024-12-20', '09:00:00', '17:00:00', TRUE), -- Friday
(2, '2024-12-21', '09:00:00', '15:00:00', TRUE), -- Saturday
(2, '2024-12-23', '09:00:00', '17:00:00', TRUE), -- Monday
(2, '2024-12-24', '09:00:00', '17:00:00', TRUE), -- Tuesday

-- Mike (Stylist) - Available Monday-Friday
(3, '2024-12-16', '10:00:00', '17:00:00', TRUE), -- Monday
(3, '2024-12-17', '10:00:00', '17:00:00', TRUE), -- Tuesday
(3, '2024-12-18', '10:00:00', '17:00:00', TRUE), -- Wednesday
(3, '2024-12-19', '10:00:00', '17:00:00', TRUE), -- Thursday
(3, '2024-12-20', '10:00:00', '17:00:00', TRUE), -- Friday
(3, '2024-12-23', '10:00:00', '17:00:00', TRUE), -- Monday

-- Lisa (Receptionist) - Available Wednesday-Saturday
(4, '2024-12-18', '09:00:00', '17:00:00', TRUE), -- Wednesday
(4, '2024-12-19', '09:00:00', '17:00:00', TRUE), -- Thursday
(4, '2024-12-20', '09:00:00', '17:00:00', TRUE), -- Friday
(4, '2024-12-21', '09:00:00', '15:00:00', TRUE), -- Saturday
(4, '2024-12-25', '09:00:00', '17:00:00', TRUE), -- Wednesday

-- Add more availability for next week
(1, '2024-12-23', '09:00:00', '17:00:00', TRUE),
(1, '2024-12-24', '09:00:00', '17:00:00', TRUE),
(1, '2024-12-26', '09:00:00', '17:00:00', TRUE),
(1, '2024-12-27', '09:00:00', '17:00:00', TRUE),
(1, '2024-12-28', '09:00:00', '15:00:00', TRUE),

(2, '2024-12-26', '09:00:00', '17:00:00', TRUE),
(2, '2024-12-27', '09:00:00', '17:00:00', TRUE),
(2, '2024-12-28', '09:00:00', '15:00:00', TRUE),

(3, '2024-12-24', '10:00:00', '17:00:00', TRUE),
(3, '2024-12-26', '10:00:00', '17:00:00', TRUE),
(3, '2024-12-27', '10:00:00', '17:00:00', TRUE);

-- Insert historical and upcoming appointments with various statuses
INSERT INTO appointments (customer_id, staff_id, service_id, appointment_date, start_time, end_time, status, total_price, notes) VALUES

-- Historical appointments (completed, cancelled, no-shows)
(5, 2, 1, '2024-12-10', '10:00:00', '11:00:00', 'completed', 45.00, 'Regular customer, very satisfied'),
(5, 2, 3, '2024-11-15', '14:00:00', '14:45:00', 'completed', 25.00, 'First time manicure'),
(6, 3, 2, '2024-12-05', '13:00:00', '15:00:00', 'completed', 85.00, 'Full color change - blonde to brunette'),
(7, 2, 4, '2024-12-08', '11:00:00', '12:00:00', 'completed', 35.00, 'Holiday pedicure'),
(8, 1, 5, '2024-12-12', '15:00:00', '16:15:00', 'completed', 65.00, 'Deep cleansing facial'),
(9, 3, 1, '2024-12-06', '16:00:00', '17:00:00', 'no_show', 45.00, 'No show - first time'),
(10, 2, 6, '2024-12-09', '09:30:00', '10:00:00', 'completed', 20.00, 'Eyebrow touch-up'),

-- Recent appointments with mixed statuses
(11, 2, 1, '2024-12-13', '10:00:00', '11:00:00', 'completed', 45.00, 'Cut and style for job interview'),
(12, 3, 3, '2024-12-14', '14:30:00', '15:15:00', 'completed', 25.00, 'Regular manicure client'),
(13, 1, 5, '2024-12-11', '13:00:00', '14:15:00', 'cancelled', 65.00, 'Cancelled due to illness'),
(14, 2, 2, '2024-12-07', '10:00:00', '12:00:00', 'completed', 85.00, 'Highlight touch-up'),

-- Upcoming appointments (confirmed, pending)
(5, 2, 1, '2024-12-18', '10:00:00', '11:00:00', 'confirmed', 45.00, 'Regular monthly cut'),
(15, 3, 4, '2024-12-19', '14:00:00', '15:00:00', 'confirmed', 35.00, 'New customer'),
(7, 1, 5, '2024-12-20', '11:00:00', '12:15:00', 'pending', 65.00, 'Follow-up facial'),
(16, 2, 3, '2024-12-21', '10:00:00', '10:45:00', 'confirmed', 25.00, 'Wedding preparation'),
(8, 3, 1, '2024-12-23', '15:00:00', '16:00:00', 'pending', 45.00, 'Holiday party prep'),

-- More historical data for revenue analysis
(5, 2, 1, '2024-11-20', '10:00:00', '11:00:00', 'completed', 45.00, 'Regular appointment'),
(5, 2, 3, '2024-10-25', '14:00:00', '14:45:00', 'completed', 25.00, 'Monthly manicure'),
(6, 3, 2, '2024-11-10', '13:00:00', '15:00:00', 'completed', 85.00, 'Root touch-up'),
(7, 2, 4, '2024-11-05', '11:00:00', '12:00:00', 'completed', 35.00, 'Regular pedicure'),
(8, 1, 5, '2024-10-15', '15:00:00', '16:15:00', 'completed', 65.00, 'Monthly facial'),
(11, 2, 1, '2024-11-08', '10:00:00', '11:00:00', 'completed', 45.00, 'Trim and style'),
(12, 3, 6, '2024-11-12', '09:30:00', '10:00:00', 'completed', 20.00, 'Eyebrow maintenance'),
(13, 1, 2, '2024-10-20', '10:00:00', '12:00:00', 'completed', 85.00, 'Full color service'),

-- Some cancelled and no-show appointments for analysis
(9, 3, 1, '2024-11-15', '16:00:00', '17:00:00', 'cancelled', 45.00, 'Last minute cancellation'),
(10, 2, 4, '2024-11-22', '14:00:00', '15:00:00', 'no_show', 35.00, 'Second no-show'),
(14, 2, 3, '2024-12-01', '11:00:00', '11:45:00', 'cancelled', 25.00, 'Rescheduled to later date');

-- Add more services to test service category analysis
INSERT INTO services (service_name, description, duration_minutes, price, category) VALUES
('Highlights', 'Partial hair highlighting', 90, 75.00, 'Hair'),
('Beard Trim', 'Professional beard grooming', 30, 15.00, 'Hair'),
('Deep Conditioning', 'Intensive hair treatment', 45, 35.00, 'Hair'),
('Nail Art', 'Creative nail designs', 60, 40.00, 'Nails'),
('Anti-aging Facial', 'Advanced skincare treatment', 90, 95.00, 'Skincare'),
('Makeup Application', 'Professional makeup service', 45, 50.00, 'Beauty');

-- Add some appointments with the new services
INSERT INTO appointments (customer_id, staff_id, service_id, appointment_date, start_time, end_time, status, total_price, notes) VALUES
(15, 2, 7, '2024-11-28', '13:00:00', '14:30:00', 'completed', 75.00, 'Highlights for holiday season'),
(16, 3, 8, '2024-12-02', '16:30:00', '17:00:00', 'completed', 15.00, 'Beard maintenance'),
(6, 1, 11, '2024-12-04', '14:00:00', '15:30:00', 'completed', 95.00, 'Premium anti-aging treatment'),
(7, 2, 10, '2024-12-15', '12:00:00', '13:00:00', 'completed', 40.00, 'Holiday nail art'),
(8, 1, 12, '2024-12-16', '16:00:00', '16:45:00', 'confirmed', 50.00, 'Wedding makeup trial');

-- Update some availability records to show staff taking time off
INSERT INTO staff_availability (staff_id, date, start_time, end_time, is_available, notes) VALUES
(2, '2024-12-25', '00:00:00', '00:00:00', FALSE, 'Christmas Day - Off'),
(3, '2024-12-26', '00:00:00', '00:00:00', FALSE, 'Boxing Day - Off'),
(1, '2024-12-31', '00:00:00', '00:00:00', FALSE, 'New Year Eve - Off');

-- Add some weekend availability
INSERT INTO staff_availability (staff_id, date, start_time, end_time, is_available) VALUES
(2, '2024-12-22', '09:00:00', '15:00:00', TRUE), -- Saturday
(3, '2024-12-29', '09:00:00', '15:00:00', TRUE); -- Saturday