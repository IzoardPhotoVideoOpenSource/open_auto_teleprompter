# Recording with a phone camera (Android)

The optional transparent overlay lets you use Open Auto Teleprompter above a separate
camera application, including when presenting to the phone's front-facing
camera. You can see the camera preview through the script background while
speech following continues. The camera application retains its own recording
and camera settings; Open Auto Teleprompter does not record video.

## Compatibility and preparation

The reference configuration tested during development is Blackmagic Camera on
an Oppo Find X9 Pro (CPH2791), using the phone microphone for English speech
following. The maintainer confirmed that the overlay was absent from recorded footage during
both the initial experiment and a longer recording rehearsal. All four orientations, English and French speech following, and a release build
were tested on the reference phone. Overlay operation was also exercised above
OpenCine and the Android home screen. These are reference-device observations,
not a guarantee of compatibility with other devices or camera apps.

The overlay is Android-only, on devices where the application and Android
permit it. It is not available on iOS. Conventional opaque presentation remains
the default. Android 11 (API 30) or later is required by the overlay host;
additional device restrictions apply (the current app excludes low-RAM devices). This is not a guarantee of compatibility with every Android
version or device.

**The camera app must disable audio capture and actually release the microphone.**
Open Auto Teleprompter needs microphone input for speech following. Muting recorded
audio is not necessarily the same as releasing the microphone. Check with a
short test recording before relying on a particular camera configuration.

## Start the overlay

1. Open the camera app, disable audio capture, and choose the desired camera
   and recording settings.
2. Return to Open Auto Teleprompter, choose a script and wait for recognition to
   become ready. Dismiss the hamburger menu if it is open.
3. Tap the **Start transparent overlay** icon (open-in-new symbol at the upper
   right of the stationary header).
4. The normal app moves into the background and the overlay appears over the
   previously visible app. Read the script naturally.

The overlay is a full-screen reading surface, not a movable or resizable window.
It receives touch input while visible.

## Phone orientation

The overlay responds to physical phone rotation independently of the app
underneath it, including apps that remain in portrait. This allows the phone
to be used as a teleprompter above a camera preview or a remote-camera
controller. The script reflows between portrait and landscape using the same
reading layout as conventional presentation. The overlay briefly fades almost
completely out during a resize to avoid showing stretched text. Speech capture
normally continues during rotation; hiding the overlay using its Hide control is a
separate action that stops capture. If rotation interrupts manual scrolling,
the gesture ends and recognition resumes, but the selected word may differ
from the intended position. Finish the gesture before rotating, or reposition
again afterwards. Check orientation and controls on your device before recording.

## Adjust the display

Tap the hamburger icon in the upper left to pause and open the menu, then
choose **Display**. Adjust text size, spoken-text width, current-word indication,
mirror mode and **Overlay background opacity** as required. Opacity ranges from
0% (transparent background) to 100% (opaque background), default 50%. The text
is not made transparent. The stationary header is ten percentage points more
opaque than the script background, capped at 100%. Dismiss the menu to resume.
The preference is remembered; normal presentation stays opaque.

## Access camera controls

- Tap **Hide teleprompter** (crossed-out eye) in the upper-right header. The
  full reading surface is replaced by a small floating eye button. Recognition
  and microphone capture stop before the button becomes usable.
- Use the camera controls, including starting or stopping a recording, while
  the overlay is hidden.
- If the floating button obstructs a camera control, press and hold it until
  haptic feedback (if enabled), then drag it to a convenient position. Releasing
  after a long press does not restore or close the overlay. Its position is
  remembered during this overlay session and adjusted when the phone rotates.
- Briefly tap the eye button to restore the script at its retained position.
  Recognition resumes unless the display was intentionally paused.
- Tap **Return to normal presentation** (full-screen icon) in the overlay header
  to close the overlay and return to the conventional app. The Android
  foreground-service notification also provides a **Stop overlay** action.
- Returning directly to Open Auto Teleprompter also closes the overlay. Locking the
  screen or revoking overlay permission ends the overlay session.

Use a short rehearsal to ensure the camera does not appear to record the
overlay itself and that your chosen audio workflow operates correctly.

## Record audio separately

Because the camera app must release the microphone, its video may be silent.
A possible workflow is to record audio independently on a transmitter with
onboard recording, such as RØDE Wireless PRO or DJI Mic 2, and synchronise the
audio with the camera footage during editing. Enable onboard recording before
the take and use a visible/audible sync reference suitable for the recordings
(e.g. a visible clap). The teleprompter does not synchronise, save or combine
these recordings. Check the transmitter's own instructions and verify the
complete recording workflow before an important take.

The external microphone configurations listed in [Getting started](getting-started.md#microphones-on-android)
were tested for conventional recognition. RØDE Wireless PRO connected by USB
was also tested with the overlay, including hide and restore. Other external
microphones are not implied to be overlay-qualified.

## Permissions and troubleshooting

Display-over-other-apps permission is mandatory during initial setup on devices
that support the overlay, even if you intend to use conventional presentation.
Notification permission is also required where Android requests it. Complete
[permission setup](getting-started.md#before-your-first-session-permissions-android)
before preparing a recording. The ongoing Open Auto Teleprompter notification provides
a Stop action; Android may also show its own overlay notification.
You can revoke permissions at any time in Android settings. Revoking overlay
permission ends the overlay session. See [Privacy and permissions](privacy.md)
and [Troubleshooting](troubleshooting.md).

<!-- Screenshots to add after final navigation changes: overlay activation,
     visible camera overlay, opacity menu, compact restore button. -->
