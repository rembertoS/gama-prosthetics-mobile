import 'package:cloud_firestore/cloud_firestore.dart';

class SfMRequest {
  final String image1Path;
  final String image2Path;
  final double? baselineCm;
  final double? baselineIn;

  SfMRequest({
    required this.image1Path,
    required this.image2Path,
    this.baselineCm,
    this.baselineIn,
  });

  Map<String, dynamic> toJson() {
    return {
      'baseline_cm': baselineCm,
      'baseline_in': baselineIn,
    };
  }
}

class SfMResponse {
  final bool success;
  final List<List<double>>? points;
  final Extents? extents;
  final Map<String, dynamic>? measurements;
  final String? unit;
  final int? pointCount;
  final String? error;

  SfMResponse({
    required this.success,
    this.points,
    this.extents,
    this.measurements,
    this.unit,
    this.pointCount,
    this.error,
  });

  factory SfMResponse.fromJson(Map<String, dynamic> json) {
    return SfMResponse(
      success: json['success'] ?? false,
      points: json['points'] != null 
          ? List<List<double>>.from(
              json['points'].map((point) => List<double>.from(point))
            )
          : null,
      extents: json['extents'] != null 
          ? Extents.fromJson(json['extents'])
          : null,
      measurements: json['measurements'],
      unit: json['unit'],
      pointCount: json['point_count'],
      error: json['error'],
    );
  }
}

class Extents {
  final double x;
  final double y;
  final double z;

  Extents({
    required this.x,
    required this.y,
    required this.z,
  });

  factory Extents.fromJson(Map<String, dynamic> json) {
    return Extents(
      x: (json['x'] ?? 0).toDouble(),
      y: (json['y'] ?? 0).toDouble(),
      z: (json['z'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'z': z,
    };
  }
}

class ProstheticDesignRequest {
  final List<String> imagePaths;
  final String? userId;
  final String? sessionId;
  final double? baselineCm;
  final double? baselineIn;
  final String units;

  ProstheticDesignRequest({
    required this.imagePaths,
    this.userId,
    this.sessionId,
    this.baselineCm,
    this.baselineIn,
    this.units = 'mm',
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'session_id': sessionId,
      'baseline_cm': baselineCm,
      'baseline_in': baselineIn,
      'units': units,
    };
  }
}

class ProstheticDesignResponse {
  final bool success;
  final String? message;
  final Map<String, dynamic>? measurements;
  final List<List<double>>? pointCloud;
  final String? fusionScript;
  final String? units;
  final List<String>? processedFiles;
  final String? userId;
  final String? sessionId;
  final String? designId;
  final String? error;

  ProstheticDesignResponse({
    required this.success,
    this.message,
    this.measurements,
    this.pointCloud,
    this.fusionScript,
    this.units,
    this.processedFiles,
    this.userId,
    this.sessionId,
    this.designId,
    this.error,
  });

  factory ProstheticDesignResponse.fromJson(Map<String, dynamic> json) {
    return ProstheticDesignResponse(
      success: json['success'] ?? false,
      message: json['message'],
      measurements: json['measurements'],
      pointCloud: json['point_cloud'] != null 
          ? List<List<double>>.from(
              json['point_cloud'].map((point) => List<double>.from(point))
            )
          : null,
      fusionScript: json['fusion_script'],
      units: json['units'],
      processedFiles: json['processed_files'] != null 
          ? List<String>.from(json['processed_files'])
          : null,
      userId: json['user_id'],
      sessionId: json['session_id'],
      designId: json['design_id'],
      error: json['error'],
    );
  }
}

class ApiError {
  final String message;
  final int? statusCode;
  final String? details;

  ApiError({
    required this.message,
    this.statusCode,
    this.details,
  });

  factory ApiError.fromException(dynamic exception) {
    return ApiError(
      message: exception.toString(),
      details: exception.toString(),
    );
  }
}

// Firebase-compatible models

class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String? photoURL;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final List<String> prostheticDesigns;
  final UserPreferences preferences;

  UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoURL,
    required this.createdAt,
    required this.lastLoginAt,
    required this.prostheticDesigns,
    required this.preferences,
  });

  factory UserProfile.fromFirestore(Map<String, dynamic> data) {
    return UserProfile(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      photoURL: data['photoURL'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp).toDate(),
      prostheticDesigns: List<String>.from(data['prostheticDesigns'] ?? []),
      preferences: UserPreferences.fromMap(data['preferences'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': Timestamp.fromDate(lastLoginAt),
      'prostheticDesigns': prostheticDesigns,
      'preferences': preferences.toMap(),
    };
  }
}

class UserPreferences {
  final String units;
  final String theme;
  final bool notifications;

  UserPreferences({
    this.units = 'mm',
    this.theme = 'dark',
    this.notifications = true,
  });

  factory UserPreferences.fromMap(Map<String, dynamic> data) {
    return UserPreferences(
      units: data['units'] ?? 'mm',
      theme: data['theme'] ?? 'dark',
      notifications: data['notifications'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'units': units,
      'theme': theme,
      'notifications': notifications,
    };
  }
}

class ProstheticDesign {
  final String id;
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String status;
  final Map<String, dynamic> designData;
  final List<String> imageUrls;
  final Map<String, dynamic> measurements;
  final List<List<double>> pointCloud;
  final String fusionScript;
  final String units;

  ProstheticDesign({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    required this.designData,
    required this.imageUrls,
    required this.measurements,
    required this.pointCloud,
    required this.fusionScript,
    required this.units,
  });

  factory ProstheticDesign.fromFirestore(String id, Map<String, dynamic> data) {
    return ProstheticDesign(
      id: id,
      userId: data['userId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      status: data['status'] ?? 'processing',
      designData: Map<String, dynamic>.from(data['designData'] ?? {}),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      measurements: Map<String, dynamic>.from(data['measurements'] ?? {}),
      pointCloud: data['pointCloud'] != null 
          ? List<List<double>>.from(
              data['pointCloud'].map((point) => List<double>.from(point))
            )
          : [],
      fusionScript: data['fusionScript'] ?? '',
      units: data['units'] ?? 'mm',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'status': status,
      'designData': designData,
      'imageUrls': imageUrls,
      'measurements': measurements,
      'pointCloud': pointCloud,
      'fusionScript': fusionScript,
      'units': units,
    };
  }
}

class SessionData {
  final String id;
  final String userId;
  final DateTime createdAt;
  final Map<String, dynamic> sessionData;

  SessionData({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.sessionData,
  });

  factory SessionData.fromFirestore(String id, Map<String, dynamic> data) {
    return SessionData(
      id: id,
      userId: data['userId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      sessionData: Map<String, dynamic>.from(data['sessionData'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
      'sessionData': sessionData,
    };
  }
}




