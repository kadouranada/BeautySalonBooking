DROP DATABASE IF EXISTS beauty_salon_booking;
CREATE DATABASE beauty_salon_booking;
USE beauty_salon_booking;

-- Users table - handles both customers and staff authentication
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- Staff table - extends users for salon employees
CREATE TABLE staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    role ENUM('admin', 'stylist', 'receptionist') DEFAULT 'stylist',
    hire_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE(user_id)
);

-- Services table - catalog of treatments offered
CREATE TABLE services (
    service_id INT PRIMARY KEY AUTO_INCREMENT,
    service_name VARCHAR(255) NOT NULL,
    description TEXT,
    duration_minutes INT NOT NULL DEFAULT 60,
    price DECIMAL(10,2) NOT NULL,
    category VARCHAR(100) DEFAULT 'General',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Business hours table - defines salon operating hours
CREATE TABLE business_hours (
    hour_id INT PRIMARY KEY AUTO_INCREMENT,
    day_of_week TINYINT NOT NULL CHECK (day_of_week BETWEEN 0 AND 6), -- 0=Sunday, 6=Saturday
    open_time TIME NOT NULL,
    close_time TIME NOT NULL,
    is_closed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(day_of_week)
);

-- Staff availability table - tracks when staff members are available
CREATE TABLE staff_availability (
    availability_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id) ON DELETE CASCADE,
    INDEX idx_staff_date (staff_id, date)
);

-- Appointments table - core booking entity
CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    staff_id INT NOT NULL,
    service_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL, -- Calculated from start_time + service duration
    status ENUM('pending', 'confirmed', 'completed', 'cancelled', 'no_show') DEFAULT 'pending',
    total_price DECIMAL(10,2) NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(service_id) ON DELETE CASCADE,
    INDEX idx_appointment_date (appointment_date),
    INDEX idx_staff_date (staff_id, appointment_date),
    INDEX idx_customer_appointments (customer_id, appointment_date)
);

-- Insert default business hours (Monday-Friday 9AM-5PM, Saturday 9AM-3PM, Sunday closed)
INSERT INTO business_hours (day_of_week, open_time, close_time, is_closed) VALUES
(0, '00:00:00', '00:00:00', TRUE),  -- Sunday closed
(1, '09:00:00', '17:00:00', FALSE), -- Monday
(2, '09:00:00', '17:00:00', FALSE), -- Tuesday
(3, '09:00:00', '17:00:00', FALSE), -- Wednesday
(4, '09:00:00', '17:00:00', FALSE), -- Thursday
(5, '09:00:00', '17:00:00', FALSE), -- Friday
(6, '09:00:00', '15:00:00', FALSE); -- Saturday

-- Insert sample services
INSERT INTO services (service_name, description, duration_minutes, price, category) VALUES
('Haircut & Style', 'Professional haircut with styling', 60, 45.00, 'Hair'),
('Hair Color', 'Full hair coloring service', 120, 85.00, 'Hair'),
('Manicure', 'Classic nail care and polish', 45, 25.00, 'Nails'),
('Pedicure', 'Foot care and nail polish', 60, 35.00, 'Nails'),
('Facial Treatment', 'Deep cleansing facial', 75, 65.00, 'Skincare'),
('Eyebrow Shaping', 'Professional eyebrow styling', 30, 20.00, 'Beauty');

-- Create indexes for performance optimization
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_services_active ON services(is_active);
CREATE INDEX idx_appointments_status ON appointments(status);
CREATE INDEX idx_staff_active ON staff(is_active);