@echo off
echo Setting up BeautyBooking Flask Application
echo ==========================================

echo Creating virtual environment...
python -m venv beauty_env

echo Activating virtual environment...
call beauty_env\Scripts\activate.bat

echo Installing required packages...
pip install Flask==2.3.3
pip install PyMySQL==1.1.0  
pip install SQLAlchemy==2.0.23
pip install Flask-Login==0.6.3
pip install Flask-WTF==1.2.1
pip install bcrypt==4.0.1
pip install python-dotenv==1.0.0
pip install cryptography

echo Setup complete!
echo.
echo Next steps:
echo 1. Update your .env file with database credentials
echo 2. Make sure your MySQL database 'beauty_salon_booking' exists with sample data
echo 3. Run: python start_app.py
echo.
pause