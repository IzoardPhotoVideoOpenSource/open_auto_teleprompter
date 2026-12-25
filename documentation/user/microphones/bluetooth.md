# Bluetooth microphones

Some wireless microphones can connect directly to your device using Bluetooth and provide audio input.

Release 1.0.0 of Open Auto Teleprompter supports compatible Bluetooth microphones on devices running Android 12 or later. If you are using an earlier version of Android, use the device's built-in microphone, a compatible USB microphone, or a wireless microphone with a USB receiver instead.

## Connect a Bluetooth microphone

1. If you need to pair the microphone with your device, follow the manufacturer's instructions. This will normally involve putting the microphone into pairing mode and opening the appropriate entry in your device's settings menus, where you confirm the pairing request.
2. Connect the microphone. This can be automatic for microphones already paired, or might require some confirmation in your device's settings menus.
3. When the microphone connects, it may trigger the manufacturer's own app to start. If you need to make configuration changes to the microphone, you'll need to run this first. However, normally, you should simply close any request to start the manufacturer's app. If you do use it, make sure to terminate it before using Open Auto Teleprompter in case it interferes with audio delivery.
4. Return to Open Auto Teleprompter, open a script and [check that the microphone is working](index.md#check-the-microphone).

If you're already reading a script, when you want to connect a microphone, pause recognition by opening the menu before making the connection, then dismiss the menu to resume.

## If Bluetooth disconnects

A Bluetooth microphone may disconnect when it moves out of range, is switched off or loses power. Your device may switch back to its internal microphone. If the Bluetooth microphone reconnects, allow a moment for the audio route to update and check that [speech following](../glossary.md#speech-following) recovers.

If the script is no longer following your words, check the connection in your device's Bluetooth settings. Return to the teleprompter and, if necessary, open and dismiss the menu to restart recognition. Check that following is working by reading a few lines before continuing your recording.

## Return to the built-in microphone

Simply switch off the Bluetooth microphone. Return to the teleprompter and pause and resume recognition if necessary, then read a few lines.

See [Tested microphone configurations](../tested-configurations/android.md#microphone-configurations) for the Bluetooth microphone configurations used in official release testing.
