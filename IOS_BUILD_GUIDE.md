# iOS IPA Build Guide for Mosfet2 Camera Monitor

## Important: Building IPA Files

**iOS IPA files can ONLY be built on macOS.** You are currently on Windows, so you'll need a macOS machine to complete the IPA build process.

---

## Prerequisites

Before building on macOS, ensure you have:

- ✅ **macOS 12.0 or later**
- ✅ **Xcode 14.0 or later** (install from App Store)
- ✅ **Flutter SDK** (macOS version)
- ✅ **CocoaPods** (installed via: `sudo gem install cocoapods`)
- ✅ **Apple Developer Account** (for code signing and provisioning profiles)

---

## Step 1: Transfer Project to macOS

Copy the entire `mosfet2` Flutter project to your macOS machine. You can:
- Use a USB drive
- Use cloud storage (Google Drive, Dropbox, etc.)
- Use `scp` or similar file transfer tools

---

## Step 2: Install Dependencies on macOS

On your macOS machine, navigate to the project and run:

```bash
cd path/to/mosfet2
flutter clean
flutter pub get
```

---

## Step 3: Verify iOS Configuration

Confirm all iOS settings are in place:

```bash
flutter doctor -v
```

Ensure Xcode and CocoaPods are properly installed.

---

## Step 4: Set Up Code Signing

### Option A: Automatic Code Signing (Recommended)

1. Open the project in Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. Select **Runner** in the left sidebar
3. Select **Runner** (the app target)
4. Go to **Signing & Capabilities**
5. Check **"Automatically manage signing"**
6. Select your **Team** from the dropdown
7. Ensure your Bundle Identifier is correct (currently: `com.example.mosfet2`)

### Option B: Manual Code Signing

Create provisioning profiles manually in [Apple Developer Portal](https://developer.apple.com):
1. Create an App ID
2. Create provisioning profiles
3. Download and install them in Xcode
4. Configure signing in Xcode project

---

## Step 5: Build the IPA

Once code signing is set up, build the IPA:

```bash
cd path/to/mosfet2
flutter build ipa --release
```

### Build Output

The IPA file will be created at:
```
build/ios/ipa/mosfet2.ipa
```

---

## Step 6: Distribute the IPA

### For TestFlight Distribution (Recommended for Testing):

```bash
# Upload to App Store Connect
xcrun altool --upload-app -f build/ios/ipa/mosfet2.ipa -t ios -u your-apple-id@example.com -p your-app-password
```

Or use Xcode:
1. Open **Xcode → Window → Organizer**
2. Select **Archives**
3. Select your app archive
4. Click **Distribute App**
5. Choose **TestFlight & App Store**
6. Follow the prompts

### For App Store Distribution:

1. Follow the TestFlight steps above
2. In App Store Connect, go to your app
3. Submit for review
4. Once approved, it will be available on the App Store

---

## iOS Configuration Already Set Up

The following configurations have been added to your project:

### Info.plist Permissions:
- ✅ **NSLocalNetworkUsageDescription** - Local network access for camera connection
- ✅ **NSBonjourServices** - Bonjour service discovery
- ✅ **NSCameraUsageDescription** - Camera access for live video
- ✅ **NSMicrophoneUsageDescription** - Audio streaming support

These allow your app to:
- Connect to cameras on local networks
- Access RTSP streams
- Handle HTTP requests to camera IP addresses

---

## Project Configuration

**Current iOS Settings:**
- **Deployment Target:** iOS 12.0+
- **Supported Orientations:** Portrait, Landscape
- **App Name:** Mosfet2 (Camera Monitor)
- **Bundle ID:** com.example.mosfet2

---

## Troubleshooting

### Build Fails - Missing Signing Identity
```bash
# Ensure you have signing certificates
# Try resetting code signing in Xcode:
# 1. Open Xcode
# 2. Preferences → Accounts
# 3. Click "Manage Certificates"
# 4. Create new iOS Development certificate if needed
```

### CocoaPods Error
```bash
cd ios
pod install --repo-update
cd ..
flutter clean
flutter pub get
```

### Media Kit Issues
The app uses `media_kit` for RTSP streaming. If you see media_kit errors:

```bash
flutter clean
flutter pub get
rm -rf ios/Pods ios/Podfile.lock
flutter build ipa
```

### Provisioning Profile Issues
```bash
# Reset Xcode's cache
defaults delete com.apple.dt.Xcode IDESourceTreeDisplayNames
defaults delete com.apple.dt.Xcode IDESourceTreeRepositoryNames
```

---

## Build Parameters

If you need specific build configurations:

```bash
# Debug build (smaller, faster for testing)
flutter build ipa

# Release build (optimized, for App Store)
flutter build ipa --release

# With verbose output
flutter build ipa -v

# Target specific provisioning profile
flutter build ipa --provisioning-profile "your-profile-name"
```

---

## Alternative: Using Codemagic (Cloud Build)

If you don't have access to a macOS machine, you can use **Codemagic** cloud CI/CD service:

1. Push your project to GitHub
2. Go to [codemagic.io](https://codemagic.io)
3. Connect your GitHub account
4. Select this repository
5. Configure build settings for iOS
6. Codemagic will build your IPA automatically

---

## Next Steps

1. **Verify on macOS:** Transfer this project to a macOS machine
2. **Follow Step 2-6:** Complete the build process above
3. **Test on Devices:** Use TestFlight to distribute to test devices
4. **App Store Submission:** When ready, submit to App Store

---

## Notes

- **App Bundle Identifier:** Update `com.example.mosfet2` to your actual bundle ID before submission
- **Privacy Policy:** Add privacy policy URL in App Store Connect
- **Screenshots & Metadata:** Prepare App Store listing materials
- **Version Number:** Update in `pubspec.yaml` as needed

For more information, see:
- [Flutter iOS Deployment](https://flutter.dev/docs/deployment/ios)
- [Apple App Store Guidelines](https://developer.apple.com/app-store/guidelines/)
