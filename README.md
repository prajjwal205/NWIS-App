# NWIS (News Workflow Information System) – Flutter App

## 📌 Project Overview
NWIS is a mobile module of the News Workflow Information System designed for reporters to efficiently manage news assignments and content.

### Key Capabilities
- 📝 Submit news reports
- 📂 View uploaded content
- 🧾 Track assignment status

---

## 🛠️ Tech Stack & Dependencies

- Flutter (SDK)
- http: ^1.2.1
- file_picker: ^6.1.1
- flutter_secure_storage: ^9.0.0
- path_provider: ^2.1.2
- video_player: ^2.7.0
- share_plus: ^7.2.1
- url_launcher: ^6.2.6
- intl: ^0.19.0
- flutter_svg: ^2.0.10+1

---

## 📱 Platform Compatibility

### Android
- Minimum SDK: 21 (Android 5.0 – Lollipop)
- Supported: Android 5.0 → Android 15
- Not supported: Android 4.x and below

### iOS
- Minimum Version: iOS 11
- Supported devices: iPhone 5S and newer
- Supported versions: iOS 11 → iOS 18

---

## 🔐 Permissions & Configuration

### Android
- Configured in `AndroidManifest.xml`

### iOS (`Info.plist`)
- `NSPhotoLibraryUsageDescription`
- `NSCameraUsageDescription`
- `NSMicrophoneUsageDescription`

---
---

## 📄 File Responsibilities

- **main.dart** – App entry point and route handling
- **splashscreen.dart** – Branding animation and session check
- **login_screen.dart** – Authentication and secure token storage
- **home.dart** – Dashboard and navigation
- **direct_upload_file_page.dart** – File upload via API
- **view_direct_uploaded_page.dart** – View uploaded content
- **session_manager.dart** – JWT & user session handling
- **api_service.dart** – API integrations

---

## 🧪 Testing & Deployment

- Android: Emulator or physical device
- iOS: macOS + Xcode or CI tools (Codemagic / Bitrise)
- Release builds must be properly signed

## 📂 Project Structure

