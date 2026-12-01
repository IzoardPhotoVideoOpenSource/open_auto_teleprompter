# Troubleshooting

## I cannot continue past the permissions screen (Android)

All applicable permissions must be granted. Tap **Allow** for each missing
permission. For display over other apps, select Open Auto Teleprompter in the
Android settings that open and enable the permission, then return to the app.
If a permission dialog is no longer offered, use **Open device settings** to
restore the grant. Continue becomes available when every required grant is
confirmed.

If you revoke a permission in Android settings, Android may terminate and
restart the application. If you granted microphone access using **Only this
time**, the permission may expire when the app is no longer in use. Complete
permission setup again if prompted. See [Getting started](getting-started.md#before-your-first-session-permissions-android).

## The teleprompter does not follow my speech

Check that the teleprompter is running rather than paused, microphone permission
has been granted, the script language is supported, and you are speaking words
that occur near the current script position.

If the application has lost your position while running, swipe vertically to
the correct part of the script. Speech recognition stops temporarily while you
scroll, then resumes automatically from a spoken word near the reading row.

For a larger jump, flick through the running script.

## The teleprompter recognises speech but does not advance with a French script

Check the script's declared language. A French Markdown script should contain:

```markdown
<!-- teleprompter-language: fr-FR -->
```

Without a declaration the app uses the default **script** language from
Settings, which may be English (`en-GB`). Merely writing the script in French,
changing the interface to French, or including French in the filename does not
select the French recogniser. The French speech model must also be downloaded
when first used.

## My external microphone is not being used

Check the receiver or transmitter is powered, connected and unmuted. For the
RØDE Wireless PRO USB receiver, use **Merged** mode when working with one
transmitter. On the tested Oppo, USB receivers and the DJI Mic 2 direct
Bluetooth input were automatically selected when available. Behaviour on
other Android devices may differ; external microphone support is not a
blanket compatibility guarantee. On the tested Oppo, recognition continued after disconnecting the RØDE USB
receiver, and the DJI Mic 2 Bluetooth connection recovered after disconnection
and reconnection. A USB receiver may remain selected when its wireless
transmitter is switched off, leaving no speech to recognise. Reconnect or
power on the microphone, and check speech following before recording. The
microphone indicator reports audio health and speech, not the identity of
the active input.

## The teleprompter is at the wrong part of the script

While the teleprompter is running, swipe vertically to the correct part of the
script. Recognition temporarily stops while you scroll.

When scrolling settles, Open Auto Teleprompter selects a spoken word near the reading row and synchronizes the speech matcher to that position before
recognition resumes automatically.

For a large move through the script, flick vertically before resuming reading.

## The script will not open

Check that the file is a `.md` Markdown file or `.txt` text file and contains
UTF-8 text.

## The script picker opens in an unexpected folder on desktop

After a successful script selection, Open Auto Teleprompter remembers that script's
directory and uses it as the starting point next time. If no previous directory
has been stored, the operating system chooses the initial location.

## Speech recognition is not ready the first time I use it

Open Auto Teleprompter downloads both the speech-recognition and Silero
voice-activity models when they are first needed. An Internet connection is
required for this initial setup. Once installed and verified, speech following
runs locally without sending microphone audio to the model download servers.

If a model download fails, check the Internet connection and retry. Model
files are verified against release-pinned integrity checks. Their download
locations are fixed in the application; if a model source has become unavailable,
a new application release is needed to change it.

## My heading or stage direction is being spoken

Check the script syntax. A heading uses Markdown heading syntax:

```markdown
## Section heading
```

A stage direction uses a stage block:

```markdown
:::stage
Pause and look at the camera.
:::
```

Ordinary paragraphs are treated as spoken text.

## Blank lines create too much or too little space

Blank lines in the source script deliberately control visual spacing. Edit the
source script and add or remove blank lines until the layout is comfortable.

## The text is too wide to read comfortably

Pause the teleprompter and reduce the spoken-text width. A narrower column
reduces the distance your eyes travel across each line.

## I cannot see the current-word indicator

The current-word indicator is optional and is on by default. Pause the
teleprompter, open the display controls and enable **Show current word**.

When enabled, the current word is marked with a subtle underline rather than a
prominent background highlight.

## Text appears backwards

If you are reading the screen directly, disable **Mirror**. Enable Mirror only
when the display is being viewed through reflective teleprompter glass.

## I changed the application language but speech recognition did not change

This is expected. The application-interface language and teleprompter-script
language are independent.

## The transparent overlay is unavailable or does not appear

The overlay is optional and Android-only. The activation icon appears in the
normal presentation header on supported devices and becomes usable when
recognition is ready and the menu is closed. Check that all applicable permissions
are granted in **Settings → Permissions**. If Android opens its special-access
settings after a permission has been revoked, allow **Display over other apps**
for Open Auto Teleprompter, return to the app and try activation again.
If the device does not support the overlay, use conventional presentation.

## The camera or teleprompter cannot use the microphone

A red microphone indicator or **No audio** status can indicate that microphone
packets are missing or the input is delivering digital silence. This does not
by itself identify the cause. Check microphone access in Android's privacy
controls, connected devices and competing apps. When usable audio returns,
recognition can recover without selecting the script again. If recognition has
stopped, return to the app and follow any permission prompts.

Disable audio capture in the camera app and ensure it releases the microphone.
Some apps retain the microphone even when audio is disabled; such configurations
are not supported. Hide the overlay to release its microphone, then restore it
when ready. If necessary, close both apps and restart with camera audio disabled.
Do not assume that an external microphone permits simultaneous audio capture by
both apps. See [Recording with a phone camera](camera-overlay.md).

## The overlay disappears unexpectedly

Locking the screen, revoking overlay permission or returning to the normal app
can close the overlay. If the app cannot confirm microphone shutdown, it may
terminate as a last resort. Reopen it, select the script and reposition as
needed. If Android still indicates microphone use, check which app is using it
in the system privacy controls. Report repeated unexpected closures.

## A problem persists

Record the platform, application version or build, what you expected, what
actually happened, and the smallest script that reproduces the problem.

Diagnostic logs can contain script words, recognition results and device details.
Review and redact them before sharing. See [Privacy and permissions](privacy.md).
