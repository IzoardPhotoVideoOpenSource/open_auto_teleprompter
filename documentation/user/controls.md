# Controls

A stationary header sits above the scrolling script. The hamburger icon at
the upper left opens the application menu. In conventional presentation the
header also shows the confirmed script position as a percentage and microphone
status. The microphone indicator is green when speech is detected, grey when
quiet or paused, and red when audio is unavailable or recognition has failed.

On supported Android devices, the open-in-new icon enters transparent overlay
mode. The overlay header instead has a compact microphone indicator and
controls to hide the overlay or return to conventional presentation.

<!-- Screenshots to add: images/teleprompter-running.png and images/application-menu.png -->

## Opening and dismissing the menu

Tap the hamburger icon to pause recognition and open the menu. Choose
**Display** to adjust presentation preferences. Use the back arrow to return
from Display to the main menu; dismiss the main menu with its back arrow or
by tapping outside it to resume recognition. Tapping the script alone does
not open the menu.

In conventional presentation, **Load script** and **Settings** are also
available, including before a script has been loaded. In overlay mode only
Display is available in the menu; return to conventional presentation to
change scripts or application settings.

## Manual repositioning while running

While the teleprompter is running, swipe vertically on the script to move to a
different position.

Speech recognition temporarily stops as soon as manual scrolling begins, so the
recognizer cannot continue advancing the script while you move it. You can drag
or flick through the text normally.

When scrolling settles, Open Auto Teleprompter selects a spoken word near the reading row
(30% from the top of the scrolling script viewport) and makes it the new current position. The speech matcher is
moved to the same word, keeping the visible script and recognition position
synchronized.

Speech recognition then resumes automatically. The header remains visible, with menu and overlay activation disabled during
repositioning.

For larger jumps, flick through the script while reading.

## Display controls

### Text size

Changes the size of the teleprompter text.

### Text width

Changes the width occupied by **spoken text**. A narrower text column can
reduce eye movement when the device is close to the camera.

Headings and stage directions retain the available display width so that narrow
spoken text does not cause non-spoken material to consume unnecessary vertical
space.

### Mirror

Horizontally mirrors the teleprompter content for use with reflective
teleprompter glass. The application controls themselves are not mirrored.

### Show current word

Enables an optional subtle underline beneath the current spoken word. This
indicates the application's current logical position in the script without
using a prominent background highlight.

The indicator is on by default. It can be useful when checking speech tracking
or confirming the new position after manually scrolling the script.

### Background opacity (Android overlay only)

On supported Android devices, the Display submenu includes an **Overlay
background opacity** slider from 0% (transparent) to 100% (opaque), with a 50%
default. It is available before a script is loaded and in either presentation
mode. The text is unaffected. In overlay mode the header background is ten
percentage points more opaque than the script background, capped at 100%.
The preference is remembered and does not change the opaque background of
conventional presentation.

## Android overlay controls

See [Recording with a phone camera](camera-overlay.md) for activation, hiding,
restoring and closing the overlay.

## Smooth following

As speech matching advances through the words, the script moves smoothly to
keep the current position near the reading area. This visual movement is there
to make the script comfortable to read, not to impose a speaking speed.
