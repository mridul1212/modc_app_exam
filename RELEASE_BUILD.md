# MODC EXAM — Release APK Build Guide

## Quick Build

```bash
cd d:\App\modc_project
flutter pub get
flutter build apk --release
```

**Output file:**
```
build/app/outputs/flutter-apk/app-release.apk
```

---

## App Info

| Item | Value |
|------|-------|
| App name | MODC EXAM |
| Package ID | `com.modc.exam` |
| Version | `1.0.0` (code: 1) |

---

## Release Signing

Release APK is signed with a keystore in this project:

| File | Purpose |
|------|---------|
| `android/key.properties` | Keystore passwords (do not share) |
| `android/app/modc-release-key.jks` | Release signing key |

**Default keystore password:** `modc2026`  
**Key alias:** `modc`

> Change these passwords before publishing to production. Keep the `.jks` file safe — you need it for all future app updates.

### Generate a new keystore (optional)

```bash
keytool -genkey -v -keystore android/app/modc-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias modc -storepass YOUR_PASSWORD -keypass YOUR_PASSWORD -dname "CN=MODC EXAM, OU=MODC, O=MODC, L=Dhaka, ST=Dhaka, C=BD"
```

Then update `android/key.properties` with your passwords.

---

## Build Variants

### Standard release APK (all devices)
```bash
flutter build apk --release
```

### Split APK per CPU (smaller file size)
```bash
flutter build apk --release --split-per-abi
```

Output:
- `app-armeabi-v7a-release.apk`
- `app-arm64-v8a-release.apk`
- `app-x86_64-release.apk`

### App Bundle (Google Play Store)
```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

---

## Before Release Checklist

1. Update API URL in `lib/config/api_config.dart` if server IP changed
2. Test login, exam, submit on a real device
3. Update version in `pubspec.yaml`:
   ```yaml
   version: 1.0.1+2
   ```
4. Run `flutter build apk --release`
5. Install and test the APK on phone:
   ```bash
   flutter install --release
   ```

---

## Install APK on Phone

1. Copy `app-release.apk` to the phone
2. Enable **Install unknown apps** for your file manager
3. Open the APK and install

Or via USB:
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Kotlin cache error | Run `flutter clean`, then build again |
| Keystore not found | Run keystore generation command above |
| Cleartext HTTP blocked | Already enabled in `AndroidManifest.xml` |
| App not connecting to API | Phone must be on same network as `192.168.10.4` |

---

## Files Changed for Release

- `android/app/build.gradle.kts` — release signing config
- `android/key.properties` — keystore credentials (gitignored)
- `android/app/modc-release-key.jks` — signing key (gitignored)
