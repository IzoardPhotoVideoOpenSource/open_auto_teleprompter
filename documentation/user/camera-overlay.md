# Recording with a phone camera (Android)

The transparent overlay lets you read your script while viewing a camera preview on the same phone. This is particularly useful when recording yourself with the front-facing camera. The teleprompter follows your speech while the camera app handles the video recording.

## Compatibility and preparation

The overlay requires Android 11 or later, on a phone that Android does not classify as low-RAM. Grant display-over-other-apps permission during [initial setup](getting-started.md#before-your-first-session-permissions-android).

The camera app must release its microphone so Open Auto Teleprompter can listen to your speech. Look for an option to disable audio capture in the camera app. Muting the recorded sound alone may leave the microphone in use.

The overlay has been tested with Blackmagic Camera and OpenCine on the Oppo Find X9 Pro. Blackmagic Camera recordings on this phone were checked to confirm that the script overlay did not appear in the recorded video. Test your chosen camera app with a short recording before using it for a take.

## Start the overlay

1. Open the camera app, disable audio capture and choose your camera and recording settings.
2. Return to Open Auto Teleprompter, open your script and allow speech recognition to become ready.
3. Close the menu and tap **Start transparent overlay** (the open-in-new icon in the upper-right header).
4. The script appears above the camera app. Adjust your framing using the preview visible through the background and begin reading when ready.

The overlay covers the screen and receives your touch gestures. Use the hide control to interact directly with the camera app.

## Phone orientation

Rotate your phone to suit the camera framing. The script reflows to match the phone's orientation, even if the camera app itself stays in portrait.

During rotation the overlay briefly fades while the layout adjusts. Recognition normally continues. Finish any manual scrolling gesture before rotating, or reposition the script again afterwards if necessary.

## Adjust the display

Open the menu and choose **Display settings**. Adjust font size and text width for comfortable reading. The **Overlay background opacity** slider helps you balance the script and the camera preview.

See [Controls](controls.md#background-opacity-android-overlay-only) for the opacity settings. Dismiss the menu when ready to continue.

## Access camera controls

You can temporarily hide the script to adjust camera settings or start and stop a recording.

1. Tap **Hide teleprompter** (the crossed-out eye in the upper-right header). The script is replaced by a small floating restore button. Speech recognition and microphone capture stop.
2. Use the camera controls.
3. Tap the floating button to restore the script at its previous position. Speech following resumes unless you left it paused.

If the floating button covers a camera control, press and hold it, then drag it to a convenient position. Release it to leave the button there. Its position is retained during the overlay session and adjusted when the phone rotates.

### Finish the overlay session

Tap **Return to normal presentation** in the overlay header to return to the conventional teleprompter. You can also use **Stop overlay** in the Android notification. Returning directly to Open Auto Teleprompter, locking the screen or revoking overlay permission ends the overlay session.

## Record audio separately

Since the camera app releases the microphone, arrange a separate audio recording if you need sound in your video. Wireless microphones with onboard recording, such as the RØDE Wireless PRO and DJI Mic 2, can provide a convenient workflow.

Enable the transmitter's onboard recording before the take. Use a visible and audible sync reference, such as a clap, and synchronise the sound with the camera footage in your video editor.

The RØDE Wireless PRO USB receiver has been tested with the overlay, including hiding and restoring it. See [Microphones on Android](getting-started.md#microphones-on-android) for other configurations tested in normal presentation. Rehearse your complete camera and audio setup before an important recording.

## Permissions and troubleshooting

Review microphone, display-over-other-apps and notification access in **Settings → Permissions**. The overlay notification provides a convenient way to stop an active session. Android may also display its own notification when an app is drawing over the screen.

If the overlay does not appear or the camera cannot share the phone's microphone, see [Troubleshooting](troubleshooting.md#the-camera-or-teleprompter-cannot-use-the-microphone).

<!-- Screenshots to add: overlay activation, visible camera overlay, opacity menu, compact restore button. -->
