# Troubleshooting

## The teleprompter does not follow my speech

Check that the teleprompter is running rather than paused, microphone permission
has been granted, the script language is supported, and you are speaking words
that occur near the current script position.

If the application has lost your position while running, swipe vertically to
the correct part of the script. Speech recognition stops temporarily while you
scroll, then resumes automatically from a spoken word near the centre of the
display.

You can also pause and use the script-position control for a larger jump.

## The teleprompter is at the wrong part of the script

While the teleprompter is running, swipe vertically to the correct part of the
script. Recognition temporarily stops while you scroll.

When scrolling settles, Auto Teleprompter selects a spoken word near the centre
of the display and synchronizes the speech matcher to that position before
recognition resumes automatically.

For a large move through the script, you can instead tap to pause and use the
transport controls.

## The script will not open

Check that the file is a `.md` Markdown file or `.txt` text file and contains
UTF-8 text.

## The script picker opens in an unexpected folder on desktop

After a successful script selection, Auto Teleprompter remembers that script's
directory and uses it as the starting point next time. If no previous directory
has been stored, the operating system chooses the initial location.

## Speech recognition is not ready the first time I use it

Auto Teleprompter downloads both the speech-recognition and Silero
voice-activity models when they are first needed. An Internet connection is
required for this initial setup. Once installed and verified, speech following
runs locally without sending microphone audio to the model download servers.

If a download fails because its original hosting location has changed, open
**Settings > Advanced** and enter a trusted HTTPS mirror containing the
**same** model files. Save the source settings and retry. A different or
corrupted model will be rejected because the files must pass integrity checks.
You can also use **Restore defaults** to undo a temporary override.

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

The current-word indicator is optional and is off by default. Pause the
teleprompter, open the display controls and enable **Show current word**.

When enabled, the current word is marked with a subtle underline rather than a
prominent background highlight.

## Text appears backwards

If you are reading the screen directly, disable **Mirror**. Enable Mirror only
when the display is being viewed through reflective teleprompter glass.

## I changed the application language but speech recognition did not change

This is expected. The application-interface language and teleprompter-script
language are independent.

## A problem persists

Record the platform, application version or build, what you expected, what
actually happened, and the smallest script that reproduces the problem.
