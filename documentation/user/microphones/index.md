# Microphones

Open Auto Teleprompter listens to your speech to follow the script. It can use the microphone built into your device or a compatible external microphone. You do not need an external microphone to use the teleprompter.

A microphone close to your mouth can help speech following when the device is farther away, or when there is background noise. A wireless microphone can be particularly useful if you need to move around while presenting.

## Choose a microphone

- **Built-in microphone:** use the device without connecting an external microphone. This is a convenient way to get started.
- [Bluetooth microphones](bluetooth.md): connect a microphone directly to the device over Bluetooth, without a separate receiver.
- [USB microphones](usb.md): connect a wired USB microphone or the USB receiver of a wireless microphone system.

Release 1.0 supports Android. See [Tested microphone configurations](../tested-configurations/android.md#microphone-configurations) for the devices and microphone connections verified during release testing.

## How the app chooses the microphone

There is no separate microphone selector in Open Auto Teleprompter. On Android, the app looks for an external audio input when capture starts, preferring USB over wired headset or line-in inputs. Otherwise it normally leaves input selection to Android. Bluetooth microphone routing depends on the device and microphone. Avoid connecting unnecessary audio inputs when setting up a recording.

## Check the microphone before reading { #check-the-microphone }

1. Connect or pair the microphone you intend to use and check that it is powered, unmuted and ready.
2. Open a script and read a few lines aloud. The [microphone status indicator](../controls.md#microphone-status) should turn green when speech is detected, and the text should follow your words.
3. If using an external microphone, try reading close to it while the phone is farther away. Check that the teleprompter still follows your speech. This is a useful practical check, but a green indicator alone does not identify which microphone Android is using.

## Changing microphones

Finish your take before changing the microphone if possible. Open the teleprompter menu to pause recognition, connect or disconnect the microphone, then dismiss the menu to resume and check that speech following works with the new input.

If a microphone disconnects unexpectedly during a session, the app can recover when usable audio returns. Android may switch to another available microphone, such as the built-in microphone. Allow time for the connection to recover and check speech following before continuing. If recognition does not recover, pause and resume using the menu.

See [Troubleshooting](../troubleshooting.md#my-external-microphone-is-not-being-used) if you still have difficulty.

## Recording audio

Open Auto Teleprompter uses microphone audio for speech recognition, not to produce an audio recording. For audio and video recording on the same Android device, see [Recording with a phone camera](../camera-overlay.md), including how to record sound separately.
