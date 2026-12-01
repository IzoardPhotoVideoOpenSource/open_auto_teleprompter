# Getting started

This section takes you through installation and a first teleprompter session.

## Android availability and compatibility

Release 1.0 is for Android only. iOS is a target for Release 1.1, subject to
device testing; desktop platforms are not supported in Release 1.0.

| Requirement or configuration | Release 1.0 |
| --- | --- |
| Android installation requirement | Android 7.0 (API 24) or later; older versions cannot install the APK. |
| Tested phones | Oppo Find X9 Pro (CPH2791), Android 17; Samsung Galaxy Note 20 Ultra 5G (SM-N986B), Android 13. Both are ARM64 devices. |
| APK processor architectures | ARM64 (arm64-v8a), ARMv7 (armeabi-v7a) and x86-64 (x86_64) are included. Only ARM64 has been device-tested. |
| Transparent camera overlay | Android 11 (API 30) or later, excluding low-RAM devices; tested on the two phones above. See [camera overlay](camera-overlay.md). |
| Interface | English and French. |
| Speech following | English (en-GB) and French (fr-FR), with separate model downloads. |

The Android version and processor requirements describe installation
eligibility, not a guarantee that every eligible device works. Other
Android versions, devices and processor architectures remain untested.
Camera and microphone compatibility also depend on the configuration;
see the specific [microphone tests](#microphones-on-android).

## Install Open Auto Teleprompter

Release 1.0 is distributed as a signed Android APK through the project's
[GitHub Releases](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/releases).
Once the release is published, choose the official release and download
`OpenAutoTeleprompter-1.0.0.apk` from its **Assets** section. Do not download
the source-code ZIP or tar archive to install the app. You do not need
Flutter, Android Studio, ADB or a computer.

1. Download the APK on your Android phone, or transfer the downloaded file
   to your phone's Downloads folder.
2. Open the APK from your browser's downloads or your phone's file manager
   (for example, My Files on Samsung).
3. Android may warn you about installing apps from outside its usual app
   store. Confirm you obtained the APK from the official GitHub release
   before proceeding. If Android asks you to allow installation from this
   source, open the offered settings and grant **Install unknown apps**
   access to the browser or file manager you are using. Return to the
   installer.
4. Review the installation prompt and select **Install**. Open the app when
   installation finishes and complete the permission setup below.
5. If you enabled installation from an unknown source, you can turn that
   permission off again in Android settings. It is not needed for normal
   operation of Open Auto Teleprompter.

Android's wording and security prompts vary by device. If your device or
organisation prohibits installation from outside its approved store, do not
circumvent that restriction. Download only from the official release;
SHA-256 file integrity information will accompany the release.

## Update an existing installation

1. Finish your recording and stop the teleprompter, including any active
   overlay.
2. Download the newer official APK from GitHub Releases and open it as above.
   Grant installation access to that source if Android requests it.
3. Android should recognise the installed app and offer to update it.
   Confirm the update; **do not uninstall the existing app first**.
4. Open Open Auto Teleprompter and check that your settings and previously
   downloaded speech models are still available. Test speech following
   before an important recording.

Updates signed with the same official key and carrying a higher internal
version code preserve app data in the tested update process. Android may
require permissions again if they were revoked or have expired. A future
release may require a new or changed speech model. If Android refuses to
update, check that the APK is the newer official release. A differently
signed development or third-party build cannot normally be updated by the
official APK. Uninstalling removes application-private settings and models;
do not use uninstall/reinstall as the routine update procedure.

The normal Android package installer was tested on the Samsung for both
fresh installation and updating. The Oppo and Samsung were also tested
with production-signed APK installation and update using development tools.

## Before your first session: permissions (Android)

When you first open Open Auto Teleprompter, the permissions screen explains the
access the application needs. All applicable permissions must be granted
before you can continue to the script loading screen.

- **Microphone access:** tap **Allow** and grant access for speech following.
  Choose **While using the app** if you want the grant to remain available
  for future sessions. If you choose **Only this time**, Android may revoke
  the temporary grant when you stop using the app.
- **Display over other apps:** on supported devices, tap **Allow**. Android
  opens its special app access settings. Select Open Auto Teleprompter from the
  application list, enable display over other apps, and return to the app.
  The exact layout and wording of Android settings can vary by device.
- **Notifications:** where Android requires consent, tap **Allow** and
  grant access. This enables the overlay status notification and its Stop action.
- **Internet access:** needed to download speech models. There is no separate
  runtime permission dialog for Internet access.

Once every applicable permission is marked **Granted**, tap **Continue**.
Subsequent launches go directly to the normal opening screen if all required
permissions remain granted. If a permission is revoked or expires, the
permission screen may appear again. You can review permissions in
[Settings](settings.md#permissions-android) or your device's settings.
Set up and test the application before starting an important recording.

## 1. Prepare a script

Open Auto Teleprompter can open Markdown (`.md`) and plain-text (`.txt`) files.

A simple plain-text script is enough to get started:

```text
Welcome to this short demonstration.

Today I want to show you how the teleprompter follows my speech.

I can pause when I want to, and then continue naturally.
```

Markdown is optional, but it allows you to add headings, stage directions and
script-language metadata. See [Preparing scripts](preparing-scripts.md).

## 2. Choose the script

Choose your teleprompter script from the opening screen. See
[Recommended locations for teleprompter script files](preparing-scripts.md#recommended-locations-for-teleprompter-script-files)
for suggested folders on each platform.

The hamburger menu also offers **Load script**, **Display** and **Settings**
before a script is selected. Display preferences can be configured in advance.

<!-- Screenshot to add: images/home-menu.png -->

## 3. Open the teleprompter

After choosing a script, the teleprompter opens automatically. Wait for any
required model downloads and preparation. Recognition starts when ready.
An Internet connection and sufficient free storage are needed for the first
use of each language. The approved English model download is about 44 MB;
the French model download is about 129 MB (decimal MB, excluding the APK
and other application storage). Once the required models are installed,
speech following works locally without an Internet connection. Prepare
both languages before going offline if you intend to use both.

Tap the hamburger icon and choose **Display**. You can adjust the display to suit your camera position and
reading distance. Useful first adjustments are text size, spoken-text width and
mirror mode if you are using a physical reflective teleprompter.

You can also enable **Show current word** if you want a subtle underline showing
the application's current spoken-word position. This indicator is optional and
is on by default.

<!-- Screenshot to add: images/display-menu.png -->

## Microphones on Android

Open Auto Teleprompter uses the phone's microphone by default and can select
certain connected external microphones. These configurations were successfully
field-tested on an **Oppo Find X9 Pro (CPH2791), Android 17**, for Release 1:

| Input | Connection | English | French | Notes |
| --- | --- | --- | --- | --- |
| Oppo built-in microphone | Internal | Tested | Not separately tested | Default when no external input is selected. |
| RØDE Wireless PRO | USB-C receiver | Tested | Tested | Receiver in **Merged** (dual-mono) mode; observed 48 kHz stereo capture. |
| DJI Mic 2 | USB receiver | Tested | Tested | External USB input observed in Android logs. |
| DJI Mic 2 | Direct Bluetooth transmitter | Tested | Tested | Bluetooth SCO input observed in Android logs during English testing; separate French field test reported by maintainer. |

Here, **Tested** refers to the specific device and configuration above, not
to universal compatibility with every Android phone, receiver firmware or
Bluetooth device. The French DJI results were practical field checks, not
separately instrumented log reviews. Further testing on the same Oppo demonstrated continued recognition when the
RØDE USB receiver was disconnected, and recognition after reconnection.
The DJI Mic 2 direct Bluetooth connection recovered automatically after the
transmitter was switched off and back on. A brief pause during reconnection
is possible. Android and the recording package manage the audio route;
continuous return to the original USB input without a capture restart was
not independently established. Check your microphone configuration before
recording.

If an external microphone does not work, verify that Android has connected it
and that the microphone is powered and unmuted. See
[Troubleshooting](troubleshooting.md).

## 4. Start speaking

Once recognition is ready, dismiss any open display menu and speak the words in
the script naturally.

The application listens to your speech and advances its position through the
script. The display follows your progress smoothly. If **Show current word** is
enabled, the current spoken word is shown with a subtle underline.

You do not need to maintain a predetermined speaking rate.

<!-- Screenshot to add: images/teleprompter-running.png -->

## 5. Pause when necessary

While the teleprompter is running, tap the hamburger icon in the upper left.
This pauses speech following and opens the menu. The menu remains open until
dismissed. Tapping the script alone does not pause recognition.

## 6. Reposition if necessary

While the teleprompter is running, swipe vertically on the script if you need to
move to a different position. Speech recognition temporarily stops while you
scroll.

When scrolling settles, Open Auto Teleprompter selects a spoken word near the reading row (30% from the top of the script viewport), makes that the new speech-following position, and resumes
recognition automatically.

For a larger move, swipe or flick through the running script before continuing.

## 7. Resume after a pause

If you paused by opening the menu, tap outside it or use the main menu's back
arrow to dismiss it and resume from the current script position.

After swipe-to-reposition, no manual resume is required.

!!! tip
    For your first real recording, use a short script. This makes it easier to
    find a comfortable text size, width and camera-reading position before
    working with longer material.

## Recording with the same Android phone

For a supported Android device, you can place the speech-following script over
another camera app. See [Recording with a phone camera](camera-overlay.md) for
microphone requirements and the hide/restore workflow. Although using the overlay
is optional, its permission is required during initial setup on supported devices.
