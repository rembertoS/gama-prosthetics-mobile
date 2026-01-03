# GamaProsthetics - Complete Application Setup

This guide will walk you through setting up and running the complete GamaProsthetics application, including both the Python backend and Flutter mobile app.

## 🎯 What You'll Get

- **Flutter Mobile App**: Dark-themed UI with camera integration
- **Python Backend**: Structure from Motion (SfM) processing, AI-driven CAD scripting
- **Real-time Integration**: Live communication between app and backend
- **3D Reconstruction**: Process images to extract prosthetic measurements

## 📋 Prerequisites

Before starting, ensure you have:

- **Python 3.8+** installed
- **Flutter SDK** installed and configured
- **Xcode** (for iOS development) or **Android Studio** (for Android)
- **Git** (for cloning the repository)

## 🚀 Step-by-Step Setup

### Step 1: Clone and Navigate to Project

```bash
# If you haven't already cloned the repository
git clone <your-repository-url>
cd gpv3
```

### Step 2: Set Up Python Backend

1. **Navigate to Backend directory:**
   ```bash
   cd Backend
   ```

2. **Create a virtual environment (recommended):**
   ```bash
   # On macOS/Linux:
   python3 -m venv venv
   source venv/bin/activate
   
   # On Windows:
   python -m venv venv
   venv\Scripts\activate
   ```

3. **Install Python dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Start the backend server:**
   ```bash
   python run.py
   ```

   You should see output like:
   ``
   Starting GamaProsthetics backend server...
   Host: 127.0.0.1
   Port: 5000
   Debug: True
   Environment: development
   * Running on http://127.0.0.1:5000
   ```

5. **Verify backend is running:**
   - Open your browser and go to: `http://localhost:5000/api/health`
   - You should see a JSON response indicating the server is healthy

### Step 3: Set Up Flutter App

1. **Open a new terminal window** (keep the backend running in the first one)

2. **Navigate to the Flutter project root:**
   ```bash
   cd gpv3  # (or wherever your project is located)
   ```

3. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

4. **Check available devices:**
   ```bash
   flutter devices
   ```

   You should see available simulators/devices like:
   ```
   Found 2 connected devices:
     macOS (desktop) • macos  • darwin-arm64
     Chrome (web)    • chrome • web-javascript
   ```

### Step 4: Run the Flutter App

Choose one of these options:

#### Option A: iOS Simulator (Recommended)
```bash
# Open iOS Simulator first
open -a Simulator

# Then run the app
flutter run
```

#### Option B: macOS Desktop
```bash
flutter run -d macos
```

#### Option C: Web Browser
```bash
flutter run -d chrome
```

### Step 5: Test the Complete Integration

1. **Launch the app** - you should see the GamaProsthetics home screen with dark theme

2. **Navigate to the "Scan" tab** (camera icon in bottom navigation)

3. **Check backend connection:**
   - Look for "Backend server connected" in green at the top
   - If it shows "Backend server offline" in red, make sure your Python backend is running

4. **Test image capture:**
   - Tap "Capture First Image" and take a photo
   - Tap "Capture Second Image" and take another photo from a different angle
   - Both image previews should appear

5. **Process with SfM:**
   - Tap "Send to Backend" button
   - Wait for processing (you'll see a loading indicator)
   - A results dialog should appear showing 3D extents and measurements

## 🔧 Troubleshooting

### Backend Issues

**Problem**: "Backend server offline" in the app
**Solution**: 
- Make sure the Python backend is running (`python run.py`)
- Check that it's running on `localhost:5000`
- Verify in browser: `http://localhost:5000/api/health`

**Problem**: "Port already in use" error
**Solution**:
```bash
# Kill any process using port 5000
lsof -ti:5000 | xargs kill -9

# Or use a different port
export FLASK_PORT=5001
python run.py
```

**Problem**: Python dependencies not installing
**Solution**:
```bash
# Upgrade pip first
pip install --upgrade pip

# Install dependencies with verbose output
pip install -r requirements.txt -v
```

### Flutter Issues

**Problem**: "No devices found"
**Solution**:
```bash
# Check Flutter doctor
flutter doctor

# Install missing dependencies (iOS)
sudo xcode-select --install

# Install missing dependencies (Android)
# Open Android Studio and install Android SDK
```

**Problem**: App crashes on camera access
**Solution**:
- For iOS: Grant camera permissions in Settings > Privacy & Security > Camera
- For Android: Grant camera permissions when prompted

**Problem**: Layout overflow warnings
**Solution**: These are just warnings and don't affect functionality. The app will work correctly.

## 🎉 Success!

If everything is working correctly, you should be able to:

1. ✅ See the dark-themed GamaProsthetics app
2. ✅ Navigate between Home, Scan, and Product tabs
3. ✅ See "Backend server connected" in the Scan tab
4. ✅ Capture two images with the camera
5. ✅ Process them with real SfM algorithms
6. ✅ View 3D reconstruction results

## 📱 App Features

- **Home Page**: Welcome screen with app overview
- **Scan Page**: Camera integration with real backend processing
- **Product Page**: Prosthetic arm product details and specifications

## 🔗 API Endpoints

Your backend provides these endpoints:
- `GET /api/health` - Health check
- `POST /api/sfm/process` - SfM processing
- `POST /api/sfm/validate` - Image validation
- `POST /api/prosthetic/design` - Complete design pipeline
- `POST /api/prosthetic/measurements` - Extract measurements
- `POST /api/prosthetic/script` - Generate Fusion 360 scripts

## 🚀 Next Steps

Once everything is running:
1. Try different image pairs for SfM processing
2. Explore the product specifications
3. Add baseline measurements for more accurate scaling
4. Extend the app with additional features as needed

## 📁 Project Structure

```
gpv3/
├── Backend/                    # Python Flask backend
│   ├── app/
│   │   ├── api/               # API endpoints (blueprints)
│   │   ├── config/            # Configuration files
│   │   ├── core/              # Core extensions
│   │   ├── models/            # Data models
│   │   ├── services/          # Business logic services
│   │   └── utils/             # Utility functions
│   ├── run.py                 # Application runner
│   ├── requirements.txt       # Python dependencies
│   └── README.md             # This file
├── lib/                       # Flutter app source code
│   ├── models/               # Data models
│   ├── screens/              # UI screens
│   ├── services/             # Backend service
│   └── main.dart             # App entry point
└── pubspec.yaml              # Flutter dependencies
```

## ⚙️ Configuration

The backend uses environment variables for configuration. Create a `.env` file in the `Backend/` directory with the following variables:

```env
# Flask Configuration
FLASK_HOST=127.0.0.1
FLASK_PORT=5000
FLASK_DEBUG=True
FLASK_ENV=development

# Secret Key (CHANGE THIS IN PRODUCTION!)
# Generate a secure random key: python -c "import secrets; print(secrets.token_hex(32))"
SECRET_KEY=dev-secret-key-change-in-production

# OpenAI API Key (optional, for AI features)
OPENAI_API_KEY=your-openai-api-key-here

# Logging
LOG_LEVEL=INFO

# CORS Origins (comma-separated list)
CORS_ORIGINS=*
```

**Note:** The `.env` file is gitignored for security. Copy the template above and create your own `.env` file with your actual values.

## 🔧 Development Tips

### Adding New API Endpoints

1. Create a new blueprint in `Backend/app/api/`
2. Register the blueprint in `Backend/app/__init__.py`
3. Add corresponding service logic in `Backend/app/services/`
4. Update the Flutter `BackendService` class to use the new endpoint

### Flutter App Customization

- **Theme**: Modify colors in `lib/main.dart`
- **Screens**: Add new screens in `lib/screens/`
- **API Integration**: Extend `lib/services/backend_service.dart`
- **Models**: Add new data models in `lib/models/`

## 📝 Logs and Debugging

- **Backend logs**: Check `Backend/logs/app.log` for server-side issues
- **Flutter logs**: Use `flutter logs` command to see app logs
- **Network debugging**: Use browser dev tools to inspect API calls
