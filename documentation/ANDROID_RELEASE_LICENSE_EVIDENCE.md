# Android release licence evidence

**Issue:** [#14](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/14)  
**Status:** Initial Android release build and dependency evidence reviewed.

This document records the practical checks used to establish which
third-party dependencies and licence notices are relevant to the
Android distribution. It is not a binary-authenticity or reproducible-build
procedure.

## Evidence reviewed

- Android release runtime dependency graph from
  `./gradlew :app:dependencies --configuration releaseRuntimeClasspath`.
- Android release APK file listing: native Flutter/sherpa-onnx/ONNX Runtime
  libraries packaged for ARM64, ARMv7 and x86_64.
- Bundled English and French `bpe.vocab` assets.
- The absence of bundled ASR and VAD ONNX model weights, which the app
  downloads after installation.
- Flutter's generated `assets/flutter_assets/NOTICES.Z` (gzip), extracted
  and inspected as readable text.

The generated Flutter notice registry includes entries for the project,
sherpa-onnx and many Dart/Flutter packages. ONNX Runtime and downloaded
models require supplementary acknowledgement because they were not
separately identified by name in the generated notice bundle.

## Remaining licence work

1. Screen production Dart and Android Gradle dependencies for restrictive
   or incompatible licensing terms.
2. Check third-party native components used by sherpa-onnx for applicable
   copyright and notice obligations.
3. Document model and vocabulary licences and attributions.
4. Supply a concise `THIRD_PARTY_NOTICES.md` and a user-facing route
   to the licence information.

No further APK hashing or comparisons with upstream compiled binaries
are required for this licensing review.
