from flask import Blueprint, request, jsonify, current_app
from werkzeug.exceptions import BadRequest
from app.services.fusion_service import FusionService

fusion_bp = Blueprint('fusion', __name__)

@fusion_bp.route('/generate', methods=['POST'])
def generate_script():
    """
    Generate Fusion 360 Python script based on measurements
    
    Expected JSON payload:
    {
        "measurements": {
            "hand_size": float,
            "forearm_diameter": float,
            "forearm_length": float
        },
        "units": "mm" (optional, defaults to "mm")
    }
    """
    try:
        data = request.get_json()
        
        if not data:
            raise BadRequest("JSON payload is required")
        
        measurements = data.get('measurements', {})
        units = data.get('units', 'mm')
        
        if not measurements:
            raise BadRequest("measurements object is required")
        
        # Initialize Fusion service
        fusion_service = FusionService()
        
        # Validate measurements
        fusion_service.validate_measurements(measurements)
        
        # Generate script
        script = fusion_service.generate_fusion_script(measurements, units)
        
        return jsonify({
            'success': True,
            'script': script,
            'measurements': measurements,
            'units': units
        })
        
    except BadRequest as e:
        current_app.logger.warning(f"Bad request in Fusion script generation: {e}")
        return jsonify({'success': False, 'error': str(e)}), 400
        
    except Exception as e:
        current_app.logger.error(f"Error in Fusion script generation: {e}")
        return jsonify({'success': False, 'error': 'Internal server error'}), 500

@fusion_bp.route('/validate', methods=['POST'])
def validate_measurements():
    """
    Validate measurement data without generating script
    """
    try:
        data = request.get_json()
        
        if not data:
            raise BadRequest("JSON payload is required")
        
        measurements = data.get('measurements', {})
        
        if not measurements:
            raise BadRequest("measurements object is required")
        
        # Initialize Fusion service
        fusion_service = FusionService()
        
        # Validate measurements
        fusion_service.validate_measurements(measurements)
        
        return jsonify({
            'success': True,
            'valid': True,
            'measurements': measurements
        })
        
    except BadRequest as e:
        current_app.logger.warning(f"Bad request in measurement validation: {e}")
        return jsonify({'success': False, 'error': str(e)}), 400
        
    except Exception as e:
        current_app.logger.error(f"Error in measurement validation: {e}")
        return jsonify({'success': False, 'error': 'Internal server error'}), 500

@fusion_bp.route('/templates', methods=['GET'])
def get_templates():
    """
    Get available prosthetic templates and their required measurements
    """
    templates = {
        'basic_forearm': {
            'name': 'Basic Forearm Prosthetic',
            'description': 'Simple cylindrical forearm with hand attachment',
            'required_measurements': ['hand_size', 'forearm_diameter', 'forearm_length'],
            'optional_measurements': ['wrist_circumference'],
            'units': ['mm', 'cm', 'in']
        },
        'advanced_forearm': {
            'name': 'Advanced Forearm Prosthetic',
            'description': 'Complex forearm with multiple joints and attachments',
            'required_measurements': ['hand_size', 'forearm_diameter', 'forearm_length', 'elbow_diameter'],
            'optional_measurements': ['wrist_circumference', 'bicep_circumference'],
            'units': ['mm', 'cm', 'in']
        }
    }
    
    return jsonify({
        'success': True,
        'templates': templates
    }) 