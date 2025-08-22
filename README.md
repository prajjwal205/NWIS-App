NWIS (News Workflow Information System) – Flutter App

============================================================
Project Overview
============================================================
This is a mobile module of the News Workflow Information System (NWIS), allowing reporters to:
- 📝 Submit news reports
- 📂 View uploaded content
- 🧾 Track their assignment status

============================================================
Dependencies
============================================================
flutter:
sdk: flutter
http: ^1.2.1
file_picker: ^6.1.1
flutter_secure_storage: ^9.0.0
path_provider: ^2.1.2
video_player: ^2.7.0
share_plus: ^7.2.1
url_launcher: ^6.2.6
intl: ^0.19.0
flutter_svg: ^2.0.10+1
flutter_native_splash: ^2.4.6
flutter_launcher_icons: ^0.14.4

============================================================
Platform Compatibility
============================================================
Android:
- Min SDK 21 = Android 5.0 Lollipop (released in 2014)
- Will NOT install on devices running Android 4.x (KitKat or older)
- Will run on Android 5.0 (Lollipop) and above (up to Android 15)

iOS:
- Requires iOS 11 or newer
- Will NOT run on iPhone 5 or older
- Will run on iPhone 5S, 6, 6 Plus, and newer (iOS 11 → iOS 18)

============================================================
Permissions & Configurations
============================================================
Android (AndroidManifest.xml):
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>

iOS (Info.plist):
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to pick files.</string>
<key>NSCameraUsageDescription</key>
<string>We need access to record videos.</string>
<key>NSMicrophoneUsageDescription</key>
<string>We need access to record audio.</string>

============================================================
Main Files & Purpose
============================================================
main.dart
- App entry point. Launches Splashscreen and routes accordingly.

splashscreen.dart
- Plays animation or branding video → checks login status using SessionManager.

login_screen.dart
- Allows users to log in. Stores JWT token securely on success.

home.dart
- Main dashboard showing assignments, navigation to upload/view pages.

direct_upload_file_page.dart
- Lets users pick and upload documents (via API).

view_direct_uploaded_page.dart
- Displays uploaded files per user with metadata and download options.

session_manager.dart
- Handles secure storage for JWT/user ID, used in auth flow.

api_service.dart
- Handles API calls like login, file upload, fetch uploaded files, etc.

============================================================
Folder Structure
============================================================
lib/
├── main.dart
├── splashscreen.dart
├── login_screen.dart
├── home.dart
├── direct_upload_file_page.dart
├── view_direct_uploaded_page.dart
├── session_manager.dart

============================================================
Testing & Deployment Notes
============================================================
- Android testing is possible on emulator or physical device.
- iOS testing requires macOS + Xcode (or cloud CI like Codemagic/Bitrise).
- Release builds should be signed before publishing.
