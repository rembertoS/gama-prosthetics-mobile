from flask import Blueprint, request, jsonify, current_app
from werkzeug.exceptions import BadRequest
import os
from app.utils.file_utils import save_uploaded_file, cleanup_file, allowed_file
from app.services.sfm_service import SfMService
import cv2
import numpy as np
from PIL import Image
import logging

upload_bp = Blueprint('upload', __name__)

@upload_bp.route('/images', methods=['POST'])
def upload_images():
    """
    Upload and process multiple images for prosthetic measurement
    
    Expected form data:
    - images: Multiple image files (2-5 images recommended)
    - user_id: Optional user identifier
    - session_id: Optional session identifier
    - baseline_cm: Optional baseline measurement in cm
    - baseline_in: Optional baseline measurement in inches
    """
    try:
        # Validate file uploads
        if 'images' not in request.files:
            raise BadRequest("No images provided")
        
        files = request.files.getlist('images')
        if len(files) < 2:
            raise BadRequest("At least 2 images are required for SfM processing")
        
        if len(files) > 10:
            raise BadRequest("Maximum 10 images allowed per upload")
        
        # Validate each file
        valid_files = []
        file_paths = []
        file_names = []
        
        for i, file in enumerate(files):
            if file.filename == '':
                continue
                
            if not allowed_file(file.filename):
                raise BadRequest(f"Invalid file type for image {i+1}: {file.filename}")
            
            # Save file with unique name
            file_path, file_name = save_uploaded_file(file, 'measurements')
            if file_path:
                valid_files.append(file)
                file_paths.append(file_path)
                file_names.append(file_name)
        
        if len(valid_files) < 2:
            raise BadRequest("At least 2 valid images are required")
        
        try:
            # Process images for measurements
            sfm_service = SfMService()
            results = process_multiple_images(sfm_service, file_paths, request.form)
            
            return jsonify({
                'success': True,
                'message': f'Successfully processed {len(valid_files)} images',
                'measurements': results['measurements'],
                'point_cloud': results['point_cloud'],
                'processed_files': file_names,
                'user_id': request.form.get('user_id'),
                'session_id': request.form.get('session_id')
            })
            
        finally:
            # Clean up uploaded files
            for file_path in file_paths:
                cleanup_file(file_path)
                
    except BadRequest as e:
        current_app.logger.warning(f"Bad request in image upload: {e}")
        return jsonify({'success': False, 'error': str(e)}), 400
        
    except Exception as e:
        current_app.logger.error(f"Error in image upload: {e}")
        return jsonify({'success': False, 'error': 'Internal server error'}), 500

@upload_bp.route('/validate', methods=['POST'])
def validate_upload():
    """
    Validate uploaded images without processing
    """
    try:
        if 'images' not in request.files:
            raise BadRequest("No images provided")
        
        files = request.files.getlist('images')
        validation_results = []
        
        for i, file in enumerate(files):
            if file.filename == '':
                continue
            
            result = {
                'index': i,
                'filename': file.filename,
                'valid': True,
                'errors': [],
                'warnings': []
            }
            
            # Check file type
            if not allowed_file(file.filename):
                result['valid'] = False
                result['errors'].append("Invalid file type")
            
            # Check file size
            file.seek(0, 2)  # Seek to end
            file_size = file.tell()
            file.seek(0)  # Reset to beginning
            
            if file_size > current_app.config['MAX_CONTENT_LENGTH']:
                result['valid'] = False
                result['errors'].append("File too large")
            elif file_size < 1024:  # Less than 1KB
                result['warnings'].append("File may be too small")
            
            validation_results.append(result)
        
        return jsonify({
            'success': True,
            'validation_results': validation_results,
            'total_files': len(validation_results),
            'valid_files': len([r for r in validation_results if r['valid']])
        })
        
    except Exception as e:
        current_app.logger.error(f"Error in upload validation: {e}")
        return jsonify({'success': False, 'error': str(e)}), 400

def process_multiple_images(sfm_service, file_paths, form_data):
    """
    Process multiple images to extract measurements
    """
    # Load all images
    images = []
    for file_path in file_paths:
        try:
            img = sfm_service.load_image(open(file_path, 'rb'))
            images.append(img)
        except Exception as e:
            current_app.logger.error(f"Error loading image {file_path}: {e}")
            raise ValueError(f"Failed to load image: {e}")
    
    if len(images) < 2:
        raise ValueError("At least 2 valid images required")
    
    # Process image pairs for SfM
    all_points = []
    measurements_list = []
    
    # Process each pair of consecutive images
    for i in range(len(images) - 1):
        try:
            pts3d, t = sfm_service.compute_sfm(images[i], images[i + 1])
            
            # Determine scale based on baseline
            baseline_cm = form_data.get('baseline_cm', type=float)
            baseline_in = form_data.get('baseline_in', type=float)
            
            if baseline_cm:
                scale = baseline_cm / np.linalg.norm(t)
                unit = 'cm'
            elif baseline_in:
                scale = baseline_in * 2.54 / np.linalg.norm(t)
                unit = 'in'
            else:
                scale = 1.0
                unit = 'unit'
            
            # Scale points and extract measurements
            pts_scaled = pts3d * scale
            measurements = sfm_service.extract_measurements(pts3d, scale)
            
            all_points.extend(pts_scaled.tolist())
            measurements_list.append(measurements)
            
        except Exception as e:
            current_app.logger.warning(f"Failed to process image pair {i}-{i+1}: {e}")
            continue
    
    if not all_points:
        raise ValueError("No valid 3D points reconstructed from any image pairs")
    
    # Combine measurements from all pairs
    combined_measurements = combine_measurements(measurements_list)
    
    return {
        'measurements': combined_measurements,
        'point_cloud': all_points,
        'unit': unit,
        'point_count': len(all_points)
    }

def combine_measurements(measurements_list):
    """
    Combine measurements from multiple image pairs
    """
    if not measurements_list:
        return {}
    
    # Calculate average measurements
    combined = {}
    for key in measurements_list[0].keys():
        if key == 'point_count':
            combined[key] = sum(m[key] for m in measurements_list)
        else:
            values = [m[key] for m in measurements_list if key in m]
            if values:
                combined[key] = sum(values) / len(values)
    
    return combined 