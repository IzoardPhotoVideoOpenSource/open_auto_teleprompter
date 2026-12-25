# Android release qualification and compatibility — Release 1.0

**Evidence date:** 2026-12-23 (publication candidate acceptance on 2026-12-16; supplementary Bluetooth test on 2026-12-23)

Release 1.0 is a stable Android-only release, prepared for distribution as a signed APK through GitHub **Releases**. The accepted publication candidate is 1.0.0+4. Its publication source is commit `df9cf7da4fb8d1b0d744c4af85f2dd5009e56bec` (see the definitive source identity below). All 162 applicable physical-device acceptance checks on 2026-12-16 and 202 automated tests passed. The earlier +2 and +3 records below document the initial qualification of installation, updates and Android 10 compatibility. See the publication candidate build and artifact verification section for the exact artifact and subsequent acceptance evidence. Publication remains subject to the recorded release gates.

## Publication source identity — 2026-12-24

This is the authoritative source identity for the accepted Android 1.0.0+4
APK and planned `v1.0.0` release.

| Item | Verified value |
| --- | --- |
| Corresponding source commit | `df9cf7da4fb8d1b0d744c4af85f2dd5009e56bec` |
| Git source tree | `fff32069c905bdfb190e5e411f09e0e111403cbb` |
| APK SHA-256 | `1efe3f0f802f2429c5487160d84bce02e8c7d6e81405e21744d9cf675b92e1ff` |
| Planned release tag | `v1.0.0` (not yet created) |
| GitHub Release | Replacement private draft ID 496444271 (original private draft ID 485451820) |

Before publication, the repository history was rewritten to remove personal
commit metadata and an obsolete bundled speech model from historical
revisions. The exact production candidate source tree was verified identical
before and after the rewrite. All 11 current branch trees were unchanged and
all 20 development tag snapshots were verified apart from the intentional
historical model removal. The accepted APK was not rebuilt or re-signed;
its digest and all six draft asset digests were unchanged. The original
build and qualification evidence remains valid. The original build provenance
is retained privately. Commit IDs in the dated evidence below reflect the
history at the time of testing and are not publication targets.

The original draft remains private. The independent canonical replacement
repository created on 2026-12-24 contains the verified rewritten refs only;
the replacement draft was recreated with the six verified assets on the same
date. No publication or tag creation is authorised. Current issue references use the replacement
repository; legacy issue identifiers describe historical records.

## Compatibility

We expect this release to work with most relatively recent Android phones and a wide range of compatible USB microphones. Direct Bluetooth microphone support is limited to compatible devices running Android 12 or later. The following tables record the device and microphone testing performed up to the evidence date.

### Device configurations

| Area | Requirements and features | Tested configurations |
| --- | --- | --- |
| Android version | Android 7.0 (API 24) or later | Android 10, 13 and 17 |
| Phone | Android phone meeting the requirements for the chosen presentation mode | Oppo Find X9 Pro, Samsung Galaxy Note 20 Ultra 5G and Samsung Galaxy Note 9 |
| Processor architecture | ARM64, ARMv7 and x86-64 | ARM64 |
| Opaque teleprompter | Standard presentation mode | All three phones |
| Transparent overlay | Android 11 (API 30) or later, with overlay permission granted; device must not be classified as low-RAM | Oppo and Galaxy Note 20 Ultra 5G; correctly unavailable on Galaxy Note 9 |
| Direct Bluetooth microphones | Android 12 (API 31) or later, with compatible microphones | Oppo and Galaxy Note 20 Ultra 5G (Android 17 and 13); DJI Mic 2 paired but did not supply usable audio on Galaxy Note 9 (Android 10) |
| Interface language | English and French | Both languages on all three phones |
| Speech recognition | English (en-GB) and French (fr-FR) | Both languages on all three phones |
| Speech models | Internet access for initial model downloads; local recognition thereafter | Both languages on all three phones |
| Permissions | Microphone, overlay where supported, and notifications from Android 13 | Applicable permissions on all three phones |
| Installation and updates | Signed APK | Fresh installation and same-key +3 to +4 updates on all three phones; ADB on Oppo and consumer package installer on both Samsung phones |

Android 7–9 and processor architectures other than ARM64 have not been physically tested. The Note 9 evidence covers conventional presentation. Internal and external USB microphone operation and recovery passed on +4; direct Bluetooth failed to deliver usable audio in the supplementary test on 2026-12-23. Android 12 has not been physically tested.

The transparent overlay requires a camera application that releases the microphone for use by Open Auto Teleprompter.

### Microphone configurations

The following microphone configurations were tested on the Oppo Find X9 Pro running Android 17 during release development and qualification.

| Input | Connection | English | French |
| --- | --- | --- | --- |
| Oppo built-in microphone | Internal | Pass | Pass |
| RØDE Wireless PRO | USB-C receiver, Merged mode | Pass | Pass |
| DJI Mic 2 | USB receiver | Pass | Pass |
| DJI Mic 2 | Direct Bluetooth transmitter | Pass | Pass |

English and French testing with the built-in microphone preceded the dedicated external microphone tests. The French built-in microphone result is recorded in legacy issue 24, including the 20 November 2026 review of `issue-24-french-smoke-test.log` on the Oppo CPH2791: French recognition and script following passed using 16 kHz mono capture. The built-in English regression log in legacy issue 40 covered English only; the combined matrix includes the earlier French evidence as well.

The final +4 tests also confirmed microphone operation and interruption recovery on the Galaxy Note 20 Ultra using its built-in microphone, the RØDE Wireless PRO and DJI Mic 2 USB receivers, and the DJI Mic 2 direct Bluetooth transmitter. On the Galaxy Note 9, its built-in microphone and the same two USB receivers passed operation and interruption recovery checks. Direct Bluetooth microphone capture did not work on the Note 9 in the separate 2026-12-23 test. The external microphone identities were confirmed on 2026-12-23; individual English and French results for each Samsung microphone configuration were not separately recorded. This clarification and the supplementary test do not change the original acceptance totals.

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

The earlier two candidate releases were used to test installation and updates. Candidate 1.0.0+2 was used to test a fresh installation of the APK. Candidate 1.0.0+3 was used to test the update process and ensure that settings and downloaded speech models were retained. The application code was identical in both candidates; the higher build number allowed Android to recognise the second APK as an update.

Both candidates were built from clean source, signed and verified using Android's apksigner and aapt tools. Signature verification confirmed the official certificate fingerprint and APK Signature Scheme v2.

The candidates are archived under `DevelopmentResources/ReleaseCandidates/`, which is intentionally ignored by Git. Each candidate directory contains the APK, its SHA-256 checksum, the Flutter version used to build it and the Git commit identifying its source code. Production APKs are distributed outside the source tree through GitHub Releases.

| Property | Fresh-install candidate | Update candidate |
| --- | --- | --- |
| Full version | 1.0.0+2 | 1.0.0+3 |
| Source commit | `3814965dc5cec664f8b0046393aa1c4cb5ee5d83` | `a0981a0dbba1c4e5042aa6ec9befe281484d30a2` |
| APK SHA-256 | `2ce58df13bed3cfe9ef003692876d00127d251bada8311cba40153fb3eec9b10` | `dd872108a77bc79e8950167bcf472f8629a9c091c89089974dc5cc7ddfcef60a` |
| APK size | 134.1 MB | 134.1 MB |
| Version name / code | 1.0.0 / 2 | 1.0.0 / 3 |
| APK inspection | Candidate 2 (legacy issue 15) | Candidate 3 (legacy issue 15) |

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

The installation and update procedure is described in the [user guide](../user/getting-started/android.md).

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

The original 36-check acceptance record and French-language follow-up were recorded under legacy issue 15. The results summarised here apply to the archived +3 candidate, before the restore-icon change in legacy issue 47. The subsequent +4 publication-artifact qualification is recorded below and under [Issue #1](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/1).

## Test records

The detailed initial test records were captured under legacy issue 15 and are summarised here; final production candidate evidence is in [Issue #1](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/1). The external microphone results from legacy issue 40 are summarised in the support matrix above.

## Pre-production privacy and logging validation — 2026-12-16 (Issue #7)

The maintainer accepted the application-specific privacy, logging and licensing
review following targeted release-mode testing on the Oppo Find X9 Pro
(CPH2791, Android 17/API 37). The signed development APK was built from clean
revision `b2a51ec33893aa71eaecfa08a70881d118c1b0d5`, inheriting version
1.0.0+3. This was not a formal production candidate; the archived +2 and +3
APKs were not replaced.

- Analyzer: only established upstream Flutter deprecation diagnostics;
  automated tests and strict online/offline user-guide builds passed.
- Release build succeeded; fresh R8 mapping reports and effective configuration
  confirmed inclusion of the rules removing Android Log.v/d/i calls.
- Installed package: versionName 1.0.0, versionCode 3, minSdk 24, targetSdk 36;
  DEBUGGABLE and ALLOW_BACKUP absent from package flags.
- Maintainer reported all targeted tests passed after a clean installation:
  English/plain-text and French/Markdown scripts, model downloads, speech
  following and pause/resume, manual repositioning, overlay hide/restore and
  rotation, external microphone interruption/recovery, offline recognition,
  settings/model persistence, offline GPL and third-party notices, updated
  artwork attribution and Material/Cupertino licence entries.
- Production logcat review found no recognised speech, script content,
  script-derived hotwords, sensitive script paths, application-owned Dart
  diagnostics, routine overlay/orientation diagnostics, recogniser configuration
  dumps or fatal application errors in the captured session. Flutter's Impeller
  startup message and a Sherpa circular-buffer expansion warning (reported by
  the library as no data loss) were non-sensitive; no corrective action required.
  Raw device logs remain private and are not release assets.
- Application source review identified model downloads as the only implemented
  network requests and no application-managed persistent audio or transcript
  storage. See the user privacy statement and dated licensing audit addendum.

Scope: targeted source and runtime evidence, not an exhaustive dependency or
network traffic audit. Exact final candidate signature/checksum, qualification
and licensing sign-off remain under #1. Contributor guidance and public
repository/history/assets/secrets review remain open under #7 before
publication. Maintainer accepted the application-specific work on 16 December
2026; merge to main is a separate maintainer action.

## Publication candidate 1.0.0+4 — build and artifact verification

On 16 December 2026, the formal publication candidate was built from clean
source revision `9b111c8fa862364f2e1db1a0f6397126a7ae367c` on
`issue-13-release-1.0-preparation`, incorporating the accepted legacy issue 47 and #7
application changes. The maintainer reported successful formatting (86 files,
no changes), analysis (two established informational localisation deprecations,
no errors or warnings), all 202 automated tests and the signed release build.

| Property | Verified candidate |
| --- | --- |
| Full version | 1.0.0+4 |
| Source commit | `9b111c8fa862364f2e1db1a0f6397126a7ae367c` |
| Flutter / Dart | 3.50.1 stable / 3.14.0 |
| Flutter framework / engine revision | `ae9b586f34` / `4d35714800` |
| Flutter engine hash | `51379e6df48ea8ee7205623b90fe66491cad8df3` |
| APK filename | `OpenAutoTeleprompter-1.0.0+4.apk` |
| APK SHA-256 | `1efe3f0f802f2429c5487160d84bce02e8c7d6e81405e21744d9cf675b92e1ff` |
| APK size (Flutter report) | 134.0 MB |
| Application ID | `com.izoardphoto.openautoteleprompter` |
| Version name / code | 1.0.0 / 4 |
| Minimum / target / compile SDK | 24 / 36 / 37 |
| Native ABIs | arm64-v8a, armeabi-v7a, x86_64 |
| Signature | Verified APK Signature Scheme v2; one RSA 4096-bit signer; permanent certificate SHA-256 matches the fingerprint above |
| Archive | `DevelopmentResources/ReleaseCandidates/1.0.0+4/` |

The maintainer verified the original APK and archived copy against the same
SHA-256 digest. The archive contains `SHA256SUMS`, `SOURCE_COMMIT.txt` and
`FLUTTER_VERSION.txt` alongside the APK, with restricted file permissions.
The two provenance text files were reconstructed after the build from the
reported pre-build source and toolchain evidence and checked against the
unchanged clean checkout and matching Flutter version; the APK was not rebuilt.
The historical +2 and +3 archives remain unchanged and both passed checksum
verification on 16 December.

This establishes build and artifact identity, not device acceptance. Exact +4
fresh-install and update qualification on the three agreed devices, key backup
continuity confirmation, final licensing/privacy sign-off and publication
approval remain tracked in [Issue #1](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/1).
Use only the archived APK for qualification and eventual distribution. The
intended source tag must identify the original build commit above, not a later
documentation commit.

### Oppo Find X9 Pro — publication candidate acceptance (2026-12-16)

Test performed by the maintainer. Device CPH2791, connected via wireless ADB;
Android 17/API 37 is the established device configuration from #7.
The exact archived +3 APK was installed after removing the earlier #7
development build. Both speech models, required permissions, customised
font size and overlay opacity were established before the update.

The archived +4 checksum was verified and ADB replacement installation
succeeded. Package metadata confirmed versionCode 3 → 4, unchanged
versionName 1.0.0, minSdk 24 and targetSdk 36. First installation time
remained 2026-12-16 15:48:43; last update time advanced from 15:48:43
to 15:53:16 (device-reported times).

| Update acceptance group | Result |
| --- | --- |
| Application data and settings retention | 4/4 passed |
| Offline English/French model retention and recognition | 5/5 passed |
| Speech, swipe repositioning, overlay, branded restore icon, rotation, notification Stop and offline licences | 10/10 passed |
| Total | 19/19 passed |

The maintainer subsequently reported successful fresh installation of the
same archived +4 APK and all applicable functional checks.

| Fresh-install acceptance group | Result |
| --- | --- |
| Installation, launcher and mandatory first-launch permissions | 8/8 passed |
| English/French plain-text and Markdown selection, model downloads, consecutive selection and cancellation | 8/8 passed |
| Speech following, pace, pauses, stage directions and slow/fast swipe repositioning with automatic recovery | 10/10 passed |
| Hamburger navigation, interface languages, font size, text width, mirror, current word, rotation and persistence | 8/8 passed |
| Transparent camera overlay, opacity, speech following, branded hide/restore, dragging, rotation, opaque return and notification Stop | 9/9 passed |
| Offline recognition, model persistence, GPL, supplementary notices and current artwork attribution | 6/6 passed |
| Total applicable checks | 49/49 passed |

The obsolete transport-control test is excluded, not marked passed;
manual repositioning uses swipes. There is no selectable display theme.
Pause/resume is governed by speech, menu interaction and scrolling.
Use the current guide rather than historical transport-control callouts
for subsequent acceptance tests.

External microphone qualification: maintainer reported all requested
checks passed for RØDE Wireless PRO USB-C (Merged mode), DJI Mic 2 USB
and DJI Mic 2 direct Bluetooth, including English/French, normal and
overlay presentation, microphone status, interruption/recovery without
reloading or restarting, and Blackmagic Camera microphone contention.
Internal microphone operation passed functional acceptance. No individual
interruption timing measurements or exhaustive permutations are claimed.

Twenty distinct documentation views were captured on the Oppo, including
first-launch permissions, model download, menu/display settings, French
script, mirrored text, About and camera overlay states. Original PNGs
are retained locally in UserGuideScreenshots/Oppo/ for review and
integration under #6. The settings language dropdown is intentionally
open. No screenshot assets are committed by this qualification change.

### Change-based privacy and licensing decision — 2026-12-16

The GitHub comparison of the accepted #7 tested source
`b2a51ec33893aa71eaecfa08a70881d118c1b0d5` with the +4 build source
`9b111c8fa862364f2e1db1a0f6397126a7ae367c` shows only this qualification
document and the pubspec version increment from 1.0.0+3 to 1.0.0+4.
No dependency, model, artwork, notice, logging or application behaviour
changes are present. The maintainer approved carrying forward the #7
privacy/logging acceptance rather than repeating logcat inspection on
+4. Runtime log inspection and R8 evidence are from the earlier signed
development build, not a new +4 inspection. Exact +4 offline licence
and artwork notice access passed on Oppo. Apply the same change-based
licensing policy; final GPL corresponding-source distribution arrangements
and candidate licensing sign-off remain publication gates.

Oppo qualification complete; no defect requiring an application change
identified. Samsung Note 20 and Note 9 acceptance remain outstanding.

### Samsung Galaxy Note 20 Ultra — publication candidate acceptance (2026-12-16)

Test performed by the maintainer. Device SM-N986B, Android 13/API 33, wireless ADB
for transfer and package inspection. Both archived +3 and +4 APKs were
verified locally, transferred to Downloads and verified again using
on-device SHA-256; both digests matched the candidate archive records.
All installations used the ordinary Android package installer via My Files,
not ADB install.

After uninstalling the previous installation, the maintainer reported
all eight +3 baseline checks passed: installation, permission setup,
English/French model downloads and recognition, customised font size
and overlay opacity, and settings persistence. The +4 consumer update
retained the first installation time of 2026-12-16 17:36:10 and advanced
the last update time to 17:41:02; versionCode increased from 3 to 4.
VersionName 1.0.0, minSdk 24 and targetSdk 36 were unchanged.

| Update acceptance group | Result |
| --- | --- |
| Consumer installation and data retention | 5/5 passed |
| Offline English/French recognition and model retention | 3/3 passed |
| Speech following, slow/fast swipe recovery, overlay, branded restore, rotation, notification Stop and opaque return | 9/9 passed |
| Total | 17/17 passed |

After uninstalling the updated application, a fresh +4 consumer installation
was verified with versionCode 4 and matching first installation and last
update timestamps of 2026-12-16 17:51:45 (all timestamps device-reported).

| Fresh-install acceptance group | Result |
| --- | --- |
| Consumer installation, launcher and first-launch permissions | 6/6 passed |
| English/plain-text and French/Markdown selection, models, picker, speech and swipe recovery | 7/7 passed |
| Hamburger navigation, interface languages, display settings, rotation and persistence | 6/6 passed |
| Transparent overlay, opacity, speech, branded restore/dragging, rotation, notification Stop and opaque return | 7/7 passed |
| Offline recognition in both languages and model persistence | 3/3 passed |
| Internal, external USB and Bluetooth microphone operation and external interruption/recovery | 5/5 passed |
| Total | 34/34 passed |

The maintainer clarified that the menu has no explicit Pause/Resume
controls. The navigation check refers to hamburger navigation and
automatic recognition suspension/resumption when the menu is opened
and dismissed, not a transport button. The maintainer confirmed on
2026-12-23 that the external microphones were the RØDE Wireless PRO and
DJI Mic 2 USB receivers, and the DJI Mic 2 direct Bluetooth transmitter,
as used on the Oppo. Individual language-by-microphone results were not
separately recorded. Application-wide privacy and licensing reviews were
not repeated on this device.

Note 20 qualification complete, including both consumer installation paths.
No defects reported. Galaxy Note 9 qualification remains outstanding.

### Samsung Galaxy Note 9 — publication candidate acceptance (2026-12-16)

Test performed by the maintainer. Device SM-N960F, Android 10/API 29, USB ADB
for transfer and inspection. Both archived +3 and +4 APKs passed SHA-256
verification locally and after transfer to Downloads on the device.
Installations used the ordinary Android package installer via My Files.

All nine archived +3 baseline checks passed, including a fresh consumer
installation, microphone permission, correct omission of overlay and runtime
notification permissions, both speech models, recognition, customised font
size and text width, and settings persistence.

The +4 consumer update retained first installation time
2026-12-16 20:02:30 and advanced last update time to 20:09:32.
VersionCode increased from 3 to 4; versionName 1.0.0, minSdk 24 and
targetSdk 36 remained unchanged.

| Update acceptance group | Result |
| --- | --- |
| Consumer installation and data retention | 5/5 passed |
| Offline recognition and model retention | 3/3 passed |
| Speech following, slow/fast swipes, recovery, navigation and rotation | 5/5 passed |
| Android 10 capability exclusions | 2/2 passed |
| Total | 15/15 passed |

The French offline check was initially unconfirmed in the submitted
checklist; the maintainer subsequently confirmed successful French speech
following in aeroplane mode without another model download. All 15
checks therefore passed.

After uninstalling the updated app, a fresh +4 consumer installation
was confirmed with matching first installation and last update times of
2026-12-16 20:17:04 and versionCode 4. All times are device-reported.

| Fresh-install acceptance group | Result |
| --- | --- |
| Consumer installation, launcher and capability-aware first-launch permissions | 6/6 passed |
| English/plain-text and French/Markdown selection, models, picker, speech and swipe recovery | 8/8 passed |
| Navigation, interface languages, display settings, rotation, persistence and overlay exclusions | 8/8 passed |
| Offline recognition in both languages and model persistence | 3/3 passed |
| Internal/USB microphone operation and interruption/recovery | 3/3 passed |
| Total | 28/28 passed |

Internal storage navigation in the older Android file picker passed;
the maintainer confirmed capture of the requested documentation screenshot
in the separate GalaxyNote9 screenshot collection for #6. The maintainer
confirmed on 2026-12-23 that the external USB microphones were the same
RØDE Wireless PRO and DJI Mic 2 receivers used on the other two phones.
Individual language-by-microphone results were not separately recorded.
Direct Bluetooth microphone operation was outside the 2026-12-16 acceptance
checks; see the supplementary Bluetooth test below. Transparent overlay
operation is not applicable on Android 10. Runtime notification permission
is correctly omitted. No defects were reported in the original acceptance checks.

### Final physical device qualification summary — 2026-12-16

All three agreed devices passed the applicable fresh-install and update
checks using the exact archived publication candidate 1.0.0+4
(source `9b111c8fa862364f2e1db1a0f6397126a7ae367c`, APK SHA-256
`1efe3f0f802f2429c5487160d84bce02e8c7d6e81405e21744d9cf675b92e1ff`).

| Device | Android / API | Update | Fresh install | Installation path |
| --- | --- | --- | --- | --- |
| Oppo Find X9 Pro | 17 / 37 | 19/19 | 49/49 | ADB |
| Galaxy Note 20 Ultra | 13 / 33 | 17/17 | 34/34 | Consumer package installer |
| Galaxy Note 9 | 10 / 29 | 15/15 | 28/28 | Consumer package installer |
| Total | | 51/51 | 111/111 | |

All 162 applicable functional checks passed (excluding baseline preparation,
separate Oppo external microphone checks and documentation captures).
The 202 automated tests also passed at the original build revision.
Twenty Oppo documentation views and one Note 9 file-picker view were
reported captured; screenshot selection, privacy review and integration
remain under #6.

**Publication candidate device qualification: PASS.** Conventional
presentation, English/French recognition, settings and model retention,
offline operation and swipe-based repositioning passed on all three
devices. Transparent overlay and branded restore control passed on
Oppo and Note 20; capability exclusions passed on Note 9.
These results do not establish testing on every supported Android
version, ABI, device or microphone combination. No application defect
requiring a rebuild was identified.

The #7 privacy/logging evidence is carried forward as recorded above.
Key backup continuity, final licensing and corresponding-source
distribution approval, user guide/support claims, repository readiness
and explicit tag/publication/visibility approval remain separate gates.
No rebuild, tag or publication is authorised by this acceptance record.

### Supplementary Galaxy Note 9 Bluetooth test — 2026-12-23

The installed signed publication candidate 1.0.0+4 on the Galaxy Note 9
(SM-N960F, Android 10/API 29) was tested with a DJI Mic 2 transmitter paired
directly over Bluetooth, without a USB receiver. Bluetooth pairing succeeded
but Open Auto Teleprompter did not receive usable microphone audio. The Android
Bluetooth settings showed the Calls profile. The audio service dump did not
show an active SCO client, and the installed package permission dump did not
list `MODIFY_AUDIO_SETTINGS`. Legacy SCO routing is a suspected cause, not a
confirmed root cause. See [Issue #25](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/25)
for the diagnostic evidence and planned investigation.

Release 1.0.0 direct Bluetooth microphone support is scoped to compatible
Android 12+ devices, with positive tests on Android 13 and 17. On older
Android versions, the built-in microphone, a compatible USB microphone or a
wireless microphone with a USB receiver is recommended. The original 162/162
acceptance tally is unchanged; the separate direct Bluetooth attempt on the
Note 9 did not pass. Investigation is deferred to post-1.0.0 enhancement #25.
The publication candidate remains unchanged.

### Release licensing sign-off — 2026-12-16

Reviewed and approved by the maintainer.
Release 1.0.0+4; source revision `9b111c8fa862364f2e1db1a0f6397126a7ae367c`;
distribution: GPL-3.0-or-later source and signed Android APK.

- Comparison baseline: accepted #7 release-mode source
  `b2a51ec33893aa71eaecfa08a70881d118c1b0d5`. Actual comparison shows
  only qualification documentation and the committed version increment.
  No changed dependencies, native libraries, model resources, artwork or
  notice assets. Carry forward the published licence sources and obligations
  reviewed in legacy issue 14, legacy issue 37 and #7, as reconciled in the licensing audit.
- Notice access: exact +4 offline GPL, supplementary third-party notices
  and current artwork attribution passed on Oppo. Flutter licence registry
  evidence from #7 is carried forward. No repeat audit required under
  the change-based release licensing checklist.
- Exceptions: no new concrete licensing incompatibility or missing
  mandatory notice identified. Previously documented upstream notice
  provenance limitations remain unchanged and are governed by the
  accepted audit policy.
- Distribution condition: before public binary distribution, make the
  matching corresponding source available through GitHub at the exact
  production source revision, with required licence/notice files, build
  instructions, dependency definitions, model preparation information and
  any additional information required under the GPL distribution method.
  Verify public access and completeness of corresponding source and notices
  alongside the APK. Private signing credentials remain private.
- Maintainer decision: **APPROVED**, conditional on implementing and
  verifying the corresponding-source distribution arrangements before
  publication. Approval explicitly received 2026-12-16. This is licensing
  acceptance only, not permission to create a tag, publish the release,
  or change repository visibility.

### Signing-key backup continuity — 2026-12-16

The maintainer confirmed that the permanent signing-key arrangements,
including independently protected backups and credential recovery arrangements,
remain unchanged since the successful 1 December 2026 recovery inspection
under legacy issue 15. See the [signing and key custody policy](android-release-signing.md).

The exact production +4 APK signature was verified against the permanent
certificate fingerprint as recorded above, and same-key updates passed on
all three qualification devices. Backup continuity is accepted based on
the maintainer's confirmation and the existing recovery evidence; no new
backup restoration or recovery inspection was performed. Repeat the
recovery inspection if arrangements change, as required by the custody
policy. Private keys, passwords and recovery details remain outside Git.

**Signing-key continuity: PASS.** Technical production-candidate
qualification, privacy/logging acceptance and conditional licensing
acceptance are complete. Draft release preparation, corresponding-source
distribution verification, user documentation and repository readiness,
and explicit tag/publication/visibility approvals remain separate gates.
The original production artifact and source revision are unchanged.

### Draft release preparation — 2026-12-16

The maintainer staged the six distribution assets under Git-ignored
`DevelopmentResources/ReleaseStaging/1.0.0/`. The archived +4 APK was
copied without rebuilding or re-signing, with the public filename
`OpenAutoTeleprompter-1.0.0.apk`; both source archive and renamed copy
passed SHA-256 verification. SHA256SUMS references the public APK filename.
Four individual sample scripts were extracted directly from accepted #6
revision `b5a16236043ba1ba8488ea5b36238a4296c530b6` (no ZIP).
The draft release notes are retained locally as RELEASE_NOTES.md, not
uploaded as an additional asset.

Using authenticated GitHub CLI, the maintainer created the draft
Open Auto Teleprompter 1.0.0 — Android in the original private repository
(release ID 485451820). CLI output and repository API inspection confirm
draft status, stable rather than prerelease, intended tag v1.0.0 and
targetCommitish `9b111c8fa862364f2e1db1a0f6397126a7ae367c`.
The repository remained private.

| Uploaded asset | Bytes | GitHub SHA-256 |
| --- | ---: | --- |
| OpenAutoTeleprompter-1.0.0.apk | 134032287 | `1efe3f0f802f2429c5487160d84bce02e8c7d6e81405e21744d9cf675b92e1ff` |
| SHA256SUMS | 97 | `b58fbe3b4f4d46611b32240adfae09b27530fe4578df88b9cd49d6e1d8e2a92a` |
| first-reading-en.txt | 717 | `6e7868ad046262b66236c47edde765f953ec2aff231f37c497cf8c0eb4d0d9e8` |
| first-reading-fr.txt | 821 | `16a28704e7a422c9289f28890ce46d885dbf1854793cc5e5ecc043cd325e49b4` |
| weather-en.md | 2656 | `9874fbe19db928de2c8bd92d4de2b81aff182ca3beec7d18a4611f6e51071df5` |
| weather-fr.md | 3147 | `271bd9d40542db6ea57e906e492df877c4177462f93900a8bde10a95efa17e9b` |

All six assets have uploaded state. GitHub's APK digest and exact byte
count match the accepted artifact. On 16 December 2026 the maintainer
confirmed that the five supplementary asset SHA-256 digests from local
staging also match the remote metadata above. The post-creation
`git ls-remote --tags origin refs/tags/v1.0.0` check returned no output,
confirming the final tag is absent. **Draft asset integrity: 6/6 PASS.**
The original draft was prepared; no public download or corresponding-source
availability check had been performed. The six assets and their verified
digests were retained for recreating the draft in the independent replacement
repository.

### Draft release migration — 2026-12-24

The independent canonical repository now holds draft release ID 496444271,
targeting `df9cf7da4fb8d1b0d744c4af85f2dd5009e56bec`. The retained source
tree was verified against the qualified tree above before creating the draft.
All six original assets passed local SHA-256 verification before upload; the
replacement release API returned identical filenames, byte counts, SHA-256
digests and uploaded states to those recorded above. Release metadata was
verified, with the source revision in the notes corrected to the rewritten
commit. The repository remains private, the release remains a draft with no
publication date, and the `v1.0.0` Git tag remains absent. **Migration asset
integrity: 6/6 PASS.** No APK rebuild, re-signing or application requalification
was performed or required for this byte-identical transfer.

Intended public release URL (canonical replacement repository):
https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/releases/tag/v1.0.0

Intended direct APK URL:
https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/releases/download/v1.0.0/OpenAutoTeleprompter-1.0.0.apk

The draft's untagged URLs are not public distribution links. Final guide,
README and launch links, corresponding-source verification, repository
readiness review and explicit tag/publication/visibility approval remain
outstanding. No rebuild or publication authorised.
