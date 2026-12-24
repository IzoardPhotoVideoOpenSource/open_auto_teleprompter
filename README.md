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
- [Using the teleprompter while recording](documentation/user/recording/index.md)
- [Privacy and permissions](documentation/user/privacy.md)
- [Speech models: developer preparation, runtime installation and verification](documentation/development/speech-model-preparation.md)
- [User settings and speech-model downloads](documentation/user/settings.md)

The speech-recognition and VAD model weights are installed from
application-approved sources at runtime. Developers preparing or changing
models should follow the speech-model preparation documentation; ordinary
users do not need Python or any of the preparation scripts.

## Contributing and feedback

Open Auto Teleprompter is in its initial public release phase. Development of
the official repository is managed by the project maintainer. External code
contributions and pull requests are not being accepted at this stage.

Bug reports and constructive feedback are welcome through
[GitHub Issues](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues).
For bug reports, include the app version, device and Android version, steps
to reproduce, and what you expected and observed. For microphone or overlay
issues, include the microphone connection and camera app where relevant.
Please use non-sensitive example scripts and redact personal information
from screenshots and logs before attaching them.

Report suspected security vulnerabilities privately; see the
[security policy](SECURITY.md).

Community contributions are intended to open at a later stage, once the
development and contribution processes have been established.

This policy does not restrict the rights granted by the project's licence,
including the freedom to fork and modify the software.

## Licence and third-party acknowledgements

Open Auto Teleprompter is free and open-source software distributed under the
[GNU General Public License version 3 or later (GPL-3.0-or-later)](LICENSE).

Copyright (C) 2026 Rhys Lewis.

The application uses third-party software and speech models with their own
licences. See [Third-party licences and acknowledgements](THIRD_PARTY_NOTICES.md).
Additional Dart/Flutter package notices are compiled into the application.

For each public source or binary release, follow the
[release licensing checklist](documentation/RELEASE_LICENSING_CHECKLIST.md).
