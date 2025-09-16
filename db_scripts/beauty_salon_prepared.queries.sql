USE beauty_salon_booking;

-- CORE FUNCTIONALITY QUERIES

-- Query 1: Get available appointment slots for a specific date and service
-- This is a complex multirelation query using JOINs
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
JOIN services serv ON serv.service_id = ?  -- Parameter: service_id
LEFT JOIN appointments a ON (
    s.staff_id = a.staff_id 
    AND a.appointment_date = ? -- Parameter: target_date
    AND a.status IN ('confirmed', 'pending')
    AND (
        (TIME(sa.start_time) < TIME(a.end_time) AND TIME(sa.end_time) > TIME(a.start_time))
    )
)
WHERE s.is_active = TRUE
    AND sa.date = ? -- Parameter: target_date
    AND sa.is_available = TRUE
    AND a.appointment_id IS NULL  -- No conflicting appointments
    AND TIMEDIFF(sa.end_time, sa.start_time) >= SEC_TO_TIME(serv.duration_minutes * 60)
ORDER BY sa.start_time, staff_name;

-- Query 2: Customer appointment history with service details and revenue analysis
-- Uses aggregation, grouping, and multiple JOINs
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
WHERE u.user_id = ? -- Parameter: customer_id
GROUP BY u.user_id, u.first_name, u.last_name, u.email
HAVING total_appointments > 0;

-- Query 3: Staff performance and schedule analysis
-- Complex aggregation with multiple dimensions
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
    AND a.appointment_date BETWEEN ? AND ? -- Parameters: start_date, end_date
LEFT JOIN services s ON a.service_id = s.service_id
WHERE st.is_active = TRUE
GROUP BY st.staff_id, u.first_name, u.last_name, st.role
ORDER BY revenue_generated DESC;

-- Query 4: Daily schedule view for staff with customer information
-- Multirelation query for daily operations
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
WHERE a.staff_id = ? -- Parameter: staff_id
    AND a.appointment_date = ? -- Parameter: target_date
    AND a.status IN ('pending', 'confirmed')
ORDER BY a.start_time;

-- Query 5: Revenue analysis by service category and time period
-- Advanced aggregation with date grouping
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
    AND a.appointment_date BETWEEN ? AND ? -- Parameters: start_date, end_date
WHERE s.is_active = TRUE
GROUP BY s.category, s.service_name, DATE_FORMAT(a.appointment_date, '%Y-%m')
HAVING bookings_count > 0
ORDER BY month_year DESC, total_revenue DESC;

-- STORED FUNCTIONS

-- Function 1: Calculate total available hours for a staff member on a given date
DELIMITER //
CREATE FUNCTION get_staff_available_hours(p_staff_id INT, p_date DATE)
RETURNS DECIMAL(5,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE total_hours DECIMAL(5,2) DEFAULT 0;
    
    SELECT COALESCE(
        SUM(
            TIME_TO_SEC(TIMEDIFF(sa.end_time, sa.start_time)) / 3600
        ), 0
    ) INTO total_hours
    FROM staff_availability sa
    WHERE sa.staff_id = p_staff_id 
        AND sa.date = p_date 
        AND sa.is_available = TRUE;
    
    RETURN total_hours;
END //
DELIMITER ;

-- Function 2: Check if a time slot is available for booking
DELIMITER //
CREATE FUNCTION is_time_slot_available(
    p_staff_id INT, 
    p_date DATE, 
    p_start_time TIME, 
    p_duration_minutes INT
)
RETURNS BOOLEAN
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE slot_count INT DEFAULT 0;
    DECLARE end_time TIME;
    
    SET end_time = ADDTIME(p_start_time, SEC_TO_TIME(p_duration_minutes * 60));
    
    -- Check for conflicting appointments
    SELECT COUNT(*) INTO slot_count
    FROM appointments a
    WHERE a.staff_id = p_staff_id
        AND a.appointment_date = p_date
        AND a.status IN ('confirmed', 'pending')
        AND (
            (p_start_time < a.end_time AND end_time > a.start_time)
        );
    
    -- Check if staff is available during this time
    IF slot_count = 0 THEN
        SELECT COUNT(*) INTO slot_count
        FROM staff_availability sa
        WHERE sa.staff_id = p_staff_id
            AND sa.date = p_date
            AND sa.is_available = TRUE
            AND p_start_time >= sa.start_time
            AND end_time <= sa.end_time;
            
        RETURN slot_count > 0;
    END IF;
    
    RETURN FALSE;
END //
DELIMITER ;

-- STORED PROCEDURES

-- Procedure 1: Book an appointment with validation
DELIMITER //
CREATE PROCEDURE book_appointment(
    IN p_customer_id INT,
    IN p_staff_id INT,
    IN p_service_id INT,
    IN p_appointment_date DATE,
    IN p_start_time TIME,
    IN p_notes TEXT,
    OUT p_appointment_id INT,
    OUT p_result_message VARCHAR(255)
)
BEGIN
    DECLARE v_duration INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_end_time TIME;
    DECLARE v_available BOOLEAN DEFAULT FALSE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_appointment_id = 0;
        SET p_result_message = 'Error occurred while booking appointment';
    END;
    
    START TRANSACTION;
    
    -- Get service details
    SELECT duration_minutes, price INTO v_duration, v_price
    FROM services 
    WHERE service_id = p_service_id AND is_active = TRUE;
    
    IF v_duration IS NULL THEN
        SET p_appointment_id = 0;
        SET p_result_message = 'Service not found or inactive';
        ROLLBACK;
    ELSE
        SET v_end_time = ADDTIME(p_start_time, SEC_TO_TIME(v_duration * 60));
        
        -- Check availability using our function
        SET v_available = is_time_slot_available(p_staff_id, p_appointment_date, p_start_time, v_duration);
        
        IF v_available THEN
            INSERT INTO appointments (
                customer_id, staff_id, service_id, appointment_date, 
                start_time, end_time, total_price, notes, status
            ) VALUES (
                p_customer_id, p_staff_id, p_service_id, p_appointment_date,
                p_start_time, v_end_time, v_price, p_notes, 'pending'
            );
            
            SET p_appointment_id = LAST_INSERT_ID();
            SET p_result_message = 'Appointment booked successfully';
            COMMIT;
        ELSE
            SET p_appointment_id = 0;
            SET p_result_message = 'Time slot not available';
            ROLLBACK;
        END IF;
    END IF;
END //
DELIMITER ;

-- Procedure 2: Generate staff availability for a date range
DELIMITER //
CREATE PROCEDURE generate_staff_availability(
    IN p_staff_id INT,
    IN p_start_date DATE,
    IN p_end_date DATE,
    IN p_daily_start_time TIME,
    IN p_daily_end_time TIME,
    OUT p_result_message VARCHAR(255)
)
BEGIN
    DECLARE v_current_date DATE;
    DECLARE v_day_of_week TINYINT;
    DECLARE v_business_open TIME;
    DECLARE v_business_close TIME;
    DECLARE v_is_closed BOOLEAN;
    DECLARE done INT DEFAULT FALSE;
    
    SET v_current_date = p_start_date;
    
    WHILE v_current_date <= p_end_date DO
        SET v_day_of_week = DAYOFWEEK(v_current_date) - 1; -- Convert to 0-6 format
        
        -- Get business hours for this day
        SELECT open_time, close_time, is_closed 
        INTO v_business_open, v_business_close, v_is_closed
        FROM business_hours 
        WHERE day_of_week = v_day_of_week;
        
        -- Only create availability if business is open
        IF NOT v_is_closed AND v_business_open IS NOT NULL THEN
            INSERT INTO staff_availability (
                staff_id, date, start_time, end_time, is_available
            ) VALUES (
                p_staff_id, 
                v_current_date,
                GREATEST(p_daily_start_time, v_business_open),
                LEAST(p_daily_end_time, v_business_close),