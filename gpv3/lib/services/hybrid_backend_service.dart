import 'package:http/http.dart' as http;
import 'package:gpv3/models/api_models.dart';
import 'package:gpv3/services/firebase_service.dart';

class HybridBackendService {
  static const String _baseUrl = 'http://localhost:5001/api';
  static const Duration _timeout = Duration(seconds: 30);
  final FirebaseService _firebaseService = FirebaseService();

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

  // Enhanced SfM processing with Firebase integration
  Future<SfMResponse> processSfMWithFirebase(SfMRequest request) async {
    try {
      // First, process with Python backend
      final sfmResponse = await processSfM(request);
      
      if (sfmResponse.success && _firebaseService.isAuthenticated) {
        // Save session data to Firebase
        final sessionData = {
          'type': 'sfm_processing',
          'image1Path': request.image1Path,
          'image2Path': request.image2Path,
          'baselineCm': request.baselineCm,
          'baselineIn': request.baselineIn,
          'result': {
            'points': sfmResponse.points,
            'extents': sfmResponse.extents?.toJson(),
            'measurements': sfmResponse.measurements,
            'unit': sfmResponse.unit,
            'pointCount': sfmResponse.pointCount,
          },
          'timestamp': DateTime.now().toIso8601String(),
        };

        await _firebaseService.saveSession(
          userId: _firebaseService.userId!,
          sessionData: sessionData,
        );
      }
      
      return sfmResponse;
    } catch (e) {
      return SfMResponse(
        success: false,
        error: 'Processing error: ${e.toString()}',
      );
    }
  }

  // Original SfM processing endpoint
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

  // Enhanced prosthetic design with Firebase integration
  Future<ProstheticDesignResponse> createProstheticDesignWithFirebase(
    ProstheticDesignRequest request,
  ) async {
    try {
      // Process with Python backend
      final response = await createProstheticDesign(request);
      
      if (response.success && _firebaseService.isAuthenticated) {
        // Save to Firebase
        final designId = await _firebaseService.saveProstheticDesign(
          userId: _firebaseService.userId!,
          designData: {
            'measurements': response.measurements,
            'pointCloud': response.pointCloud,
            'fusionScript': response.fusionScript,
            'units': response.units,
            'sessionId': response.sessionId,
            'designId': response.designId,
            'message': response.message,
          },
          imagePaths: request.imagePaths,
        );

        // Update response with Firebase design ID
        return ProstheticDesignResponse(
          success: response.success,
          message: response.message,
          measurements: response.measurements,
          pointCloud: response.pointCloud,
          fusionScript: response.fusionScript,
          units: response.units,
          processedFiles: response.processedFiles,
          userId: response.userId,
          sessionId: response.sessionId,
          designId: designId, // Use Firebase design ID
          error: response.error,
        );
      }
      
      return response;
    } catch (e) {
      return ProstheticDesignResponse(
        success: false,
        error: 'Processing error: ${e.toString()}',
      );
    }
  }

  // Original prosthetic design endpoint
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

  // Get user's prosthetic designs from Firebase
  Future<List<ProstheticDesign>> getUserProstheticDesigns() async {
    if (!_firebaseService.isAuthenticated) {
      throw Exception('User must be authenticated to access designs');
    }
    
    final docs = await _firebaseService.getUserProstheticDesigns(_firebaseService.userId!);
    return docs.map((doc) => ProstheticDesign.fromFirestore(doc.id, doc.data() as Map<String, dynamic>)).toList();
  }

  // Get specific prosthetic design from Firebase
  Future<ProstheticDesign?> getProstheticDesign(String designId) async {
    if (!_firebaseService.isAuthenticated) {
      throw Exception('User must be authenticated to access designs');
    }
    
    final doc = await _firebaseService.getProstheticDesign(designId);
    if (doc != null && doc.exists) {
      return ProstheticDesign.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // Delete prosthetic design from Firebase
  Future<void> deleteProstheticDesign(String designId) async {
    if (!_firebaseService.isAuthenticated) {
      throw Exception('User must be authenticated to delete designs');
    }
    
    await _firebaseService.deleteProstheticDesign(designId, _firebaseService.userId!);
  }

  // Get user sessions from Firebase
  Future<List<SessionData>> getUserSessions() async {
    if (!_firebaseService.isAuthenticated) {
      throw Exception('User must be authenticated to access sessions');
    }
    
    final docs = await _firebaseService.getUserSessions(_firebaseService.userId!);
    return docs.map((doc) => SessionData.fromFirestore(doc.id, doc.data() as Map<String, dynamic>)).toList();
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

