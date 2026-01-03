import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:gpv3/services/backend_service.dart';
import 'package:gpv3/models/api_models.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final ImagePicker _picker = ImagePicker();
  final BackendService _backendService = BackendService();
  File? _firstImage;
  File? _secondImage;
  bool _isProcessing = false;
  bool _isBackendConnected = false;
  SfMResponse? _lastResponse;

  Future<void> _takeFirstImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _firstImage = File(image.path);
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to capture first image: $e');
    }
  }

  Future<void> _takeSecondImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _secondImage = File(image.path);
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to capture second image: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _checkBackendConnection();
  }

  Future<void> _checkBackendConnection() async {
    final isConnected = await _backendService.checkHealth();
    setState(() {
      _isBackendConnected = isConnected;
    });
    
    if (!isConnected) {
      _showErrorSnackBar('Backend server is not available. Please ensure the Python backend is running on localhost:5000');
    }
  }

  Future<void> _sendImagesToBackend() async {
    if (_firstImage == null || _secondImage == null) {
      _showErrorSnackBar('Please capture both images before sending to backend');
      return;
    }

    if (!_isBackendConnected) {
      _showErrorSnackBar('Backend server is not available');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Create SfM request
      final request = SfMRequest(
        image1Path: _firstImage!.path,
        image2Path: _secondImage!.path,
        // You can add baseline measurements here if needed
        // baselineCm: 10.0, // Example: 10cm baseline
      );

      // Send to backend
      final response = await _backendService.processSfM(request);
      
      setState(() {
        _lastResponse = response;
        _isProcessing = false;
      });

      if (response.success) {
        _showSuccessSnackBar('SfM processing completed successfully!');
        _showResultsDialog(response);
      } else {
        _showErrorSnackBar('SfM processing failed: ${response.error}');
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showErrorSnackBar('Error processing images: $e');
    }
  }

  void _showResultsDialog(SfMResponse response) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text(
            'SfM Processing Results',
            style: TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (response.extents != null) ...[
                  const Text(
                    '3D Extents:',
                    style: TextStyle(
                      color: Color(0xFF3350FF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('X: ${response.extents!.x.toStringAsFixed(2)} ${response.unit ?? 'units'}'),
                  Text('Y: ${response.extents!.y.toStringAsFixed(2)} ${response.unit ?? 'units'}'),
                  Text('Z: ${response.extents!.z.toStringAsFixed(2)} ${response.unit ?? 'units'}'),
                  const SizedBox(height: 16),
                ],
                if (response.pointCount != null) ...[
                  Text('Point Count: ${response.pointCount}'),
                  const SizedBox(height: 16),
                ],
                if (response.measurements != null) ...[
                  const Text(
                    'Measurements:',
                    style: TextStyle(
                      color: Color(0xFF3350FF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...response.measurements!.entries.map(
                    (entry) => Text('${entry.key}: ${entry.value}'),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Close',
                style: TextStyle(color: Color(0xFF3350FF)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF3350FF),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('3D Scanning'),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black, Color(0xFF0A0A0A)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Backend Status
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isBackendConnected 
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isBackendConnected 
                        ? Colors.green.withOpacity(0.3)
                        : Colors.red.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isBackendConnected ? Icons.check_circle : Icons.error,
                      color: _isBackendConnected ? Colors.green : Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isBackendConnected 
                            ? 'Backend server connected'
                            : 'Backend server offline',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _isBackendConnected ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (!_isBackendConnected)
                      TextButton(
                        onPressed: _checkBackendConnection,
                        child: const Text(
                          'Retry',
                          style: TextStyle(color: Color(0xFF3350FF)),
                        ),
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Instructions
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF3350FF).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: const Color(0xFF3350FF),
                      size: 32,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Capture two images from different angles for 3D reconstruction',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Image Capture Section
              Expanded(
                child: Row(
                  children: [
                    // First Image
                    Expanded(
                      child: _buildImageCaptureSection(
                        'First Image',
                        _firstImage,
                        _takeFirstImage,
                        Icons.camera_alt,
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Second Image
                    Expanded(
                      child: _buildImageCaptureSection(
                        'Second Image',
                        _secondImage,
                        _takeSecondImage,
                        Icons.camera_alt,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Send to Backend Button
              ElevatedButton(
                onPressed: (_firstImage != null && _secondImage != null && !_isProcessing && _isBackendConnected)
                    ? _sendImagesToBackend
                    : null,
                child: _isProcessing
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('Processing...'),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.send),
                          SizedBox(width: 8),
                          Text('Send to Backend'),
                        ],
                      ),
              ),
              
              if (_isProcessing) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3350FF)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Processing images with Structure from Motion algorithm...',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageCaptureSection(
    String title,
    File? image,
    VoidCallback onCapture,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF3350FF).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Image Preview or Placeholder
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF3350FF).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        image,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          size: 48,
                          color: const Color(0xFF3350FF).withOpacity(0.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No image captured',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Capture Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onCapture,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3350FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16),
                  const SizedBox(height: 4),
                  Text(
                    title == 'First Image' ? 'Capture 1st' : 'Capture 2nd',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
