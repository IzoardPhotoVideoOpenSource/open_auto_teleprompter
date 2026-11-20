# Release 1.0 licensing audit — GPL-3.0-or-later

**Status:** In progress — **not** a release sign-off.  
**Issue:** [#14](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/14)  
**Related implementation:** [#23 — runtime VAD download and configurable model sources](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/23)  
**Source checked:** Issue #14 branch after integrating `main` through Issue #23 (2026-11-20), including `pubspec.yaml`, `pubspec.lock`, `lib/speech/sherpa_model_manager.dart`, `lib/speech/teleprompter_vad_model_manager.dart`, `lib/speech/teleprompter_model_sources.dart`, `lib/speech/sherpa_bpe_vocab.dart`, and Android Gradle configuration.

## Chosen project licence

The maintainer has selected **GNU General Public License version 3 or any later version** (`GPL-3.0-or-later`) for original Auto Teleprompter code. The root `LICENSE` contains the unmodified GPLv3 text. Add a clear `GPL-3.0-or-later` notice in the public README and appropriate source headers or an equivalent repository-wide copyright notice, after confirming the copyright owner and any non-original contributions.

**Compatibility principle:** permissively licensed components such as BSD-3-Clause, MIT and Apache-2.0 can generally be included with GPLv3-covered software, but they **retain their original copyrights, licences, patent terms and notice obligations**. Apache-2.0 compatibility is specifically for GPLv3, not GPLv2-only.

Reference: https://www.apache.org/licenses/GPL-compatibility.html and https://www.gnu.org/licenses/license-compatibility.html

## Model delivery — implemented in Issue #23

| Resource | Current code (as audited) | Integrity and provenance evidence | Upstream licensing / obligation |
| --- | --- | --- | --- |
| Zipformer streaming ASR encoder, decoder and joiner (`.int8.onnx`) | **Downloaded at runtime**, not bundled | Fixed SHA-256 digests and lengths in `SherpaModelManager`; default Hugging Face source pinned to revision `d42f2d9f7ca24806fb667456a18a9f1b60f70d16`. Independent upstream-file comparison still outstanding. | Model card identifies **Apache-2.0**. Provide source, model licence attribution and any accompanying notices even when files are user-downloaded. |
| Zipformer `tokens.txt` | **Downloaded at runtime** | Exact size 5,048 bytes; validated against bundled `bpe.vocab` tokens, not a separately pinned SHA-256 digest. | Treat as part of the same model; verify provenance and notices. |
| Zipformer `bpe.vocab` | **Bundled** Flutter asset, copied to app support directory | Exact committed file still requires source-of-origin comparison, hash record and licensing evidence. | Record its exact source and confirm licence/copyright; model card alone is not a hash/provenance record for the particular committed file. |
| Silero `silero_vad.onnx` | **Downloaded at runtime**, not bundled as an asset | Fixed expected size **643,854 bytes** and SHA-256 `9e2449e1087496d8d4caba907f23e0bd3f78d91fa552479bb9c23ac09cbb1fd6`; sourced from `k2-fsa/sherpa-onnx` `asr-models` GitHub release; independently compare exact upstream version/conversion. | Silero upstream is MIT; include copyright and licence notice in distribution/information shown to user. Verify fixed file hash, revision and provenance. |
| sherpa-onnx runtime + native libraries | Flutter/Dart packages plus platform binaries in application | Remain included in binary distribution | sherpa-onnx Apache-2.0; also inventory native ONNX Runtime and included third-party components/notices at the **actual binary** level. |
| Flutter engine, Dart runtime, third-party Flutter packages | Included via Flutter build | Same | BSD-3-Clause and per-component licences; inspect generated notices and platform dependencies. |

**Important:** a model being downloaded by the application rather than shipped in our APK changes which bytes we directly distribute, **not** the need to respect the model publisher's licence, patent conditions, authorship and attribution. Runtime download is not a technique for avoiding licences. For GPL compliance, record precise component boundaries, especially any combined/relinked native code.

Relevant sources:
- ASR model: https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17
- ASR origin: https://huggingface.co/desh2608/icefall-asr-librispeech-pruned-transducer-stateless7-streaming-small
- Silero licence: https://github.com/snakers4/silero-vad/blob/master/LICENSE
- Silero model licence clarification: https://github.com/snakers4/silero-vad/discussions/817
- sherpa-onnx: https://github.com/k2-fsa/sherpa-onnx

The default ASR model source is `https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/resolve/d42f2d9f7ca24806fb667456a18a9f1b60f70d16/`. The default VAD source is `https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad.onnx`. Alternative HTTPS sources are user-configurable, but expected ONNX checksums remain fixed in code. The successful on-device fresh-install test of #23 verifies actual download and recognition, **not** upstream authorship or permission.

## Dart/Flutter dependency inventory

The locked dependency graph contains **101 packages including SDK, direct, development and transitive packages**, at the date audited. Direct, runtime hosted dependencies:

| Package | Locked version | Published licence (preliminary) |
| --- | --- | --- |
| crypto | 3.0.7 | BSD-3-Clause |
| diacritic | 0.1.6 | BSD-3-Clause |
| file_selector | 1.1.0 | BSD-3-Clause |
| http | 1.6.0 | BSD-3-Clause |
| intl | 0.20.3 | BSD-3-Clause |
| logging | 1.3.0 | BSD-3-Clause |
| path | 1.9.1 | BSD-3-Clause |
| path_provider | 2.1.6 | BSD-3-Clause |
| record | 7.1.2 | BSD-3-Clause |
| shared_preferences | 2.5.6 | BSD-3-Clause |
| sherpa_onnx | 1.13.8 | Apache-2.0 |
| wakelock_plus | 1.8.1 | BSD-3-Clause |

`flutter` and `flutter_localizations` are Flutter SDK dependencies (BSD-3-Clause framework); `flutter_test` and `flutter_lints` are development dependencies. Confirm license texts in **the exact locked archives** rather than treating published metadata as a final audit. The full 101-package *transitive* list has been enumerated, but **its per-archive licence text has not yet been individually audited**, nor have platform-specific native transitive dependencies.

For each targeted release platform, run `flutter pub get` against the committed lockfile and retain a generated record of Flutter's dependency licences (`NOTICES` / `NOTICES.Z` / `LicenseRegistry`). The built-in Flutter licence page can show collected package licences, but it is **not by itself proof that all Android Gradle/Maven and native sherpa-onnx binary notices are represented**.

Flutter guidance: https://docs.flutter.dev/resources/faq
LicenseRegistry: https://api.flutter.dev/flutter/foundation/LicenseRegistry-class.html

## Native binary / packaging audit — still required

A GitHub repository inspection cannot prove what a specific APK contains. On the maintainer's Mac, now that #23 is implemented and once the release build process is settled:

1. Build an actual **release** APK/AAB on the intended Flutter/Android toolchain (not just a debug build). Record toolchain versions, release ref, hashes and signing identity as appropriate.
2. Inspect its packaged `lib/**` shared libraries, APK assets and manifests; enumerate bundled native frameworks and vendored AAR files.
3. Trace the native sherpa-onnx libraries and ONNX Runtime version/third-party components to their accompanying binary distribution notices; check Apache `NOTICE` files, third-party copyright, static/dynamic linking and source-offer requirements.
4. Inspect the generated Flutter `NOTICES` asset and verify that the user can access appropriate licences (for example via an About/Licences page). Add separately missing native and downloaded-model attributions.
5. Inspect Android Gradle/Maven resolved dependencies and licences, not only `pubspec.lock`.
6. Verify **there are no ONNX model weights inside the released APK** after Issue #23. `bpe.vocab` is currently still intentionally bundled.
7. Preserve a release-specific component list / evidence file, with exact versions and any third-party notices under a stable documentation location.

Do **not** claim a completed native or per-package licence audit until these steps are performed. No observed GPL-incompatible direct dependency is a positive preliminary result, but not final legal clearance.

## Notices and user-facing attribution

Prepare a human-readable third-party-notices list covering:
- Flutter/Dart and the distributed runtime;
- sherpa-onnx, ONNX Runtime and included native third-party libraries;
- Dart and Flutter packages used in production builds;
- the Zipformer speech model (downloaded at first use) and included/downloaded vocabulary;
- Silero VAD (downloaded at first use after #23), with correct MIT copyright;
- any other bundled images, fonts, icons and assets not owned by this project's copyright holder.

Link the notices from README/user guide and ideally provide an in-app **About / Open-source licences** destination. Keep full licence text for components that require it; a bare link alone may not satisfy every notice condition.

## Outstanding release blockers and sign-off record

- [x] Maintainer chose `GPL-3.0-or-later`.
- [x] Root GPLv3 licence text prepared on Issue #14 branch.
- [x] Confirmed ASR downloads and current versus future VAD distribution from source code.
- [x] Preliminary licence compatibility of direct Dart dependencies and principal engine/models.
- [ ] Verify rights to distribute the *exact* bundled `bpe.vocab`, with traceable source and notices.
- [x] Pin runtime Silero expected size and hash in #23.
- [ ] Independently verify the exact pinned Silero binary's upstream origin, conversion/version and rights.
- [ ] Perform per-package licence extraction for locked transitive packages, **and** Gradle/Maven/native package audit.
- [ ] Audit final release binaries, inspect generated notices and supply missing notices.
- [ ] Confirm application's copyright attribution and mark `GPL-3.0-or-later` explicitly in README/relevant source.
- [ ] Review all non-code assets/fonts and documentation/media rights before making repository public.
- [ ] Final maintainer review of this inventory and release-specific licence/compliance artefacts.

This is a technical licence-compliance inventory, not legal advice or an assurance that a final binary is ready to distribute.
