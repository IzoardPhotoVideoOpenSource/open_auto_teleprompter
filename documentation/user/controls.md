# Controls

Teleprompter controls are available while the teleprompter is paused. When it
is running, they are hidden so the script can fill the display without
unnecessary distraction.

<!-- Main annotated screenshot to add: images/teleprompter-paused.png -->

## Transport controls

### Jump to beginning

Moves the teleprompter to the start of the spoken script. The speech matcher is
repositioned to the same place.

### Start / Resume

Starts speech following or resumes it after a pause. When speech following
starts, the teleprompter controls and main application navigation are hidden.

### Jump to end

Moves the teleprompter to the end of the spoken script. This can also be useful
when checking the layout of the final section before a take.

### Script position

The position control lets you seek through the spoken words in the script while
paused. Moving it changes both the position shown in the teleprompter and the
position used by speech matching.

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

The **Script position** control remains available while paused and is useful for
making larger jumps through a long script.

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

The indicator is off by default. It can be useful when checking speech tracking
or confirming the new position after manually scrolling the script.

## Smooth following

As speech matching advances through the words, the script moves smoothly to
keep the current position near the reading area. This visual movement is there
to make the script comfortable to read, not to impose a speaking speed.
