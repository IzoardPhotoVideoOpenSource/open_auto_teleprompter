# Controlling the overlay

On compatible Android devices, the [transparent overlay](glossary.md#transparent-overlay) displays the script above another application. The overlay requires Android 11 or later on a device that Android does not classify as low-RAM. You need to allow **Display over other apps** during [initial setup](getting-started/android.md#before-your-first-session-permissions-android).

The following controls are common to recording on the [teleprompter device](glossary.md#teleprompter-device) and remotely controlling a separate camera. See [Using the teleprompter while recording](recording/index.md) for help choosing and preparing a recording configuration.

## Start the overlay

1. Open the app you want to use beneath the teleprompter, such as a camera or remote camera-control app. Prepare it for recording and make sure it does not need the teleprompter device's microphone.
2. Return to Open Auto Teleprompter, open your script and allow speech recognition to become ready.
3. Close the menu and tap ![Start transparent overlay](images/icons/open-in-new.svg){ .app-icon width="24" } **Start transparent overlay** in the upper-right header.
4. The script appears above the other app. If it displays a camera preview, you can see the preview through the script background while reading.

The overlay covers the screen and receives your touch gestures. Hide the script temporarily to interact directly with the app beneath it.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Normal teleprompter presentation with overlay activation control](images/overlay-activation.png)](images/overlay-activation.png)

<figcaption>Start the transparent overlay using the control in the upper-right header.</figcaption>
</figure>

<figure markdown="1">

[![Transparent script above a portrait camera preview](images/camera-overlay.png)](images/camera-overlay.png)

<figcaption>Read the script while viewing the camera preview beneath it.</figcaption>
</figure>

</div>

## Device orientation

Rotate the teleprompter device to suit your presentation. The script reflows to match the device's orientation, even if the other app stays in portrait.

During rotation the overlay briefly fades while the layout adjusts. Recognition normally continues. Finish any manual scrolling gesture before rotating, or reposition the script again afterwards if necessary.

<div class="guide-screenshots guide-screenshots--wide" markdown="1">

<figure markdown="1">

[![Transparent overlay with the script reflowed in landscape](images/camera-overlay-landscape.png)](images/camera-overlay-landscape.png)

<figcaption>The overlay adapts to landscape orientation.</figcaption>
</figure>

</div>

## Adjust the overlay display

Tap the menu icon ![Menu](images/icons/menu.svg){ .app-icon width="24" } and choose ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings**. Adjust font size and text width for comfortable reading. The **Overlay background opacity** slider helps you balance the script and the camera preview.

See [Background opacity](controls.md#background-opacity-android-overlay-only) for the opacity settings. Dismiss the menu when ready to continue.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Overlay display settings with background opacity control](images/overlay-opacity-menu.png)](images/overlay-opacity-menu.png)

<figcaption>Adjust the background opacity to balance the script and camera preview.</figcaption>
</figure>

</div>

## Access controls in the other app

You can temporarily hide the script to interact with the app beneath it, for example to adjust camera settings or start and stop a recording.

1. Tap ![Hide teleprompter](images/icons/visibility-off.svg){ .app-icon width="24" } **Hide teleprompter** in the upper-right header. The script is replaced by a small floating button displaying the full-colour Open Auto Teleprompter app icon. Speech recognition and microphone capture stop.
2. Use the controls in the other app.
3. Tap the floating app icon to restore the script at its previous position. [Speech following](glossary.md#speech-following) resumes unless you left it paused.

If the floating button covers a control, press and hold it, then drag it to a convenient position. Release it to leave the button there. Its position is retained during the overlay session and adjusted when the phone rotates. The icon follows the phone's orientation even if the camera interface stays in portrait.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Camera preview with the small full-colour floating teleprompter icon](images/overlay-floating-restore.png)](images/overlay-floating-restore.png)

<figcaption>The script is hidden. Tap the floating app icon to restore it, or drag it out of the way.</figcaption>
</figure>

</div>

## Finish the overlay session

Tap ![Return to normal presentation](images/icons/fullscreen.svg){ .app-icon width="24" } **Return to normal presentation** in the overlay header to return to the conventional teleprompter. You can also use **Stop overlay** in the Android notification. Android may also display its own notification when an app is drawing over the screen. Returning directly to Open Auto Teleprompter, locking the screen or revoking overlay permission ends the overlay session.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android overlay notification with Stop action](images/camera-overlay-notification.png)](images/camera-overlay-notification.png)

<figcaption>Use Stop overlay in the notification to end the session.</figcaption>
</figure>

</div>

## Permissions and troubleshooting

Review microphone, display-over-other-apps and notification access in **Settings → Permissions**. If the overlay does not appear, see [The transparent overlay is unavailable or does not appear](troubleshooting.md#the-transparent-overlay-is-unavailable-or-does-not-appear). If speech following fails because another app is capturing audio, see [The camera or teleprompter cannot use the microphone](troubleshooting.md#the-camera-or-teleprompter-cannot-use-the-microphone).
