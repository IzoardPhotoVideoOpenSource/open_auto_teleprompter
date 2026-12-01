# Using the teleprompter

## Paused and running states

The teleprompter has two important operating states.

### Paused

While the menu is open, speech following is inactive,
and you can change display settings. In conventional presentation the menu also
provides access to another script and Settings. Dismiss the menu to resume.

### Running

When running, speech following is active, the display menu is hidden, and the script follows your progress.

If **Show current word** is enabled in the display controls, the current spoken
position is indicated with a subtle underline. This indicator is optional and is
on by default.

## Pausing a take

Tap the hamburger icon in the stationary header while the teleprompter is
running. This pauses speech following and opens the menu. Tapping the script
alone has no effect.

A vertical swipe has a different purpose: it lets you reposition the script
without leaving the immersive teleprompter view.

## Resuming

Tap outside the menu or use its main-menu back arrow to dismiss it. Speech following resumes from the
current teleprompter position.

## Following your speech

Open Auto Teleprompter does not use a fixed scrolling speed. It compares recognized
speech with the words in the loaded teleprompter script and advances its current
position as matches are found.

The display scrolls continuously at a velocity based on your speaking pace,
adjusted by confirmed matches. The matcher remains authoritative for spoken
position; the visual display never jumps straight to a newly recognised word.
During sustained silence at the end of a spoken passage, it can scroll smoothly
through a following non-spoken section, including blank lines, and stop at the
next spoken passage near the reading row.

## If you pause while speaking

You can stop speaking for as long as necessary. Scrolling normally stops
when speech activity stops. At a stage-direction boundary, it may continue as
far as the next spoken passage. When you resume, Open Auto Teleprompter continues
matching your speech against the script.

## Repositioning while the teleprompter is running

If the teleprompter loses your position, or if you deliberately want to move to
a different part of the script, swipe vertically on the teleprompter display.

As soon as you begin scrolling, speech recognition temporarily stops so that it
cannot continue advancing the script while you reposition it. You can drag or
flick through the text normally.

When scrolling comes to rest, Open Auto Teleprompter selects a spoken word near the
reading row (30% from the top of the script viewport) and makes that the new current word. The speech matcher is
moved to the same position, so the visible text and recognition position remain
synchronized.

Speech recognition then resumes automatically from the new position. You do not
need to press **Resume** after a manual scroll.

If **Show current word** is enabled, the underline moves to the newly selected
word when the repositioning completes.

## Leaving the application

In conventional presentation, recognition stops when the app goes into the
background and resumes when you return, unless you intentionally paused it by
opening the display menu. The optional Android overlay is different: it remains
visible while the camera app is underneath it. See [Recording with a phone
camera](camera-overlay.md) for how to hide or close it.

## Physical teleprompters

If you are using the device with reflective teleprompter glass, enable
**Mirror** while paused. Only the teleprompter content is mirrored; application
controls remain in their normal orientation.
