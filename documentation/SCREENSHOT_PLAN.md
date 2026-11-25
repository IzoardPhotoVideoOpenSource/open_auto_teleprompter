# User Guide Screenshot Plan

Use the macOS build as the canonical documentation platform unless a feature
differs materially on another platform.

## Capture convention

Use the same application window size, sample teleprompter script, application
language, display theme, font size and text width throughout.

Crop screenshots to the application UI where possible so that macOS window
decoration does not imply that the guide is platform-specific.

## Required screenshots

### `images/script-tab.png`
Show the Script tab before or just after selecting a script.

### `images/script-loaded.png`
Show a loaded sample script.

### `images/teleprompter-paused.png`
Show the teleprompter paused with its controls visible. This should become the
main control-reference image, with later numbered callouts for:

1. Jump to beginning
2. Resume
3. Jump to end
4. Script-position control
5. Text-size control
6. Text-width control
7. Mirror display

### `images/teleprompter-running.png`
Show the teleprompter actively following speech with the current word
highlighted and controls hidden.

### `images/settings.png`
Show the Settings screen, including application language and default
teleprompter-script language.

## Android overlay screenshots

Capture on the tested Android phone rather than macOS. Show the activation
control, Android overlay permission flow, transparent script above the camera
preview, background opacity menu, and compact restore button. Use a non-sensitive
sample script and camera scene. Retake navigation and display-menu screenshots
after #41; the existing transport callouts above are historical and must not be
used as final release references.

## Optional later screenshots

Only add these if they materially improve the explanation:

- first speech-model download;
- microphone-permission prompt;
- platform-specific file picker behaviour;
- mirrored teleprompter display.

Do not document ordinary operating-system dialogs unless users need
platform-specific instructions.
