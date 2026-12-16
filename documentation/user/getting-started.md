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

The signed Release 1.0 publication candidate (1.0.0+4) passed fresh installation, same-key updates and conventional teleprompting, including English and French speech following, on all three phones. Android 7–9 meet the minimum installation requirement but have not been tested on physical devices. On the Galaxy Note 9 running Android 10, the transparent overlay is unavailable and its permission and controls are omitted.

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

The first time you open the app, the permissions screen explains the access needed for speech following and camera overlay operation. The screenshots below show the setup before and after granting permissions on a phone that supports the transparent overlay.

- **Microphone access:** tap **Allow** and choose **While using the app**. Android also offers **Only this time** on some phones, which grants temporary access.
- **Display over other apps:** on phones that support the overlay, tap **Allow**. In the Android settings that open, select Open Auto Teleprompter, enable the permission and return to the app.
- **Notifications:** tap **Allow** where Android requests consent. Notifications provide status information and a Stop action for the overlay.
- **Internet access:** used to download the speech models; Android grants this as part of installation.

Tap **Continue** when all applicable permissions are marked **Granted**. On subsequent launches, the app goes directly to the opening screen while these permissions remain available. You can review them in [Settings](settings.md#permissions-android).

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Initial permission screen on the Oppo, with microphone, overlay and notifications not granted](images/first-launch-permissions.png)](images/first-launch-permissions.png)

<figcaption>Before granting permissions.</figcaption>
</figure>

<figure markdown="1">

[![Permission setup completed on the Oppo](images/first-launch-permissions-complete.png)](images/first-launch-permissions-complete.png)

<figcaption>All applicable permissions granted; Continue is available.</figcaption>
</figure>

</div>

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android settings for permission to display over other apps](images/overlay-permission-settings.png)](images/overlay-permission-settings.png)

<figcaption>Enable display over other apps in Android settings, then return to the teleprompter.</figcaption>
</figure>

</div>

On Android 10, the Galaxy Note 9 does not support the overlay and does not request runtime notification permission. Only the applicable user-granted permission is required.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Initial permission setup on the Galaxy Note 9](images/note9-first-launch-permissions.png)](images/note9-first-launch-permissions.png)

<figcaption>Android 10: microphone access is required.</figcaption>
</figure>

<figure markdown="1">

[![Completed permission setup on the Galaxy Note 9](images/note9-first-launch-permissions-complete.png)](images/note9-first-launch-permissions-complete.png)

<figcaption>Android 10: ready to continue after granting microphone access.</figcaption>
</figure>

</div>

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

The menu ![Menu](images/icons/menu.svg){ .app-icon width="24" } in the upper left also provides ![Open Script](images/icons/folder-open.svg){ .app-icon width="24" } **Open Script**, ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** and ![Settings](images/icons/settings.svg){ .app-icon width="24" } **Settings**, so you can adjust your preferences before choosing a script.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Open Auto Teleprompter opening screen](images/home-screen.png)](images/home-screen.png)

<figcaption>Open a script from the opening screen.</figcaption>
</figure>

<figure markdown="1">

[![Opening screen with the application menu expanded](images/home-menu.png)](images/home-menu.png)

<figcaption>The menu also gives access to display and application settings.</figcaption>
</figure>

</div>

If the Android file picker offers only **Recent** and **Downloads**, open its three-dot menu and choose **Show internal storage**. You can then select your phone's storage and browse to your script folder. This option was needed on the Galaxy Note 9 running Android 10; the wording and layout may differ on other phones.

If you can see the storage location but its folders appear empty, see [Troubleshooting](troubleshooting.md#my-script-folders-appear-empty-in-the-file-picker).

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android 10 Open from navigation drawer](images/note9-script-picker-open-from.png)](images/note9-script-picker-open-from.png)

<figcaption>Choose the storage location in the file picker's navigation drawer.</figcaption>
</figure>

<figure markdown="1">

[![Script folder in the Android 10 document picker](images/note9-script-picker-internal-storage.png)](images/note9-script-picker-internal-storage.png)

<figcaption>Browse to the folder containing your Markdown or plain-text script, then select it.</figcaption>
</figure>

</div>

## 3. Open the teleprompter

When a required speech model is missing, the app displays a message and a ![Download Speech Models](images/icons/download.svg){ .app-icon width="24" } **Download Speech Models** button. Tap the button and allow the download and preparation to finish. Recognition starts when ready.

You need an Internet connection and free storage for this initial preparation. The English recognition model is approximately 44 MB and the French model approximately 129 MB, in addition to the small voice-activity model and application storage. Once installed, the models allow you to use speech following offline.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Speech model download progress in the teleprompter](images/model-download.png)](images/model-download.png)

<figcaption>Wait for the required speech models to download and prepare.</figcaption>
</figure>

<figure markdown="1">

[![A loaded example script in the teleprompter](images/script-loaded.png)](images/script-loaded.png)

<figcaption>Once the script is ready, you can begin reading.</figcaption>
</figure>

</div>

Open the menu ![Menu](images/icons/menu.svg){ .app-icon width="24" } and choose ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings**. Adjust the font size and text width until the script is comfortable to read. Enable **Mirror text** if you use reflective teleprompter glass. **Show current word** provides a subtle underline to help you see the application's current position. See [Display controls](controls.md#display-controls) for an illustrated reference.

## Microphones on Android

The phone's built-in microphone is a convenient starting point. The app can also use connected external microphones. Connect or pair your microphone before starting a session, then read a few lines to check that the teleprompter follows your speech.

The following configurations were tested on an Oppo Find X9 Pro (CPH2791), Android 17:

| Input | Connection | English | French |
| --- | --- | --- | --- |
| Oppo built-in microphone | Internal | Pass | — |
| RØDE Wireless PRO | USB-C receiver in Merged mode | Pass | Pass |
| DJI Mic 2 | USB receiver | Pass | Pass |
| DJI Mic 2 | Direct Bluetooth transmitter | Pass | Pass |

A dash indicates a combination that was not separately tested in this named-microphone matrix. The final release tests also confirmed internal, USB and Bluetooth microphone operation and recovery on the Galaxy Note 20 Ultra, and internal and USB microphone operation and recovery on the Galaxy Note 9. The specific external microphone models were not recorded for these Samsung tests; Bluetooth microphones were not separately tested on the Note 9.

In further tests on the Oppo, speech recognition continued after disconnecting the RØDE USB receiver and worked after reconnecting it. The DJI Mic 2 Bluetooth connection recovered after switching the transmitter off and on. Allow a moment for reconnection, and check the microphone before recording. Android manages audio routing, and a connected receiver may remain selected when its transmitter is switched off.

See [Troubleshooting](troubleshooting.md#my-external-microphone-is-not-being-used) if your microphone is not working as expected.

## 4. Start speaking

Dismiss the menu and read your script naturally. The text follows your spoken words, adjusting to your pace. If the current-word indicator is enabled, the underline shows your position.

See [Microphone status](controls.md#microphone-status) for an illustration of the reading display and its indicators.

## 5. Pause when necessary

To pause speech following and adjust the display, tap the menu icon ![Menu](images/icons/menu.svg){ .app-icon width="24" } in the upper left. If you simply need to pause while speaking, stop speaking for as long as you need.

## 6. Reposition if necessary

Swipe vertically to move to another part of the script. Recognition pauses while you scroll and resumes automatically from the spoken word selected near the reading row when scrolling settles.

## 7. Resume after a pause

Tap outside the menu or use its back arrow ![Back arrow](images/icons/arrow-back.svg){ .app-icon width="24" } to resume reading. See [Using the teleprompter](using-the-teleprompter.md) for more on pausing, repositioning and speech following.

## Recording with the same Android phone

On supported phones running Android 11 or later, the transparent overlay lets you see a camera preview through the script while reading. Follow [Recording with a phone camera](camera-overlay.md) to prepare your camera and audio setup.
