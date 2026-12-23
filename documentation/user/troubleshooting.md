# Troubleshooting

Start by checking the microphone indicator and whether the script is ready to read. The following sections explain common problems and how to resolve them.

## I cannot install or update the app

Follow the detailed installation or update instructions for your particular operating system in [Gettting started](getting-started/index.md).

## I cannot continue past the permissions screen (Android)

Tap **Allow** for each missing permission. For **Display over other apps** access, select Open Auto Teleprompter in the list of apps that Android opens, and enable the permission, before returning to the app.

If Android no longer offers a permission dialog, use **Open device settings** to review the grant. **Continue** becomes available when every applicable permission is granted.

Android may restart the app after you revoke a permission, and temporary microphone grants may expire. Complete the setup again if prompted.

## The script will not open

Check that the file is saved as UTF-8 text with a `.txt` or `.md` extension. If you transferred it from another device, check that the file is visible in your phone's file manager and can be opened there.

Include some spoken text in your script. A file containing only headings, [stage directions](glossary.md#stage-direction) or comments has no words for the teleprompter to follow.

## I cannot see internal storage in the file picker

If only **Recent** and **Downloads** are listed, open the file picker's three-dot menu and choose **Show internal storage**. Select the phone's storage to browse to your script folder. See [Finding scripts in the file picker](getting-started/android.md#finding-scripts-in-the-file-picker).

## My script folders appear empty in the file picker

If your scripts are present in the phone's file manager but folders appear empty in the Android file picker, disconnect any software on your computer that mounts the phone's storage. Safely unmount the phone after any file transfers have finished, then reopen the script picker and try again. If the folders remain empty, restart the phone.

This behaviour was observed on an Oppo Find X9 Pro while its storage was being accessed through MacDroid on a Mac. It also affected the Android system file picker when Open Auto Teleprompter was not running. The exact cause has not been established. Disconnecting MacDroid and restoring normal picker access allowed scripts to be selected and read successfully.

## Speech recognition is not ready the first time I use it

When the app needs a [speech model](glossary.md#speech-recognition-model), it will display a ![Download Speech Models](images/icons/download.svg){ .app-icon width="24" } **Download Speech Models** button. Tap the button to download the model. Once the required downloads have finished, you can read scripts in that language, offline. Model downloads require an Internet connection and enough storage space on the device

If a download fails, check your connection and available storage, then retry. The app checks downloaded model files for integrity. If the problem continues, note the error message when asking for help.

## The teleprompter does not follow my speech

Close the menu to resume recognition. Check the microphone indicator, your microphone permission and the script language. Speak words from the passage currently on the screen.

Check that no other application has acquired the microphone input. In particular this might happen when you start a camera app.

If the teleprompter has lost your position, manually move to the passage you want to read.

## The teleprompter is at the wrong part of the script

Swipe vertically to the correct passage. Use a slow drag for small changes or flick to move further through the script.

When scrolling settles, the app selects a spoken word and resumes recognition automatically. Start speaking from near that position.

## The teleprompter recognises speech but does not advance the script

Check that the language you are reading matches the language that Open Teleprompter is expecting to recognise.

If the script specifies its language, check that the specification is correct. For example, a French markdown script should specify

```markdown
<!-- teleprompter-language: fr-FR -->
```

near the start of the script.

If the script does not specify its language, check that the default language setting in Open Auto Teleprompter matches the script language.

Download any additional speech models if prompted.

## I changed the application language but speech recognition did not change

The language of the menus and the language you speak are separate settings. Set the default script language in **Settings**, or declare the language in the script itself.

## My external microphone is not being used

Direct Bluetooth microphone support in Release 1.0.0 requires Android 12 or later. On earlier versions, use the device's built-in microphone, a compatible USB microphone, or a wireless microphone with a USB receiver.

Check that the microphone and any receiver are powered, connected and unmuted. Follow the setup and reconnection guidance for [Bluetooth microphones](microphones/bluetooth.md) or [USB microphones](microphones/usb.md).

If necessary, [check the microphone](microphones/index.md#check-the-microphone), reconnect it and pause and resume recognition using the menu. See [Tested microphone configurations](tested-configurations/android.md#microphone-configurations) for the results of release testing.

## My heading or stage direction is being spoken

Use Markdown heading syntax with a space after the hash characters:

```markdown
## Section heading
```

For stage directions, use a stage block:

```markdown
:::stage
Pause and look at the camera.
:::
```

The text outside these structures is treated as spoken words. See [Preparing scripts](preparing-scripts.md) for more examples.

## Blank lines create too much or too little space

Add or remove blank lines in the source script to adjust the visual spacing between passages. Open the revised script and check the layout.

## The text is too wide to read comfortably

Open ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** and reduce **Text width**. A narrower column reduces the distance your eyes travel across each line when presenting.

## I cannot see the current-word indicator

Open ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** and enable **Show current word**. The current spoken word is marked with a subtle underline.

## Text appears backwards

Open ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** and turn off **Mirror text** when reading the screen directly. Turn it on when using [physical teleprompter](glossary.md#physical-teleprompter).

## The transparent overlay is unavailable or does not appear

The [overlay](glossary.md#transparent-overlay) is only available on supported devices. If a device does not support the overlay, the overlay permission and controls are not shown, and neither is the ![Start transparent overlay](images/icons/open-in-new.svg){ .app-icon width="24" } icon.

If the device does not offer the overlay, use normal presentation.

## The camera or teleprompter cannot use the microphone

A red microphone indicator ![Microphone off](images/icons/mic-off.svg){ .app-icon width="24" } or **No audio** status means usable microphone audio is unavailable or recognition has encountered an error. Check permissions, the connected microphone and other apps using audio.

Disable audio capture in your camera app and ensure that it releases the microphone. The teleprompter needs the microphone for [speech following](glossary.md#speech-following).

Hide the overlay ![Hide teleprompter](images/icons/visibility-off.svg){ .app-icon width="24" } to release its microphone before using camera controls, then restore the script. When usable audio returns, recognition can recover in the existing session. If necessary, close both apps and restart with camera audio disabled.

See [Recording on the teleprompter device](recording/same-device.md) for preparation and separate audio recording.

## The overlay disappears unexpectedly

Locking the screen, revoking overlay permission or returning to normal presentation ends an overlay session. The app may also close if microphone shutdown cannot be confirmed.

Reopen the app, select your script and reposition if needed. Use Android's privacy controls to check which app is using the microphone. Report repeated unexpected closures.

## A problem persists

Report the phone model, Android version, application version, what you were trying to do and what happened. A small example script and steps to reproduce the problem are particularly helpful.

Use the project's [GitHub Issues](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues) to report problems. Review logs and sample scripts for sensitive information before sharing them, as explained in [Privacy and permissions](privacy.md#diagnostic-information).
