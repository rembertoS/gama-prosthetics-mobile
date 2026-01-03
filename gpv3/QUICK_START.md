# Quick Start Guide

## Running the App on iOS Simulator

### Option 1: Using the Run Script (Easiest)
```bash
./run_ios.sh
```

### Option 2: Manual Steps
```bash
# 1. Open iOS Simulator
open -a Simulator

# 2. Get dependencies (first time only)
flutter pub get

# 3. Run the app
flutter run -d ios
```

### Option 3: Using Xcode
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select an iOS Simulator from the device dropdown
3. Click the Run button (▶️)

## Running the Backend (Optional)

If you want to test the full integration with the Python backend:

```bash
# 1. Navigate to backend directory
cd Backend

# 2. Create virtual environment (first time only)
python3 -m venv venv
source venv/bin/activate

# 3. Install dependencies (first time only)
pip install -r requirements.txt

# 4. Run the backend server
python run.py
```

The backend will run on `http://localhost:5000`

## Troubleshooting

### Simulator not showing up?
```bash
# List available simulators
xcrun simctl list devices available

# Boot a specific simulator
xcrun simctl boot "iPhone 16 Pro"
```

### Flutter dependencies issues?
```bash
flutter clean
flutter pub get
```

### iOS build issues?
```bash
cd ios
pod install
cd ..
flutter run -d ios
```

### App crashes on startup?
- Check that `lib/firebase_options.dart` has valid Firebase configuration (or placeholder values)
- Ensure you have internet connection for Firebase initialization

## What to Expect

1. **Login Screen**: You'll see the authentication screen first
2. **Home Page**: After login (or if already authenticated), you'll see the home screen
3. **Navigation**: Use the bottom navigation bar to switch between:
   - 🏠 Home
   - 📷 Scan (camera functionality)
   - 🏥 Product (product details)

## Notes

- The app uses Firebase for authentication - you may need to configure Firebase if you want full functionality
- Camera features require camera permissions (granted automatically on simulator)
- Backend connection status is shown in the Scan tab

