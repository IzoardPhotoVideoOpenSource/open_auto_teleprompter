# Open Auto Teleprompter

Open Auto Teleprompter is a speech-following teleprompter.

Instead of moving the script at a fixed speed, it listens to the words you
speak and follows your position in the script. This lets you speak naturally,
pause when you need to, and change your pace without having to keep up with an
automatic scroll rate.

The application is intended for situations such as:

- recording videos;
- presenting to camera;
- delivering a prepared talk;
- working with a physical mirrored teleprompter;
- recording with a separate camera app on the same supported Android phone, using the optional transparent overlay.

Speech recognition is performed locally by the application after the required
speech model has been installed.

## Quick start

1. [Install the official Android APK](getting-started.md#install-open-auto-teleprompter) and complete the first-launch permission setup.
2. Choose a `.md` or `.txt` teleprompter script and allow any required model downloads.
3. When recognition is ready, speak the script naturally.
4. Tap the hamburger icon to pause and open the menu; choose Display to adjust preferences.
5. Dismiss the menu to resume, or swipe the running script to reposition.

See [Getting started](getting-started.md) for a complete first run,
[Android compatibility](getting-started.md#android-availability-and-compatibility)
and [updates](getting-started.md#update-an-existing-installation). Release 1.0
is Android-only; iOS and desktop are not supported in this release.

## How the display works

Spoken text is displayed prominently. As you speak, the current position is
highlighted and the script moves to keep your reading position comfortable.

Headings and stage directions can also be displayed, but they are not treated
as words that you are expected to speak. They are deliberately shown in a more
subdued style than spoken text.

The stationary header provides menu access, microphone status and, in normal
presentation, a script-position percentage. On supported Android devices the
header also provides transparent overlay activation. Tap the hamburger icon
to pause speech following and open the menu. Display preferences and Settings
are available even before a script is selected.

## Current language support

Speech following supports **English (United Kingdom, `en-GB`)** and **French
(France, `fr-FR`)** teleprompter scripts. Each language requires its own
speech-recognition model, which the application downloads when first needed.

The application interface can be displayed in English or French; interface
language and script-recognition language are independent.

For tested Android microphone configurations and limitations, see
[Getting started](getting-started.md#microphones-on-android).

## Next steps

- [Getting started](getting-started.md)
- [Preparing scripts](preparing-scripts.md)
- [Using the teleprompter](using-the-teleprompter.md)
- [Recording with a phone camera (Android)](camera-overlay.md)
- [Controls](controls.md)
- [Privacy and permissions](privacy.md)
- [Settings](settings.md)
- [Troubleshooting](troubleshooting.md)
