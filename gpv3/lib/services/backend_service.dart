import 'package:http/http.dart' as http;
import 'package:gpv3/models/api_models.dart';

class BackendService {
  static const String _baseUrl = 'http://localhost:5001/api';
  static const Duration _timeout = Duration(seconds: 30);

  // Health check endpoint
  Future<bool> checkHealth() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);
      
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // SfM processing endpoint
  Future<SfMResponse> processSfM(SfMRequest request) async {
    try {
      final uri = Uri.parse('$_baseUrl/sfm/process');
      final multipartRequest = http.MultipartRequest('POST', uri);

      // Add image files
      multipartRequest.files.add(
        await http.MultipartFile.fromPath('image1', request.image1Path),
      );
      multipartRequest.files.add(
        await http.MultipartFile.fromPath('image2', request.image2Path),
      );

      // Add form fields
      if (request.baselineCm != null) {
        multipartRequest.fields['baseline_cm'] = request.baselineCm.toString();
      }
      if (request.baselineIn != null) {
        multipartRequest.fields['baseline_in'] = request.baselineIn.toString();
      }

      final streamedResponse = await multipartRequest.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonData = response.body;
        final Map<String, dynamic> data = 
            jsonData.isNotEmpty ? 
            Map<String, dynamic>.from(
              Uri.splitQueryString(jsonData)
            ) : 
            {};
        
        return SfMResponse.fromJson(data);
      } else {
        return SfMResponse(
          success: false,
          error: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return SfMResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Validate images for SfM
  Future<Map<String, dynamic>> validateImages(List<String> imagePaths) async {
    try {
      final uri = Uri.parse('$_baseUrl/sfm/validate');
      final multipartRequest = http.MultipartRequest('POST', uri);

      // Add image files
      for (int i = 0; i < imagePaths.length; i++) {
        multipartRequest.files.add(
          await http.MultipartFile.fromPath('image${i + 1}', imagePaths[i]),
        );
      }

      final streamedResponse = await multipartRequest.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonData = response.body;
        return jsonData.isNotEmpty ? 
            Map<String, dynamic>.from(
              Uri.splitQueryString(jsonData)
            ) : 
            {};
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }

  // Complete prosthetic design pipeline
  Future<ProstheticDesignResponse> createProstheticDesign(
    ProstheticDesignRequest request,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/prosthetic/design');
      final multipartRequest = http.MultipartRequest('POST', uri);

      // Add image files
      for (int i = 0; i < request.imagePaths.length; i++) {
        multipartRequest.files.add(
          await http.MultipartFile.fromPath('images', request.imagePaths[i]),
        );
      }

      // Add form fields
      if (request.userId != null) {
        multipartRequest.fields['user_id'] = request.userId!;
      }
      if (request.sessionId != null) {
        multipartRequest.fields['session_id'] = request.sessionId!;
      }
      if (request.baselineCm != null) {
        multipartRequest.fields['baseline_cm'] = request.baselineCm.toString();
      }
      if (request.baselineIn != null) {
        multipartRequest.fields['baseline_in'] = request.baselineIn.toString();
      }
      multipartRequest.fields['units'] = request.units;

      final streamedResponse = await multipartRequest.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonData = response.body;
        final Map<String, dynamic> data = 
            jsonData.isNotEmpty ? 
            Map<String, dynamic>.from(
              Uri.splitQueryString(jsonData)
            ) : 
            {};
        
        return ProstheticDesignResponse.fromJson(data);
      } else {
        return ProstheticDesignResponse(
          success: false,
          error: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ProstheticDesignResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Get measurements only
  Future<ProstheticDesignResponse> getMeasurementsOnly(
    ProstheticDesignRequest request,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/prosthetic/measurements');
      final multipartRequest = http.MultipartRequest('POST', uri);

      // Add image files
      for (int i = 0; i < request.imagePaths.length; i++) {
        multipartRequest.files.add(
          await http.MultipartFile.fromPath('images', request.imagePaths[i]),
        );
      }

      // Add form fields
      if (request.userId != null) {
        multipartRequest.fields['user_id'] = request.userId!;
      }
      if (request.sessionId != null) {
        multipartRequest.fields['session_id'] = request.sessionId!;
      }
      if (request.baselineCm != null) {
        multipartRequest.fields['baseline_cm'] = request.baselineCm.toString();
      }
      if (request.baselineIn != null) {
        multipartRequest.fields['baseline_in'] = request.baselineIn.toString();
      }

      final streamedResponse = await multipartRequest.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonData = response.body;
        final Map<String, dynamic> data = 
            jsonData.isNotEmpty ? 
            Map<String, dynamic>.from(
              Uri.splitQueryString(jsonData)
            ) : 
            {};
        
        return ProstheticDesignResponse.fromJson(data);
      } else {
        return ProstheticDesignResponse(
          success: false,
          error: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ProstheticDesignResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Generate Fusion script from measurements
  Future<Map<String, dynamic>> generateFusionScript(
    Map<String, dynamic> measurements,
    String units,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/prosthetic/script');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: {
          'measurements': measurements,
          'units': units,
        },
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        final jsonData = response.body;
        return jsonData.isNotEmpty ? 
            Map<String, dynamic>.from(
              Uri.splitQueryString(jsonData)
            ) : 
            {};
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
}

