from flask import Flask
from flask_cors import CORS
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

def create_app(config_name='default'):
    """Application factory pattern for Flask app creation"""
    app = Flask(__name__)
    
    # Configure CORS
    CORS(app, resources={r"/api/*": {"origins": "*"}})
    
    # Load configuration
    from app.config.config import config
    app.config.from_object(config[config_name])
    
    # Register blueprints
    from app.api.sfm import sfm_bp
    from app.api.fusion import fusion_bp
    from app.api.health import health_bp
    from app.api.upload import upload_bp
    from app.api.prosthetic import prosthetic_bp
    
    app.register_blueprint(sfm_bp, url_prefix='/api/sfm')
    app.register_blueprint(fusion_bp, url_prefix='/api/fusion')
    app.register_blueprint(health_bp, url_prefix='/api/health')
    app.register_blueprint(upload_bp, url_prefix='/api/upload')
    app.register_blueprint(prosthetic_bp, url_prefix='/api/prosthetic')
    
    # Initialize extensions
    from app.core.extensions import init_extensions
    init_extensions(app)
    
    return app 