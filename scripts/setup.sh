#!/bin/bash
# =============================================================================
# RightPDF AI Converter — One-Time Setup Script
# Run this ONCE after cloning the project.
# =============================================================================

set -e

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║          RightPDF AI Converter — Project Setup               ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# --- 1. Check Flutter installation ---
echo "▶  Checking Flutter installation..."
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found. Install from: https://docs.flutter.dev/get-started/install"
    exit 1
fi
flutter --version
echo "✅ Flutter found"

# --- 2. Check Java ---
echo ""
echo "▶  Checking Java (JDK 17+)..."
if ! command -v java &> /dev/null; then
    echo "❌ Java not found. Install JDK 17 from: https://adoptium.net/"
    exit 1
fi
java -version
echo "✅ Java found"

# --- 3. Install Flutter dependencies ---
echo ""
echo "▶  Installing Flutter packages..."
flutter pub get
echo "✅ Packages installed"

# --- 4. Generate code (Riverpod, etc.) ---
echo ""
echo "▶  Running code generation (build_runner)..."
dart run build_runner build --delete-conflicting-outputs
echo "✅ Code generation complete"

# --- 5. Setup signing (key.properties) ---
echo ""
echo "▶  Setting up signing configuration..."
if [ ! -f "key.properties" ]; then
    cp key.properties.template key.properties
    echo "⚠️  Created key.properties from template."
    echo "    Please edit it with your actual keystore values."
    echo "    See the README for keystore creation instructions."
else
    echo "✅ key.properties already exists"
fi

# --- 6. Setup Firebase ---
echo ""
echo "▶  Firebase setup..."
if [ ! -f "android/app/google-services.json" ]; then
    echo "⚠️  google-services.json not found!"
    echo "    1. Go to: https://console.firebase.google.com"
    echo "    2. Create project → Add Android app"
    echo "    3. Package name: com.rightpdf.aiconverter"
    echo "    4. Download google-services.json"
    echo "    5. Place at: android/app/google-services.json"
    echo "    6. Run: dart pub global activate flutterfire_cli"
    echo "           flutterfire configure"
    echo "    This regenerates lib/firebase_options.dart"
else
    echo "✅ google-services.json found"
fi

# --- 7. Setup local.properties ---
echo ""
echo "▶  Android SDK configuration..."
if [ ! -f "android/local.properties" ]; then
    cp android/local.properties.template android/local.properties
    echo "⚠️  Created android/local.properties"
    echo "    Update with your Android SDK path:"
    FLUTTER_PATH=$(which flutter | sed 's|/bin/flutter||')
    ANDROID_HOME="${HOME}/Library/Android/sdk"
    if [ -d "$ANDROID_HOME" ]; then
        sed -i.bak "s|/path/to/your/Android/Sdk|${ANDROID_HOME}|g" android/local.properties
        echo "    Auto-detected Android SDK: $ANDROID_HOME"
    fi
    sed -i.bak "s|/path/to/your/flutter|${FLUTTER_PATH}|g" android/local.properties
    echo "    Auto-set Flutter path: $FLUTTER_PATH"
    rm -f android/local.properties.bak
else
    echo "✅ android/local.properties already exists"
fi

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    Setup Complete! 🎉                        ║"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║  Next steps:                                                  ║"
echo "║  1. Configure Firebase (see ⚠️  above if needed)             ║"
echo "║  2. Edit key.properties with your keystore                   ║"
echo "║  3. Run: bash scripts/build_release.sh                       ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
