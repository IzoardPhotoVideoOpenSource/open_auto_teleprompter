# Privacy and permissions

Open Auto Teleprompter processes your speech on your device. This allows you to use it while recording offline, once the required models have been downloaded.

## Speech and scripts

Microphone audio is processed locally to recognise speech and detect pauses. The selected script is read locally to display it and match your spoken words. Display and language preferences are stored on your device.

The microphone is used for speech following rather than making an audio or video recording. When you use a separate camera app or microphone recorder, that product handles its own recordings.

## Model downloads

The app needs an Internet connection to download its speech-recognition and voice-activity models. The downloaded files are checked for integrity and stored on your device.

The download servers receive ordinary network request information, such as your IP address. Speech recognition uses the installed models locally; microphone audio is not sent to those servers for recognition.

## Android permissions

| Permission | Purpose |
| --- | --- |
| Microphone | Listen to your speech for local recognition. |
| Internet | Download the required speech models. |
| Display over other apps | Show the transparent reading overlay on supported phones. |
| Notifications | Provide status information and the overlay's Stop action. Android 13 and later require your consent. |
| Foreground service and microphone foreground service | Allow speech following to continue while the visible overlay is above another app. |

All applicable permissions must be granted during [initial setup](getting-started.md#before-your-first-session-permissions-android), including overlay permission on phones that support it. Android grants Internet and foreground-service permissions during installation.

Review or change your grants in **Settings**, then ![Permissions](images/icons/security.svg){ .app-icon width="24" } **Permissions** or your phone's settings. Android may expire temporary microphone access or reset permissions for unused apps.

## When microphone capture stops

During normal presentation, opening the menu, manually repositioning the script or switching away from the app stops speech recognition. Recognition resumes when you dismiss the menu, finish repositioning or return to an active session, as appropriate.

In overlay mode, recognition continues while the script is visible above another app. Hiding the overlay releases the microphone before the floating restore button becomes available. Closing the overlay, locking the phone or revoking overlay access ends that overlay session.

If microphone shutdown cannot be confirmed, the app may close as a last resort. You can reopen it to start a fresh session. Use Android's privacy controls to check which app is using the microphone.

## Diagnostic information

Diagnostic console logs help developers investigate problems. They can include recognised words, script-derived vocabulary, positions in the script, local file paths, microphone and device details, and timing information.

Review and remove sensitive information from logs and sample scripts before sharing them in a support request or public issue.

## Other applications

When recording with another camera app or an external microphone recorder, consult that product's privacy and storage settings for the resulting recordings. Open Auto Teleprompter handles the reading display and speech following; your camera and recording tools handle the recorded media.
