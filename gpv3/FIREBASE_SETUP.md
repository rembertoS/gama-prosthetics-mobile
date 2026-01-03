# Firebase Setup Guide for GamaProsthetics

This guide will help you complete the Firebase integration for your GamaProsthetics app.

## Prerequisites

1. **Firebase Project Created**: You should already have created your Firebase project in the Firebase Console.
2. **Flutter SDK**: Make sure you have Flutter installed and configured.
3. **Firebase CLI**: Install the Firebase CLI for easier configuration.

## Step 1: Install Firebase CLI

```bash
npm install -g firebase-tools
firebase login
```

## Step 2: Configure Firebase for Flutter

### For Android

1. In the Firebase Console, go to Project Settings > General tab
2. Scroll down to "Your apps" section
3. Click "Add app" and select Android
4. Enter your Android package name: `com.example.gpv3` (or your actual package name)
5. Download the `google-services.json` file
6. Place it in `android/app/` directory

### For iOS

1. In the Firebase Console, go to Project Settings > General tab
2. Click "Add app" and select iOS
3. Enter your iOS bundle ID: `com.example.gpv3` (or your actual bundle ID)
4. Download the `GoogleService-Info.plist` file
5. Place it in `ios/Runner/` directory

### For Web (if needed)

1. In the Firebase Console, go to Project Settings > General tab
2. Click "Add app" and select Web
3. Register your app and copy the configuration

## Step 3: Generate Firebase Configuration

Run the FlutterFire CLI to generate the configuration:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This will:
- Automatically configure Firebase for your Flutter project
- Generate the `lib/firebase_options.dart` file with your actual configuration
- Update your `pubspec.yaml` if needed

## Step 4: Update Firebase Options

After running `flutterfire configure`, your `lib/firebase_options.dart` file will be automatically generated with the correct configuration for your project.

## Step 5: Enable Authentication

1. In the Firebase Console, go to Authentication > Sign-in method
2. Enable "Email/Password" authentication
3. Optionally enable other sign-in methods as needed

## Step 6: Configure Firestore Security Rules

Since you've already created the Firestore database, you need to update the security rules. Go to Firestore Database > Rules and update with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Users can only access their own prosthetic designs
    match /prostheticDesigns/{designId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.userId;
    }
    
    // Users can only access their own sessions
    match /sessions/{sessionId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.userId;
    }
  }
}
```

## Step 7: Install Dependencies

Run the following command to install all the Firebase dependencies:

```bash
flutter pub get
```

## Step 8: Test the Integration

1. Run your Flutter app: `flutter run`
2. Try creating a new account
3. Test signing in and out
4. Verify that user data is being saved to Firestore

## Data Structure

The app will create the following collections in Firestore:

### Users Collection (`users`)
```json
{
  "uid": "user_id",
  "email": "user@example.com",
  "displayName": "User Name",
  "photoURL": "profile_image_url",
  "createdAt": "timestamp",
  "lastLoginAt": "timestamp",
  "prostheticDesigns": ["design_id_1", "design_id_2"],
  "preferences": {
    "units": "mm",
    "theme": "dark",
    "notifications": true
  }
}
```

### Prosthetic Designs Collection (`prostheticDesigns`)
```json
{
  "userId": "user_id",
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  "status": "completed",
  "designData": {},
  "imageUrls": ["url1", "url2"],
  "measurements": {},
  "pointCloud": [],
  "fusionScript": "script_content",
  "units": "mm"
}
```

### Sessions Collection (`sessions`)
```json
{
  "userId": "user_id",
  "createdAt": "timestamp",
  "sessionData": {}
}
```

## Troubleshooting

### Common Issues

1. **Configuration not found**: Make sure you've run `flutterfire configure` and the `firebase_options.dart` file has the correct values.

2. **Authentication errors**: Verify that Email/Password authentication is enabled in the Firebase Console.

3. **Permission denied**: Check your Firestore security rules and ensure they match the structure above.

4. **Build errors**: Make sure all dependencies are installed with `flutter pub get`.

### Debug Mode

To debug Firebase issues, you can add logging:

```dart
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Enable Firebase logging in debug mode
  if (kDebugMode) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  
  runApp(const GamaProstheticsApp());
}
```

## Next Steps

1. Test the authentication flow
2. Verify data is being saved to Firestore
3. Test the prosthetic design saving functionality
4. Implement additional features like image upload to Firebase Storage

## Support

If you encounter any issues:
1. Check the Firebase Console for any error messages
2. Review the Flutter console output for detailed error information
3. Ensure all configuration files are in the correct locations
4. Verify your Firebase project settings match your app configuration

