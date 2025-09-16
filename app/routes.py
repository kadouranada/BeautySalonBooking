from flask import Blueprint, render_template, request, redirect, url_for, flash, jsonify
from flask_login import login_user, logout_user, login_required, current_user
from app.models import User, AppointmentService, ServiceModel
from app.database import init_database
from datetime import datetime, date, timedelta, time
import json

# Create blueprints
main_bp = Blueprint('main', __name__)
auth_bp = Blueprint('auth', __name__)
admin_bp = Blueprint('admin', __name__)

# Initialize database when blueprint is registered
# @main_bp.before_app_request
# def initialize_database():
#     from flask import current_app
#     init_database(current_app)

# ===== MAIN ROUTES =====
@main_bp.route('/')
def index():
    """Home page showing services"""
    services_by_category = ServiceModel.get_by_category()
    return render_template('index.html', services_by_category=services_by_category)

@main_bp.route('/services')
def services():
    """Services page"""
    services_by_category = ServiceModel.get_by_category()
    return render_template('services.html', services_by_category=services_by_category)

@main_bp.route('/book/<int:service_id>')
@login_required
def book_appointment(service_id):
    """Booking page for a specific service"""
    service = ServiceModel.get_by_id(service_id)
    if not service:
        flash('Service not found.', 'error')
        return redirect(url_for('main.services'))
    
    return render_template('book_appointment.html', service=service)

@main_bp.route('/api/available-slots')
@login_required
def get_available_slots():
    """API endpoint to get available slots"""
    service_id = request.args.get('service_id', type=int)
    appointment_date = request.args.get('date')
    
    if not service_id or not appointment_date:
        return jsonify({'error': 'Missing required parameters'}), 400
    
    try:
        # Validate date format
        datetime.strptime(appointment_date, '%Y-%m-%d')
        
        slots = AppointmentService.get_available_slots(service_id, appointment_date)
        
        # 🔧 Serialize datetime, time, timedelta
        def serialize(obj):
            if isinstance(obj, (datetime, time)):
                return obj.strftime("%H:%M:%S")
            elif isinstance(obj, timedelta):
                return int(obj.total_seconds() // 60)  # minutes
            return obj

        clean_slots = [
            {k: serialize(v) for k, v in slot.items()} if isinstance(slot, dict) else serialize(slot)
            for slot in slots
        ]

        return jsonify({'slots': clean_slots})
    except ValueError:
        return jsonify({'error': 'Invalid date format'}), 400
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@main_bp.route('/api/book', methods=['POST'])
@login_required
def book_service():
    data = request.get_json()

    try:
        service_id = int(data.get('service_id'))
        staff_id = int(data.get('staff_id'))
        appointment_date = data.get('date')
        start_time_minutes = int(data.get('start_time'))  # minutes from midnight
        notes = data.get('notes', '')

        # Get service info
        service = ServiceModel.get_by_id(service_id)
        if not service:
            return jsonify({'success': False, 'error': 'Service not found'}), 404

        # Service is a dict
        duration_minutes = service['duration_minutes']
        total_price = service['price']

        # Convert start_time from minutes to HH:MM
        hours = start_time_minutes // 60
        minutes = start_time_minutes % 60
        start_time_str = f"{hours:02d}:{minutes:02d}"

        # Calculate end time
        end_dt = datetime.strptime(start_time_str, "%H:%M") + timedelta(minutes=duration_minutes)
        end_time_str = end_dt.strftime("%H:%M")

        # Create appointment via AppointmentService helper
        AppointmentService.create_appointment(
            customer_id=current_user.id,
            staff_id=staff_id,
            service_id=service_id,
            appointment_date=appointment_date,
            start_time=start_time_str,
            end_time=end_time_str,
            total_price=total_price,
            notes=notes
        )

        return jsonify({'success': True})

    except Exception as e:
        return jsonify({'success': False, 'error': str(e)})

@main_bp.route('/my-appointments')
@login_required
def my_appointments():
    """User's appointment history and upcoming appointments"""
    history = AppointmentService.get_customer_history(current_user.id)
    
    # Get upcoming appointments
    query = """
        SELECT 
            a.appointment_id, a.appointment_date, a.start_time, a.end_time, 
            a.status, a.total_price, a.notes,
            s.service_name, s.duration_minutes,
            CONCAT(su.first_name, ' ', su.last_name) as staff_name
        FROM appointments a
        JOIN services s ON a.service_id = s.service_id
        JOIN staff st ON a.staff_id = st.staff_id
        JOIN users su ON st.user_id = su.user_id
        WHERE a.customer_id = :customer_id 
            AND a.appointment_date >= CURDATE()
            AND a.status IN ('pending', 'confirmed')
        ORDER BY a.appointment_date, a.start_time
    """
    
    from app.database import get_db
    upcoming = get_db().execute_query(query, {'customer_id': current_user.id})
    
    return render_template('my_appointments.html', history=history, upcoming=upcoming)

# ===== AUTH ROUTES =====
@auth_bp.route('/login', methods=['GET', 'POST'])
def login():
    """User login"""
    if request.method == 'POST':
        email = request.form.get('email')
        password = request.form.get('password')
        
        if not email or not password:
            flash('Please provide both email and password.', 'error')
            return render_template('auth/login.html')
        
        user = User.authenticate(email, password)
        if user:
            login_user(user)
            next_page = request.args.get('next')
            flash(f'Welcome back, {user.first_name}!', 'success')
            return redirect(next_page) if next_page else redirect(url_for('main.index'))
        else:
            flash('Invalid email or password.', 'error')
    
    return render_template('auth/login.html')

@auth_bp.route('/logout')
@login_required
def logout():
    """User logout"""
    logout_user()
    flash('You have been logged out successfully.', 'info')
    return redirect(url_for('main.index'))

# ===== ADMIN ROUTES =====
@admin_bp.route('/')
@login_required
def dashboard():
    """Admin dashboard"""
    if not current_user.is_staff():
        flash('Access denied. Staff only.', 'error')
        return redirect(url_for('main.index'))
    
    # Get staff performance for current month
    today = date.today()
    start_of_month = today.replace(day=1)
    
    performance = AppointmentService.get_staff_performance(start_of_month, today)
    
    return render_template('admin/dashboard.html', performance=performance)

@admin_bp.route('/schedule')
@login_required
def schedule():
    """Staff schedule view"""
    if not current_user.is_staff():
        flash('Access denied. Staff only.', 'error')
        return redirect(url_for('main.index'))
    
    staff_info = current_user.get_staff_info()
    today = date.today()
    
    schedule_data = AppointmentService.get_daily_schedule(staff_info['staff_id'], today)
    
    return render_template('admin/schedule.html', schedule=schedule_data, date=today)