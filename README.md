**BeautyBooking - Salon Appointment Management System**
A Flask-based web application for small beauty salons to manage appointments, services, and staff schedules.

**Features** 

Customer Portal: Browse services, book appointments, view history
Staff Dashboard: View schedules, manage appointments
Admin Panel: Staff performance analytics, business insights
Real-time Availability: Dynamic slot checking with no double-bookings
Role-based Access: Customer, Staff, and Admin roles  

**Database Design**
**E/R Model** 

Users: Customer and staff authentication
Staff: Extends users for salon employees
Services: Treatment catalog with pricing
Appointments: Core booking entity
Staff_Availability: Staff scheduling
Business_Hours: Salon operating hours 

**Key SQL Features** 

Complex multi-table queries with JOINs
Aggregation and grouping for analytics
Stored procedures for booking logic
Triggers for automatic calculations
Functions for availability checking  

**Tech Stack** 

Backend: Flask, PyMySQL, SQLAlchemy Core (no ORM)
Frontend: Jinja2, Bootstrap 5, Vanilla JavaScript
Database: MySQL 8.0+
Authentication: Flask-Login with bcrypt  

**Setup Instructions**

1. Prerequisites  - Python 3.9+, MySQL 8.0+, Windows 11 (tested environment)
2. Create database - Run db_scripts/beauty_salon_booking_schema.sql
3. Application Setup:
Clone/create project directory
Run setup script - setup_project.bat
Configure environment
Start application - Run python start_app.py
Access Application - URL: http://localhost:5000