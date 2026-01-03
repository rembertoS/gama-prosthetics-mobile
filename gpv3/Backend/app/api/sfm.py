from flask import Blueprint, request, jsonify, current_app
from werkzeug.exceptions import BadRequest, InternalServerError
import numpy as np
import os
from app.services.sfm_service import SfMService
from app.utils.file_utils import save_uploaded_file, cleanup_file

sfm_bp = Blueprint('sfm', __name__)

@sfm_bp.route('/process', methods=['POST'])
def process_sfm():
    """
    Process two images for Structure from Motion reconstruction
    
    Expected form data:
    - image1: First image file
    - image2: Second image file  
    - baseline_cm: Optional baseline in cm for scaling
    - baseline_in: Optional baseline in inches for scaling
    """
    try:
        # Validate file uploads
        if 'image1' not in request.files or 'image2' not in request.files:
            raise BadRequest("Both image1 and image2 files are required")
        
        file1 = request.files['image1 ']
        file2 = request.files['image2 ']
        
        if file1.filename == '' or file2.filename == '':
            raise BadRequest("Both image files must be selected")
        
        # Save uploaded files
        file1_path, file1_name = save_uploaded_file(file1, 'sfm')
        file2_path, file2_name = save_uploaded_file(file2, 'sfm')
        
        if not file1_path or not file2_path:
            raise BadRequest("Failed to save uploaded files")
        
        try:
            # Initialize SfM service
            sfm_service = SfMService()
            
            # Load images
            img1 = sfm_service.load_image(open(file1_path, 'rb'))
            img2 = sfm_service.load_image(open(file2_path, 'rb'))
            
            # Compute SfM
            pts3d, t = sfm_service.compute_sfm(img1, img2)
            
            # Determine scale based on baseline
            baseline_cm = request.form.get('baseline_cm', type=float)
            baseline_in = request.form.get('baseline_in', type=float)
            
            if baseline_cm:
                scale = baseline_cm / np.linalg.norm(t)
                unit = 'cm'
            elif baseline_in:
                scale = baseline_in * 2.54 / np.linalg.norm(t)
                unit = 'in'
            else:
                scale = 1.0
                unit = 'unit'
            
            # Scale points
            pts_scaled = (pts3d * scale).tolist()
            
            # Extract measurements
            measurements = sfm_service.extract_measurements(pts3d, scale)
            
            # Compute extents
            arr = np.array(pts_scaled)
            mins = arr.min(axis=0).tolist()
            maxs = arr.max(axis=0).tolist()
            extents = (np.array(maxs) - np.array(mins)).tolist()
            
            return jsonify({
                'success': True,
                'points': pts_scaled,
                'extents': {
                    'x': extents[0],
                    'y': extents[1], 
                    'z': extents[2]
                },
                'measurements': measurements,
                'unit': unit,
                'point_count': len(pts_scaled)
            })
            
        finally:
            # Clean up uploaded files
            cleanup_file(file1_path)
            cleanup_file(file2_path)
            
    except BadRequest as e:
        current_app.logger.warning(f"Bad request in SfM processing: {e}")
        return jsonify({'success': False, 'error': str(e)}), 400
        
    except Exception as e:
        current_app.logger.error(f"Error in SfM processing: {e}")
        return jsonify({'success': False, 'error': 'Internal server error'}), 500

@sfm_bp.route('/validate', methods=['POST'])
def validate_images():
    """
    Validate that uploaded images are suitable for SfM processing
    """
    try:
        if 'image1' not in request.files or 'image2' not in request.files:
            raise BadRequest("Both image1 and image2 files are required")
        
        file1 = request.files['image1']
        file2 = request.files['image2']
        
        # Save files temporarily for validation
        file1_path, _ = save_uploaded_file(file1, 'validation')
        file2_path, _ = save_uploaded_file(file2, 'validation')
        
        try:
            sfm_service = SfMService()
            
            # Load and validate images
            img1 = sfm_service.load_image(open(file1_path, 'rb'))
            img2 = sfm_service.load_image(open(file2_path, 'rb'))
            
            # Basic validation checks
            validation_result = {
                'valid': True,
                'image1_size': img1.shape,
                'image2_size': img2.shape,
                'warnings': []
            }
            
            # Check image sizes
            if img1.shape != img2.shape:
                validation_result['warnings'].append("Images have different dimensions")
            
            # Check if images are too small
            if img1.shape[0] < 100 or img1.shape[1] < 100:
                validation_result['warnings'].append("Images may be too small for reliable SfM")
            
            return jsonify(validation_result)
            
        finally:
            cleanup_file(file1_path)
            cleanup_file(file2_path)
            
    except Exception as e:
        current_app.logger.error(f"Error in image validation: {e}")
        return jsonify({'success': False, 'error': str(e)}), 400 