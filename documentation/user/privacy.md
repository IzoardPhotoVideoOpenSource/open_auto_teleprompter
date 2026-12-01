# Privacy and permissions

This page describes the current application behaviour. The final public-release
privacy review, including dependencies and distribution configuration, remains
part of release preparation.

## Speech and scripts

Speech recognition and voice-activity detection run locally on the device using
installed models. Microphone audio is processed for speech following; the
teleprompter does not provide an audio or video recording feature. The script
you select is read locally to display it and match recognised words. The
application remembers display and language preferences on the device.

An Internet connection is needed to download approved speech and voice-activity
models when they are missing. The model files are installed locally and checked
for integrity. Recognition can work offline after installation. Audio is not
sent to model download servers as part of speech recognition. Download hosts
can receive normal network request information, such as the requesting IP
address.

## Android permissions

| Permission | Purpose |
| --- | --- |
| Microphone | Capture speech for local recognition. |
| Internet | Download required model resources. |
| Display over other apps | Transparent reading overlay on supported devices; granted separately through Android settings. |
| Notifications | Show the foreground overlay status notification and its Stop action; runtime consent is required on Android 13 and later. |
| Foreground service and microphone foreground service | Keep microphone access associated with the explicitly activated, visible overlay while the normal application is in the background. |

All applicable runtime and special-access permissions must be granted during
initial setup before the application can be used. This includes overlay permission
on supported devices even when you intend to use normal opaque presentation.
Internet and foreground-service permissions do not require separate runtime
consent. You can review grants through **Settings → Permissions** or Android
settings. Android may revoke temporary microphone access or reset permissions
for unused applications. Missing required grants are checked on launch.
The overlay service has a foreground-service notification; Android determines
where it is shown. Android may also show its own overlay notification.

## When microphone capture stops

In conventional presentation, opening the display menu or moving the app into
the background stops recognition. Manual repositioning temporarily stops it.
Recognition resumes when the menu is dismissed, scrolling settles or the normal
app returns to the foreground, as appropriate.

During a visible transparent overlay session, recognition can run while the
normal app is in the background. Hiding the overlay stops microphone capture
before enabling the compact restore control. Closing the overlay, locking the
screen or revoking overlay permission ends the overlay session. Returning to the
normal app may resume recognition there unless deliberately paused.

If microphone shutdown cannot be confirmed, the overlay service may terminate
the app process as a last resort. Reopening the app starts a fresh session.
The failure and timeout paths have been tested on the reference Oppo device;
immediate operating-system microphone release after emergency termination was
not independently measured. Android privacy controls can show which application
is using the microphone.

## Diagnostic information

Application diagnostic logging can include recognised words, script-derived
hotwords, script positions, local paths, microphone/device information and
timing details. Console logs are used for development and troubleshooting.
Treat them as potentially sensitive: review and redact logs and sample scripts
before sharing them in a support request or public issue.

## Other applications

A camera app or external microphone recorder is separate from Open Auto Teleprompter.
Its recording, storage, network and privacy behaviour is governed by that
product. Open Auto Teleprompter does not control or combine its recordings.
