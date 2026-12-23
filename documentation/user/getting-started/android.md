# Getting started on Android

This guide takes you from installing Open Auto Teleprompter to reading your first script. Set aside a little time to complete permission setup, download the [speech models](../glossary.md#speech-recognition-model) and find a comfortable display layout before your first recording.

## Android compatibility

The Android version of Open Auto Teleprompter is built to run on devices dating from late 2016 to the present. The [transparent overlay](../glossary.md#transparent-overlay) feature supports newer devices, dating from late 2020 to the present.

| Requirement or feature | Release 1.0 |
| --- | --- |
| Android version | Android 7.0 (API 24) or later (from around September 2016)|
| Processor architectures | ARM64, ARMv7 and x86-64 |
| Transparent camera overlay | Android 11 or later (from around September 2020), excluding devices classified by Android as low-RAM |
| Direct Bluetooth microphones | Android 12 or later, with compatible Bluetooth microphones |

For full details of the devices, Android versions and microphones used in official release testing, see [Tested configurations for Android](../tested-configurations/android.md).

## Install Open Auto Teleprompter for the first time

Open the **Assets** section, near the bottom of the project's [GitHub Releases](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/releases) page. This lists all of the files in the release. Locate the  `OpenAutoTeleprompter-x.y.z.apk` file. This is the installation file for your Android device. Optionally, download the `.txt` and `.md` files. These are the sample scripts you can use to try out Open Auto Teleprompter in English and French.

1. Download the APK to your phone. You can use your phone's browser directly from the GitHub releases page. Your browser may warn you about the file and ask you to confirm if you want to download it. This is perfectly normal for installation files from sources other than the official PlayStore.
2. Open the APK from your phone browser's Downloads. Choose the Package installer to process the file.
3. Android may ask you to allow installation from this source. Check that the APK came from the official GitHub release, grant **Install unknown apps** access to the browser or file manager when prompted, then return to the installer.
4. Tap **Install** and open the application when installation finishes.
5. If you wish, you can turn off installation access for the browser again in Android settings.

Rather than downloading directly to your device, you can download the APK to a computer and transfer the file manually. Then locate the file using your phone's file manager and select it to install Open Auto Teleprompter. Again, you may be asked to confirm the installation because it came from an unauthorised source.

The **Assets** section also includes a `SHA256SUMS` file. If you want to check the integrity of your download, calculate the SHA-256 checksum of the APK using a checksum utility on your phone or computer and compare it with the value listed for the APK in `SHA256SUMS`.

## Update an existing installation

If Open Auto Teleprompter is already installed, Android will offer to update the existing application when you run open the APK file. In this case, your settings, permissions and downloaded speech models should remain available. However, if a permission has expired or been revoked, Android may ask for it again.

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

Tap **Allow** under **Microphone access**. Android opens a permission dialog. Choose **While using the app** (or the equivalent option allowing microphone access while the app is in use). The dialog closes and the app shows the permission as granted. Avoid a temporary grant such as **Only this time** if you want to avoid having to grant the permission the next time you use Open Auto Teleprompter.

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

Tap **Allow** under **Notifications**, then choose **Allow** in the Android permission dialog. Notifications provide status information and an additional way to stop the transparent overlay, from the Android status bar.

When all applicable permissions are marked **Granted**, tap **Continue** to reach the normal opening screen.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Completed app permissions screen with all applicable permissions granted](../images/first-launch-permissions-complete.png)](../images/first-launch-permissions-complete.png)

<figcaption>Permission setup complete. Tap Continue.</figcaption>
</figure>

</div>

You don't need to grant Internet access to Open Auto Teleprompter. It is granted automatically by Android. It is needed only to download speech models. Normal operation of Open Auto Teleprompter does not require network access.

You can review the settings for Open Auto Teleprompter at any time by using the [Settings](../settings.md#permissions-android) menu.

## Optionally, choose your language

Open Auto Teleprompter's user interface appears in the language of your device, if supported. Otherwise it appears in English. You can control which supported language is used from [Settings](../settings.md).

By default, Open Auto Teleprompter sets the language used for scripts to English. You can change this to any of the supported script languages from [Settings](../settings.md),

## Choose a script

If you don't already have a suitable script, you can download ready-to-read examples from [Sample scripts](../sample-scripts.md), and save them on your phone. Example scripts are available in each of the the supported languages.  If using a plain-text sample make sure the default script language, in [Settings](../settings.md#default-teleprompter-script-language), matches the language you intend to read.

You can also write your own script in any text editor and save it as a plain-text (`.txt`) or Markdown (`.md`) file. See [Preparing scripts](../preparing-scripts.md).

Tap ![Open Script](../images/icons/folder-open.svg){ .app-icon width="24" } **Open Script** on the opening screen, to choose the script you want to read.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Opening screen with Open Script button](../images/home-screen.png)](../images/home-screen.png)

<figcaption>Tap Open Script to choose your file.</figcaption>
</figure>

</div>

Android opens its file picker. Navigate to the folder where you saved the script. For example, this might be **Downloads** if you used your browser to download one of the sample scripts.  Tap the file to open it. The teleprompter starts automatically.

You can also choose a script or change preferences through the application menu. See [Controls](../controls.md#opening-and-dismissing-the-menu) for details.

## Use the teleprompter

Whenever a [speech model](../glossary.md#speech-recognition-model) needs to be downloaded, Open Auto Teleprompter displays a message and a ![Download Speech Models](../images/icons/download.svg){ .app-icon width="24" } **Download Speech Models** button. This will happen the first time you run the app. Tap the button and wait until the download and preparation are complete.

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

Open the menu ![Menu](../images/icons/menu.svg){ .app-icon width="24" } and choose ![Display settings](../images/icons/tune.svg){ .app-icon width="24" } **Display settings** if you need to adjust font size or text width. Enable **Mirror text** only if you are reading when using a [physical teleprompter](../glossary.md#physical-teleprompter). See [Display settings](../controls.md#display-settings) for full details.

## Start speaking

Dismiss the menu and read your script naturally. The text follows your spoken words, adjusting to your pace. If the current-word indicator is enabled, the underline shows your position.

See [Microphone status](../controls.md#microphone-status) for an illustration of the reading display and its indicators.

## Pause when necessary

If you simply need to pause, stop speaking for as long as you need.

To pause [speech following](../glossary.md#speech-following) and adjust the display, tap the menu icon ![Menu](../images/icons/menu.svg){ .app-icon width="24" } at the upper left of the screen. Change any settings as needed.

Tap outside the menu or use its back arrow ![Back arrow](../images/icons/arrow-back.svg){ .app-icon width="24" } to resume reading.

## 6. Reposition if necessary

Swipe vertically to move to another part of the script. Recognition pauses while you scroll and resumes automatically when you stop scrolling. The current word indicator shows the approximate position from which the teleprompter expects to restart.

See [Controlling the teleprompter](../using-the-teleprompter.md) for more on pausing, repositioning and speech following.

## Recording and reading on the same Android phone

On supported phones, the [transparent overlay](../glossary.md#transparent-overlay) lets you see a camera preview through the script while reading. See [Using the teleprompter while recording](../recording/index.md) to choose and prepare your camera and audio setup.

## Microphones on Android

You can use the built-in microphone or a compatible USB microphone, including a wireless microphone with a USB receiver. Direct Bluetooth microphones are supported on compatible devices running Android 12 or later. See [Microphones](../microphones/index.md) for instructions on connecting external microphones.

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

If you need to browse other folders, open the picker's three-dot menu and choose **Show internal storage**, if that option is available. Open the navigation drawer using the menu at the upper left, choose the phone's storage entry, in this case **Galaxy Note 9**. Then browse to the folder containing your script and tap the file.

<div class="guide-screenshots guide-screenshots--bordered" markdown="1">

<figure markdown="1">

[![Android 10 file picker navigation drawer with storage locations](../images/note9-script-picker-open-from.png)](../images/note9-script-picker-open-from.png)

<figcaption>Open from: choose the phone's storage entry once it is visible.</figcaption>
</figure>

<figure markdown="1">

[![Android 10 document picker showing a folder of script files](../images/note9-script-picker-internal-storage.png)](../images/note9-script-picker-internal-storage.png)

<figcaption>Browse to your script folder and select the file.</figcaption>
</figure>

</div>

The exact storage names and menus vary between Android implementations.
