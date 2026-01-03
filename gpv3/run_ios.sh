#!/bin/bash

# Simple script to run GamaProsthetics app on iOS Simulator
# Usage: ./run_ios.sh

echo "🚀 Starting GamaProsthetics on iOS Simulator..."

# Open Simulator if not already open
if ! pgrep -x "Simulator" > /dev/null; then
    echo "📱 Opening iOS Simulator..."
    open -a Simulator
    sleep 8
fi

# Boot iPhone 16 Pro if not already booted
echo "📱 Ensuring iPhone 16 Pro is booted..."
xcrun simctl boot "iPhone 16 Pro" 2>/dev/null || true

# Wait for simulator to be ready
sleep 3

# Get Flutter dependencies
echo "📦 Checking Flutter dependencies..."
flutter pub get

# Run on iOS - explicitly select the device
echo "▶️  Launching app on iPhone 16 Pro..."
flutter run -d "iPhone 16 Pro"

