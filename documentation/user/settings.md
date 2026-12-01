# Settings

Open **Settings** from the hamburger menu in conventional presentation or on
the initial screen, even without a loaded script. Return to conventional
presentation before changing application settings in Android overlay mode.

<!-- Screenshot to add: images/settings.png -->

## Application language

The application interface can use:

- **System default**;
- **English**;
- **Français**.

With **System default**, Open Auto Teleprompter follows the operating-system language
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
word** indicator are adjusted in the hamburger menu's **Display** submenu,
with or without a loaded script. These
choices are remembered so that you do not need to configure them again for
every script.

**Show current word** adds a subtle underline beneath the application's current
spoken-word position. It is on by default, and can be switched off.

The Android overlay also remembers its background opacity separately from the
normal opaque display. See [Controls](controls.md#background-opacity-android-overlay-only).



## Speech-model downloads

The application automatically downloads its approved speech-recognition and
Silero VAD models when they are required and not already installed. Downloads
need an Internet connection; recognition works offline after installation.

Model identities and download locations are fixed and tested as part of each
application release. Users select a supported teleprompter-script language;
the application chooses the corresponding model. Download URLs are not
user-configurable.

## Permissions (Android)

Open **Settings → Permissions** to review the application's required permissions
and their current grant status. The screen explains microphone, overlay,
notification and Internet access, showing runtime permissions only where they
apply to your device.

Use **Allow** to restore a missing permission, or **Open device settings** to
review grants directly in Android. Return to Open Auto Teleprompter after making
changes. Android may restart the application when you revoke a permission;
if a required grant is missing on launch, complete permission setup before
continuing. See [Getting started](getting-started.md#before-your-first-session-permissions-android).

## About and licences

Open **Settings → About Open Auto Teleprompter** for the application's copyright
and GPL-3.0-or-later licensing information. The About screen provides:

- **Open-source licences:** Flutter's built-in list of package licences.
- **Third-party acknowledgements:** the supplementary notices for native
  libraries and downloaded speech models, bundled with the application.

Both are available offline; viewing the licences does not require a speech
model download or an Internet connection. The About navigation is available
in English and French. The legal notice text itself is reproduced in its
original language to preserve its wording.
