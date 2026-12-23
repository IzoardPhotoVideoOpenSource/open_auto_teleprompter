# Preparing scripts

You can write your [scripts](glossary.md#script) in any ordinary text editor. Save plain text files with the extension `.txt`. Save files written in Markdown with the extension `.md`. A simple text file is all you need. However, Markdown adds useful structure, such as headings and [stage directions](glossary.md#stage-direction), to help you find your way through a longer recording.

You can download ready-to-read examples from [Sample scripts](sample-scripts.md), including a Markdown presentation that demonstrates the supported formatting.

## Storing teleprompter script files on Android devices

It's a good idea to keep your scripts together in a dedicated, top-level folder on your phone, such as:

```text
Teleprompter Scripts
```
You can choose another folder if you prefer. You can also nest sub-folders under the top level folder, if you wish.

Avoid using the Downloads folder for any files not downloaded by your browser. Also it's best to avoid a folder called Documents. Android typically treats Documents as a collection of files from a variety of sources in the device. This may conflict with usage for teleprompter scripts.

 Use ![Open Script](images/icons/folder-open.svg){ .app-icon width="24" } **Open Script** to browse to the file using Android's file picker.

## Spoken text

Write the words you intend to say as ordinary text:

```text
This sentence is intended to be spoken.

So is this one.
```

Open Auto Teleprompter uses these words to follow your speech.

## Paragraphs and spacing

Blank lines create space between passages on the display. Use short paragraphs and add blank lines where you want a visual break.

## Markdown headings

In Markdown files, you can divide your script into sections using Markdown headings. For top level headings, begin a line with a hash character followed by a space. For second level headings, use two hash characters followed by a space.

```Markdown
# Introduction

This is the opening paragraph.

## Main demonstration

Now I will demonstrate the feature.
```

In the teleprompter, headings appear left-aligned in bold, subdued text at 65% of the spoken text size. The hash characters are removed, and the headings are skipped during speech matching.

## Markdown stage directions

In Markdown, you can use a stage block for reminders to yourself during a recording. Stage direction blocks start with `::::stage`, and end with `::::`.

```Markdown
:::stage
Pause. Look directly at the camera.
:::
```

In the teleprompter, the directions appear centred in smaller, subdued italic text (65% of the spoken text size) and are skipped during speech matching. Close each block with `:::` on its own line;

## Markdown script language

In Markdown, you can specify the language used in a script near the beginning of the file using a special HTML style comment. For example, for English, use:

```Markdown
<!-- teleprompter-language: en-GB -->
```
or

```Markdown
<!-- teleprompter-language: en-US -->
```

Currently, both British English (en-GB) and American English (en-US) use the same [speech model](glossary.md#speech-recognition-model), and so can be used interchangeably. This might not always be the case, so it is best to choose the most appropriate value for your particular script.

For French, use:

```Markdown
<!-- teleprompter-language: fr-FR -->
```

If you omit a language declaration, Open Auto Teleprompter uses the default teleprompter script language from [Settings](settings.md#default-teleprompter-script-language).

## Markdown Invisible comments

You can use a single-line, HTML style, comments for editing notes you want to keep in the source file but hide from the teleprompter:

```Markdown
<!-- Rewrite this paragraph before the final recording. -->
```

Comments can't be placed inside stage direction blocks.

## Example Markdown script

Here is a short Markdown example that combines headings, spoken paragraphs, stage directions and a language declaration.

```Markdown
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

Keep the script easy to read aloud. Short paragraphs, deliberate visual breaks and brief stage directions are easier to understand at a glance. Practise reading the script in the teleprompter before trying to record.
