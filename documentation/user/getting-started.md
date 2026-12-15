# Getting started

This guide takes you from installing Open Auto Teleprompter to reading your first script. Set aside a little time to complete permission setup, download the speech models and find a comfortable display layout before your first recording.

## Android availability and compatibility

Release 1.0 is available for Android. It is designed to work with a wide range of Android phones and microphones. The table shows the application requirements and the phones used for release testing.

| Requirement or configuration | Release 1.0 |
| --- | --- |
| Android version | Android 7.0 (API 24) or later |
| Processor architectures | ARM64, ARMv7 and x86-64 |
| Tested phones (ARM64) | Oppo Find X9 Pro, Android 17; Samsung Galaxy Note 20 Ultra 5G, Android 13; Samsung Galaxy Note 9, Android 10 |
| Transparent camera overlay | Android 11 or later, excluding devices classified by Android as low-RAM; tested on the Oppo and Galaxy Note 20 Ultra 5G |
| Interface and speech following | English and French, with separate speech model downloads |

Conventional teleprompting, including English and French speech following, has been tested on all three phones. Android 7–9 meet the minimum installation requirement but have not been tested on physical devices. On the Galaxy Note 9 running Android 10, the transparent overlay is unavailable and its permission and controls are omitted.

See [Recording with a phone camera](camera-overlay.md) for overlay requirements and [Microphones on Android](#microphones-on-android) for tested audio configurations.

## Install Open Auto Teleprompter

Download `OpenAutoTeleprompter-1.0.0.apk` from the **Assets** section of the project's [GitHub Releases](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/releases) page. The APK is the installation file for your Android phone.

1. Download the APK on your phone, or transfer it to your phone's Downloads folder.
2. Open the APK using your browser's downloads or your phone's file manager.
3. Android may ask you to allow installation from this source. Check that the APK came from the official GitHub release, grant **Install unknown apps** access to the browser or file manager when prompted, then return to the installer.
4. Tap **Install** and open the application when installation finishes.
5. You can turn off installation access for the browser or file manager again in Android settings.

The precise wording of the installation prompts varies between phones. Follow any security restrictions set by your organisation or device. The release also includes a SHA-256 checksum for verifying the downloaded file.

## Update an existing installation

Finish your recording and stop the teleprompter, including any active overlay. Download the newer official APK from GitHub Releases and open it as described above. Android will offer to update the existing application.

Confirm the update and open Open Auto Teleprompter. Your settings, permissions and downloaded speech models should remain available. If a permission has expired or been revoked, Android may ask for it again.

Keep the existing application installed when updating: uninstalling it removes its saved settings and downloaded models. If an update fails, check that you have downloaded the newer official APK. Development builds signed with a different key require a separate installation procedure.

## Before your first session: permissions (Android)

The first time you open the app, the permissions screen explains the access needed for speech following and camera overlay operation.

- **Microphone access:** tap **Allow** and choose **While using the app**. Android also offers **Only this time** on some phones, which grants temporary access.
- **Display over other apps:** on phones that support the overlay, tap **Allow**. In the Android settings that open, select Open Auto Teleprompter, enable the permission and return to the app.
- **Notifications:** tap **Allow** where Android requests consent. Notifications provide status information and a Stop action for the overlay.
- **Internet access:** used to download the speech models; Android grants this as part of installation.

Tap **Continue** when all applicable permissions are marked **Granted**. On subsequent launches, the app goes directly to the opening screen while these permissions remain available. You can review them in [Settings](settings.md#permissions-android).

## 1. Prepare a script

Download a first reading script in English or French from [Sample scripts](sample-scripts.md), or write your own short script in a text editor and save it as a `.txt` or `.md` file on your phone. For example:

```text
Welcome to this short demonstration.

Today I want to show you how the teleprompter follows my speech.

I can pause when I want to, and then continue naturally.
```

You can use Markdown to add headings, stage directions and language information. See [Preparing scripts](preparing-scripts.md) for examples and suggested file locations.

## 2. Choose the script

Tap ![Open Script](images/icons/folder-open.svg){ .app-icon width="24" } **Open Script** on the opening screen and select your file. The teleprompter opens automatically.

If the Android file picker offers only **Recent** and **Downloads**, open its three-dot menu and choose **Show internal storage**. You can then select your phone's storage and browse to your script folder. This option was needed on the Galaxy Note 9 running Android 10; the wording and layout may differ on other phones.

If you can see the storage location but its folders appear empty, see [Troubleshooting](troubleshooting.md#my-script-folders-appear-empty-in-the-file-picker).

The menu ![Menu](images/icons/menu.svg){ .app-icon width="24" } in the upper left also provides ![Open Script](images/icons/folder-open.svg){ .app-icon width="24" } **Open Script**, ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** and ![Settings](images/icons/settings.svg){ .app-icon width="24" } **Settings**, so you can adjust your preferences before choosing a script.

<!-- Screenshot to add: images/home-menu.png -->

<!-- Screenshot to add: images/script-picker-internal-storage.png (Galaxy Note 9, Android 10, if helpful) -->

## 3. Open the teleprompter

When a required speech model is missing, the app displays a message and a ![Download Speech Models](images/icons/download.svg){ .app-icon width="24" } **Download Speech Models** button. Tap the button and allow the download and preparation to finish. Recognition starts when ready.

You need an Internet connection and free storage for this initial preparation. The English recognition model is approximately 44 MB and the French model approximately 129 MB, in addition to the small voice-activity model and application storage. Once installed, the models allow you to use speech following offline.

Open the menu ![Menu](images/icons/menu.svg){ .app-icon width="24" } and choose ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings**. Adjust the font size and text width until the script is comfortable to read. Enable **Mirror text** if you use reflective teleprompter glass. **Show current word** provides a subtle underline to help you see the application's current position.

<!-- Screenshot to add: images/display-menu.png -->

## Microphones on Android

The phone's built-in microphone is a convenient starting point. The app can also use connected external microphones. Connect or pair your microphone before starting a session, then read a few lines to check that the teleprompter follows your speech.

The following configurations were tested on an Oppo Find X9 Pro (CPH2791), Android 17:

| Input | Connection | English | French |
| --- | --- | --- | --- |
| Oppo built-in microphone | Internal | Pass | — |
| RØDE Wireless PRO | USB-C receiver in Merged mode | Pass | Pass |
| DJI Mic 2 | USB receiver | Pass | Pass |
| DJI Mic 2 | Direct Bluetooth transmitter | Pass | Pass |

A dash indicates a combination that was not separately tested.

In further tests on the Oppo, speech recognition continued after disconnecting the RØDE USB receiver and worked after reconnecting it. The DJI Mic 2 Bluetooth connection recovered after switching the transmitter off and on. Allow a moment for reconnection, and check the microphone before recording. Android manages audio routing, and a connected receiver may remain selected when its transmitter is switched off.

See [Troubleshooting](troubleshooting.md#my-external-microphone-is-not-being-used) if your microphone is not working as expected.

## 4. Start speaking

Dismiss the menu and read your script naturally. The text follows your spoken words, adjusting to your pace. If the current-word indicator is enabled, the underline shows your position.

<!-- Screenshot to add: images/teleprompter-running.png -->

## 5. Pause when necessary

To pause speech following and adjust the display, tap the menu icon ![Menu](images/icons/menu.svg){ .app-icon width="24" } in the upper left. If you simply need to pause while speaking, stop speaking for as long as you need.

## 6. Reposition if necessary

Swipe vertically to move to another part of the script. Recognition pauses while you scroll and resumes automatically from the spoken word selected near the reading row when scrolling settles.

## 7. Resume after a pause

Tap outside the menu or use its back arrow ![Back arrow](images/icons/arrow-back.svg){ .app-icon width="24" } to resume reading. See [Using the teleprompter](using-the-teleprompter.md) for more on pausing, repositioning and speech following.

## Recording with the same Android phone

On supported phones running Android 11 or later, the transparent overlay lets you see a camera preview through the script while reading. Follow [Recording with a phone camera](camera-overlay.md) to prepare your camera and audio setup.
