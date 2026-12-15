# Preparing scripts

Write your scripts in an ordinary text editor and save them as plain text (`.txt`) or Markdown (`.md`). A simple text file is all you need to start. Markdown adds useful structure, such as headings and stage directions, to help you find your way through a longer recording.

Download ready-to-read English and French examples from [Sample scripts](sample-scripts.md), including a Markdown presentation that demonstrates the supported formatting.

## Recommended locations for teleprompter script files

Keep your scripts together in a dedicated folder on your phone, such as:

```text
Documents/teleprompter_scripts
```

You can choose another folder if you prefer. Use ![Open Script](images/icons/folder-open.svg){ .app-icon width="24" } **Open Script** to browse to the file using Android's file picker. Save your files using UTF-8 encoding.

## Spoken text

Write the words you intend to say as ordinary text:

```text
This sentence is intended to be spoken.

So is this one.
```

Open Auto Teleprompter uses these words to follow your speech.

## Paragraphs and spacing

Blank lines create space between passages on the display. Use short paragraphs and add blank lines where you want a visual break.

## Headings

Divide your script into sections using Markdown headings. Begin a line with one to six hash characters followed by a space:

```markdown
# Introduction

This is the opening paragraph.

## Main demonstration

Now I will demonstrate the feature.
```

Headings appear left-aligned in bold, subdued text at 65% of the spoken text size. The hash characters are removed, and the headings are skipped during speech matching.

## Stage directions

Use a stage block for reminders to yourself during a recording:

```markdown
:::stage
Pause. Look directly at the camera.
:::
```

The instructions appear centred in smaller, subdued italic text (65% of the spoken text size) and are skipped during speech matching. Close each block with `:::` on its own line, so the following text is treated as spoken words. Ordinary text in square brackets is treated as spoken text too.

## Script language

The app supports English (United Kingdom, `en-GB`) and French (France, `fr-FR`) scripts. You can specify the language near the beginning of the file:

```markdown
<!-- teleprompter-language: en-GB -->
```

For French, use:

```markdown
<!-- teleprompter-language: fr-FR -->
```

If you omit this declaration, the app uses the default teleprompter script language in [Settings](settings.md#default-teleprompter-script-language). The language of the menus is a separate preference. The app chooses the recognition model from the declared or default script language, so check that it matches what you intend to read.

The language declaration is hidden from the reading display. When opening a script in a language for the first time, download the requested speech model before recording.

## Invisible comments

Use a single-line HTML comment for editing notes you want to keep in the source file but hide from the teleprompter:

```markdown
<!-- Rewrite this paragraph before the final recording. -->
```

Place comments outside stage-direction blocks.

## Example script

Here is a short example that combines headings, spoken paragraphs, stage directions and a language declaration.

```markdown
<!-- teleprompter-language: en-GB -->

# Open Auto Teleprompter Demonstration

Hello, and welcome to this short demonstration.

Today I want to show how the teleprompter follows the speaker rather than
scrolling at a fixed speed.

:::stage
Pause briefly and look directly at the camera.
:::

## Changing pace

I can slow down here.

Or I can continue more quickly without having to change a scrolling-speed
control.

:::stage
Pause before the conclusion.
:::

## Conclusion

That is the basic idea behind Open Auto Teleprompter.
```

## Writing for the camera

Keep the script easy to read aloud. Short paragraphs, deliberate visual breaks and brief stage directions are easier to understand at a glance. Try reading the script in the teleprompter and adjust the spacing until it feels comfortable.
