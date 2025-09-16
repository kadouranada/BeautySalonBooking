import pymysql
from sqlalchemy import create_engine, text
from sqlalchemy.pool import QueuePool
from contextlib import contextmanager
from flask import current_app, g
import logging

class DatabaseManager:
    def __init__(self, config):
        # Create connection string for MySQL
        connection_string = (
            f"mysql+pymysql://{config['user']}:{config['password']}"
            f"@{config['host']}:{config['port']}/{config['database']}"
            f"?charset={config['charset']}"
        )
        
        self.engine = create_engine(
            connection_string,
            poolclass=QueuePool,
            pool_size=10,
            max_overflow=20,
            pool_pre_ping=True,  # Verify connections before use
            echo=current_app.debug if current_app else False
        )
    
    @contextmanager
    def get_connection(self):
        """Get a database connection with automatic cleanup"""
        conn = self.engine.connect()
        try:
            yield conn
        except Exception as e:
            logging.error(f"Database error: {e}")
            raise
        finally:
            conn.close()
    
    @contextmanager
    def get_transaction(self):
        """Get a database connection with transaction management"""
        conn = self.engine.connect()
        trans = conn.begin()
        try:
            yield conn
            trans.commit()
        except Exception as e:
            trans.rollback()
            logging.error(f"Transaction error: {e}")
            raise
        finally:
            conn.close()
    
    def execute_query(self, query, params=None):
        """Execute a SELECT query and return results"""
        with self.get_connection() as conn:
            if isinstance(query, str):
                query = text(query)
            result = conn.execute(query, params or {})
            return [dict(row._mapping) for row in result]
        
    def execute_non_query(self, query, params=None):
        with self.engine.begin() as conn:   # auto commit/rollback
            conn.execute(query, params or {})
    
    def execute_single(self, query, params=None):
        """Execute a query and return single result"""
        results = self.execute_query(query, params)
        return results[0] if results else None
    
    def execute_update(self, query, params=None):
        """Execute an INSERT, UPDATE, or DELETE query"""
        with self.get_transaction() as conn:
            if isinstance(query, str):
                query = text(query)
            result = conn.execute(query, params or {})
            return result.rowcount

# Global database manager instance
db_manager = None

def init_database(app):
    """Initialize database manager with app config"""
    global db_manager
    db_manager = DatabaseManager(app.config['DB_CONFIG'])
    return db_manager

def get_db():
    """Get database manager instance"""
    if db_manager is None:
        raise RuntimeError("Database not initialized. Call init_database() first.")
    return db_manager