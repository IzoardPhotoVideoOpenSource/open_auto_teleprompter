# Getting started

This section takes you through installation and a first teleprompter session.

## Android availability and compatibility

Release 1.0 is available for Android. It is designed to work with a wide
range of Android phones and microphones. The table shows the application
requirements and the phones used for release testing.

| Requirement or configuration | Release 1.0 |
| --- | --- |
| Android version | Android 7.0 (API 24) or later |
| Processor architectures | ARM64, ARMv7 and x86-64 |
| Tested phones (ARM64) | Oppo Find X9 Pro, Android 17; Samsung Galaxy Note 20 Ultra 5G, Android 13 |
| Transparent camera overlay | Android 11 or later, excluding devices classified by Android as low-RAM; tested on both phones |
| Interface and speech following | English and French, with separate speech model downloads |

See [Recording with a phone camera](camera-overlay.md) for overlay
requirements and [Microphones on Android](#microphones-on-android) for
tested audio configurations.

## Install Open Auto Teleprompter

Download `OpenAutoTeleprompter-1.0.0.apk` from the **Assets** section of the
project's [GitHub Releases](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/releases)
page. The APK is the installation file for your Android phone.

1. Download the APK on your phone, or transfer it to your phone's Downloads folder.
2. Open the APK using your browser's downloads or your phone's file manager.
3. Android may ask you to allow installation from this source. Check that
   the APK came from the official GitHub release, grant **Install unknown
   apps** access to the browser or file manager when prompted, then return
   to the installer.
4. Tap **Install** and open the application when installation finishes.
5. You can turn off installation access for the browser or file manager
   again in Android settings.

The precise wording of the installation prompts varies between phones.
Follow any security restrictions set by your organisation or device.
The release also includes a SHA-256 checksum for verifying the downloaded file.

## Update an existing installation

Finish your recording and stop the teleprompter, including any active
overlay. Download the newer official APK from GitHub Releases and open it
as described above. Android will offer to update the existing application.

Confirm the update and open Open Auto Teleprompter. Your settings,
permissions and downloaded speech models should remain available. If a
permission has expired or been revoked, Android may ask for it again.

Keep the existing application installed when updating: uninstalling it
removes its saved settings and downloaded models. If an update fails,
check that you have downloaded the newer official APK. Development builds
signed with a different key require a separate installation procedure.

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
certain connected external microphones. The following configurations were tested on an **Oppo Find X9 Pro (CPH2791), Android 17**:

| Input | Connection | English | French | Notes |
| --- | --- | --- | --- | --- |
| Oppo built-in microphone | Internal | Tested | Not separately tested | Default when no external input is selected. |
| RØDE Wireless PRO | USB-C receiver | Tested | Tested | Receiver in **Merged** (dual-mono) mode; observed 48 kHz stereo capture. |
| DJI Mic 2 | USB receiver | Tested | Tested | USB receiver connected to the phone. |
| DJI Mic 2 | Direct Bluetooth transmitter | Tested | Tested | Transmitter paired directly with the phone. |

Further testing on the Oppo demonstrated continued recognition when the
RØDE USB receiver was disconnected and recognition after reconnection.
The DJI Mic 2 direct Bluetooth connection recovered automatically after
the transmitter was switched off and back on. A brief pause during
reconnection is possible. Android manages audio routing, so check the
selected microphone before recording, particularly after reconnecting it.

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
