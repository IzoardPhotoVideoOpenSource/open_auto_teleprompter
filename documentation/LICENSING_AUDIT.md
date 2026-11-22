# Release 1.0 licensing and third-party attribution audit

**Status:** In progress — not a release sign-off.  
**Issue:** [#14](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/14)  
**Audit branch:** `issue-14-release-licensing-audit-refresh`  
**Baseline:** current `main` at `a560719ceda2797ac6d74e07e50ea1f14f27f320` (2026-11-22), plus licensing-only commits on this branch.

This document is a technical compliance inventory for Release 1.0. It records the
software, model and asset licences we have found, the evidence still required,
and the notices/distribution work that must be completed before public release.
It is not legal advice.

## 1. Project licence and copyright notice

The maintainer has selected **GNU General Public License version 3 or, at the
recipient's option, any later version** (`GPL-3.0-or-later`) for original Auto
Teleprompter project code.

Public copyright notice:

```text
Copyright (C) 2026 Rhys Lewis
```

The root `LICENSE` contains the unmodified GPL version 3 licence text. The
repository should also identify the project licence with the SPDX expression
`GPL-3.0-or-later` in the README and other appropriate release metadata.

This project notice does **not** replace or absorb third-party copyright,
licence, patent or notice obligations. Dependencies, model weights, generated
model resources and external contributions retain their own rights and notices.

Permissive licences currently identified in the dependency set — including
BSD-3-Clause, MIT and Apache-2.0 — are compatible in principle with a
GPL-3.0-or-later application, subject to preserving their own conditions and
notices. Exact packaged artefacts still require verification.

## 2. Current Release 1.0 distribution boundary

The current codebase has three different kinds of third-party material:

1. **Code and native runtime shipped in the Android application**, including
   Flutter/Dart runtime components, Dart/Flutter packages, sherpa-onnx and its
   Android native binaries.
2. **Small speech resources bundled as Flutter assets**:
   - English `bpe.vocab`
   - French `bpe.vocab`
3. **Model weights/resources downloaded by the application at runtime**:
   - English streaming Zipformer ONNX files and `tokens.txt`
   - French streaming Zipformer ONNX files and `tokens.txt`
   - Silero VAD `silero_vad.onnx`

Runtime download changes which bytes are inside the APK; it does not remove
licence, attribution or provenance obligations for the resources the
application is designed to obtain.

## 3. Principal third-party components

| Component | Current version / identity | Delivery | Licence evidence found | Remaining verification |
| --- | --- | --- | --- | --- |
| Flutter / Dart runtime | Exact release toolchain not yet recorded for the final build | Shipped in app | Flutter/Dart are predominantly BSD-3-Clause; generated Flutter licences expected | Record exact Flutter/Dart versions used for the release; inspect generated licence asset and shipped engine/runtime components |
| `sherpa_onnx` | **2.0.2** | Dart package + native platform packages | pub.dev reports Apache-2.0; sherpa-onnx repository and Android POM declare Apache-2.0 | Inspect exact 2.0.2 package archives, ABI packages and native binaries; capture Apache notices and bundled third-party licences |
| sherpa Android ABI packages | `sherpa_onnx_android_arm64`, `_armeabi`, `_x86`, `_x86_64` **2.0.2** | Shipped for applicable Android ABIs | Published as sherpa-onnx platform packages | Inspect archives and final APK to identify actual `.so` files and their notices |
| ONNX Runtime / native dependencies used by sherpa | Exact packaged version to determine from 2.0.2 binaries | Shipped in native runtime | Expected to have its own third-party notices | Determine exact binary/version and transitive native notices from package/release artefacts, not assumption |
| English ASR model | `sherpa-onnx-streaming-zipformer-en-20M-2023-02-17`, revision `d42f2d9f7ca24806fb667456a18a9f1b60f70d16` | ONNX + `tokens.txt` downloaded; `bpe.vocab` bundled | ONNX model card: Apache-2.0; cited source training model also Apache-2.0 | File-level provenance for bundled `bpe.vocab`; record exact upstream hash/provenance of English `tokens.txt`; preserve model/source attribution |
| French ASR model | `sherpa-onnx-streaming-zipformer-fr-2023-04-14`, revision `3db9565d9633758d6b87b9a7b3dc09ebfb6b2c73` | ONNX + `tokens.txt` downloaded; `bpe.vocab` bundled | ONNX model card: Apache-2.0; cited Common Voice training model also Apache-2.0 | Confirm exact generated `bpe.vocab` from pinned training `bpe.model`; preserve model/source attribution and generation evidence |
| Silero VAD | fixed `silero_vad.onnx`, 643,854 bytes, SHA-256 `9e2449e1087496d8d4caba907f23e0bd3f78d91fa552479bb9c23ac09cbb1fd6` | Downloaded at runtime | Silero project is MIT; upstream maintainer has explicitly stated the ONNX weights are MIT | Map the exact sherpa-hosted binary/hash to the relevant upstream Silero version/conversion and retain copyright/licence notice |

Primary public evidence currently used:

- sherpa-onnx 2.0.2 package: https://pub.dev/packages/sherpa_onnx/versions/2.0.2
- sherpa-onnx repository: https://github.com/k2-fsa/sherpa-onnx
- English ONNX model: https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17
- English source training model: https://huggingface.co/desh2608/icefall-asr-librispeech-pruned-transducer-stateless7-streaming-small
- French ONNX model: https://huggingface.co/shaojieli/sherpa-onnx-streaming-zipformer-fr-2023-04-14
- French source training model: https://huggingface.co/shaojieli/icefall-asr-commonvoice-fr-pruned-transducer-stateless7-streaming-2023-04-02
- Silero project: https://github.com/snakers4/silero-vad
- Silero ONNX-weight licence clarification: https://github.com/snakers4/silero-vad/discussions/817

## 4. Exact speech-model manifest in current code

### English

Pinned source revision:

`https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/resolve/d42f2d9f7ca24806fb667456a18a9f1b60f70d16/`

| File | Expected bytes | Expected SHA-256 in application |
| --- | ---: | --- |
| `encoder-epoch-99-avg-1.int8.onnx` | 42,845,182 | `3810755ce7c3ab26b42a8bcf39d191308fa27fb0f53358823ba46141d03b7eb3` |
| `decoder-epoch-99-avg-1.int8.onnx` | 539,499 | `21e2a2acd961b3ac72f55be2f10f1a285e1b0b0ba010d7c0b6eab141411b163c` |
| `joiner-epoch-99-avg-1.int8.onnx` | 259,572 | `e085d73b593cf9b0707f370dbd656d58327d3fe36d80d849202ef81df02cb01e` |
| `tokens.txt` | 5,048 | no SHA-256 currently stored; exact token ordering is checked against the bundled vocabulary |

Bundled vocabulary:

`assets/speech/en/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/bpe.vocab`

The English model and its cited source model both identify Apache-2.0. The
remaining gap is traceable provenance for this exact bundled vocabulary and an
independent file-level record for the English token resource.

### French

Pinned source revision:

`https://huggingface.co/shaojieli/sherpa-onnx-streaming-zipformer-fr-2023-04-14/resolve/3db9565d9633758d6b87b9a7b3dc09ebfb6b2c73/`

| File | Expected bytes | Expected SHA-256 in application |
| --- | ---: | --- |
| `encoder-epoch-29-avg-9-with-averaged-model.int8.onnx` | 126,655,903 | `47a94a7fdc8dff63d708be4ea0535747640224467f91e238311f1ddbdd09327e` |
| `decoder-epoch-29-avg-9-with-averaged-model.onnx` | 2,092,272 | `3ef2840b684440e26382af87b2174d25732a9f113f1965cd8abba7ffc5d033fb` |
| `joiner-epoch-29-avg-9-with-averaged-model.int8.onnx` | 259,572 | `fc2f3bb851a15a532c6f2422d53eecd1ca949f12b0897e07a852021c30481711` |
| `tokens.txt` | 4,819 | `37fb3f2a7bcb85e5fff3f1f66be04e6fbb05077a22f56d177fe85704e945fb31` |

Bundled vocabulary:

`assets/speech/fr/sherpa-onnx-streaming-zipformer-fr-2023-04-14/bpe.vocab`

The repository records the French vocabulary preparation inputs:

- training `bpe.model`: 244,624 bytes; SHA-256
  `787932caf5c0adf93e850c18742279142ab33cdff5a6bd1234ad3aca2fc0b998`
- generated `bpe.vocab`: 500 pieces; SHA-256
  `e36bf47b0f5856f75c09073d42b06584c34ab6da32c1df3191f8def158a1bedc`

The preparation script follows sherpa-onnx's documented SentencePiece
`bpe.model` to `bpe.vocab` procedure and checks token-ID compatibility.
For the licensing audit we still need to independently confirm that the pinned
training `bpe.model` belongs to the Apache-2.0 French training-model release
and retain that evidence with the release record.

## 5. Dart / Flutter package inventory

The current `pubspec.lock` contains **101 packages** including SDK,
development and transitive packages.

Direct runtime dependencies currently resolve as follows:

| Package | Locked version |
| --- | --- |
| `crypto` | 3.0.7 |
| `diacritic` | 0.1.6 |
| `file_selector` | 1.1.0 |
| `http` | 1.6.0 |
| `intl` | 0.20.3 |
| `logging` | 1.3.0 |
| `path` | 1.9.1 |
| `path_provider` | 2.1.6 |
| `record` | 7.1.2 |
| `shared_preferences` | 2.5.6 |
| `sherpa_onnx` | **2.0.2** |
| `wakelock_plus` | 1.8.1 |

`flutter` and `flutter_localizations` are SDK dependencies.

The previous Issue #14 work preliminarily identified BSD-3-Clause for the
non-sherpa direct hosted packages and Apache-2.0 for sherpa-onnx. That is useful
screening, but the refreshed audit must verify the **exact locked package
archives and licence files**, including platform implementations and transitive
packages. Published metadata alone is not the final evidence record.

Android-relevant package implementations visible in the lockfile include:

- `file_selector_android 0.5.2+11`
- `path_provider_android 2.3.1`
- `record_android 2.2.0`
- `shared_preferences_android 2.5.0`
- the four sherpa-onnx 2.0.2 Android ABI packages listed above

## 6. Actual Android release dependency audit

Repository metadata does not prove the contents of the final APK/AAB. The
release audit must inspect a reproducible **release** build produced from the
candidate Release 1.0 commit.

Required evidence:

1. Record the exact Flutter, Dart, Java, Android Gradle Plugin, Gradle, Android
   SDK/NDK and build-host versions.
2. Resolve and save the Android `releaseRuntimeClasspath` dependency report.
3. Build the actual release APK/AAB and record its SHA-256.
4. Enumerate every packaged native library (`lib/<abi>/*.so`), AAR-derived
   asset and relevant manifest/resource.
5. Identify the sherpa-onnx 2.0.2 native libraries actually selected for the
   supported ABI(s), and determine the exact ONNX Runtime/native third-party
   components they contain or link.
6. Extract/inspect Flutter's generated licence/notices asset from the release
   package and reconcile it against the locked Dart/Flutter packages.
7. Reconcile Gradle/Maven dependencies and native libraries against their
   licence/NOTICE files. Add anything not covered by Flutter's generated
   licences to the project's third-party notices.
8. Verify the APK contains the two intended `bpe.vocab` assets but **does not
   contain** English/French ONNX weights, `tokens.txt`, or
   `silero_vad.onnx`.
9. Save a release-specific component inventory and evidence record so that a
   later dependency/model upgrade can be audited as a diff rather than from
   scratch.

This work should be performed against the same commit that will be submitted
for Release 1.0. A debug build is not sufficient evidence.

Detailed, non-formatting Mac commands for collecting the actual Android release dependency graph and APK inventory are in [Android release licence evidence](ANDROID_RELEASE_LICENSE_EVIDENCE.md).

### November 22, 2026: first local evidence and corrected APK

The maintainer supplied the Gradle `releaseRuntimeClasspath` report, APK
file inventory, Flutter/Gradle/Java versions, and release-build log.
The evidence was collected at Git commit
`f28305c0868f9c99f87c7458f83d3cf6d208867f`.
Dependency resolution succeeded with Flutter 3.47.2 / Dart 3.13.2,
Gradle 9.3.1, Kotlin 2.4.0, and Java 18.0.2.1.

**Important correction:** The initial `apk-inventory.txt` listed only the
English `bpe.vocab` and included a bundled
`assets/vad/silero_vad.onnx` (643,854 bytes). That file was evidently
not an inventory of the freshly built candidate at the specified commit,
so it **must not** be treated as release-asset evidence. A subsequent
explicit `flutter build apk --release` succeeded (131.1 MB as displayed
by Flutter) and the maintainer inspected the **rebuilt** APK using
`unzip -Z1 ... | grep -E 'bpe\.vocab|silero_vad\.onnx|tokens\.txt|\.onnx

## 7. Notice and attribution plan

Before release, prepare a stable third-party notice document (proposed path:
`THIRD_PARTY_NOTICES.md`) covering at least:

- Flutter/Dart and relevant runtime components;
- every production Dart/Flutter package whose licence requires preservation;
- sherpa-onnx 2.0.2 and the Android ABI/native packages;
- ONNX Runtime and any native third-party notices shipped with sherpa;
- the English ASR model and cited source model;
- the French ASR model and cited source model;
- both bundled `bpe.vocab` resources and how they were obtained/generated;
- Silero VAD and its MIT notice;
- any additional fonts, icons, images, sample media or other third-party
  resources found in the final repository/build audit.

The final README should show the project copyright and
`GPL-3.0-or-later` licence and link to the third-party notices. The
application should provide a practical user-facing route to open-source
licences/attributions; Flutter's licence registry may be part of that UI, but
supplemental native/model notices must be included when Flutter's generated
licence list does not cover them.

## 8. Remaining Release 1.0 blockers

- [x] Select project licence: `GPL-3.0-or-later`.
- [x] Establish project copyright notice:
      `Copyright (C) 2026 Rhys Lewis`.
- [x] Restore the full GPLv3 text on the refreshed Issue #14 branch.
- [x] Confirm current application uses `sherpa_onnx 2.0.2`.
- [x] Confirm both currently configured ONNX model repositories and their cited
      source training models declare Apache-2.0.
- [x] Record current English and French model revisions/files/hashes from code.
- [ ] Verify exact locked Dart/Flutter package archive licence files for all
      production/transitive packages and save the resulting inventory.
- [ ] Inspect exact sherpa-onnx 2.0.2 Android ABI package contents and notices.
- [ ] Produce and inspect an actual Release 1.0 Android release dependency
      graph and APK/AAB.
- [ ] Identify exact ONNX Runtime/native versions and third-party notices
      present in the release binary.
- [ ] Establish file-level provenance/hash evidence for the bundled English
      `bpe.vocab` and English `tokens.txt`.
- [ ] Independently recheck the French `bpe.vocab` generation input/output
      against the pinned Apache-2.0 source model.
- [ ] Map the exact pinned sherpa-hosted Silero VAD file to upstream Silero and
      retain its MIT copyright/licence evidence.
- [ ] Audit all other bundled assets, fonts, icons and media.
- [ ] Create `THIRD_PARTY_NOTICES.md` and user-facing licence/attribution
      access.
- [ ] Add the project GPL/copyright statement to README/release metadata.
- [ ] Perform final release-candidate reconciliation and maintainer sign-off.

`.
The output listed precisely:

- `assets/flutter_assets/assets/speech/en/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/bpe.vocab`
- `assets/flutter_assets/assets/speech/fr/sherpa-onnx-streaming-zipformer-fr-2023-04-14/bpe.vocab`

Thus the corrected binary has **both** vocabularies and no packaged ONNX
model weights, downloaded `tokens.txt` files or Silero VAD ONNX asset,
according to the maintainer's ZIP filename check.
SHA-256 of the rebuilt `app-release.apk`:

`9273f4d9a43499313ac499af859d833bedc2517f66e47f8d0abd5567529729c8`

The Gradle report includes native sherpa-onnx ABI projects, AndroidX,
Kotlin/coroutines, DataStore, Okio and other resolved components. The
**original native `.so` inventory also requires fresh enumeration** from
the corrected APK before marking native packaging fully reconciled.
The first APK's native filenames are an indication of what to check,
not definitive proof of the rebuilt APK contents.

The rebuilt APK is a **local evidence build**, not a final release-candidate
build: subsequent Issue #14 commits and signing changes will require a final
recheck. Exact licence texts, native binary provenance, generated notices
and required third-party attributions remain unverified.


## 7. Notice and attribution plan

Before release, prepare a stable third-party notice document (proposed path:
`THIRD_PARTY_NOTICES.md`) covering at least:

- Flutter/Dart and relevant runtime components;
- every production Dart/Flutter package whose licence requires preservation;
- sherpa-onnx 2.0.2 and the Android ABI/native packages;
- ONNX Runtime and any native third-party notices shipped with sherpa;
- the English ASR model and cited source model;
- the French ASR model and cited source model;
- both bundled `bpe.vocab` resources and how they were obtained/generated;
- Silero VAD and its MIT notice;
- any additional fonts, icons, images, sample media or other third-party
  resources found in the final repository/build audit.

The final README should show the project copyright and
`GPL-3.0-or-later` licence and link to the third-party notices. The
application should provide a practical user-facing route to open-source
licences/attributions; Flutter's licence registry may be part of that UI, but
supplemental native/model notices must be included when Flutter's generated
licence list does not cover them.

## 8. Remaining Release 1.0 blockers

- [x] Select project licence: `GPL-3.0-or-later`.
- [x] Establish project copyright notice:
      `Copyright (C) 2026 Rhys Lewis`.
- [x] Restore the full GPLv3 text on the refreshed Issue #14 branch.
- [x] Confirm current application uses `sherpa_onnx 2.0.2`.
- [x] Confirm both currently configured ONNX model repositories and their cited
      source training models declare Apache-2.0.
- [x] Record current English and French model revisions/files/hashes from code.
- [ ] Verify exact locked Dart/Flutter package archive licence files for all
      production/transitive packages and save the resulting inventory.
- [ ] Inspect exact sherpa-onnx 2.0.2 Android ABI package contents and notices.
- [ ] Produce and inspect an actual Release 1.0 Android release dependency
      graph and APK/AAB.
- [ ] Identify exact ONNX Runtime/native versions and third-party notices
      present in the release binary.
- [ ] Establish file-level provenance/hash evidence for the bundled English
      `bpe.vocab` and English `tokens.txt`.
- [ ] Independently recheck the French `bpe.vocab` generation input/output
      against the pinned Apache-2.0 source model.
- [ ] Map the exact pinned sherpa-hosted Silero VAD file to upstream Silero and
      retain its MIT copyright/licence evidence.
- [ ] Audit all other bundled assets, fonts, icons and media.
- [ ] Create `THIRD_PARTY_NOTICES.md` and user-facing licence/attribution
      access.
- [ ] Add the project GPL/copyright statement to README/release metadata.
- [ ] Perform final release-candidate reconciliation and maintainer sign-off.

