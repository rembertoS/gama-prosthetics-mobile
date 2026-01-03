import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Authentication Methods
  
  /// Get the current user
  User? get currentUser => _auth.currentUser;
  
  /// Get authentication state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  /// Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update display name if provided
      if (displayName != null && result.user != null) {
        await result.user!.updateDisplayName(displayName);
      }
      
      // Create user document in Firestore
      await _createUserDocument(result.user!);
      
      return result;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }
  
  /// Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }
  
  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
  
  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }
  
  /// Update user profile
  Future<void> updateUserProfile({
    String? displayName,
    String? photoURL,
  }) async {
    final user = _auth.currentUser;
    if (user != null) {
      if (displayName != null) {
        await user.updateDisplayName(displayName);
      }
      if (photoURL != null) {
        await user.updatePhotoURL(photoURL);
      }
      await user.reload();
      
      // Update user document in Firestore
      await _updateUserDocument(user);
    }
  }

  // Firestore Database Methods
  
  /// Create user document in Firestore
  Future<void> _createUserDocument(User user) async {
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': user.email,
      'displayName': user.displayName ?? '',
      'photoURL': user.photoURL ?? '',
      'createdAt': FieldValue.serverTimestamp(),
      'lastLoginAt': FieldValue.serverTimestamp(),
      'prostheticDesigns': [],
      'preferences': {
        'units': 'mm',
        'theme': 'dark',
        'notifications': true,
      },
    });
  }
  
  /// Update user document in Firestore
  Future<void> _updateUserDocument(User user) async {
    await _firestore.collection('users').doc(user.uid).update({
      'displayName': user.displayName ?? '',
      'photoURL': user.photoURL ?? '',
      'lastLoginAt': FieldValue.serverTimestamp(),
    });
  }
  
  /// Get user document
  Future<DocumentSnapshot> getUserDocument(String uid) async {
    return await _firestore.collection('users').doc(uid).get();
  }
  
  /// Save prosthetic design data
  Future<String> saveProstheticDesign({
    required String userId,
    required Map<String, dynamic> designData,
    List<String>? imagePaths,
  }) async {
    try {
      // Create design document
      final docRef = await _firestore.collection('prostheticDesigns').add({
        'userId': userId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'status': 'processing',
        'designData': designData,
        'imageUrls': [],
        'measurements': designData['measurements'] ?? {},
        'pointCloud': designData['pointCloud'] ?? [],
        'fusionScript': designData['fusionScript'] ?? '',
        'units': designData['units'] ?? 'mm',
      });
      
      // Upload images if provided
      if (imagePaths != null && imagePaths.isNotEmpty) {
        final imageUrls = await _uploadDesignImages(docRef.id, imagePaths);
        await docRef.update({
          'imageUrls': imageUrls,
          'status': 'completed',
        });
      }
      
      // Update user's designs list
      await _firestore.collection('users').doc(userId).update({
        'prostheticDesigns': FieldValue.arrayUnion([docRef.id]),
      });
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to save prosthetic design: $e');
    }
  }
  
  /// Get user's prosthetic designs
  Future<List<DocumentSnapshot>> getUserProstheticDesigns(String userId) async {
    final querySnapshot = await _firestore
        .collection('prostheticDesigns')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    
    return querySnapshot.docs;
  }
  
  /// Get specific prosthetic design
  Future<DocumentSnapshot?> getProstheticDesign(String designId) async {
    try {
      return await _firestore.collection('prostheticDesigns').doc(designId).get();
    } catch (e) {
      return null;
    }
  }
  
  /// Update prosthetic design
  Future<void> updateProstheticDesign({
    required String designId,
    required Map<String, dynamic> updates,
  }) async {
    await _firestore.collection('prostheticDesigns').doc(designId).update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
  
  /// Delete prosthetic design
  Future<void> deleteProstheticDesign(String designId, String userId) async {
    // Remove from user's designs list
    await _firestore.collection('users').doc(userId).update({
      'prostheticDesigns': FieldValue.arrayRemove([designId]),
    });
    
    // Delete the design document
    await _firestore.collection('prostheticDesigns').doc(designId).delete();
    
    // TODO: Delete associated images from Storage
  }
  
  /// Save session data
  Future<String> saveSession({
    required String userId,
    required Map<String, dynamic> sessionData,
  }) async {
    final docRef = await _firestore.collection('sessions').add({
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
      'sessionData': sessionData,
    });
    
    return docRef.id;
  }
  
  /// Get user sessions
  Future<List<DocumentSnapshot>> getUserSessions(String userId) async {
    final querySnapshot = await _firestore
        .collection('sessions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    
    return querySnapshot.docs;
  }

  // Firebase Storage Methods
  
  /// Upload design images
  Future<List<String>> _uploadDesignImages(String designId, List<String> imagePaths) async {
    final List<String> imageUrls = [];
    
    for (int i = 0; i < imagePaths.length; i++) {
      final file = File(imagePaths[i]);
      final fileName = 'design_${designId}_image_$i.jpg';
      final ref = _storage.ref().child('prosthetic_designs/$designId/$fileName');
      
      final uploadTask = await ref.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      
      imageUrls.add(downloadUrl);
    }
    
    return imageUrls;
  }
  
  /// Upload user profile image
  Future<String> uploadProfileImage(String userId, String imagePath) async {
    final file = File(imagePath);
    final ref = _storage.ref().child('profile_images/$userId/profile.jpg');
    
    final uploadTask = await ref.putFile(file);
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    
    return downloadUrl;
  }
  
  /// Delete image from storage
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      // Handle error silently - image might already be deleted
    }
  }

  // Utility Methods
  
  /// Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      case 'operation-not-allowed':
        return 'Signing in with Email and Password is not enabled.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }
  
  /// Check if user is authenticated
  bool get isAuthenticated => _auth.currentUser != null;
  
  /// Get user ID
  String? get userId => _auth.currentUser?.uid;
  
  /// Get user email
  String? get userEmail => _auth.currentUser?.email;
  
  /// Get user display name
  String? get userDisplayName => _auth.currentUser?.displayName;
}

