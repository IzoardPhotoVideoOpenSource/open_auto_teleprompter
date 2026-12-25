# Android build requirements and runtime compatibility

Open Auto Teleprompter uses three Android SDK settings to determine which APIs are available when building, which Android behaviour rules apply, and the earliest Android version on which the APK can be installed.

## SDK configuration

The effective settings come from the Flutter SDK and [Android Gradle configuration](../../android/app/build.gradle.kts).

| Setting | Value | Purpose |
| --- | --- | --- |
| `compileSdk` | 37 (Android 17) | API level used to compile the application. |
| `targetSdk` | 36 (Android 16) | Android behaviour and compatibility rules targeted by the application. |
| `minSdk` | 24 (Android 7.0) | Earliest Android API level eligible to install the APK. |

The locked permission_handler_android 14.1.1 dependency requires compile SDK 37 or later. The Gradle configuration uses `maxOf(flutter.compileSdkVersion, 37)` to meet this requirement and accommodate a higher Flutter default. Flutter supplies the minimum and target SDK values.

## Building on a development machine

Install Android SDK Platform 37 (or the higher platform selected by the configuration) using Android Studio's SDK Manager. Use the project's Flutter SDK and committed dependency lockfile.

From the repository root:

```sh
flutter doctor -v
flutter pub get
flutter build apk --debug
```

For official release builds, follow [Android release signing and key custody](android-release-signing.md). This explains the signing inputs, artifact verification and archive procedure.

The Android SDK and Flutter tools are needed on the development machine. Users install the resulting APK directly on their phones.

## Runtime requirements

The APK supports installation from Android 7.0 (API 24) and includes ARM64, ARMv7 and x86-64 native libraries.

The transparent overlay requires Android 11 (API 30) or later, on a device Android does not classify as low-RAM, with display-over-other-apps permission granted. Android 13 (API 33) and later also require notification runtime consent.

See [Android release qualification and compatibility](android-release-qualification.md) for the tested device, OS, processor and microphone configurations. The [user guide](../user/getting-started/android.md) explains installation and permission setup.

## When dependencies or Flutter change

Review compile, target and minimum SDK settings independently. An increase in the compile SDK to satisfy a dependency need not change the minimum or target SDK. Review the compatibility implications of changes to either runtime setting, including changes inherited from Flutter.

After a change, check the effective SDK values in the merged manifest or packaged APK, validate the build and relevant runtime behaviour, and update the build requirements, user guide and qualification records as appropriate.
