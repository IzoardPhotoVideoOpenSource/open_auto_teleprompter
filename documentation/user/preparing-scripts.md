# Preparing scripts

Open Auto Teleprompter is designed so that scripts can be written in an ordinary
text editor.

Markdown can enhance a script, but Markdown is **not required**. A normal
`.txt` file is a valid teleprompter script.

## Recommended locations for teleprompter script files

Keep your teleprompter scripts together in a dedicated folder, separate from
temporary downloads. Open Auto Teleprompter opens Markdown (`.md`) and plain-text
(`.txt`) files through the operating system's file picker; it does not require
a particular folder name or location.

### Android

`Documents/teleprompter_scripts`

## Spoken text

Ordinary text is spoken text:

```text
This sentence is intended to be spoken.

So is this one.
```

The words in spoken text are used by the speech-following system.

## Paragraphs and spacing

Blank lines create visual separation in the teleprompter. Add or remove blank
lines to control the vertical separation that you want to see while reading.

## Headings

Markdown headings can divide the script into sections:

```markdown
# Introduction

This is the opening paragraph.

## Main demonstration

Now I will demonstrate the feature.
```

The leading `#` characters are not shown in the teleprompter. Headings are
visible but are **not spoken text**. They are displayed at **65% of the spoken
text size** in a subdued italic style, with section spacing.

## Stage directions

Use a stage block for notes that you want to see but do not want to speak:

```markdown
:::stage
Pause. Look directly at the camera.
:::
```

Stage directions remain visible, are not included in speech matching, and are
displayed at **65% of the spoken text size** in a subdued italic style. Use a
`:::stage` block rather than square brackets: bracketed text on an ordinary
line is treated as spoken text. An opening `:::stage` without a closing
marker is treated as a stage direction through to the end of the file.

## Script language

A Markdown/HTML comment can declare the language of a teleprompter script:

```markdown
<!-- teleprompter-language: en-GB -->
```

The comment itself is not displayed. If no language is declared, Auto
Teleprompter uses the default teleprompter script language selected in Settings.
The current speech-following implementation supports **`en-GB`** (English,
United Kingdom) and **`fr-FR`** (French, France). For example, begin a French
Markdown script with:

```markdown
<!-- teleprompter-language: fr-FR -->
```

The application does not infer the language from the words in your script or
its filename. If a French script has no declaration while the default script
language is English, the English recogniser will be used and may not follow
the text. The interface language is independent of the script language.

The appropriate speech-recognition model must be installed for each language.
The application offers to download it when needed; this requires Internet
access initially, but speech recognition then runs locally.

## Invisible comments

Single-line HTML comments can be used for notes that should not appear in the
teleprompter:

```markdown
<!-- Rewrite this paragraph before the final recording. -->
```

## Example script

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

## A useful principle

Keep the script easy to read aloud. Short paragraphs and deliberate visual
breaks are generally easier to use on a teleprompter than large blocks of
prose. Stage directions should be brief enough to understand at a glance.
