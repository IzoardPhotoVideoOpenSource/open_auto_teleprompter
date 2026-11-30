# Getting started

This section takes you through a first teleprompter session.

## Android compatibility

The current application has an installation floor of Android 7.0 (API 24).
This is not a guarantee of operation on every Android version from 7.0 onward.
Transparent overlay presentation requires Android 11 or later and a device
that supports the overlay. Android 13 and later require notification consent
through Android's runtime permission mechanism. The current reference device
with field-test evidence is the Oppo Find X9 Pro running Android 17; final
Release 1 supported device and OS coverage is still being qualified.

Installing the APK does not require developer tools or Android 17 solely
because the application is built using the Android 17 SDK.

## 1. Prepare a script

Auto Teleprompter can open Markdown (`.md`) and plain-text (`.txt`) files.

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

On desktop platforms, Auto Teleprompter remembers the directory from which you
last successfully selected a script, so choosing another script should return
you to the same location.

The hamburger menu also offers **Load script**, **Display** and **Settings**
before a script is selected. Display preferences can be configured in advance.

<!-- Screenshot to add: images/home-menu.png -->

## 3. Open the teleprompter

After choosing a script, the teleprompter opens automatically. Allow microphone
access and wait for required model downloads and preparation. Recognition starts
when ready.

Tap the hamburger icon and choose **Display**. You can adjust the display to suit your camera position and
reading distance. Useful first adjustments are text size, spoken-text width and
mirror mode if you are using a physical reflective teleprompter.

You can also enable **Show current word** if you want a subtle underline showing
the application's current spoken-word position. This indicator is optional and
is on by default.

<!-- Screenshot to add: images/display-menu.png -->

## Microphones on Android

Auto Teleprompter uses the phone's microphone by default and can select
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
separately instrumented log reviews. USB disconnection/recovery while running
is not a supported use case.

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

When scrolling settles, Auto Teleprompter selects a spoken word near the reading row (30% from the top of the script viewport), makes that the new speech-following position, and resumes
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
permissions, microphone requirements and the hide/restore workflow. Normal opaque
presentation does not require overlay permission.
