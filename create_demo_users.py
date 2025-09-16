import bcrypt
import pymysql
import os
from dotenv import load_dotenv

load_dotenv()

# Database connection
connection = pymysql.connect(
    host=os.getenv('DB_HOST', 'localhost'),
    port=int(os.getenv('DB_PORT', 3306)),
    user=os.getenv('DB_USER', 'root'),
    password=os.getenv('DB_PASSWORD', ''),
    database=os.getenv('DB_NAME', 'beauty_salon_booking'),
    charset='utf8mb4'
)

def hash_password(password):
    """Hash a password using bcrypt"""
    return bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')

def update_demo_passwords():
    """Update demo user passwords with proper bcrypt hashes"""
    cursor = connection.cursor()
    
    # Demo password for all accounts
    demo_password = "password123"
    hashed_password = hash_password(demo_password)
    
    # Update all user passwords
    update_query = """
        UPDATE users 
        SET password_hash = %s 
        WHERE email IN (
            'sarah.manager@beautysalon.com',
            'emma.stylist@beautysalon.com', 
            'mike.stylist@beautysalon.com',
            'lisa.receptionist@beautysalon.com',
            'alice.smith@email.com',
            'bob.jones@email.com',
            'carol.white@email.com'
        )
    """
    
    cursor.execute(update_query, (hashed_password,))
    connection.commit()
    
    print(f"Updated passwords for demo accounts. Password: {demo_password}")
    print("Demo accounts:")
    print("- Customer: alice.smith@email.com")
    print("- Staff: emma.stylist@beautysalon.com") 
    print("- Admin: sarah.manager@beautysalon.com")
    
    cursor.close()

if __name__ == "__main__":
    update_demo_passwords()
    connection.close()