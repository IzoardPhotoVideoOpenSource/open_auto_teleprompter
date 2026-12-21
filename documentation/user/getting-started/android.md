# Getting started on Android

This guide takes you from installing Open Auto Teleprompter to reading your first script. Set aside a little time to complete permission setup, download the speech models and find a comfortable display layout before your first recording.

## Android availability and compatibility

Release 1.0 is available for Android. Check that your device meets the requirements for the presentation mode you intend to use.

| Requirement or feature | Release 1.0 |
| --- | --- |
| Android version | Android 7.0 (API 24) or later |
| Processor architectures | ARM64, ARMv7 and x86-64 |
| Transparent camera overlay | Android 11 or later, excluding devices classified by Android as low-RAM |
| Interface and speech following | English and French, with separate speech model downloads |

See [Tested configurations for Android](../tested-configurations/android.md) for the devices, Android versions and microphones used in release testing. Meeting the installation requirements does not necessarily mean that a particular configuration has been tested. See [Differences on earlier Android versions](#differences-on-earlier-android-versions) for permission and file-picker differences.

See [Recording with a phone camera](../camera-overlay.md) for overlay requirements.

## Install Open Auto Teleprompter for the first time

Open the **Assets** section, near the bottom of the project's [GitHub Releases](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/releases) page. This lists all of the files in the release. Locate the  `OpenAutoTeleprompter-x.y.z.apk` file. This is the installation file for your Android device. Optionally, download the `.txt` and `.md` files. These are the sample scripts you can use to try out Open Auto Teleprompter in English and French.

1. Download the APK to your phone. You can use your phone's browser directly from the GitHub releases page. Your browser may warn you about the file and ask you to confirm if you want to download it. This is perfectly normal for installation files from sources other than the official PlayStore.
2. Open the APK from your phone browser's Downloads. Choose the Package installer to process the file.
3. Android may ask you to allow installation from this source. Check that the APK came from the official GitHub release, grant **Install unknown apps** access to the browser or file manager when prompted, then return to the installer.
4. Tap **Install** and open the application when installation finishes.
5. If you wish, you can turn off installation access for the browser again in Android settings.

Alternatively, you can download the APK to a computer and transfer the file manually to your to your phone. Then locate the file using your phone's file manager and select it to install Open Auto Teleprompter. Again, you may be asked to confirm the installation because it came from an unauthorised source.

The **Assets** section also includes a `SHA256SUMS` file. If you want to check the integrity of your download, calculate the SHA-256 checksum of the APK using a checksum utility on your phone or computer and compare it with the value listed for the APK in `SHA256SUMS`.

## Update an existing installation

If Open Auto Teleprompter is already installed, Android will offer to update the existing application. In this case, your settings, permissions and downloaded speech models should remain available. If a permission has expired or been revoked, Android may ask for it again.

## Before your first session: permissions (Android)

When you start Open Auto Teleprompter for the first time, you'll see the permissions screen. Here you grant the permissions that Open Auto Teleprompter needs.  The screen explains why each permission is required, and provides a button you can use to allow it.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Initial permissions screen with microphone, overlay and notification access not granted](../images/first-launch-permissions.png)](../images/first-launch-permissions.png)

<figcaption>The permissions screen before setup.</figcaption>
</figure>

</div>

When you click an **Allow** button, Android will present an appropriate screen or dialogue for that specific permission.

If you are using an older variant of Android, the permissions screen and Android's own permission dialogs and settings may look different. (See [Differences on earlier Android versions](#differences-on-earlier-android-versions)).

### Allow microphone access

Tap **Allow** under **Microphone access**. Android opens a permission dialog. Choose **While using the app** (or the equivalent option allowing microphone access while the app is in use). The dialog closes and the app shows the permission as granted. Avoid a temporary grant such as **Only this time** if you want the permission to remain available next time you use Open Auto Teleprompter.

### Allow display over other apps

This permission allows the teleprompter to appear over a camera app. It won't appear if your device does not support this feature.

1. Tap **Allow** under **Display over other apps** on the app's permissions screen.
2. Android opens its own special-access settings. If you see a list of apps, scroll to **Open Auto Teleprompter** and tap its entry. If Android opens the app-specific settings page directly, proceed to the next step.
3. Check that the page identifies Open Auto Teleprompter. Turn on the switch labelled **Display over other apps** (sometimes called **Allow display over other apps** or **Appear on top**).
4. Use Android's Back button or back gesture to return to Open Auto Teleprompter. If the first Back action returns you to the list of apps, go back again. The app's permissions screen should now show **Granted** for display over other apps.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android app-specific Display over other apps settings showing the Open Auto Teleprompter name and enabled switch](../images/overlay-permission-settings.png)](../images/overlay-permission-settings.png)

<figcaption>Android Settings: the app-specific permission page after turning on the switch. Use Back to return to setup.</figcaption>
</figure>

</div>

### Allow notifications and finish setup

Tap **Allow** under **Notifications**, then choose **Allow** in the Android permission dialog. Notifications provide status information and an additional way to stop the transparent overlay from the Android status bar.

When all applicable permissions are marked **Granted**, tap **Continue** to reach the normal opening screen.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Completed app permissions screen with all applicable permissions granted](../images/first-launch-permissions-complete.png)](../images/first-launch-permissions-complete.png)

<figcaption>Permission setup complete. Tap Continue.</figcaption>
</figure>

</div>

You don't need to grant Internet access to Open Auto Teleprompter. It is granted automatically by Android. It is needed only to download speech models. Normal operation of Open Auto Teleprompter works without it.

You can review the settings for Open Auto Teleprompter at any time by using the [Settings](../settings.md#permissions-android) menu.

## 1. Choose your language

Open Auto Teleprompter's user interface appears in the language of your device, if supported. Otherwise it appears in English.

By default, Open Auto Teleprompter sets the language used for scripts to English. You can change this in, [Settings](../settings.md), to any of the supported languages.

## 2. Choose a script

If you don't already have a suitable script, you can download a  ready-to-read English or French script from [Sample scripts](../sample-scripts.md) and save it on your phone. If using a plain-text sample, make sure the default script language in [Settings](../settings.md#default-teleprompter-script-language) matches the language you intend to read.

You can also write your own script in any text editor and save it as a plain-text (`.txt`) or Markdown (`.md`) file. See [Preparing scripts](../preparing-scripts.md).

Tap ![Open Script](../images/icons/folder-open.svg){ .app-icon width="24" } **Open Script** on the opening screen, to choose the script you want to read.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Opening screen with Open Script button](../images/home-screen.png)](../images/home-screen.png)

<figcaption>Tap Open Script to choose your file.</figcaption>
</figure>

</div>

Android opens its file picker. Navigate to the folder where you saved the script. For example, this might be **Downloads** if you used your browser to download one of the sample scripts.  Tap the file to open it. The teleprompter starts automatically.

You can also choose a script or change preferences through the application menu; see [Controls](../controls.md#opening-and-dismissing-the-menu).

## 3. Use the teleprompter

Whenever a speech model needs to be downloaded, Open Auto Teleprompter displays a message and a ![Download Speech Models](../images/icons/download.svg){ .app-icon width="24" } **Download Speech Models** button. This will happen the first time you run the app. Tap the button and wait until the download and preparation are complete.

You need an Internet connection and free storage for this initial preparation. The English recognition model is approximately 44 MB and the French model approximately 129 MB. Other than when installing speech models, Open Auto Teleprompter works locally to your device, without needing a network connection.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Speech-model download in progress](../images/model-download.png)](../images/model-download.png)

<figcaption>Wait for the download and preparation to finish.</figcaption>
</figure>

<figure markdown="1">

[![Loaded script with Listening status and the first spoken word underlined](../images/script-loaded.png)](../images/script-loaded.png)

<figcaption>The script is ready when recognition starts and the header shows Listening.</figcaption>
</figure>

</div>

Open the menu ![Menu](../images/icons/menu.svg){ .app-icon width="24" } and choose ![Display settings](../images/icons/tune.svg){ .app-icon width="24" } **Display settings** if you need to adjust font size or text width. Enable **Mirror text** only if you are reading through reflective teleprompter glass. See [Display controls](../controls.md#display-controls) for an illustrated reference.

## 4. Start speaking

Dismiss the menu and read your script naturally. The text follows your spoken words, adjusting to your pace. If the current-word indicator is enabled, the underline shows your position.

See [Microphone status](../controls.md#microphone-status) for an illustration of the reading display and its indicators.

## 5. Pause when necessary

If you simply need to pause, stop speaking for as long as you need.

To pause speech following and adjust the display, tap the menu icon ![Menu](../images/icons/menu.svg){ .app-icon width="24" } at the upper left of the screen. Change any settings as needed.

Tap outside the menu or use its back arrow ![Back arrow](../images/icons/arrow-back.svg){ .app-icon width="24" } to resume reading.

## 6. Reposition if necessary

Swipe vertically to move to another part of the script. Recognition pauses while you scroll and resumes automatically when you stop scrolling. The current word indicator shows the approximate position from which the teleprompter expects to restart.

See [Using the teleprompter](../using-the-teleprompter.md) for more on pausing, repositioning and speech following.

## Recording and reading on the same Android phone

On supported phones, the transparent overlay lets you see a camera preview through the script while reading. Follow [Recording with a phone camera](../camera-overlay.md) to prepare your camera and audio setup.

## Microphones on Android

Open Auto Teleprompter uses your device's built-in microphone. It can also use external microphones connected via USB or Bluetooth. Connect or pair your microphone before starting a session, then read a few lines to check that the teleprompter follows your speech.

See [Tested microphone configurations](../tested-configurations/android.md#microphone-configurations) for details of specific microphone combinations that have been tested with Open Auto Teleprompter.

See [Troubleshooting](../troubleshooting.md#my-external-microphone-is-not-being-used) if your microphone is not working as expected.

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

[![Android 10 permission screen with microphone access as the only user-granted permission](../images/note9-first-launch-permissions.png)](../images/note9-first-launch-permissions.png)

<figcaption>Example on Android 10: grant microphone access, then tap Continue when available.</figcaption>
</figure>

</div>

### Finding scripts in the file picker

On some older Android implementations, including the Android 10 configuration used for release testing, the file picker's navigation drawer may initially show only **Recent** and **Downloads**, rather than the phone's internal storage.

If you need to browse other folders, open the picker's three-dot menu and choose **Show internal storage**, if that option is available. Open the navigation drawer using the menu at the upper left, choose the phone's storage entry, then browse to the folder containing your script and tap the file.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android 10 file picker navigation drawer with storage locations](../images/note9-script-picker-open-from.png)](../images/note9-script-picker-open-from.png)

<figcaption>Open from: choose the phone's storage entry once it is visible.</figcaption>
</figure>

<figure markdown="1">

[![Android 10 document picker showing a folder of script files](../images/note9-script-picker-internal-storage.png)](../images/note9-script-picker-internal-storage.png)

<figcaption>Browse to your script folder and select the file.</figcaption>
</figure>

</div>

The screenshots illustrate navigation after internal storage is available; they do not show the overflow menu used to enable it. The exact storage names and menus vary between Android implementations. You can also save scripts in Downloads and select them from there.
