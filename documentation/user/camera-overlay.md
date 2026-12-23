# Recording on the teleprompter device

When recording yourself using the device's own camera, you can use the teleprompter to follow your script while viewing the live camera preview. This is particularly useful when using the front-facing camera.

## Android

The transparent overlay lets you read your script above a suitable camera application. It requires Android 11 or later on a device that Android does not classify as low-RAM. See [Android overlay controls](controls.md#android-overlay-controls) for the shared operation and device requirements.

### Camera and microphone compatibility

For privacy and security, Android allows only one ordinary app at a time to receive live microphone audio. When Open Auto Teleprompter is listening to your speech, the camera app cannot simultaneously receive microphone audio. You therefore need to record the video without sound on the teleprompter device and record your audio separately.

Choose a camera app that allows you to turn off audio capture, such as Blackmagic Camera. Turning down or muting the recorded sound is not enough if the camera app continues to hold the microphone. Check that the camera can record video with audio capture disabled and that the teleprompter can follow your speech.

### Prepare and start recording

1. Open the camera app, disable audio capture and choose your camera and recording settings.
2. Prepare your separate audio recording and connect the microphone that will supply speech to the teleprompter, if using an external microphone.
3. Open your script and [start the transparent overlay](controls.md#start-the-overlay).
4. Check your framing and [adjust the overlay display](controls.md#adjust-the-overlay-display) to keep both the script and preview comfortably visible.
5. Start your audio recording. [Hide the teleprompter](controls.md#access-controls-in-the-other-app), start video recording, then restore the script and begin presenting.
6. When you finish the take, hide the teleprompter again and stop the camera and audio recordings.

If the device does not support the transparent overlay, use a [dedicated teleprompter device](recording/dedicated-device.md) and record with a separate camera.

## Record audio separately

An external microphone is a good choice for recording speech even when you are not using a teleprompter. A microphone worn close to your mouth, such as a wireless transmitter or a lavalier microphone, usually captures clearer speech than a phone microphone at camera distance. The shorter distance helps reduce the relative level of background noise and room reflections, and allows your audio to remain consistent as you move around.

### Wireless microphones with onboard recording

Systems such as the RØDE Wireless PRO and DJI Mic 2 can record sound directly on their transmitters. This is particularly useful when recording with the teleprompter device and using the transparent overlay: the transmitter can capture the sound for your video independently while a compatible microphone connection supplies speech to the teleprompter.

See [Microphones](microphones/index.md) for information on connecting the microphone to the teleprompter device for speech following.

Enable onboard recording on the transmitter before each take and confirm that it is recording.

### Synchronise the audio and video

At the beginning of each take, once both recordings have started, make a sharp sound that is also visible to the camera, such as a clap with your hands in the frame. This gives you a clear reference in both recordings.

In your video editor, import the camera footage and the separately recorded audio. Find the frame where your hands meet and align the sharp peak in the audio waveform with that frame. Check that your speech and lip movements are in sync before trimming the clap from the finished video.

Make a short rehearsal recording to check your complete setup before an important take.

## Permissions and troubleshooting

Review microphone, display-over-other-apps and notification access in **Settings → Permissions**. See [Finish the overlay session](controls.md#finish-the-overlay-session) for how to return to normal presentation.

If the overlay does not appear or the camera cannot share the phone's microphone, see [Troubleshooting](troubleshooting.md#the-camera-or-teleprompter-cannot-use-the-microphone).
