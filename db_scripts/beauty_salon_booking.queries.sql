USE beauty_salon_booking;

-- CORE FUNCTIONALITY QUERIES

-- Query 1: Get available appointment slots for Haircut & Style service on December 18, 2024
-- Uses service_id = 1 (Haircut & Style) and date = '2024-12-18'
SELECT DISTINCT 
    s.staff_id,
    CONCAT(u.first_name, ' ', u.last_name) AS staff_name,
    s.role,
    sa.start_time,
    sa.end_time,
    serv.service_name,
    serv.duration_minutes,
    serv.price
FROM staff s
JOIN users u ON s.user_id = u.user_id
JOIN staff_availability sa ON s.staff_id = sa.staff_id
JOIN services serv ON serv.service_id = 1  -- Haircut & Style
LEFT JOIN appointments a ON (
    s.staff_id = a.staff_id 
    AND a.appointment_date = '2024-12-18'
    AND a.status IN ('confirmed', 'pending')
    AND (
        (TIME(sa.start_time) < TIME(a.end_time) AND TIME(sa.end_time) > TIME(a.start_time))
    )
)
WHERE s.is_active = TRUE
    AND sa.date = '2024-12-18'
    AND sa.is_available = TRUE
    AND a.appointment_id IS NULL  -- No conflicting appointments
    AND TIMEDIFF(sa.end_time, sa.start_time) >= SEC_TO_TIME(serv.duration_minutes * 60)
ORDER BY sa.start_time, staff_name;

-- Query 2: Customer appointment history for Alice Smith (customer_id = 5)
-- Shows her booking patterns, revenue contribution, and service preferences
SELECT 
    CONCAT(u.first_name, ' ', u.last_name) AS customer_name,
    u.email,
    COUNT(a.appointment_id) AS total_appointments,
    COUNT(CASE WHEN a.status = 'completed' THEN 1 END) AS completed_appointments,
    COUNT(CASE WHEN a.status = 'cancelled' THEN 1 END) AS cancelled_appointments,
    COUNT(CASE WHEN a.status = 'no_show' THEN 1 END) AS no_show_count,
    SUM(CASE WHEN a.status = 'completed' THEN a.total_price ELSE 0 END) AS total_revenue,
    AVG(CASE WHEN a.status = 'completed' THEN a.total_price ELSE NULL END) AS avg_appointment_value,
    MAX(a.appointment_date) AS last_appointment_date,
    GROUP_CONCAT(DISTINCT s.service_name ORDER BY s.service_name) AS services_used
FROM users u
JOIN appointments a ON u.user_id = a.customer_id
JOIN services s ON a.service_id = s.service_id
WHERE u.user_id = 5  -- Alice Smith
GROUP BY u.user_id, u.first_name, u.last_name, u.email
HAVING total_appointments > 0;

-- Query 3: Staff performance analysis for December 2024
-- Analyzes all staff performance from December 1-31, 2024
SELECT 
    st.staff_id,
    CONCAT(u.first_name, ' ', u.last_name) AS staff_name,
    st.role,
    COUNT(a.appointment_id) AS total_appointments,
    COUNT(CASE WHEN a.status = 'completed' THEN 1 END) AS completed_appointments,
    COUNT(CASE WHEN a.status = 'no_show' THEN 1 END) AS no_shows,
    ROUND(
        (COUNT(CASE WHEN a.status = 'completed' THEN 1 END) * 100.0 / 
         NULLIF(COUNT(CASE WHEN a.status IN ('completed', 'no_show') THEN 1 END), 0)), 2
    ) AS completion_rate_percent,
    SUM(CASE WHEN a.status = 'completed' THEN a.total_price ELSE 0 END) AS revenue_generated,
    AVG(CASE WHEN a.status = 'completed' THEN s.duration_minutes ELSE NULL END) AS avg_service_duration,
    COUNT(DISTINCT a.appointment_date) AS days_worked
FROM staff st
JOIN users u ON st.user_id = u.user_id
LEFT JOIN appointments a ON st.staff_id = a.staff_id 
    AND a.appointment_date BETWEEN '2024-12-01' AND '2024-12-31'
LEFT JOIN services s ON a.service_id = s.service_id
WHERE st.is_active = TRUE
GROUP BY st.staff_id, u.first_name, u.last_name, st.role
ORDER BY revenue_generated DESC;

-- Query 4: Daily schedule for Emma Davis (staff_id = 2) on December 18, 2024
-- Shows her confirmed and pending appointments for the day
SELECT 
    a.appointment_id,
    a.appointment_date,
    a.start_time,
    a.end_time,
    a.status,
    CONCAT(customer.first_name, ' ', customer.last_name) AS customer_name,
    customer.phone AS customer_phone,
    s.service_name,
    s.duration_minutes,
    a.total_price,
    a.notes,
    CONCAT(staff_user.first_name, ' ', staff_user.last_name) AS staff_name
FROM appointments a
JOIN users customer ON a.customer_id = customer.user_id
JOIN staff st ON a.staff_id = st.staff_id
JOIN users staff_user ON st.user_id = staff_user.user_id
JOIN services s ON a.service_id = s.service_id
WHERE a.staff_id = 2  -- Emma Davis
    AND a.appointment_date = '2024-12-18'
    AND a.status IN ('pending', 'confirmed')
ORDER BY a.start_time;

-- Query 5: Revenue analysis by service category for November-December 2024
-- Shows performance of different service categories over 2-month period
SELECT 
    s.category,
    s.service_name,
    COUNT(a.appointment_id) AS bookings_count,
    COUNT(CASE WHEN a.status = 'completed' THEN 1 END) AS completed_count,
    SUM(CASE WHEN a.status = 'completed' THEN a.total_price ELSE 0 END) AS total_revenue,
    AVG(CASE WHEN a.status = 'completed' THEN a.total_price ELSE NULL END) AS avg_price,
    ROUND(
        (COUNT(CASE WHEN a.status = 'completed' THEN 1 END) * 100.0 / 
         NULLIF(COUNT(a.appointment_id), 0)), 2
    ) AS completion_rate_percent,
    DATE_FORMAT(a.appointment_date, '%Y-%m') AS month_year
FROM services s
LEFT JOIN appointments a ON s.service_id = a.service_id 
    AND a.appointment_date BETWEEN '2024-11-01' AND '2024-12-31'
WHERE s.is_active = TRUE
GROUP BY s.category, s.service_name, DATE_FORMAT(a.appointment_date, '%Y-%m')
HAVING bookings_count > 0
ORDER BY month_year DESC, total_revenue DESC;

-- Query 6: Find all available slots for Hair Color service (service_id = 2) on December 19, 2024
SELECT DISTINCT 
    s.staff_id,
    CONCAT(u.first_name, ' ', u.last_name) AS staff_name,
    sa.start_time,
    sa.end_time,
    serv.service_name,
    serv.duration_minutes,
    serv.price,
    TIME(sa.end_time) AS latest_start_for_service
FROM staff s
JOIN users u ON s.user_id = u.user_id
JOIN staff_availability sa ON s.staff_id = sa.staff_id
JOIN services serv ON serv.service_id = 2  -- Hair Color (120 minutes)
WHERE s.is_active = TRUE
    AND sa.date = '2024-12-19'
    AND sa.is_available = TRUE
    AND TIMEDIFF(sa.end_time, sa.start_time) >= SEC_TO_TIME(serv.duration_minutes * 60)
ORDER BY staff_name, sa.start_time;

-- Query 7: Customer loyalty analysis - customers with multiple bookings
SELECT 
    CONCAT(u.first_name, ' ', u.last_name) AS customer_name,
    u.email,
    COUNT(a.appointment_id) AS total_bookings,
    MIN(a.appointment_date) AS first_visit,
    MAX(a.appointment_date) AS last_visit,
    SUM(CASE WHEN a.status = 'completed' THEN a.total_price ELSE 0 END) AS lifetime_value,
    ROUND(AVG(CASE WHEN a.status = 'completed' THEN a.total_price ELSE NULL END), 2) AS avg_spend_per_visit
FROM users u
JOIN appointments a ON u.user_id = a.customer_id
GROUP BY u.user_id, u.first_name, u.last_name, u.email
HAVING total_bookings > 1
ORDER BY lifetime_value DESC, total_bookings DESC;

-- Query 8: Staff utilization - compare available hours vs booked hours for December 2024
SELECT 
    st.staff_id,
    CONCAT(u.first_name, ' ', u.last_name) AS staff_name,
    COUNT(DISTINCT sa.date) AS days_available,
    SUM(TIME_TO_SEC(TIMEDIFF(sa.end_time, sa.start_time)) / 3600) AS total_available_hours,
    COUNT(a.appointment_id) AS appointments_booked,
    SUM(CASE WHEN a.status IN ('completed', 'confirmed', 'pending') 
        THEN TIME_TO_SEC(TIMEDIFF(a.end_time, a.start_time)) / 3600 
        ELSE 0 END) AS hours_booked,
    ROUND(
        (SUM(CASE WHEN a.status IN ('completed', 'confirmed', 'pending') 
              THEN TIME_TO_SEC(TIMEDIFF(a.end_time, a.start_time)) / 3600 
              ELSE 0 END) * 100.0 / 
         NULLIF(SUM(TIME_TO_SEC(TIMEDIFF(sa.end_time, sa.start_time)) / 3600), 0)), 2
    ) AS utilization_rate_percent
FROM staff st
JOIN users u ON st.user_id = u.user_id
LEFT JOIN staff_availability sa ON st.staff_id = sa.staff_id 
    AND sa.date BETWEEN '2024-12-01' AND '2024-12-31'
    AND sa.is_available = TRUE
LEFT JOIN appointments a ON st.staff_id = a.staff_id 
    AND a.appointment_date BETWEEN '2024-12-01' AND '2024-12-31'
WHERE st.is_active = TRUE
GROUP BY st.staff_id, u.first_name, u.last_name
ORDER BY utilization_rate_percent DESC;

-- EXECUTABLE FUNCTION AND PROCEDURE CALLS

-- Check Emma's (staff_id = 2) available hours on December 18, 2024
SELECT get_staff_available_hours(2, '2024-12-18') as emma_available_hours;

-- Check if 2:00 PM slot is available for Emma for a 60-minute service on December 19, 2024
SELECT is_time_slot_available(2, '2024-12-19', '14:00:00', 60) as slot_2pm_available;

-- Check if 10:00 AM slot is available for Mike (staff_id = 3) for Hair Color (120 minutes) on December 23, 2024
SELECT is_time_slot_available(3, '2024-12-23', '10:00:00', 120) as mike_10am_available_for_color;

-- Book an appointment for Leo Lewis (customer_id = 16) with Emma (staff_id = 2) for Haircut (service_id = 1)
CALL book_appointment(
    16,                   -- Leo Lewis (customer_id)
    2,                    -- Emma Davis (staff_id)  
    1,                    -- Haircut & Style (service_id)
    '2024-12-26',         -- appointment_date
    '11:00:00',           -- start_time
    'New customer - first haircut',  -- notes
    @appointment_id,      -- OUT parameter
    @result_message       -- OUT parameter
);
SELECT @appointment_id as new_appointment_id, @result_message as booking_result;

-- Generate availability for Emma (staff_id = 2) for first week of January 2025
CALL generate_staff_availability(
    2,                    -- Emma Davis (staff_id)
    '2025-01-06',         -- start_date (Monday)
    '2025-01-10',         -- end_date (Friday)
    '09:00:00',           -- daily_start_time
    '17:00:00',           -- daily_end_time
    @availability_result  -- OUT parameter
);
SELECT @availability_result as availability_generation_result;

-- TRIGGER DEMONSTRATION QUERIES

-- Insert a new appointment to see the trigger calculate end_time automatically
INSERT INTO appointments (customer_id, staff_id, service_id, appointment_date, start_time, status, notes)
VALUES (14, 3, 4, '2024-12-30', '14:00:00', 'pending', 'Test appointment to demonstrate trigger');

-- Check the automatically calculated end_time
SELECT 
    appointment_id,
    start_time,
    end_time,
    total_price,
    CONCAT('Duration: ', TIME_TO_SEC(TIMEDIFF(end_time, start_time))/60, ' minutes') as calculated_duration
FROM appointments 
WHERE notes = 'Test appointment to demonstrate trigger';

-- Update appointment status to see audit trigger
UPDATE appointments 
SET status = 'confirmed' 
WHERE notes = 'Test appointment to demonstrate trigger';