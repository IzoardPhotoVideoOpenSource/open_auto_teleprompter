# Android release qualification and compatibility — Release 1.0

**Evidence date:** 2026-12-03

Release 1.0 is a stable Android-only release, distributed as a signed APK through GitHub **Releases**.

## Compatibility

We expect this release to work with most relatively recent Android phones and a wide range of USB and Bluetooth microphones. The following tables record the device and microphone testing performed up to the evidence date.

### Device configurations

| Area | Requirements and features | Tested configurations |
| --- | --- | --- |
| Android version | Android 7.0 (API 24) or later | Android 10, 13 and 17 |
| Phone | Android phone meeting the requirements for the chosen presentation mode | Oppo Find X9 Pro, Samsung Galaxy Note 20 Ultra 5G and Samsung Galaxy Note 9 |
| Processor architecture | ARM64, ARMv7 and x86-64 | ARM64 |
| Opaque teleprompter | Standard presentation mode | All three phones |
| Transparent overlay | Android 11 (API 30) or later, with overlay permission granted; device must not be classified as low-RAM | Oppo and Galaxy Note 20 Ultra 5G; correctly unavailable on Galaxy Note 9 |
| Interface language | English and French | Both languages on Oppo and Galaxy Note 20 Ultra 5G |
| Speech recognition | English (en-GB) and French (fr-FR) | Both languages on all three phones |
| Speech models | Internet access for initial model downloads; local recognition thereafter | Both languages on all three phones |
| Permissions | Microphone, overlay where supported, and notifications from Android 13 | Applicable permissions on all three phones |
| Installation and updates | Signed APK | Installation on all three phones; same-key updates via ADB on Oppo and Galaxy Note 20 Ultra 5G; Android package installer installation and update on Galaxy Note 20 Ultra 5G |

Android 7–9 and processor architectures other than ARM64 have not been physically tested. The Note 9 evidence covers conventional presentation; external microphones were not tested on that phone.

The transparent overlay requires a camera application that releases the microphone for use by Open Auto Teleprompter.

### Microphone configurations

The following microphone configurations were tested on the Oppo Find X9 Pro running Android 17.

| Input | Connection | English | French |
| --- | --- | --- | --- |
| Oppo built-in microphone | Internal | Pass | — |
| RØDE Wireless PRO | USB-C receiver, Merged mode | Pass | Pass |
| DJI Mic 2 | USB receiver | Pass | Pass |
| DJI Mic 2 | Direct Bluetooth transmitter | Pass | Pass |

A dash indicates a language and microphone combination that was not separately tested.

## Application identity

The permanent Android application ID is `com.izoardphoto.openautoteleprompter`. Android uses this identifier to distinguish Open Auto Teleprompter from other installed applications and to identify its existing installation when applying an update.

## Signing certificate

All official Android APKs are signed using the project's permanent signing key. The associated certificate identifies the signer and allows Android to verify that an update comes from the same signing identity as the installed application. The same certificate is used across releases.

| Property | Value |
| --- | --- |
| Certificate subject | Open Auto Teleprompter |
| Organisation | Izoard Photo Video Open Source |
| Certificate type | Self-signed X.509 v3 |
| Public key | RSA, 4096 bits |
| Certificate signature algorithm | SHA256withRSA |
| Valid from | 1 December 2026 |
| Valid until | 1 December 2076 |

The public SHA-256 certificate fingerprint is:

```text
99:FF:CC:18:78:86:7C:04:09:2B:BE:DF:33:0E:7B:D6:
8E:24:88:18:D1:14:B3:5C:02:D9:D7:51:FD:93:97:DC
```

This fingerprint can be used to check that an APK has been signed with the official signing identity. Full certificate details and the signing procedure are in [Android release signing](android-release-signing.md).

## Release candidates

Two candidate releases were used to test installation and updates. Candidate 1.0.0+2 was used to test a fresh installation of the APK. Candidate 1.0.0+3 was used to test the update process and ensure that settings and downloaded speech models were retained. The application code was identical in both candidates; the higher build number allowed Android to recognise the second APK as an update.

Both candidates were built from clean source, signed and verified using Android's apksigner and aapt tools. Signature verification confirmed the official certificate fingerprint and APK Signature Scheme v2.

The candidates are archived under `DevelopmentResources/ReleaseCandidates/`, which is intentionally ignored by Git. Each candidate directory contains the APK, its SHA-256 checksum, the Flutter version used to build it and the Git commit identifying its source code. Production APKs are distributed outside the source tree through GitHub Releases.

| Property | Fresh-install candidate | Update candidate |
| --- | --- | --- |
| Full version | 1.0.0+2 | 1.0.0+3 |
| Source commit | `3814965dc5cec664f8b0046393aa1c4cb5ee5d83` | `a0981a0dbba1c4e5042aa6ec9befe281484d30a2` |
| APK SHA-256 | `2ce58df13bed3cfe9ef003692876d00127d251bada8311cba40153fb3eec9b10` | `dd872108a77bc79e8950167bcf472f8629a9c091c89089974dc5cc7ddfcef60a` |
| APK size | 134.1 MB | 134.1 MB |
| Version name / code | 1.0.0 / 2 | 1.0.0 / 3 |
| APK inspection | [Candidate 2](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7316595940) | [Candidate 3](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7318945306) |

Both APKs have a minimum SDK of 24, a target SDK of 36 and contain ARM64 (arm64-v8a), ARMv7 (armeabi-v7a) and x86-64 (x86_64) native libraries. See [Android build requirements](android-build-requirements.md) for the development SDK configuration.

## Device acceptance

Installation and update tests were performed on the following phones on 1 December 2026.

| Phone | Model | Android version | Processor architecture |
| --- | --- | --- | --- |
| Oppo Find X9 Pro | CPH2791 | Android 17 (API 37) | ARM64 |
| Samsung Galaxy Note 20 Ultra 5G | SM-N986B | Android 13 (API 33) | ARM64 |

### Fresh installation

Candidate 1.0.0+2 was installed using ADB after removing the existing development installation. Android reported a fresh installation with microphone and notification permissions initially ungranted.

**First launch and permissions.** The launcher name and icon were checked, and the application was opened for the first time. The permission setup screen was displayed, and Continue remained disabled until the required permissions had been granted. Setup then completed normally.

**Speech recognition.** English and French scripts were loaded and the required speech models downloaded. The presenter varied their reading speed, paused and resumed speaking, and manually repositioned the script using both slow scrolling and faster gestures.

**Camera overlay.** The transparent overlay was opened over a camera application. Its hide and restore controls were exercised, and the phone was rotated between portrait and landscape. Microphone interruption and recovery were tested, along with the Stop action in the overlay notification.

**Settings and offline operation.** The English and French interfaces were checked, together with access to the GPL licence and third-party notices while offline. Display settings were changed and checked after closing and reopening the application. The downloaded speech models were used offline.

| Test group | Oppo | Samsung |
| --- | --- | --- |
| First launch and permissions | 4/4 passed | 4/4 passed |
| Speech recognition | 5/5 passed | 5/5 passed |
| Camera overlay | 5/5 passed | 5/5 passed |
| Settings and offline operation | 5/5 passed | 5/5 passed |
| Total | 19/19 passed | 19/19 passed |

### Updating an existing installation

Candidate 1.0.0+3 was installed over candidate 1.0.0+2 using ADB's replacement installation option. The existing settings, speech models and permissions were left in place.

**Application data retention.** The updated application was opened and checked for normal launch. The initial permission setup was not repeated. Customised display settings and other application settings were still present.

**Offline speech recognition.** English and French scripts were loaded using the previously downloaded speech models. Both languages continued to work without downloading their models again.

**Functional regression.** Speech following was checked by pausing and resuming speech and manually repositioning the script. The transparent camera overlay, hide and restore controls, microphone interruption and recovery, notification Stop action and access to the licence and notices were exercised again.

| Test group | Oppo | Samsung |
| --- | --- | --- |
| Application data retention | 4/4 passed | 4/4 passed |
| Offline speech recognition | 4/4 passed | 4/4 passed |
| Functional regression | 7/7 passed | 7/7 passed |
| Total | 15/15 passed | 15/15 passed |

Android's package information confirmed that the installed version code changed from 2 to 3. The original installation timestamp was retained, the last update timestamp advanced, and microphone, notification and overlay access were preserved on both phones.

All 68 functional checks passed across the two phones.

### Installation and updates using the Android package installer

To test the installation experience for users downloading an APK, both candidate files were transferred to the Samsung and installed using the normal Android package installer.

A fresh installation of candidate 1.0.0+3 displayed the expected Android security prompts for installing an app from outside the usual app store. Installation completed, the required speech models downloaded and English speech following worked.

The application was then uninstalled so that candidate 1.0.0+2 could be installed as the starting point for the update test. After a successful smoke test, the teleprompter was stopped and candidate 1.0.0+3 was opened in the package installer.

Android recognised the installation as an update and completed it normally. The application worked with its existing speech models and settings.

The installation and update procedure is described in the [user guide](../user/getting-started.md).

### Additional acceptance on Android 10

On 3 December 2026, the archived signed candidate 1.0.0+3 was installed on a Samsung Galaxy Note 9 (SM-N960F), running Android 10 (API 29), security patch 2023-02-01, with an ARM64 processor and nominal 6 GB RAM. The installed application ID, version name and code, minimum SDK and target SDK were verified against the candidate metadata above.

This test extends physical-device evidence to an older Android version and exercises the application on a device without transparent overlay support. The overlay permission, activation controls and opacity setting were correctly omitted. Android 10 did not request notification runtime consent. The system document picker initially offered only Recent and Downloads; enabling **Show internal storage** in its overflow menu allowed scripts in internal storage to be selected.

| Test group | Galaxy Note 9 |
| --- | --- |
| Installation and first launch | 7/7 passed |
| Script selection | 6/6 passed |
| Speech following and scrolling | 9/9 passed |
| Display and settings | 8/8 passed |
| Offline operation and stability | 6/6 passed |
| Total | 36/36 passed |

The checks included Markdown and plain-text script selection, cancellation and repeat selection, changes in reading speed, pauses, manual repositioning, non-spoken content, portrait and landscape operation, preference retention and offline relaunch. No defects were reported. A separate French-language follow-up confirmed model download, speech following, rotation and offline operation. These results are additional to the 68 installation and update checks reported for the original two phones; same-key updates were not separately reported for the Note 9.

See the [36-check acceptance record](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7368156672) and [French-language follow-up](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7368165940). The results apply to the archived +3 candidate, not a later post-#47 build. Final publication-artifact qualification remains under Issue #13.

## Test records

The detailed test records are in [Issue #15](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15). External microphone testing is recorded in [Issue #40](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/40).
