# Settings

Open Settings using the settings control in the main application.

<!-- Screenshot to add: images/settings.png -->

## Application language

The application interface can use:

- **System default**;
- **English**;
- **Français**.

With **System default**, Auto Teleprompter follows the operating-system language
when that language is supported by the application.

Changing the application language changes menus, labels and other interface
text. It does **not** change the language of the teleprompter script.

## Default teleprompter script language

The default teleprompter script language is used when a script does not declare
its own language. The current initial default is:

```text
English (United Kingdom) — en-GB
```

A script can override the default with:

```markdown
<!-- teleprompter-language: en-GB -->
```

## Application language and script language are independent

For example, you can use a French application interface with an English
teleprompter script and English speech recognition.

## Teleprompter display preferences

Text size, spoken-text width, mirror mode and the optional **Show current
word** indicator are adjusted from the paused teleprompter controls. These
choices are remembered so that you do not need to configure them again for
every script.

**Show current word** adds a subtle underline beneath the application's current
spoken-word position. It is on by default, and can be switched off.


## Advanced — model download sources

The **Advanced** section lets you change the download location of the speech
recognition model directory and the Silero VAD model file. The defaults are
provided automatically. You normally do not need to change them.

If a model download location becomes unavailable, enter a trusted HTTPS mirror
with the same files and choose **Save model sources**. The speech-model
directory URL must end in `/`; the Silero URL must end in
`/silero_vad.onnx`. **Restore defaults** discards both overrides.

These settings affect **future downloads only**. An already installed verified
model remains usable offline. Changing the location does not let you select a
different model: the application verifies ONNX files against fixed SHA-256
checksums and rejects changed or corrupted weights.

Both speech recognition and VAD models are downloaded on first setup (with an
Internet connection). After they are installed, speech following operates
offline. The model sources are not destinations for recording or transmitting
microphone audio.
