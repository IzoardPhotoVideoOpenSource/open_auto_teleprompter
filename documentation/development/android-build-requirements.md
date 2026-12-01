# Android build requirements and runtime compatibility

This document distinguishes the Android SDK needed to build Open Auto Teleprompter
from the Android versions on which the packaged application can be installed,
the requirements of individual features and actual device validation.

## Current SDK configuration (Issue #46, 2026-11-30)

The source of truth is [android/app/build.gradle.kts](../../android/app/build.gradle.kts)
and the effective SDK values supplied by the project's Flutter toolchain.

| Setting | Effective value | Meaning |
| --- | --- | --- |
| `compileSdk` | 37 (Android 17 API) | Compile-time API level; developers need the corresponding SDK platform installed. |
| `targetSdk` | 36 (Android 16 API) | Targeted Android behaviour and compatibility rules, not a maximum supported OS version. |
| `minSdk` | 24 (Android 7.0 API) | Android installation floor; not a claim of tested or supported operation on every version from this level. |

The locked `permission_handler_android` 14.1.1 requires compile SDK 37 or
later. The app uses `maxOf(flutter.compileSdkVersion, 37)` so that the
dependency requirement is met without preventing a newer Flutter default.
Minimum and target SDK remain supplied by Flutter; the successful Issue #46
debug build's merged manifest and both Issue #15 production APKs confirm
24 and 36 respectively.

Install Android SDK Platform 37 (or the higher platform selected by the
current configuration) using Android Studio's SDK Manager. Use the project's
Flutter SDK and committed dependency lockfile. From the repository root:

```sh
flutter doctor -v
flutter pub get
flutter build apk --debug
```

The API 37 requirement is for compilation, not for installation or normal use
of the APK. End users do not need Flutter, Android Studio or an Android SDK.

## Release builds

Ordinary debug builds do not require the official signing key. The Gradle
release build type now uses a dedicated PKCS12 signing configuration with
explicit environment inputs and release-only validation. Local signing validation passed;
versioned device installation/update qualification passed on both reference
devices. See [qualification evidence](android-release-qualification.md) and
[Android release signing and key custody](android-release-signing.md) for
the build interface, signing policy and verification steps.

## Runtime and feature requirements

- The configured Android installation floor is API 24. This alone does not
  establish a supported runtime range.
- Transparent overlay presentation requires Android 11 (API 30) or later and
  is excluded on low-RAM devices by the current capability policy.
- Explicit notification runtime consent applies on Android 13 (API 33) or
  later. On earlier versions there is no equivalent runtime permission dialog.
- Production APKs include arm64-v8a, armeabi-v7a and x86_64 native code.
  Only ARM64 was device-tested.
- Reference devices: Oppo Find X9 Pro (CPH2791), Android 17/API 37, and
  Samsung Galaxy Note 20 Ultra 5G (SM-N986B), Android 13/API 33. Both passed
  fresh installation and in-place update qualification. Do not infer
  support for all intervening Android versions or other architectures.

See the [user guide](../user/getting-started.md) for runtime requirements and
[tested overlay configurations](../user/camera-overlay.md).

## When dependencies or the Flutter SDK change

Review compile, target and minimum SDK independently. Raise the compile SDK
when required by a dependency, without automatically raising the target or
minimum SDK. A target or minimum SDK change, including one inherited from a
Flutter upgrade, requires deliberate compatibility review.

Confirm effective minimum and target SDK in the merged manifest or packaged
APK, validate the build and relevant runtime behaviour, and record the
actual device/OS test evidence. Update this document and relevant user
documentation when requirements change. Final release compatibility claims
must agree with the packaged application and validated evidence, as required
by the [release plan](../RELEASE_PLAN.md).
