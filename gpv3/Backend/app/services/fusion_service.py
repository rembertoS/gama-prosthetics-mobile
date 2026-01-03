import os
import json
import openai
from flask import current_app
import logging

class FusionService:
    """Service class for Fusion 360 script generation"""
    
    def __init__(self):
        self.logger = logging.getLogger(__name__)
        openai.api_key = os.getenv("OPENAI_API_KEY")
        if not openai.api_key:
            raise ValueError("OPENAI_API_KEY environment variable is required")

    def generate_fusion_script(self, measures: dict, units: str = "mm") -> str:
        """
        Generate Fusion 360 Python script based on measurements
        
        Args:
            measures: dict with measurements from SfM processing
            units: "mm", "cm", or "in"
            
        Returns:
            str: Python code for Fusion 360
        """
        try:
            # Extract key measurements for prosthetic design
            hand_size = measures.get("hand_size_mm", measures.get("hand_size", 80))
            forearm_diameter = measures.get("forearm_diameter_mm", measures.get("forearm_diameter", 60))
            forearm_length = measures.get("forearm_length_mm", measures.get("forearm_length", 250))
            
            # Ensure minimum values for safety
            hand_size = max(hand_size, 50)  # Minimum 50mm
            forearm_diameter = max(forearm_diameter, 40)  # Minimum 40mm
            forearm_length = max(forearm_length, 100)  # Minimum 100mm
            
            system = {
                "role": "system",
                "content": (
                    "You are an expert in the Fusion 360 Python API. "
                    "Produce a standalone script that:\n"
                    "  1) Imports all necessary Fusion 360 modules (adsk.core, adsk.fusion, adsk.cam, traceback).\n"
                    "  2) Defines exactly one function:\n"
                    "       def build_prosthetic_forearm(hand_size, forearm_diameter, forearm_length):\n"
                    "           \"\"\"Generates a prosthetic forearm design with:\n"
                    "             - A hand shell/block with dimensions based on hand_size\n"
                    "             - A cylindrical forearm with given diameter and length\n"
                    "             - Proper connection between hand and forearm sections\n"
                    "             - Rounded edges and ergonomic design\n"
                    "             - Saves the design to 'prosthetic_forearm.f3d'\"\"\"\n"
                    "           # Create a new design document\n"
                    "           # Design the hand section with proper proportions\n"
                    "           # Create the forearm cylinder with specified dimensions\n"
                    "           # Join the components with smooth transitions\n"
                    "           # Add fillets and chamfers for comfort\n"
                    "           # Save the design file\n"
                    "           # Return success message\n\n"
                    "  3) At the bottom of the file, automatically call build_prosthetic_forearm with\n"
                    "     the three parameters passed from the user.\n\n"
                    "Only output valid Python code—no comments, no additional prose, no markdown fences."
                )
            }

            user = {
                "role": "user",
                "content": json.dumps({
                    "hand_size": hand_size,
                    "forearm_diameter": forearm_diameter,
                    "forearm_length": forearm_length,
                    "units": units,
                    "additional_measurements": {
                        "forearm_circumference": measures.get("forearm_circumference", 0),
                        "hand_circumference": measures.get("hand_circumference", 0),
                        "volume": measures.get("volume", 0)
                    }
                })
            }

            response = openai.ChatCompletion.create(
                model="gpt-4o-mini",
                messages=[system, user],
                temperature=0
            )

            raw = response.choices[0].message.content
            return raw.strip().strip("```python").strip("```")
            
        except Exception as e:
            self.logger.error(f"Error generating Fusion script: {e}")
            raise ValueError(f"Failed to generate Fusion script: {e}")

    def validate_measurements(self, measures: dict) -> bool:
        """
        Validate that required measurements are present and reasonable
        """
        required_fields = ['hand_size', 'forearm_diameter', 'forearm_length']
        
        for field in required_fields:
            if field not in measures:
                raise ValueError(f"Missing required measurement: {field}")
            
            value = measures[field]
            if not isinstance(value, (int, float)) or value <= 0:
                raise ValueError(f"Invalid measurement for {field}: {value}")
        
        return True 