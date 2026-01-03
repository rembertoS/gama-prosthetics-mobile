# GamaProsthetics (gpv3)

A Flutter mobile application for controlling and managing robotic prosthetic arms, featuring camera-based 3D scanning, Structure from Motion (SfM) processing, and integration with a Python Flask backend for CAD script generation.

## 🎯 Project Overview

GamaProsthetics is a comprehensive mobile application that enables users to:
- Capture images of limbs using the device camera
- Process images through Structure from Motion (SfM) algorithms
- Generate 3D reconstructions and measurements
- Create prosthetic designs with AI-driven CAD scripting
- Manage prosthetic designs through Firebase integration

## 🏗️ Architecture

This project consists of two main components:

1. **Flutter Mobile App** (`lib/`) - Cross-platform mobile application
   - Dark-themed Material Design UI
   - Camera integration for image capture
   - Firebase Authentication and Firestore integration
   - Real-time backend communication

2. **Python Flask Backend** (`Backend/`) - RESTful API server
   - Structure from Motion (SfM) processing
   - Image validation and processing
   - AI-driven Fusion 360 CAD script generation
   - Prosthetic design pipeline

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (3.9.0 or higher)
- **Python** (3.8 or higher)
- **Xcode** (for iOS development) or **Android Studio** (for Android development)
- **Git**

## 🚀 Quick Start

### Running on iOS Simulator (Easiest)

**Option 1: Use the run script**
```bash
./run_ios.sh
```

**Option 2: Manual steps**
```bash
# 1. Open iOS Simulator
open -a Simulator

# 2. Install Flutter dependencies
flutter pub get

# 3. Run the app
flutter run -d ios
```

**Option 3: Using Xcode**
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select an iOS Simulator from the device dropdown
3. Click Run (▶️)

For more details, see [QUICK_START.md](QUICK_START.md)

### 1. Clone the Repository

```bash
git clone <your-repository-url>
cd gpv3
```

### 2. Set Up Flutter App

```bash
# Install Flutter dependencies
flutter pub get

# Run the app (iOS Simulator)
flutter run -d ios

# Or run on other platforms
flutter run -d macos    # macOS desktop
flutter run -d chrome   # Web browser
```

### 3. Set Up Python Backend

```bash
# Navigate to backend directory
cd Backend

# Create virtual environment
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Run the backend server
python run.py
```

For detailed setup instructions, see [Backend/README.md](Backend/README.md).

## 📱 Features

### Mobile App
- **Authentication**: Firebase-based user authentication
- **Home Screen**: Welcome interface with app overview
- **Scan Page**: Camera integration for capturing limb images
- **Product Page**: Prosthetic arm specifications and details
- **Real-time Backend Connection**: Status monitoring and API communication

### Backend API
- **Health Check**: `/api/health` - Server status endpoint
- **SfM Processing**: `/api/sfm/process` - 3D reconstruction from images
- **Image Validation**: `/api/sfm/validate` - Validate image quality
- **Prosthetic Design**: `/api/prosthetic/design` - Complete design pipeline
- **Measurements**: `/api/prosthetic/measurements` - Extract measurements
- **CAD Scripting**: `/api/prosthetic/script` - Generate Fusion 360 scripts

## 📁 Project Structure

```
gpv3/
├── lib/                          # Flutter app source code
│   ├── models/                  # Data models
│   ├── providers/               # State management (Provider)
│   ├── screens/                 # UI screens
│   │   ├── auth/               # Authentication screens
│   │   ├── home_page.dart      # Home screen
│   │   ├── scan_page.dart      # Camera/scanning screen
│   │   └── product_page.dart   # Product details screen
│   ├── services/                # Backend services
│   │   ├── backend_service.dart
│   │   ├── firebase_service.dart
│   │   └── hybrid_backend_service.dart
│   └── main.dart                # App entry point
├── Backend/                      # Python Flask backend
│   ├── app/
│   │   ├── api/                # API endpoints (blueprints)
│   │   ├── config/             # Configuration
│   │   ├── core/               # Core extensions
│   │   ├── models/             # Data models
│   │   ├── services/           # Business logic
│   │   └── utils/              # Utility functions
│   ├── run.py                   # Application runner
│   ├── requirements.txt        # Python dependencies
│   └── README.md               # Backend documentation
├── android/                      # Android platform files
├── ios/                         # iOS platform files
├── web/                         # Web platform files
├── pubspec.yaml                 # Flutter dependencies
└── README.md                    # This file
```

## 🔧 Configuration

### Firebase Setup

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Follow the instructions in [FIREBASE_SETUP.md](FIREBASE_SETUP.md)
3. Configure Firebase for your platforms (iOS/Android/Web)
4. Update `lib/firebase_options.dart` with your Firebase configuration

### Backend Configuration

The backend uses environment variables for configuration. Create a `.env` file in the `Backend/` directory:

```env
FLASK_HOST=127.0.0.1
FLASK_PORT=5000
FLASK_DEBUG=True
SECRET_KEY=your-secret-key-here
OPENAI_API_KEY=your-openai-api-key-here
```

See [Backend/README.md](Backend/README.md) for more details.

## 🧪 Testing

### Flutter Tests

```bash
flutter test
```

### Backend Tests

```bash
cd Backend
python -m pytest
```

## 📝 Development

### Adding New Features

1. **Flutter**: Add new screens in `lib/screens/`, services in `lib/services/`
2. **Backend**: Add new API endpoints in `Backend/app/api/`, services in `Backend/app/services/`

### Code Style

- Flutter: Follow Dart style guide and use `flutter_lints`
- Python: Follow PEP 8 style guide

## 🐛 Troubleshooting

### Common Issues

**Backend not connecting:**
- Ensure the backend server is running on `localhost:5000`
- Check CORS configuration in `Backend/app/__init__.py`

**Firebase errors:**
- Verify Firebase configuration files are present
- Check that Firebase Authentication is enabled in Firebase Console

**Camera permissions:**
- iOS: Grant camera permissions in Settings > Privacy & Security > Camera
- Android: Grant permissions when prompted

For more troubleshooting tips, see [Backend/README.md](Backend/README.md).

## 📄 License

This project is not currently licensed for public use.

## 👥 Contributing

This project is not accepting contributions at this time.

## 📞 Support

For issues and questions, please refer to the documentation in:
- [Backend/README.md](Backend/README.md) - Backend setup and API documentation
- [FIREBASE_SETUP.md](FIREBASE_SETUP.md) - Firebase configuration guide

## 🙏 Acknowledgments

- Flutter team for the excellent framework
- Firebase for backend services
- OpenCV and other computer vision libraries for SfM processing
