# Flutter Android Build Troubleshooting Guide

## Problem: JDK Version Mismatch
**Error**: `Error while executing process ... java\21\bin\jmod.exe`

### Root Cause
Gradle is trying to use Java 21 from VS Code extension, but Android SDK only supports up to Java 17.

### Solution Applied
1. **Set compileSdk to 34** (instead of 35 which requires Java 21)
2. **Set Java version to 17** in `build.gradle.kts`
3. **Configured JDK home** in `gradle.properties` to use Java 23 (compatible fallback)
4. **Disabled caching** to prevent metadata corruption

## Configuration Files Modified

### android/gradle.properties
```properties
org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError -XX:+IgnoreUnrecognizedVMOptions
android.useAndroidX=true
android.enableJetifier=true
android.suppressUnsupportedCompileSdkWarning=true
org.gradle.caching=false
org.gradle.parallel=false
org.gradle.java.home=C:\\Program Files\\Java\\jdk-23
```

### android/app/build.gradle.kts
```gradle-kotlin-dsl
android {
    namespace = "com.example.mosfet2"
    compileSdk = 34  # Changed from flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"
    
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.mosfet2"
        minSdk = 21  # Changed from flutter.minSdkVersion
        targetSdk = 34  # Changed from flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
}
```

## Build Commands

### Fresh Build (Recommended)
```bash
flutter clean
flutter pub get
flutter build apk --debug --no-shrink
```

### If Cache Issues Persist
```bash
# Delete gradle cache
cd %USERPROFILE%
for /d %i in (.gradle\*) do rd /s /q "%i" 2>nul

# Then rebuild
cd C:\Users\hp\Documents\Flutter\mosfet2
flutter build apk --debug
```

## Dependencies Modified
- **Removed**: `webview_flutter` (was causing complex Android compilation)
- **Kept**: `flutter_mjpeg`, `media_kit`, `dio`, `xml`

## Output Location
After successful build, APK will be at:
```
build/app/outputs/flutter-apk/app-debug.apk
```

## Alternative: Build Release APK
```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Notes
- Android SDK API 34 is stable and widely supported
- Java 17 is the recommended version for Android development
- If Java 23 causes issues, you can downgrade to Java 17 manually
- Build times may be longer due to disabled parallel compilation
