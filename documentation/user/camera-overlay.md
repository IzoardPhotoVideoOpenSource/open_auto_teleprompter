# Recording with a phone camera (Android)

The transparent overlay lets you read your script while viewing a camera preview on the same phone. This is particularly useful when recording yourself with the front-facing camera. The teleprompter follows your speech while the camera app handles the video recording.

## Compatibility

For privacy and security, Android allows only one ordinary app at a time to receive live microphone audio. When Open Auto Teleprompter is listening to your speech, the camera app cannot simultaneously receive microphone audio. You therefore need to record the video without sound on the phone and record your audio separately.

Choose a camera app that allows you to turn off audio capture, such as Blackmagic Camera. Turning down or muting the recorded sound is not enough if the camera app continues to hold the microphone. Check that the camera can record video with audio capture disabled and that the teleprompter can follow your speech.

The transparent overlay requires Android 11 or later, on a phone that Android does not classify as low-RAM. Grant display-over-other-apps permission during [initial setup](getting-started/android.md#before-your-first-session-permissions-android).

See [Record audio separately](#record-audio-separately) for a convenient way to capture good-quality sound alongside your video.

## Start the overlay

1. Open the camera app, disable audio capture and choose your camera and recording settings.
2. Return to Open Auto Teleprompter, open your script and allow speech recognition to become ready.
3. Close the menu and tap ![Start transparent overlay](images/icons/open-in-new.svg){ .app-icon width="24" } **Start transparent overlay** in the upper-right header.
4. The script appears above the camera app. Adjust your framing using the preview visible through the background and begin reading when ready.

The overlay covers the screen and receives your touch gestures. Use the hide control to interact directly with the camera app.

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

## Phone orientation

Rotate your phone to suit the camera framing. The script reflows to match the phone's orientation, even if the camera app itself stays in portrait.

During rotation the overlay briefly fades while the layout adjusts. Recognition normally continues. Finish any manual scrolling gesture before rotating, or reposition the script again afterwards if necessary.

<div class="guide-screenshots guide-screenshots--wide" markdown="1">

<figure markdown="1">

[![Transparent overlay with the script reflowed in landscape](images/camera-overlay-landscape.png)](images/camera-overlay-landscape.png)

<figcaption>The overlay adapts to landscape orientation.</figcaption>
</figure>

</div>

## Adjust the display

Tap the menu icon ![Menu](images/icons/menu.svg){ .app-icon width="24" } and choose ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings**. Adjust font size and text width for comfortable reading. The **Overlay background opacity** slider helps you balance the script and the camera preview.

See [Controls](controls.md#background-opacity-android-overlay-only) for the opacity settings. Dismiss the menu when ready to continue.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Overlay display settings with background opacity control](images/overlay-opacity-menu.png)](images/overlay-opacity-menu.png)

<figcaption>Adjust the background opacity to balance the script and camera preview.</figcaption>
</figure>

</div>

## Access camera controls

You can temporarily hide the script to adjust camera settings or start and stop a recording.

1. Tap ![Hide teleprompter](images/icons/visibility-off.svg){ .app-icon width="24" } **Hide teleprompter** in the upper-right header. The script is replaced by a small floating button displaying the full-colour Open Auto Teleprompter app icon. Speech recognition and microphone capture stop.
2. Use the camera controls.
3. Tap the floating app icon to restore the script at its previous position. Speech following resumes unless you left it paused.

If the floating button covers a camera control, press and hold it, then drag it to a convenient position. Release it to leave the button there. Its position is retained during the overlay session and adjusted when the phone rotates. The icon follows the phone's orientation even if the camera interface stays in portrait.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Camera preview with the small full-colour floating teleprompter icon](images/overlay-floating-restore.png)](images/overlay-floating-restore.png)

<figcaption>The script is hidden. Tap the floating app icon to restore it, or drag it out of the way.</figcaption>
</figure>

</div>

### Finish the overlay session

Tap ![Return to normal presentation](images/icons/fullscreen.svg){ .app-icon width="24" } **Return to normal presentation** in the overlay header to return to the conventional teleprompter. You can also use **Stop overlay** in the Android notification. Returning directly to Open Auto Teleprompter, locking the screen or revoking overlay permission ends the overlay session.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Android overlay notification with Stop action](images/camera-overlay-notification.png)](images/camera-overlay-notification.png)

<figcaption>Use Stop overlay in the notification to end the session.</figcaption>
</figure>

</div>

## Record audio separately

An external microphone is a good choice for recording speech even when you are not using a teleprompter. A microphone worn close to your mouth, such as a wireless transmitter or a lavalier microphone, usually captures clearer speech than a phone microphone at camera distance. The shorter distance helps reduce the relative level of background noise and room reflections, and allows your audio to remain consistent as you move around.

### Wireless microphones with onboard recording

Systems such as the RØDE Wireless PRO and DJI Mic 2 can record sound directly on their transmitters. This is particularly useful when recording with a phone and the transparent overlay: the transmitter can capture the sound for your video independently while a compatible microphone connection supplies speech to the teleprompter.

See [Microphones](microphones/index.md) for information on connecting the microphone to the device for speech following.

Enable onboard recording on the transmitter before each take and confirm that it is recording. Start the camera recording using the overlay's hide and restore controls, then make sure the teleprompter is following your speech.

### Synchronise the audio and video

At the beginning of each take, once both recordings have started, make a sharp sound that is also visible to the camera, such as a clap with your hands in the frame. This gives you a clear reference in both recordings.

In your video editor, import the camera footage and the separately recorded audio. Find the frame where your hands meet and align the sharp peak in the audio waveform with that frame. Check that your speech and lip movements are in sync before trimming the clap from the finished video.

Make a short rehearsal recording to check your complete setup before an important take.

## Permissions and troubleshooting

Review microphone, display-over-other-apps and notification access in **Settings → Permissions**. The overlay notification provides a convenient way to stop an active session. Android may also display its own notification when an app is drawing over the screen.

If the overlay does not appear or the camera cannot share the phone's microphone, see [Troubleshooting](troubleshooting.md#the-camera-or-teleprompter-cannot-use-the-microphone).
