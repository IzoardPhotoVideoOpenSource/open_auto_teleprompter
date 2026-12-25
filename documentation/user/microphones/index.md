# Microphones

Open Auto Teleprompter listens to your speech to follow your script. It can use the microphone built into your device, or a compatible external microphone.

An external microphone, placed an appropriate distance from your mouth, can help Open Auto Teleprompter follow your words when the device is farther away, or when there is background noise. A wireless microphone can be particularly useful if you need to move around while presenting.

## Types of external microphone

There are typically two types of external microphone used with the sorts of device on which Open Auto Teleprompter runs.

-  **Bluetooth Microphones** connect directly to your device over Bluetooth. You don't need any additional equipment. As the connection is wireless, you have the freedom to move while presenting. Availability depends on your device's operating system and version. See [Bluetooth microphones](bluetooth.md) for compatibility and connection details.
- **USB Microphones** connect to your device's USB socket. There are two main types. Some microphones connect directly, using a standard USB cable. These are fine for use in a studio, but the cable is an additional consideration when presenting. Other wireless microphones may not be able to connect to your device directly, but instead have a receiver that can be plugged in to the USB socket of your device. These are as convenient to use as Bluetooth microphones, when presenting. Some receivers also have an additional output that you can use to record your audio, for example on the camera you are using. See [USB microphones](usb.md) for full details on using USB microphones.

See [Tested microphone configurations](../tested-configurations/android.md#microphone-configurations) for the specific devices and microphone connections verified during official release testing.

## How the app chooses the microphone

Open Auto Teleprompter checks for available microphones before it starts following your speech. Together with your device's operating system, it chooses the most appropriate if several are available. As a result, if you plug in a supported external microphone, Open Auto Teleprompter will automatically detect and use it. The check for the microphone happens every time the teleprompter starts listening, even when it restarts after the menu is closed. If you connect the microphone before starting Open Auto Teleprompter, it will automatically use it. If the teleprompter is already running and listening, you can simply open the menu, connect the microphone and close the menu again to start using it.

There may be a small delay of a few seconds while the device's audio system switches over to the new input.

## Check an external microphone before reading { #check-the-microphone }

1. Connect the external microphone you intend to use and check that it is powered, unmuted and ready.
2. Open a script and read a few lines aloud. The [microphone status indicator](../controls.md#microphone-status) should turn green when speech is detected, and the text should follow your words.
3. You can check that your device is using the external microphone, rather than its internal microphone.  Try reading softly with your mouth close to the microphone while the phone is farther away. The teleprompter should still be able to follow your speech.

## Changing microphones during a session

You can actually change microphones at any time during a session without restarting Open Auto Teleprompter. This might be necessary if a microphone runs out of battery, for example.

Finish your take before changing the microphone if possible. Open the teleprompter menu to pause recognition. Disconnect the current microphone, and connect the replacement, or revert to using the device's internal microphone. Dismiss the menu to resume the teleprompter and check that [speech following](../glossary.md#speech-following) works with the new input.

If a microphone disconnects unexpectedly during a session, the app can recover when usable audio returns. Android may switch to another available microphone, such as the built-in microphone. Allow time for the connection to recover and check speech following before continuing. If recognition does not recover, pause and resume using the menu.

See [Troubleshooting](../troubleshooting.md#my-external-microphone-is-not-being-used) if you still have difficulty.

## Recording audio while using the teleprompter

Open Auto Teleprompter uses microphone audio for speech recognition. It does not produce an audio recording. Arrange for your camera or a separate audio recorder to capture the sound for your video. For details about recording video on the same Android device, see [Recording on the teleprompter device](../recording/same-device.md).

An external microphone is a good choice for recording speech even when you are not using a teleprompter. A microphone worn close to your mouth, such as a wireless transmitter or a lavalier microphone, usually captures clearer speech than a phone microphone at camera distance. The shorter distance helps reduce the relative level of background noise and room reflections, and allows your audio to remain consistent as you move around.

### Wireless microphones with onboard recording

Systems such as the RØDE Wireless PRO and DJI Mic 2 can record sound directly on their transmitters. This is particularly useful when the [teleprompter device](../glossary.md#teleprompter-device) is also recording video and the camera app must release the microphone: the transmitter can capture the sound for your video independently while a compatible microphone connection supplies speech to the teleprompter.

See [Bluetooth microphones](bluetooth.md) and [USB microphones](usb.md) for information on connecting the microphone to the teleprompter device for speech following.

Enable onboard recording on the transmitter before each take and confirm that it is recording.

### Synchronise the audio and video

At the beginning of each take, once both recordings have started, make a sharp sound that is also visible to the camera, such as a clap with your hands in the frame. This gives you a clear reference in both recordings.

In your video editor, import the camera footage and the separately recorded audio. Find the frame where your hands meet and align the sharp peak in the audio waveform with that frame. Check that your speech and lip movements are in sync before trimming the clap from the finished video.

Make a short rehearsal recording to check your complete setup before an important take.
