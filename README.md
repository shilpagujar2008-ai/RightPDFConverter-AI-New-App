# RightPDF AI Converter

> **Premium Android PDF & AI Document Suite** — Material Design 3, Gemini AI, 25+ tools, Google Play ready.

[![Flutter](https://img.shields.io/badge/Flutter-3.27+-blue?logo=flutter)](https://flutter.dev)
[![Android](https://img.shields.io/badge/Android-SDK%2024+-green?logo=android)](https://developer.android.com)
[![License](https://img.shields.io/badge/License-Proprietary-red)]()

---

## 📱 App Overview

RightPDF AI Converter is a production-ready Android application comparable to Adobe Acrobat, iLovePDF, and Smallpdf. It combines **25+ PDF tools** with **26 AI-powered features** powered by Google Gemini AI.

**Package name:** `com.rightpdf.converter`

---

## ✨ Features

### PDF Tools (25+)
| Convert | Organize | Edit | Security |
|---------|----------|------|----------|
| PDF → Word | Merge PDF | Rotate PDF | Protect PDF |
| Word → PDF | Split PDF | Watermark | Unlock PDF |
| PDF → JPG | Delete Pages | Digital Signature | |
| JPG → PDF | Rearrange Pages | Compress PDF | |

### AI Features (26)
- 🤖 **AI Document Chat** — Chat with any PDF (Gemini AI)
- 📝 **AI Summary** — Instant smart summaries (Brief/Detailed/Executive)
- 🌍 **AI Translation** — 30+ languages shown, 100+ supported
- 📷 **AI OCR** — Extract text from images (Google ML Kit, on-device)
- 📄 **AI Resume Builder** — Generate professional resumes
- ⚖️ **AI Contract Analyzer** — Legal risk analysis
- 📸 **Document Scanner** — Camera-based scanning with edge detection
- ✍️ **Grammar Correction, Cover Letter, Invoice Reader, Handwriting Recognition, Table Extraction, Voice TTS, Smart Search, and more**

### Cloud & Storage
- Google Drive, OneDrive, Dropbox, Box integration
- Auto cloud backup
- Recent files & favorites
- File manager with grid/list views

### Premium UI
- Material Design 3
- Dark / Light / System theme
- Smooth animations (flutter_animate)
- Beautiful onboarding
- Premium subscription paywall

### Security
- Biometric authentication (fingerprint)
- PIN lock
- Privacy mode
- AES-256 file encryption

### Monetization
- Google AdMob (Banner, Interstitial, Rewarded)
- In-App Purchase (Premium Monthly/Yearly, Remove Ads)
- Firebase Analytics + Crashlytics

---

## 🏗️ Architecture

```
lib/
├── main.dart                    # Entry point
├── app.dart                     # App widget, theme, routing
├── firebase_options.dart        # Firebase config (generated)
├── core/
│   ├── constants/               # App constants, Hive keys
│   ├── theme/                   # Material Design 3 light/dark themes
│   ├── navigation/              # go_router setup
│   ├── providers/               # Riverpod providers (theme, etc.)
│   ├── widgets/                 # Shared widgets (ConversionScaffold, MainShell)
│   └── services/                # Ad service, encryption, etc.
└── features/
    ├── home/                    # Dashboard with quick actions
    ├── pdf_tools/               # All 14 PDF conversion/edit tools
    ├── ai_features/             # AI Chat, Summary, OCR, Resume, etc.
    ├── file_manager/            # File browser with search & grid view
    ├── cloud/                   # Cloud storage connections
    ├── settings/                # Theme, security, AI keys, legal pages
    ├── subscription/            # Premium paywall with IAP
    └── onboarding/              # 4-screen animated onboarding
```

**State management:** Riverpod 2 + `riverpod_annotation`  
**Navigation:** go_router with ShellRoute (bottom nav)  
**Storage:** Hive (local prefs), SQLite/Drift (file metadata)  
**AI:** Google Gemini AI (`google_generative_ai` package)  
**OCR:** Google ML Kit (`google_mlkit_text_recognition`, on-device)

---

## 🚀 Quick Start

### Prerequisites

| Tool | Min Version | Install |
|------|------------|---------|
| Flutter | 3.27+ | [flutter.dev/get-started](https://flutter.dev/get-started) |
| Dart | 3.3+ | Bundled with Flutter |
| Android Studio | 2024+ | [developer.android.com/studio](https://developer.android.com/studio) |
| JDK | 17+ | [adoptium.net](https://adoptium.net/) |
| Android SDK | API 35 | Via Android Studio SDK Manager |

### 1. Clone & Setup

```bash
git clone https://github.com/yourname/rightpdf-ai-converter.git
cd rightpdf_ai_converter

# Run the setup script (first time only)
bash scripts/setup.sh
```

### 2. Firebase Setup (Required)

1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Create project → **Add Android app**
3. Package name: `com.rightpdf.converter`
4. Download `google-services.json` → place at `android/app/google-services.json`
5. Install FlutterFire CLI and configure:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This regenerates `lib/firebase_options.dart` automatically.

### 3. Create Keystore (Required for Release)

```bash
keytool -genkey -v \
  -keystore rightpdf_release.jks \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias rightpdf_key \
  -dname "CN=RightPDF AI, OU=Mobile, O=YourCompany, L=City, S=State, C=US"
```

Then copy and fill in `key.properties`:

```bash
cp key.properties.template key.properties
# Edit key.properties with your passwords and path
```

**⚠️ CRITICAL:** Back up `rightpdf_release.jks` and `key.properties` securely.  
Losing the keystore = you cannot update the app on Google Play.

### 4. Configure AdMob (Required for Ads)

1. Create account at [admob.google.com](https://admob.google.com)
2. Create Android app → get App ID
3. Update in `lib/core/constants/app_constants.dart`:
   ```dart
   static const String admobAppId = 'ca-app-pub-XXXXXXXX~XXXXXXXXXX';
   static const String bannerAdUnitId = 'ca-app-pub-XXXXXXXX/XXXXXXXXXX';
   static const String interstitialAdUnitId = 'ca-app-pub-XXXXXXXX/XXXXXXXXXX';
   static const String rewardedAdUnitId = 'ca-app-pub-XXXXXXXX/XXXXXXXXXX';
   ```
4. Also update `android/app/src/main/AndroidManifest.xml` meta-data value.

### 5. Configure Google Gemini AI (For AI Features)

1. Get API key from [ai.google.dev](https://ai.google.dev)
2. Pass it at build time:
   ```bash
   export GEMINI_API_KEY="AIzaSy..."
   flutter build appbundle --dart-define=GEMINI_API_KEY=$GEMINI_API_KEY
   ```
   Or set it in the app's Settings → AI API Key screen (stored in Flutter Secure Storage).

### 6. Build Release AAB

```bash
# Use the build script (recommended)
bash scripts/build_release.sh

# Or manually:
flutter build appbundle --release \
    --dart-define=GEMINI_API_KEY=$GEMINI_API_KEY \
    --obfuscate \
    --split-debug-info=build/app/outputs/symbols
```

Output: `build/app/outputs/bundle/release/app-release.aab`

---

## 📤 Google Play Console Upload

### Required Assets (prepare before uploading)

| Asset | Size | Notes |
|-------|------|-------|
| App icon | 512×512 PNG | No transparency |
| Feature graphic | 1024×500 PNG | Required for Play Store listing |
| Screenshots (phone) | Min 2, max 8 | 16:9 or 9:16 |
| Screenshots (tablet 7") | Optional | Recommended |
| Short description | Max 80 chars | |
| Full description | Max 4000 chars | |

### Upload Steps

1. Go to [play.google.com/console](https://play.google.com/console)
2. **Create app** → App name: "RightPDF AI Converter" → Android → Free → Developer Program Policy confirmation
3. **Production track** → Create new release
4. Upload `build/app/outputs/bundle/release/app-release.aab`
5. Release name: `1.0.0 (1)`
6. Fill release notes (what's new)
7. Complete store listing (description, screenshots, icons)
8. Set content rating (fill questionnaire)
9. Set target audience: Everyone (13+)
10. Set up pricing: Free with in-app purchases
11. **Submit for review** (1-3 days typical)

### Permissions Justification (for Play Console)

| Permission | Justification |
|-----------|---------------|
| `CAMERA` | Document scanning feature requires camera access |
| `READ_MEDIA_IMAGES` | Selecting images for JPG-to-PDF conversion |
| `READ_EXTERNAL_STORAGE` | Accessing PDF files for conversion |
| `WRITE_EXTERNAL_STORAGE` | Saving converted/processed files |
| `USE_BIOMETRIC` | Optional biometric app lock security feature |
| `INTERNET` | AI features, cloud sync, AdMob |
| `FOREGROUND_SERVICE` | Background file processing for large files |

---

## ⚙️ Configuration Reference

### `lib/core/constants/app_constants.dart`

| Constant | What to Change |
|----------|---------------|
| `admobAppId` | Your AdMob App ID |
| `bannerAdUnitId` | Your banner ad unit ID |
| `interstitialAdUnitId` | Your interstitial ad unit ID |
| `rewardedAdUnitId` | Your rewarded ad unit ID |
| `privacyPolicyUrl` | Your Privacy Policy URL |
| `termsUrl` | Your Terms & Conditions URL |
| `supportEmail` | Your support email |

### `android/app/build.gradle`

| Setting | Value |
|---------|-------|
| `applicationId` | `com.rightpdf.converter` (change for white-label) |
| `minSdk` | 24 (Android 7.0+) |
| `targetSdk` | 35 (Android 15) |
| `versionCode` | Increment on every Play Store release |
| `versionName` | Semantic version string |

---

## 🔧 Development Commands

```bash
# Run on connected device
flutter run

# Run in release mode
flutter run --release

# Hot reload (in debug)
r

# Regenerate code (Riverpod, JSON serialization)
dart run build_runner build --delete-conflicting-outputs

# Watch mode for code generation
dart run build_runner watch --delete-conflicting-outputs

# Run tests
flutter test

# Analyze code
flutter analyze

# Check for dependency updates
flutter pub outdated

# Build debug APK (for testing)
flutter build apk --debug

# Build release AAB
flutter build appbundle --release
```

---

## 🛠️ Adding New PDF Operations

The `ConversionScaffold` widget provides a ready-made UI for any file conversion. To add a new tool:

1. Create a new page in `lib/features/pdf_tools/presentation/pages/`
2. Use `ConversionScaffold` as the base widget
3. Add a route in `lib/core/navigation/app_router.dart`
4. Add to the tool list in `lib/features/pdf_tools/presentation/pages/pdf_tools_page.dart`

Example:
```dart
class MyNewToolPage extends ConsumerStatefulWidget {
  @override
  Widget build(BuildContext context) => ConversionScaffold(
    title: 'My Tool',
    icon: Icons.my_icon,
    gradient: AppTheme.primaryGradient,
    onPickFile: _pickFile,
    onConvert: _convert,
    // ... etc
  );
}
```

---

## 🔐 Security Notes

- All API keys are passed via `--dart-define` at build time (never hardcoded)
- File content is NOT permanently stored on servers
- Cloud credentials use OAuth 2.0 (no password storage)
- Biometric authentication uses Android Keystore
- Release builds use ProGuard obfuscation
- Network security config enforces HTTPS-only

---

## 📦 Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `go_router` | Navigation |
| `google_generative_ai` | Gemini AI integration |
| `google_mlkit_text_recognition` | On-device OCR |
| `syncfusion_flutter_pdf` | PDF reading/writing |
| `syncfusion_flutter_pdfviewer` | PDF display |
| `google_mobile_ads` | AdMob integration |
| `in_app_purchase` | Google Play subscriptions |
| `firebase_core/auth/crashlytics` | Firebase services |
| `local_auth` | Biometric authentication |
| `hive_flutter` | Fast local key-value storage |
| `flutter_animate` | Smooth animations |
| `hand_signature` | Digital signature pad |
| `file_picker` | File selection |
| `share_plus` | Android sharing |
| `flutter_tts` | Text-to-speech |
| `cunning_document_scanner` | Camera document scanning |

---

## 📋 Syncfusion License

Some PDF features use **Syncfusion Flutter packages**. These require a license for commercial use.

- **Community License:** Free for companies/individuals with revenue < $1M/year
- Get license: [syncfusion.com/products/communitylicense](https://www.syncfusion.com/products/communitylicense)
- Add to `main.dart`:
  ```dart
  SfLicenseKey.registerLicenseKey('YOUR_SYNCFUSION_LICENSE_KEY');
  ```

---

## 🤝 Third-Party Services Setup Summary

| Service | Required? | Where to Get |
|---------|-----------|-------------|
| Firebase | ✅ Yes | [console.firebase.google.com](https://console.firebase.google.com) |
| AdMob | ✅ Yes (for ads) | [admob.google.com](https://admob.google.com) |
| Google Gemini AI | ✅ Yes (for AI) | [ai.google.dev](https://ai.google.dev) |
| Syncfusion | ✅ Yes (for PDF) | [syncfusion.com](https://syncfusion.com) |
| Google Play Console | ✅ Yes | [play.google.com/console](https://play.google.com/console) ($25 one-time) |
| Google Sign-In | Optional | Via Firebase |
| Dropbox/OneDrive | Optional | Their developer portals |

---

## 📄 License

This project is proprietary. All rights reserved.

© 2025 RightPDF AI Converter
