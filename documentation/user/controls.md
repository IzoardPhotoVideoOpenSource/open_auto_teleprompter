# Controls

Open Auto Teleprompter includes a header which remains above the script as it scrolls. It gives you access to the menu, microphone status and, in normal presentation, your approximate position in the script, as a percentage.

## Microphone status

The microphone indicator, in the header, helps you check that speech is reaching the teleprompter. See [Microphones](microphones/index.md) for connection and setup guidance.

| Symbol | Colour | Meaning |
| --- | --- | --- |
| ![Microphone](images/icons/mic.svg){ .app-icon width="24" } | Green | Speech is being detected. |
| ![Microphone](images/icons/mic.svg){ .app-icon width="24" } | Grey | Listening, with no speech detected. |
| ![Microphone off](images/icons/mic-off.svg){ .app-icon width="24" } | Grey | Recognition is paused or preparing. |
| ![Microphone off](images/icons/mic-off.svg){ .app-icon width="24" } | Red | Audio is unavailable or recognition has encountered an error. |

On devices that support the [transparent overlay](glossary.md#transparent-overlay) mode, which lets you view the script displayed in front of another application, the header also includes the ![Start transparent overlay](images/icons/open-in-new.svg){ .app-icon width="24" } **Start transparent overlay** control.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Reading display with current word underline, stage directions and header indicators](images/teleprompter-running.png)](images/teleprompter-running.png)

<figcaption>The header showing the status and controls.</figcaption>
</figure>

</div>

## Opening and dismissing the menu

Tap the menu icon ![Menu](images/icons/menu.svg){ .app-icon width="24" } in the upper left to pause recognition. From here, choose ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** to adjust the appearance of the teleprompter. In normal presentation you can also choose ![Open Script](images/icons/folder-open.svg){ .app-icon width="24" } **Open Script** or ![Settings](images/icons/settings.svg){ .app-icon width="24" } **Settings**. You can access the menu whether or not a script is currently loaded.

Use the back arrows ![Back arrow](images/icons/arrow-back.svg){ .app-icon width="24" } in each menu to return to the previous menu. Tap outside the menu or use the main menu's back arrow to close the menu entirely and resume [speech following](glossary.md#speech-following).

When using the transparent overlay, the menu provides display settings only. Return to normal presentation to change scripts or application settings.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Application menu open above the loaded script](images/application-menu.png)](images/application-menu.png)

<figcaption>The main menu pauses speech following while you choose an action.</figcaption>
</figure>

</div>

## Manual repositioning while running

Swipe vertically on the script to move to another passage. You can drag slowly or flick to travel further. Speech following pauses during the gesture and automatically resumes at the new position when scrolling settles.

The header remains visible. Its menu and overlay activation controls become available again after repositioning. See [Controlling the teleprompter](using-the-teleprompter.md#repositioning-while-the-teleprompter-is-running).

## Display settings

Open ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** from the menu to adjust the reading layout. The app remembers your preferences for subsequent sessions.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Display settings showing font size, text width, mirror and current word controls](images/display-menu.png)](images/display-menu.png)

<figcaption>Example display settings. The slider values shown are customised, not defaults.</figcaption>
</figure>

</div>

### Text size

Use the **Font size** slider to make the words comfortable to read from your presenting position. The range is 20–72, with a default of 32.

### Text width

Use **Text width** to adjust the spoken text column between 40% and 100% of the available width. A narrower column helps reduce visible eye movement when presenting to a camera. It may also make text easier to read right at the edge of the device screen. Headings and [stage directions](glossary.md#stage-direction) use the entire width of the display.

### Mirror

Enable **Mirror text** when reading the script using a [physical teleprompter](glossary.md#physical-teleprompter). It reverses the script horizontally while leaving the application controls in their normal orientation.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Mirrored script with normally oriented application controls](images/teleprompter-mirrored.png)](images/teleprompter-mirrored.png)

<figcaption>Mirror text reverses the script for use with physical teleprompters</figcaption>
</figure>

</div>

### Show current word

Enable **Show current word** to display a subtle underline beneath the application's current spoken word. This helps you check your position, particularly after manually repositioning the script. The indicator is enabled by default.

### Background opacity

On devices that support the [transparent overlay](glossary.md#transparent-overlay) mode, you can view the script displayed in front of another application. This might be a camera app, for example.

You can use **Overlay background opacity** to balance the readability of the script with the visibility of the underlying app. The slider ranges from 0% (fully transparent background) to 100% (opaque), with a default of 50%.

The text remains fully visible. The header background remains a little more opaque than the rest of the background, to keep the controls legible.

See [Controlling the overlay](camera-overlay.md) for the full instructions on starting, adjusting, hiding, restoring and ending an overlay session.

## Smooth following

As you speak, the scrolling speed adjusts to your reading pace. See [Following your speech](using-the-teleprompter.md#following-your-speech) for information about how Open Auto Teleprompter moves through spoken passages and stage directions.
