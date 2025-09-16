import os
import sys
from pathlib import Path

def check_requirements():
    """Check if all required packages are installed"""
    required_packages = {
        'flask': 'flask',
        'pymysql': 'pymysql',
        'sqlalchemy': 'sqlalchemy',
        'flask_login': 'flask_login',
        'flask_wtf': 'flask_wtf',
        'bcrypt': 'bcrypt',
        'python-dotenv': 'dotenv',  # 👈 map python-dotenv to dotenv
        'cryptography': 'cryptography'
    }
    
    missing_packages = []
    
    for package, module in required_packages.items():
        try:
            __import__(module)
        except ImportError:
            missing_packages.append(package)
    
    if missing_packages:
        print(" Missing required packages:")
        for package in missing_packages:
            print(f"   - {package}")
        print("\nInstall missing packages with:")
        print(f"pip install {' '.join(missing_packages)}")
        return False
    
    print(" All required packages are installed")
    return True

def check_env_file():
    """Check if .env file exists and has required variables"""
    env_path = Path('.env')
    if not env_path.exists():
        print(" .env file not found")
        print("Create .env file with your database configuration:")
        print("""
DB_HOST=localhost
DB_PORT=3306
DB_NAME=beauty_salon_booking
DB_USER=root
DB_PASSWORD=your_mysql_password
SECRET_KEY=your-secret-key-here
FLASK_ENV=development
FLASK_DEBUG=True
        """)
        return False
    
    print(" .env file found")
    return True

def test_database_connection():
    """Test database connection"""
    try:
        from dotenv import load_dotenv
        import pymysql
        
        load_dotenv()
        
        connection = pymysql.connect(
            host=os.getenv('DB_HOST', 'localhost'),
            port=int(os.getenv('DB_PORT', 3306)),
            user=os.getenv('DB_USER', 'root'),
            password=os.getenv('DB_PASSWORD', ''),
            database=os.getenv('DB_NAME', 'beauty_salon_booking'),
            charset='utf8mb4'
        )
        
        cursor = connection.cursor()
        cursor.execute("SELECT COUNT(*) FROM users")
        user_count = cursor.fetchone()[0]
        
        cursor.execute("SELECT COUNT(*) FROM services")
        service_count = cursor.fetchone()[0]
        
        cursor.close()
        connection.close()
        
        print(f" Database connection successful")
        print(f"   - Users: {user_count}")
        print(f"   - Services: {service_count}")
        
        return True
        
    except Exception as e:
        print(f" Database connection failed: {e}")
        print("Make sure:")
        print("1. MySQL is running")
        print("2. Database 'beauty_salon_booking' exists")
        print("3. Database credentials in .env are correct")
        print("4. Sample data has been inserted")
        return False

def setup_demo_passwords():
    """Set up demo user passwords"""
    try:
        import create_demo_users
        create_demo_users.update_demo_passwords()
        create_demo_users.connection.close()
        print(" Demo passwords configured")
        return True
    except Exception as e:
        print(f" Failed to set up demo passwords: {e}")
        return False

def start_application():
    """Start the Flask application"""
    print("\n Starting BeautyBooking application...")
    print("=" * 50)
    
    # Run all checks
    checks = [
        check_requirements,
        check_env_file, 
        test_database_connection,
        setup_demo_passwords
    ]
    
    for check in checks:
        if not check():
            print("\n Startup checks failed. Please fix the issues above.")
            return False
    
    print("\n All checks passed!")
    print("\nDemo Accounts:")
    print("- Customer: alice.smith@email.com (password: password123)")
    print("- Staff: emma.stylist@beautysalon.com (password: password123)")
    print("- Admin: sarah.manager@beautysalon.com (password: password123)")
    
    print("\n Starting Flask development server...")
    print("Access your application at: http://localhost:5000")
    print("Press Ctrl+C to stop the server")
    print("=" * 50)
    
    # Start the Flask app
    from app import create_app
    app = create_app()
    app.run(host='0.0.0.0', port=5000, debug=True)

if __name__ == "__main__":
    start_application()