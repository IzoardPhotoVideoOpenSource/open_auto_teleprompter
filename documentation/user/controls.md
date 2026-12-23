# Controls

The header remains above the script as it scrolls. It gives you access to the menu, microphone status and, in normal presentation, your position in the script.

## Microphone status

The microphone indicator helps you check that speech is reaching the teleprompter. It does not identify which microphone is being used; see [Microphones](microphones/index.md) for connection and setup guidance.

| Symbol | Colour | Meaning |
| --- | --- | --- |
| ![Microphone](images/icons/mic.svg){ .app-icon width="24" } | Green | Speech is being detected. |
| ![Microphone](images/icons/mic.svg){ .app-icon width="24" } | Grey | Listening, with no speech detected. |
| ![Microphone off](images/icons/mic-off.svg){ .app-icon width="24" } | Grey | Recognition is paused or preparing. |
| ![Microphone off](images/icons/mic-off.svg){ .app-icon width="24" } | Red | Audio is unavailable or recognition has encountered an error. |

The percentage in the normal presentation header shows your current position in the script. On phones that support the transparent overlay, the header also includes the ![Start transparent overlay](images/icons/open-in-new.svg){ .app-icon width="24" } **Start transparent overlay** control.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Reading display with current word underline, stage directions and header indicators](images/teleprompter-running.png)](images/teleprompter-running.png)

<figcaption>The header shows microphone status and script progress. The underline indicates the current spoken word.</figcaption>
</figure>

</div>

## Opening and dismissing the menu

Tap the menu icon ![Menu](images/icons/menu.svg){ .app-icon width="24" } in the upper left to pause recognition. From here, choose ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** to adjust the appearance of the teleprompter. In normal presentation you can also choose ![Open Script](images/icons/folder-open.svg){ .app-icon width="24" } **Open Script** or ![Settings](images/icons/settings.svg){ .app-icon width="24" } **Settings**, including before loading a script.

Use the back arrow ![Back arrow](images/icons/arrow-back.svg){ .app-icon width="24" } to return from Display settings to the main menu. Tap outside the menu or use the main menu's back arrow to close it and resume speech following.

When using the transparent overlay, the menu provides display settings. Return to normal presentation to change scripts or application settings.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Application menu open above the loaded script](images/application-menu.png)](images/application-menu.png)

<figcaption>The main menu pauses speech following while you choose an action.</figcaption>
</figure>

</div>

## Manual repositioning while running

Swipe vertically on the script to move to another passage. You can drag slowly or flick to travel further. Speech following pauses during the gesture and automatically resumes at the new position when scrolling settles.

The header remains visible. Its menu and overlay activation controls become available again after repositioning. See [Controlling the teleprompter](using-the-teleprompter.md#repositioning-while-the-teleprompter-is-running).

## Display settings

Open ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** from the menu to adjust the reading layout. The app remembers your preferences for subsequent sessions.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Display settings showing font size, text width, mirror and current word controls](images/display-menu.png)](images/display-menu.png)

<figcaption>Example display settings. The slider values shown are customised, not defaults.</figcaption>
</figure>

</div>

### Text size

Use the **Font size** slider to make the words comfortable to read from your presenting position. The range is 20–72, with a default of 32.

### Text width

Use **Text width** to adjust the spoken text column between 40% and 100% of the available width. A narrower column helps reduce visible eye movement when presenting to a camera. Headings and stage directions retain the available display width.

### Mirror

Enable **Mirror text** when reading the script through reflective teleprompter glass. It reverses the script horizontally while leaving the application controls in their normal orientation.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Mirrored script with normally oriented application controls](images/teleprompter-mirrored.png)](images/teleprompter-mirrored.png)

<figcaption>Mirror text reverses the script for reflective teleprompter glass.</figcaption>
</figure>

</div>

### Show current word

Enable **Show current word** to display a subtle underline beneath the application's current spoken word. This helps you check your position, particularly after manually repositioning the script. The indicator is enabled by default.

### Background opacity (Android overlay only)

Use **Overlay background opacity** to balance the readability of the script with the visibility of the camera preview. The slider ranges from 0% (fully transparent background) to 100% (opaque), with a default of 50%.

The text remains fully visible. The header background is ten percentage points more opaque than the script background, up to 100%, to keep the controls readable.

On phones supporting the overlay, this setting is available even before opening a script. It is remembered for the next overlay session; normal presentation keeps its opaque background.

## Android overlay controls

On compatible Android devices, the transparent overlay displays the script above another application. The overlay requires Android 11 or later on a device that Android does not classify as low-RAM. You need to allow **Display over other apps** during [initial setup](getting-started/android.md#before-your-first-session-permissions-android).

The following controls are common to recording on the teleprompter device and remotely controlling a separate camera. See [Using the teleprompter while recording](recording/index.md) for help choosing and preparing a recording configuration.

### Start the overlay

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

### Device orientation

Rotate the teleprompter device to suit your presentation. The script reflows to match the device's orientation, even if the other app stays in portrait.

During rotation the overlay briefly fades while the layout adjusts. Recognition normally continues. Finish any manual scrolling gesture before rotating, or reposition the script again afterwards if necessary.

<div class="guide-screenshots guide-screenshots--wide" markdown="1">

<figure markdown="1">

[![Transparent overlay with the script reflowed in landscape](images/camera-overlay-landscape.png)](images/camera-overlay-landscape.png)

<figcaption>The overlay adapts to landscape orientation.</figcaption>
</figure>

</div>

### Adjust the overlay display

Tap the menu icon ![Menu](images/icons/menu.svg){ .app-icon width="24" } and choose ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings**. Adjust font size and text width for comfortable reading. The **Overlay background opacity** slider helps you balance the script and the camera preview.

See [Background opacity](#background-opacity-android-overlay-only) for the opacity settings. Dismiss the menu when ready to continue.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Overlay display settings with background opacity control](images/overlay-opacity-menu.png)](images/overlay-opacity-menu.png)

<figcaption>Adjust the background opacity to balance the script and camera preview.</figcaption>
</figure>

</div>

### Access controls in the other app

You can temporarily hide the script to interact with the app beneath it, for example to adjust camera settings or start and stop a recording.

1. Tap ![Hide teleprompter](images/icons/visibility-off.svg){ .app-icon width="24" } **Hide teleprompter** in the upper-right header. The script is replaced by a small floating button displaying the full-colour Open Auto Teleprompter app icon. Speech recognition and microphone capture stop.
2. Use the controls in the other app.
3. Tap the floating app icon to restore the script at its previous position. Speech following resumes unless you left it paused.

If the floating button covers a control, press and hold it, then drag it to a convenient position. Release it to leave the button there. Its position is retained during the overlay session and adjusted when the phone rotates. The icon follows the phone's orientation even if the camera interface stays in portrait.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Camera preview with the small full-colour floating teleprompter icon](images/overlay-floating-restore.png)](images/overlay-floating-restore.png)

<figcaption>The script is hidden. Tap the floating app icon to restore it, or drag it out of the way.</figcaption>
</figure>

</div>

### Finish the overlay session

Tap ![Return to normal presentation](images/icons/fullscreen.svg){ .app-icon width="24" } **Return to normal presentation** in the overlay header to return to the conventional teleprompter. You can also use **Stop overlay** in the Android notification. Android may also display its own notification when an app is drawing over the screen. Returning directly to Open Auto Teleprompter, locking the screen or revoking overlay permission ends the overlay session.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android overlay notification with Stop action](images/camera-overlay-notification.png)](images/camera-overlay-notification.png)

<figcaption>Use Stop overlay in the notification to end the session.</figcaption>
</figure>

</div>

## Smooth following

As you speak, the scrolling speed adjusts to your reading pace. See [Following your speech](using-the-teleprompter.md#following-your-speech) for how the app moves through spoken passages and stage directions.
