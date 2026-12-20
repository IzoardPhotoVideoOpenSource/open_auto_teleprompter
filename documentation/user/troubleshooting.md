# Troubleshooting

Start by checking the microphone indicator and whether the script is ready to read. The following sections explain common problems and how to resolve them.

## I cannot install or update the app

Open the official APK downloaded from GitHub Releases. Android may ask you to grant installation access to the browser or file manager that opened the APK. Follow the [installation instructions](getting-started/android.md#install-open-auto-teleprompter).

For an update, use a newer official APK and keep your existing installation in place so your settings and downloaded models are retained. If Android refuses the update, check that the installed copy and the new APK are official builds. A differently signed development build may need to be removed first, which removes its saved application data.

## I cannot continue past the permissions screen (Android)

Tap **Allow** for each missing permission. For display-over-other-apps access, select Open Auto Teleprompter in the Android settings that open, enable the permission and return to the app.

If Android no longer offers a permission dialog, use **Open device settings** to review the grant. **Continue** becomes available when every applicable permission is granted.

Android may restart the app after you revoke a permission, and temporary microphone grants may expire. Complete the setup again if prompted.

## The script will not open

Check that the file is saved as UTF-8 text with a `.txt` or `.md` extension. If you transferred it from another device, check that the file is visible in your phone's file manager and can be opened there.

Include some spoken text in your script. A file containing only headings, stage directions or comments has no words for the teleprompter to follow.

## I cannot see internal storage in the file picker

If only **Recent** and **Downloads** are listed, open the file picker's three-dot menu and choose **Show internal storage**. Select the phone's storage to browse to your script folder. See [Finding scripts in the file picker](getting-started/android.md#finding-scripts-in-the-file-picker).

## My script folders appear empty in the file picker

If your scripts are present in the phone's file manager but folders appear empty in the Android file picker, disconnect any software on your computer that mounts the phone's storage. Safely unmount the phone after any file transfers have finished, then reopen the script picker and try again. If the folders remain empty, restart the phone.

This behaviour was observed on an Oppo Find X9 Pro while its storage was being accessed through MacDroid on a Mac. It also affected the Android system file picker when Open Auto Teleprompter was not running. The exact cause has not been established. Disconnecting MacDroid and restoring normal picker access allowed scripts to be selected and read successfully.

## Speech recognition is not ready the first time I use it

When the app needs speech models, tap ![Download Speech Models](images/icons/download.svg){ .app-icon width="24" } **Download Speech Models** and wait for preparation to finish. The first download for each language requires an Internet connection and free storage.

If a download fails, check your connection and available storage, then retry. The app checks downloaded model files for integrity. If the problem continues, note the error message when asking for help.

## The teleprompter does not follow my speech

Close the menu to resume recognition. Check the microphone indicator, your microphone permission and the script language. Speak words from the passage currently on the screen.

If the teleprompter has lost your position, manually move to the passage you want to read.

## The teleprompter is at the wrong part of the script

Swipe vertically to the correct passage. Use a slow drag for small changes or flick to move further through the script.

When scrolling settles, the app selects a spoken word near the reading row and resumes recognition automatically. Start speaking from that position.

## The teleprompter recognises speech but does not advance with a French script

Choose French as your default script language, or add this declaration near the beginning of your French script:

```markdown
<!-- teleprompter-language: fr-FR -->
```

Download the French model if prompted. See [Script language](preparing-scripts.md#script-language) for how the app chooses the recogniser.

## I changed the application language but speech recognition did not change

The language of the menus and the language you speak are separate settings. Set the default script language in **Settings**, or declare the language in the script itself.

## My external microphone is not being used

Check that the microphone and receiver are powered, connected and unmuted. For the RØDE Wireless PRO USB receiver, use **Merged** mode when working with a single transmitter.

Connect your microphone before opening the script, then read a few lines to check recognition. If you reconnect a microphone during a session, allow time for Android to update the audio route. A USB receiver may remain selected even when its wireless transmitter is switched off.

The microphone indicator shows speech and audio status rather than the name of the selected microphone. If necessary, reconnect the microphone and restart the session. See [Tested microphone configurations](tested-configurations/android.md#microphone-configurations) for the results of release testing.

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

Open ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** and turn off **Mirror text** when reading the screen directly. Turn it on when using reflective teleprompter glass.

## The transparent overlay is unavailable or does not appear

The overlay requires Android 11 or later on a phone that Android does not classify as low-RAM. On devices that do not meet these requirements, the overlay permission and controls are not shown. On supported phones, its activation control ![Start transparent overlay](images/icons/open-in-new.svg){ .app-icon width="24" } appears in the normal presentation header and becomes available when recognition is ready and the menu is closed.

Review **Settings → Permissions**, enable **Display over other apps** if needed, and return to the app. If the phone does not offer the overlay, use normal presentation.

## The camera or teleprompter cannot use the microphone

A red microphone indicator ![Microphone off](images/icons/mic-off.svg){ .app-icon width="24" } or **No audio** status means usable microphone audio is unavailable or recognition has encountered an error. Check permissions, the connected microphone and other apps using audio.

Disable audio capture in your camera app and ensure that it releases the microphone. The teleprompter needs that microphone for speech following.

Hide the overlay ![Hide teleprompter](images/icons/visibility-off.svg){ .app-icon width="24" } to release its microphone before using camera controls, then restore the script. When usable audio returns, recognition can recover in the existing session. If necessary, close both apps and restart with camera audio disabled.

See [Recording with a phone camera](camera-overlay.md) for preparation and separate audio recording.

## The overlay disappears unexpectedly

Locking the screen, revoking overlay permission or returning to normal presentation ends an overlay session. The app may also close if microphone shutdown cannot be confirmed.

Reopen the app, select your script and reposition if needed. Use Android's privacy controls to check which app is using the microphone. Report repeated unexpected closures.

## A problem persists

Report the phone model, Android version, application version, what you were trying to do and what happened. A small example script and steps to reproduce the problem are particularly helpful.

Use the project's [GitHub Issues](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues) to report problems. Review logs and sample scripts for sensitive information before sharing them, as explained in [Privacy and permissions](privacy.md#diagnostic-information).
