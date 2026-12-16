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

The signed Release 1.0 publication candidate (1.0.0+4) passed fresh installation, same-key updates and conventional teleprompting, including English and French speech following, on all three phones. Android 7–9 meet the minimum installation requirement but have not been tested on physical devices. See [Differences on earlier Android versions](#differences-on-earlier-android-versions) for permission and file-picker differences.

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

Open the app after installation. The permissions screen explains why access is needed and provides an **Allow** button for each permission that requires your approval.

The following walkthrough shows setup on Android 13 or later on a phone that supports the camera overlay. Android's own permission dialogs and settings screens may look different on your phone. If fewer permissions are listed, see [Differences on earlier Android versions](#differences-on-earlier-android-versions).

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Initial permissions screen with microphone, overlay and notification access not granted](images/first-launch-permissions.png)](images/first-launch-permissions.png)

<figcaption>The app's permissions screen before setup.</figcaption>
</figure>

</div>

### Allow microphone access

Tap **Allow** under **Microphone access**. Android opens a permission dialog. Choose **While using the app** (or the equivalent option allowing microphone access while the app is in use). The dialog closes and the app shows the permission as granted. Avoid a temporary grant such as **Only this time** if you want the permission to remain available for subsequent sessions.

### Allow display over other apps

This permission allows the teleprompter to appear over a camera app. On phones that support this feature, the permission is required during setup even if you intend to use only the normal teleprompter display.

1. Tap **Allow** under **Display over other apps** on the app's permissions screen.
2. Android opens its own special-access settings. If you see a list of apps, scroll to **Open Auto Teleprompter** and tap its entry. If Android opens the app-specific settings page directly, proceed to the next step.
3. Check that the page identifies Open Auto Teleprompter. Turn on the switch labelled **Display over other apps** (sometimes called **Allow display over other apps** or **Appear on top**).
4. Use Android's Back button or back gesture to return to Open Auto Teleprompter. If the first Back action returns you to the list of apps, go back again. The app's permissions screen should now show **Granted** for display over other apps.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android app-specific Display over other apps settings showing the Open Auto Teleprompter name and enabled switch](images/overlay-permission-settings.png)](images/overlay-permission-settings.png)

<figcaption>Android Settings: the app-specific permission page after turning on the switch. Use Back to return to setup.</figcaption>
</figure>

</div>

### Allow notifications and finish setup

Tap **Allow** under **Notifications**, then choose **Allow** in the Android permission dialog. Notifications provide status information and a way to stop the overlay.

Internet access is granted automatically by Android; there is no separate permission to approve. It is needed to download speech models.

When all applicable permissions are marked **Granted**, tap **Continue** to reach the opening screen.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Completed app permissions screen with all applicable permissions granted](images/first-launch-permissions-complete.png)](images/first-launch-permissions-complete.png)

<figcaption>Permission setup complete. Tap Continue.</figcaption>
</figure>

</div>

On subsequent launches, the app goes directly to the opening screen while the required permissions remain granted. You can review them later in [Settings](settings.md#permissions-android).

## 1. Prepare a script

For your first session, download a ready-to-read English or French script from [Sample scripts](sample-scripts.md) and save it on your phone. If using a plain-text sample, make sure the default script language in [Settings](settings.md#default-teleprompter-script-language) matches the language you intend to read.

You can also write your own script in any text editor and save it as a UTF-8 plain-text (`.txt`) or Markdown (`.md`) file. See [Preparing scripts](preparing-scripts.md) for formatting and language declarations.

## 2. Choose the script

Tap ![Open Script](images/icons/folder-open.svg){ .app-icon width="24" } **Open Script** on the opening screen.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Opening screen with Open Script button](images/home-screen.png)](images/home-screen.png)

<figcaption>Tap Open Script to choose your file.</figcaption>
</figure>

</div>

Android opens its file picker. Navigate to the folder where you saved the script (for example, **Downloads**) and tap the file to open it. The teleprompter opens automatically.

If internal storage is not visible in the picker, see [Differences on earlier Android versions](#differences-on-earlier-android-versions). If the storage location is visible but its folders appear empty, see [Troubleshooting](troubleshooting.md#my-script-folders-appear-empty-in-the-file-picker).

You can also choose a script or change preferences through the application menu; see [Controls](controls.md#opening-and-dismissing-the-menu).

## 3. Open the teleprompter

When a required speech model is missing, the app displays a message and a ![Download Speech Models](images/icons/download.svg){ .app-icon width="24" } **Download Speech Models** button. Tap it and wait until the download and preparation are complete.

You need an Internet connection and free storage for this initial preparation. The English recognition model is approximately 44 MB and the French model approximately 129 MB, in addition to the small voice-activity model and application storage. Once installed, the models allow you to use speech following offline.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Speech-model download in progress](images/model-download.png)](images/model-download.png)

<figcaption>Wait for the download and preparation to finish.</figcaption>
</figure>

<figure markdown="1">

[![Loaded script with Listening status and the first spoken word underlined](images/script-loaded.png)](images/script-loaded.png)

<figcaption>The script is ready when recognition starts and the header shows Listening.</figcaption>
</figure>

</div>

Open the menu ![Menu](images/icons/menu.svg){ .app-icon width="24" } and choose ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** if you need to adjust font size or text width. Enable **Mirror text** only if you are reading through reflective teleprompter glass. See [Display controls](controls.md#display-controls) for an illustrated reference.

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

## Differences on earlier Android versions

The permissions and file-selection screens can vary with the Android version and the phone manufacturer's software. The main setup procedure remains the same: grant the permissions that are presented, then open a script.

### Permissions and feature availability

| Android version | Permissions requested during setup |
| --- | --- |
| Android 13 and later (API 33+; Android 13 introduced in 2022) | Microphone and notifications; display over other apps on phones that support the overlay. |
| Android 11–12 (API 30–32; versions introduced in 2020–2022) | Microphone; display over other apps on phones that support the overlay. No runtime notification permission. |
| Android 7–10 (API 24–29; versions introduced in 2016–2019) | Microphone only. The transparent overlay is unavailable in Open Auto Teleprompter on these versions. No runtime notification permission. |

The overlay is also unavailable on phones that Android classifies as low-RAM, regardless of Android version. When the overlay is unavailable, its permission, activation control and opacity setting are omitted.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android 10 permission screen with microphone access as the only user-granted permission](images/note9-first-launch-permissions.png)](images/note9-first-launch-permissions.png)

<figcaption>Example on Android 10: grant microphone access, then tap Continue when available.</figcaption>
</figure>

</div>

Android 10 has been tested on a physical phone. Android 7–9 meet the minimum installation requirement but have not been tested on physical devices.

### Finding scripts in the file picker

On some older Android implementations, including the Android 10 configuration used for release testing, the file picker's navigation drawer may initially show only **Recent** and **Downloads**, rather than the phone's internal storage.

If you need to browse other folders, open the picker's three-dot menu and choose **Show internal storage**, if that option is available. Open the navigation drawer using the menu at the upper left, choose the phone's storage entry, then browse to the folder containing your script and tap the file.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android 10 file picker navigation drawer with storage locations](images/note9-script-picker-open-from.png)](images/note9-script-picker-open-from.png)

<figcaption>Open from: choose the phone's storage entry once it is visible.</figcaption>
</figure>

<figure markdown="1">

[![Android 10 document picker showing a folder of script files](images/note9-script-picker-internal-storage.png)](images/note9-script-picker-internal-storage.png)

<figcaption>Browse to your script folder and select the file.</figcaption>
</figure>

</div>

The screenshots illustrate navigation after internal storage is available; they do not show the overflow menu used to enable it. The exact storage names and menus vary between Android implementations. You can also save scripts in Downloads and select them from there.
