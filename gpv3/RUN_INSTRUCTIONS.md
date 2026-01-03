# How to Run GamaProsthetics App

## 🎯 Simplest Way to Run

### For iOS Simulator (Recommended)

**Just run this one command:**
```bash
./run_ios.sh
```

That's it! The script will:
1. ✅ Open iOS Simulator if needed
2. ✅ Check Flutter dependencies
3. ✅ Launch the app automatically

---

## 📱 Alternative Methods

### Method 1: Flutter Command Line
```bash
# Open simulator
open -a Simulator

# Run the app
flutter run -d ios
```

### Method 2: Xcode
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select "iPhone 16 Pro" (or any simulator) from the device dropdown
3. Press `Cmd + R` or click the Run button

### Method 3: VS Code / Your IDE
1. Open the project folder
2. Select the iOS Simulator as the target device
3. Press F5 or click Run

---

## 🔧 First Time Setup

If this is your first time running the app:

```bash
# 1. Get Flutter dependencies
flutter pub get

# 2. Install iOS pods (if needed)
cd ios
pod install
cd ..

# 3. Run the app
flutter run -d ios
```

---

## 🐛 Troubleshooting

### Simulator won't open?
```bash
# Manually open Simulator
open -a Simulator

# Or boot a specific device
xcrun simctl boot "iPhone 16 Pro"
```

### Build errors?
```bash
# Clean and rebuild
flutter clean
flutter pub get
cd ios && pod install && cd ..
flutter run -d ios
```

### App crashes on startup?
- The app uses Firebase - check `lib/firebase_options.dart` has valid config
- For testing, placeholder values should work but some features may be limited

### Can't find simulator?
```bash
# List available simulators
xcrun simctl list devices available

# Boot one
xcrun simctl boot "iPhone 16 Pro"
```

---

## ✅ What You Should See

1. **Login Screen** - Dark themed authentication screen
2. **Home Page** - After login, you'll see the main home screen
3. **Bottom Navigation** - Three tabs:
   - 🏠 Home
   - 📷 Scan (camera features)
   - 🏥 Product (product details)

---

## 🚀 Running with Backend (Optional)

To test full functionality with the Python backend:

**Terminal 1 - Backend:**
```bash
cd Backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python run.py
```

**Terminal 2 - Flutter App:**
```bash
./run_ios.sh
```

The backend runs on `http://localhost:5000` and the app will connect automatically.

---

## 📝 Notes

- **First build takes longer** - Subsequent builds are much faster
- **Hot reload works** - Press `r` in the terminal to hot reload
- **Hot restart** - Press `R` for full restart
- **Quit app** - Press `q` in the terminal

---

## 🎉 Success!

If you see the app running in the iOS Simulator, you're all set! The app is working correctly.

