# Controls

Teleprompter controls are available while the teleprompter is paused. When it
is running, they are hidden so the script can fill the display without
unnecessary distraction.

<!-- Main annotated screenshot to add: images/teleprompter-paused.png -->

## Opening and dismissing the display menu

Tap the running script to pause recognition and open the menu. Tap outside the
menu to dismiss it and resume. In conventional presentation, the menu also
provides **Choose another script** and **Settings**.

## Manual repositioning while running

While the teleprompter is running, swipe vertically on the script to move to a
different position.

Speech recognition temporarily stops as soon as manual scrolling begins, so the
recognizer cannot continue advancing the script while you move it. You can drag
or flick through the text normally.

When scrolling settles, Auto Teleprompter selects a spoken word near the centre
of the display and makes it the new current position. The speech matcher is
moved to the same word, keeping the visible script and recognition position
synchronized.

Speech recognition then resumes automatically. The teleprompter controls remain
hidden throughout the repositioning operation.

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

While the transparent overlay is active, the display menu includes a background
opacity slider from 0% (transparent) to 100% (opaque), with a 50% default.
The text is unaffected. The preference is remembered and does not change the
opaque background of conventional presentation.

## Android overlay controls

See [Recording with a phone camera](camera-overlay.md) for activation, hiding,
restoring and closing the overlay.

## Smooth following

As speech matching advances through the words, the script moves smoothly to
keep the current position near the reading area. This visual movement is there
to make the script comfortable to read, not to impose a speaking speed.
