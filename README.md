# Open Auto Teleprompter

A Flutter application for speech-following teleprompting. Conventional opaque
presentation is the default. An optional transparent overlay on supported Android
devices lets presenters read above a separate camera app that releases its
microphone when audio capture is disabled.

Release 1.0 targets Android, with a minimum installation requirement of Android
7.0 (API 24). Conventional teleprompting in English and French has been tested on
the Oppo Find X9 Pro (Android 17), Samsung Galaxy Note 20 Ultra 5G (Android 13)
and Samsung Galaxy Note 9 (Android 10). Android 7–9 have not been physically
tested. The transparent overlay requires Android 11 or later on a device not
classified by Android as low-RAM; it was tested on the Oppo and Galaxy Note 20
Ultra 5G. Final publication-artifact qualification remains outstanding. iOS is
outside the scope of Release 1.0.

## Documentation

- [User guide](documentation/user/index.md)
- [Android build requirements (developers)](documentation/development/android-build-requirements.md)
- [Recording with a phone camera (Android)](documentation/user/camera-overlay.md)
- [Privacy and permissions](documentation/user/privacy.md)
- [Speech models: developer preparation, runtime installation and verification](documentation/development/speech-model-preparation.md)
- [User settings and speech-model downloads](documentation/user/settings.md)

The speech-recognition and VAD model weights are installed from
application-approved sources at runtime. Developers preparing or changing
models should follow the speech-model preparation documentation; ordinary
users do not need Python or any of the preparation scripts.

## Licence and third-party acknowledgements

Open Auto Teleprompter is free and open-source software distributed under the
[GNU General Public License version 3 or later (GPL-3.0-or-later)](LICENSE).

Copyright (C) 2026 Rhys Lewis.

The application uses third-party software and speech models with their own
licences. See [Third-party licences and acknowledgements](THIRD_PARTY_NOTICES.md).
Additional Dart/Flutter package notices are compiled into the application.

For each public source or binary release, follow the
[release licensing checklist](documentation/RELEASE_LICENSING_CHECKLIST.md).
