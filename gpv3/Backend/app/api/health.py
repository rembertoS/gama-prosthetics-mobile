from flask import Blueprint, jsonify
from flask import current_app
import os

health_bp = Blueprint('health', __name__)

@health_bp.route('/', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'service': 'prosthetic-backend',
        'version': '1.0.0'
    })

@health_bp.route('/status', methods=['GET'])
def detailed_status():
    """Detailed status check including dependencies"""
    status = {
        'status': 'healthy',
        'service': 'prosthetic-backend',
        'version': '1.0.0',
        'dependencies': {}
    }
    
    # Check OpenAI API key
    openai_key = os.getenv('OPENAI_API_KEY')
    status['dependencies']['openai'] = 'available' if openai_key else 'missing'
    
    # Check upload directory
    upload_dir = current_app.config.get('UPLOAD_FOLDER', '')
    status['dependencies']['upload_directory'] = 'available' if os.path.exists(upload_dir) else 'missing'
    
    return jsonify(status) 