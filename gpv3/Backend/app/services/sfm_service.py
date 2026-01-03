import cv2
import numpy as np
from PIL import Image
import pillow_heif
from flask import current_app
import logging

# Register HEIC handler
pillow_heif.register_heif_opener()

class SfMService:
    """Service class for Structure from Motion operations"""
    
    def __init__(self):
        self.logger = logging.getLogger(__name__)
    
    def load_image(self, stream) -> np.ndarray:
        """
        Read an image file-like, convert to RGB then to grayscale.
        """
        try:
            img = Image.open(stream)
            img = img.convert('RGB')
            gray = cv2.cvtColor(np.array(img), cv2.COLOR_RGB2GRAY)
            return gray
        except Exception as e:
            self.logger.error(f"Error loading image: {e}")
            raise ValueError(f"Failed to load image: {e}")

    def compute_sfm(self, img1: np.ndarray, img2: np.ndarray, K: np.ndarray=None) -> tuple:
        """
        Returns (pts3d, t):
          - pts3d: Nx3 point cloud
          - t:     3-vector relative translation
        """
        try:
            h, w = img1.shape
            if K is None:
                f = max(h,w)
                K = np.array([[f,0,w/2], [0,f,h/2], [0,0,1]])

            # Feature detection
            orb = cv2.ORB_create(nfeatures=2000)
            kp1, des1 = orb.detectAndCompute(img1, None)
            kp2, des2 = orb.detectAndCompute(img2, None)

            if des1 is None or des2 is None:
                raise ValueError("No features detected in one or both images")

            # Match
            matcher = cv2.BFMatcher(cv2.NORM_HAMMING, crossCheck=True)
            matches = matcher.match(des1, des2)
            matches = sorted(matches, key=lambda m: m.distance)[:1000]

            if len(matches) < 8:
                raise ValueError("Insufficient feature matches for SfM")

            pts1 = np.float32([kp1[m.queryIdx].pt for m in matches])
            pts2 = np.float32([kp2[m.trainIdx].pt for m in matches])

            # Undistort
            pts1u = cv2.undistortPoints(pts1.reshape(-1,1,2), K, None)
            pts2u = cv2.undistortPoints(pts2.reshape(-1,1,2), K, None)

            # Essential matrix
            E, mask = cv2.findEssentialMat(pts1u, pts2u, K, cv2.RANSAC, 0.999, 1.0)
            if E is None:
                raise ValueError("Could not compute essential matrix")
                
            mask = mask.ravel().astype(bool)
            pts1u, pts2u = pts1u[mask], pts2u[mask]

            # Recover pose
            _, R, t, mask2 = cv2.recoverPose(E, pts1u, pts2u, K)
            mask2 = mask2.ravel().astype(bool)
            pts1u, pts2u = pts1u[mask2], pts2u[mask2]

            # Triangulate
            P1 = np.hstack((np.eye(3), np.zeros((3,1))))
            P2 = np.hstack((R, t))
            pts4d = cv2.triangulatePoints(P1, P2, pts1u.reshape(2,-1), pts2u.reshape(2,-1))
            pts3d = (pts4d[:3]/pts4d[3]).T
            pts3d = pts3d[pts3d[:,2]>0]
            
            if len(pts3d) == 0:
                raise ValueError("No valid 3D points reconstructed")
                
            return pts3d, t.ravel()
            
        except Exception as e:
            self.logger.error(f"Error in SfM computation: {e}")
            raise

    def extract_measurements(self, pts3d: np.ndarray, scale: float = 1.0) -> dict:
        """
        Extract anthropometric measurements from 3D point cloud
        """
        try:
            # Scale the points
            pts_scaled = pts3d * scale
            
            # Compute extents
            mins = pts_scaled.min(axis=0)
            maxs = pts_scaled.max(axis=0)
            extents = maxs - mins
            
            # Calculate anthropometric measurements
            measurements = self._calculate_anthropometric_measurements(pts_scaled, extents)
            
            return measurements
            
        except Exception as e:
            self.logger.error(f"Error extracting measurements: {e}")
            raise

    def _calculate_anthropometric_measurements(self, pts_scaled: np.ndarray, extents: np.ndarray) -> dict:
        """
        Calculate specific anthropometric measurements for prosthetic design
        """
        # Basic measurements
        width = float(extents[0])
        height = float(extents[1])
        depth = float(extents[2])
        
        # Estimate forearm measurements
        # Assuming the point cloud represents a forearm
        forearm_length = height  # Usually the longest dimension
        forearm_diameter = max(width, depth)  # Cross-sectional diameter
        
        # Estimate hand measurements
        # For a hand, width and depth are typically similar
        hand_size = max(width, depth)  # Hand width/depth
        
        # Calculate circumference (approximate)
        forearm_circumference = np.pi * forearm_diameter
        hand_circumference = np.pi * hand_size
        
        # Volume estimation (simplified)
        volume = width * height * depth
        
        # Additional measurements for prosthetic design
        measurements = {
            # Basic dimensions
            'width': width,
            'height': height,
            'depth': depth,
            'volume': volume,
            
            # Prosthetic-specific measurements
            'forearm_length': forearm_length,
            'forearm_diameter': forearm_diameter,
            'forearm_circumference': forearm_circumference,
            'hand_size': hand_size,
            'hand_circumference': hand_circumference,
            
            # Derived measurements for Fusion 360
            'hand_size_mm': hand_size * 10,  # Convert to mm if in cm
            'forearm_diameter_mm': forearm_diameter * 10,
            'forearm_length_mm': forearm_length * 10,
            
            # Point cloud statistics
            'point_count': len(pts_scaled),
            'density': len(pts_scaled) / volume if volume > 0 else 0
        }
        
        return measurements 