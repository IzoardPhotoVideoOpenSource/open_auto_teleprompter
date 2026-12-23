# Recording on the teleprompter device

When recording yourself using your phone's own camera, it can be useful to see the live camera preview while reading your script, particularly when using the front-facing camera.

Mobile devices typically allow only one ordinary app at a time to receive live microphone audio. To use [speech following](../glossary.md#speech-following) while also recording video on the teleprompter device, you'll need a camera app that can record without capturing audio. A good example is the free [Blackmagic Camera](https://www.blackmagicdesign.com/products/blackmagiccamera/). You can disable audio recording in its settings screen. This allows Open Auto Teleprompter to follow your speech while the camera app records just video.


## Android

On a compatible Android device, the [transparent overlay](../glossary.md#transparent-overlay) lets you read your script above a camera app. See [Controlling the overlay](../camera-overlay.md) for details on operating the overlay.

### Prepare the camera and audio

Because the audio input on the [teleprompter device](../glossary.md#teleprompter-device) is being used for speech following, you need to record your audio separately. A microphone system with separate onboard recording is a particularly convenient way to achieve this. The audio stream is sent to the teleprompter device, while a copy of the audio is saved in the microphone system, typically the transmitter of a wireless system.

See [Recording audio while using the teleprompter](../microphones/index.md#recording-audio-while-using-the-teleprompter) for more information about possible configurations, and how to synchronise your audio and video when recorded separately.

1. Open the camera app, disable audio capture and choose your camera and recording settings.

2. Prepare your separate audio recorder and connect the microphone you intend to use for speech following, if applicable.

3. Start Open Auto Teleprompter, open your script, [start the transparent overlay](../camera-overlay.md#start-the-overlay) and check that speech following is working.

4. Check the camera framing through the overlay.

### Record a take

1. Start your separate audio recording.

2. Temporarily [hide the script](../camera-overlay.md#access-controls-in-the-other-app) and start recording using the camera app.

3. [Restore the script](../camera-overlay.md#access-controls-in-the-other-app), make a visible hand clap for synchronising the recordings, and begin presenting.

4. When you finish, hide the script again and stop the camera and audio recordings.

See [Synchronise the audio and video](../microphones/index.md#synchronise-the-audio-and-video) for aligning the separate recordings in your video editor.
