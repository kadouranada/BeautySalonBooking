from app.database import get_db
from sqlalchemy import text
from flask_login import UserMixin
import bcrypt
from datetime import datetime, date

class User(UserMixin):
    def __init__(self, user_id, email, first_name, last_name, phone=None, is_active=True):
        self.id = user_id
        self.email = email
        self.first_name = first_name
        self.last_name = last_name
        self.phone = phone
        self._is_active = is_active

    @property
    def is_active(self):
        return self._is_active
    
    @property
    def full_name(self):
        return f"{self.first_name} {self.last_name}"
    
    def is_staff(self):
        """Check if user is a staff member"""
        query = "SELECT staff_id FROM staff WHERE user_id = :user_id AND is_active = TRUE"
        result = get_db().execute_single(query, {'user_id': self.id})
        return result is not None
    
    def get_staff_info(self):
        """Get staff information if user is staff"""
        query = """
            SELECT s.staff_id, s.role, s.hire_date 
            FROM staff s 
            WHERE s.user_id = :user_id AND s.is_active = TRUE
        """
        return get_db().execute_single(query, {'user_id': self.id})
    
    @staticmethod
    def get_by_id(user_id):
        """Get user by ID"""
        query = """
            SELECT user_id, email, first_name, last_name, phone, is_active 
            FROM users 
            WHERE user_id = :user_id AND is_active = TRUE
        """
        result = get_db().execute_single(query, {'user_id': user_id})
        if result:
            return User(**result)
        return None
    
    @staticmethod
    def get_by_email(email):
        """Get user by email"""
        query = """
            SELECT user_id, email, first_name, last_name, phone, is_active 
            FROM users 
            WHERE email = :email AND is_active = TRUE
        """
        result = get_db().execute_single(query, {'email': email})
        if result:
            return User(**result)
        return None
    
    @staticmethod
    def authenticate(email, password):
        """Authenticate user with email and password"""
        query = """
            SELECT user_id, email, password_hash, first_name, last_name, phone, is_active 
            FROM users 
            WHERE email = :email AND is_active = TRUE
        """
        result = get_db().execute_single(query, {'email': email})
        
        if result and bcrypt.checkpw(password.encode('utf-8'), result['password_hash'].encode('utf-8')):
            return User(
                user_id=result['user_id'],
                email=result['email'],
                first_name=result['first_name'],
                last_name=result['last_name'],
                phone=result['phone'],
                is_active=result['is_active']
            )
        return None

class AppointmentService:
    """Service class for appointment-related database operations"""
    
    @staticmethod
    def get_available_slots(service_id, appointment_date):
        """Get available appointment slots for a service on a specific date"""
        query = text("""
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
            JOIN services serv ON serv.service_id = :service_id
            LEFT JOIN appointments a ON (
                s.staff_id = a.staff_id 
                AND a.appointment_date = :target_date
                AND a.status IN ('confirmed', 'pending')
                AND (
                    (TIME(sa.start_time) < TIME(a.end_time) AND TIME(sa.end_time) > TIME(a.start_time))
                )
            )
            WHERE s.is_active = TRUE
                AND sa.date = :target_date
                AND sa.is_available = TRUE
                AND a.appointment_id IS NULL
                AND TIMEDIFF(sa.end_time, sa.start_time) >= SEC_TO_TIME(serv.duration_minutes * 60)
            ORDER BY sa.start_time, staff_name
        """)
        
        return get_db().execute_query(query, {
            'service_id': service_id,
            'target_date': appointment_date
        })
    @staticmethod
    @staticmethod
    def create_appointment(customer_id, staff_id, service_id, appointment_date, start_time, end_time, total_price, notes=None):
        """Create a new appointment"""
        db = get_db()
        query = text("""
            INSERT INTO appointments 
                (customer_id, staff_id, service_id, appointment_date, start_time, end_time, status, total_price, notes, created_at)
            VALUES 
                (:customer_id, :staff_id, :service_id, :appointment_date, :start_time, :end_time, 'pending', :total_price, :notes, NOW())
        """)
        params = {
            "customer_id": customer_id,
            "staff_id": staff_id,
            "service_id": service_id,
            "appointment_date": appointment_date,
            "start_time": start_time,
            "end_time": end_time,
            "total_price": total_price,
            "notes": notes
        }
        db.execute_non_query(query, params)  # commit handled internally
        return True

    # def create_appointment(customer_id, staff_id, service_id, appointment_date, start_time, end_time, total_price, notes=None):
    #     """Create a new appointment"""
    #     db = get_db()
    #     query = text("""
    #         INSERT INTO appointments 
    #             (customer_id, staff_id, service_id, appointment_date, start_time, end_time, status, total_price, notes, created_at)
    #         VALUES 
    #             (:customer_id, :staff_id, :service_id, :appointment_date, :start_time, :end_time, 'pending', :total_price, :notes, NOW())
    #     """)
    #     params = {
    #         "customer_id": customer_id,
    #         "staff_id": staff_id,
    #         "service_id": service_id,
    #         "appointment_date": appointment_date,
    #         "start_time": start_time,
    #         "end_time": end_time,
    #         "total_price": total_price,
    #         "notes": notes
    #     }
    #     db.execute_non_query(query, params)   # requires non-query helper
    #     db.commit()
    #     return True
    
    @staticmethod
    def get_customer_history(customer_id):
        """Get appointment history for a customer"""
        query = text("""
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
            WHERE u.user_id = :customer_id
            GROUP BY u.user_id, u.first_name, u.last_name, u.email
            HAVING total_appointments > 0
        """)
        
        return get_db().execute_single(query, {'customer_id': customer_id})
    
    @staticmethod
    def get_staff_performance(start_date, end_date):
        """Get staff performance analysis"""
        query = text("""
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
                AND a.appointment_date BETWEEN :start_date AND :end_date
            LEFT JOIN services s ON a.service_id = s.service_id
            WHERE st.is_active = TRUE
            GROUP BY st.staff_id, u.first_name, u.last_name, st.role
            ORDER BY revenue_generated DESC
        """)
        
        return get_db().execute_query(query, {
            'start_date': start_date,
            'end_date': end_date
        })
    
    @staticmethod
    def get_daily_schedule(staff_id, appointment_date):
        """Get daily schedule for a staff member"""
        query = text("""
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
            WHERE a.staff_id = :staff_id
                AND a.appointment_date = :target_date
                AND a.status IN ('pending', 'confirmed')
            ORDER BY a.start_time
        """)
        
        return get_db().execute_query(query, {
            'staff_id': staff_id,
            'target_date': appointment_date
        })

class ServiceModel:
    """Service model for managing salon services"""
    
    @staticmethod
    def get_all_active():
        """Get all active services"""
        query = """
            SELECT service_id, service_name, description, duration_minutes, price, category
            FROM services 
            WHERE is_active = TRUE 
            ORDER BY category, service_name
        """
        return get_db().execute_query(query)
    
    @staticmethod
    def get_by_id(service_id):
        """Get service by ID"""
        query = """
            SELECT service_id, service_name, description, duration_minutes, price, category
            FROM services 
            WHERE service_id = :service_id AND is_active = TRUE
        """
        return get_db().execute_single(query, {'service_id': service_id})
    
    @staticmethod
    def get_by_category():
        """Get services grouped by category"""
        services = ServiceModel.get_all_active()
        categories = {}
        for service in services:
            category = service['category']
            if category not in categories:
                categories[category] = []
            categories[category].append(service)
        return categories