import logging
import os
from logging.handlers import RotatingFileHandler

def init_extensions(app):
    """Initialize Flask extensions"""
    # Set up logging
    setup_logging(app)
    
    # Ensure upload directory exists
    os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)
    
    # Ensure logs directory exists
    os.makedirs(os.path.dirname(app.config['LOG_FILE']), exist_ok=True)

def setup_logging(app):
    """Configure logging for the application"""
    if not app.debug and not app.testing:
        # File handler for production
        file_handler = RotatingFileHandler(
            app.config['LOG_FILE'], 
            maxBytes=10240000, 
            backupCount=10
        )
        file_handler.setFormatter(logging.Formatter(
            '%(asctime)s %(levelname)s: %(message)s [in %(pathname)s:%(lineno)d]'
        ))
        file_handler.setLevel(logging.INFO)
        app.logger.addHandler(file_handler)
        
        app.logger.setLevel(logging.INFO)
        app.logger.info('Prosthetic Backend startup') 