#!/bin/bash
# =============================================================================
# RightPDF AI Converter — Release Build Script
# Produces a signed Android App Bundle (.aab) ready for Google Play Console.
# =============================================================================

set -e

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║       RightPDF AI — Release AAB Build                       ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# --- Pre-flight checks ---
echo "▶  Pre-flight checks..."

if [ ! -f "key.properties" ]; then
    echo "❌ key.properties not found!"
    echo "   Run: cp key.properties.template key.properties"
    echo "   Then fill in your keystore details."
    exit 1
fi

if [ ! -f "android/app/google-services.json" ]; then
    echo "❌ android/app/google-services.json not found!"
    echo "   See README.md → Firebase Setup for instructions."
    exit 1
fi

KEYSTORE_FILE=$(grep "storeFile" key.properties | cut -d'=' -f2)
if [ ! -f "$KEYSTORE_FILE" ] && [ ! -f "android/$KEYSTORE_FILE" ]; then
    echo "⚠️  Keystore file not found at: $KEYSTORE_FILE"
    echo "   Creating a new keystore..."
    keytool -genkey -v \
        -keystore rightpdf_release.jks \
        -keyalg RSA \
        -keysize 2048 \
        -validity 10000 \
        -alias rightpdf_key \
        -dname "CN=RightPDF AI, OU=Mobile, O=RightPDF, L=City, S=State, C=US"
    echo "✅ New keystore created: rightpdf_release.jks"
    echo "   ⚠️  BACKUP THIS FILE IMMEDIATELY - you cannot update the app without it!"
fi

echo "✅ Pre-flight checks passed"

# --- Clean previous builds ---
echo ""
echo "▶  Cleaning previous build artifacts..."
flutter clean
echo "✅ Clean complete"

# --- Get dependencies ---
echo ""
echo "▶  Getting Flutter packages..."
flutter pub get
echo "✅ Packages ready"

# --- Code generation ---
echo ""
echo "▶  Running code generation..."
dart run build_runner build --delete-conflicting-outputs
echo "✅ Code generation complete"

# --- Run tests (optional — comment out to skip) ---
# echo ""
# echo "▶  Running tests..."
# flutter test
# echo "✅ Tests passed"

# --- Build the AAB ---
echo ""
echo "▶  Building release Android App Bundle..."
echo "   This may take 3-5 minutes..."
echo ""

flutter build appbundle \
    --release \
    --dart-define=GEMINI_API_KEY="${GEMINI_API_KEY:-}" \
    --dart-define=OPENAI_API_KEY="${OPENAI_API_KEY:-}" \
    --obfuscate \
    --split-debug-info=build/app/outputs/symbols

BUILD_STATUS=$?

if [ $BUILD_STATUS -ne 0 ]; then
    echo ""
    echo "❌ Build failed! Check the error above."
    exit 1
fi

# --- Locate output ---
AAB_PATH="build/app/outputs/bundle/release/app-release.aab"

if [ -f "$AAB_PATH" ]; then
    AAB_SIZE=$(du -sh "$AAB_PATH" | cut -f1)
    echo ""
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                  ✅ BUILD SUCCESSFUL! 🎉                    ║"
    echo "╠══════════════════════════════════════════════════════════════╣"
    echo "║  Output: $AAB_PATH"
    echo "║  Size:   $AAB_SIZE"
    echo "╠══════════════════════════════════════════════════════════════╣"
    echo "║  Google Play Upload Steps:                                   ║"
    echo "║  1. Go to: https://play.google.com/console                  ║"
    echo "║  2. Create app → Package: com.rightpdf.aiconverter          ║"
    echo "║  3. Production → Create new release                         ║"
    echo "║  4. Upload: $AAB_PATH            ║"
    echo "║  5. Fill release notes & submit for review                  ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo ""
else
    echo "❌ AAB not found at expected path: $AAB_PATH"
    exit 1
fi
