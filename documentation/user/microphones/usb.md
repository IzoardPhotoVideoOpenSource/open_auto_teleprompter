# USB microphones

A compatible USB microphone can be connected directly to the USB socket of your device. Some wireless microphone systems, that cannot directly connect wirelessly, have a receiver that can connect to your device. The microphone transmits audio wirelessly to the receiver, which supplies it to the phone through the USB connection.

## Connect a USB microphone or receiver

1. Connect the microphone or receiver to the device's USB port, using the microphone manufacturer's recommended cable or adapter. The connection must support USB audio, not just charging.
2. If using a wireless system, switch on the transmitter and receiver, check that they are connected to one another and make sure the microphone is unmuted.
3. When the microphone or wireless microphone receiver connects, it may trigger the manufacturer's own app to start. If you need to make configuration changes to the microphone, you'll need to run this first. However, normally, you should simply close any request to start the manufacturer's app. If you do use it, make sure to terminate it before using Open Auto Teleprompter in case it interferes with audio delivery.
4. When using a microphone receiver that supports multiple microphone transmitters, you may need to use a mode where the receiver combines all audio into a single merged output. For example RØDE terms this **merged mode**. This will ensure that Open Auto Teleprompter receives a suitable audio stream for recognition.
5. Open a script in Open Auto Teleprompter and [check that the microphone is working](index.md#check-the-microphone).

## Disconnecting and reconnecting

If the USB microphone or receiver is disconnected, Android may switch to the phone's built-in microphone. Reconnecting the microphone or receiver may automatically restore use of the external microphone. Check [speech following](../glossary.md#speech-following) after reconnecting. If necessary, pause recognition by opening Open Auto Teleprompter's menu and then dismiss the menu to resume. You may need to allow a moment for the audio route to update before speech following recovers.

When a wireless receiver is in use, you'll need to switch that off or unplug it to stop using the external microphone. Switching off just the wireless transmitter usually won't be sufficient on its own.

## Return to the built-in microphone

Unplug the USB microphone or receiver from the phone. Resume recognition if needed and read a few lines to check operation.

See [Tested microphone configurations](../tested-configurations/android.md#microphone-configurations) for the specific USB microphones and receivers used in release testing.
