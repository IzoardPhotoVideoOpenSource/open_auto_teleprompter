# Release 1.0 licensing and third-party attribution audit

**Status:** In progress — not a release sign-off.  
**Issue:** legacy issue 14\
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
notices.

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
licence and attribution obligations for the resources the
application is designed to obtain.

## 3. Principal third-party components

| Component | Current version / identity | Delivery | Licence evidence found | Remaining verification |
| --- | --- | --- | --- | --- |
| Flutter / Dart runtime | Flutter 3.47.2 / Dart 3.13.2 in inspected build | Shipped in app | Flutter/Dart are predominantly BSD-3-Clause; generated Flutter licences expected | Confirm applicable Flutter/Dart licence notices are available to users |
| `sherpa_onnx` | **2.0.2** | Dart package + native platform packages | pub.dev reports Apache-2.0; sherpa-onnx repository and Android POM declare Apache-2.0 | Check whether native dependencies require supplementary notices |
| sherpa Android ABI packages | `sherpa_onnx_android_arm64`, `_armeabi`, `_x86`, `_x86_64` **2.0.2** | Shipped for applicable Android ABIs | Published as sherpa-onnx platform packages | Confirm required notices are supplied for shipped libraries |
| ONNX Runtime / native dependencies used by sherpa | ONNX Runtime used by sherpa-onnx 2.0.2 | Shipped in native runtime | Expected to have its own third-party notices | Confirm licence and notices for ONNX Runtime and relevant native components |
| English ASR model | `sherpa-onnx-streaming-zipformer-en-20M-2023-02-17`, revision `d42f2d9f7ca24806fb667456a18a9f1b60f70d16` | ONNX + `tokens.txt` downloaded; `bpe.vocab` bundled | ONNX model card: Apache-2.0; cited source training model also Apache-2.0 | Confirm licence and attribution for bundled vocabulary and downloaded resources |
| French ASR model | `sherpa-onnx-streaming-zipformer-fr-2023-04-14`, revision `3db9565d9633758d6b87b9a7b3dc09ebfb6b2c73` | ONNX + `tokens.txt` downloaded; `bpe.vocab` bundled | ONNX model card: Apache-2.0; cited Common Voice training model also Apache-2.0 | Confirm source model licence applies to the generated vocabulary; preserve attribution |
| Silero VAD | `silero_vad.onnx` downloaded by app | Downloaded at runtime | Silero project is MIT; upstream maintainer has explicitly stated the ONNX weights are MIT | Preserve the MIT copyright/licence notice for the downloaded model |

Primary public evidence currently used:

- sherpa-onnx 2.0.2 package: https://pub.dev/packages/sherpa_onnx/versions/2.0.2
- sherpa-onnx repository: https://github.com/k2-fsa/sherpa-onnx
- English ONNX model: https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17
- English source training model: https://huggingface.co/desh2608/icefall-asr-librispeech-pruned-transducer-stateless7-streaming-small
- French ONNX model: https://huggingface.co/shaojieli/sherpa-onnx-streaming-zipformer-fr-2023-04-14
- French source training model: https://huggingface.co/shaojieli/icefall-asr-commonvoice-fr-pruned-transducer-stateless7-streaming-2023-04-02
- Silero project: https://github.com/snakers4/silero-vad
- Silero ONNX-weight licence clarification: https://github.com/snakers4/silero-vad/discussions/817

## 4. Speech model and vocabulary licensing

The application downloads its English and French Zipformer model resources
and bundles the corresponding English and French `bpe.vocab` assets.

- **English:** `csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17`.
  Its cited source model is
  `desh2608/icefall-asr-librispeech-pruned-transducer-stateless7-streaming-small`.
  Both model cards identify Apache-2.0.
- **French:** `shaojieli/sherpa-onnx-streaming-zipformer-fr-2023-04-14`.
  Its cited Common Voice training model is
  `shaojieli/icefall-asr-commonvoice-fr-pruned-transducer-stateless7-streaming-2023-04-02`.
  Both model cards identify Apache-2.0.
- **Vocabularies:** The bundled `bpe.vocab` files must retain attribution
  to the relevant English/French source-model creators. The French preparation procedure is explicitly documented and pinned in
  `scripts/prepare_french_speech_vocabulary.py`: its training `bpe.model`
  comes from the Apache-2.0 French source model, and generation is checked
  against the downstream French `tokens.txt`. English origin still needs a
  corresponding documented preparation path.
- **Silero VAD:** The model downloaded by the application is covered by
  Silero's upstream MIT licensing statement; include its copyright and
  licence terms in the supplementary notices.

The model download implementation independently maintains its own
integrity checks. Their implementation values are not part of this
licence-compliance document.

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

The previous legacy issue 14 work identified BSD-3-Clause for the
non-sherpa direct hosted packages and Apache-2.0 for sherpa-onnx. The remaining review should screen production and transitive packages for
licence conflicts and check that applicable licence/notice texts are supplied.

Android-relevant package implementations visible in the lockfile include:

- `file_selector_android 0.5.2+11`
- `path_provider_android 2.3.1`
- `record_android 2.2.0`
- `shared_preferences_android 2.5.0`
- the four sherpa-onnx 2.0.2 Android ABI packages listed above

## 6. Android distribution and generated licence notices

The maintainer inspected a working Android release build and the resolved
Gradle runtime dependencies. The APK contains three supported ABIs
(`arm64-v8a`, `armeabi-v7a`, `x86_64`), including Flutter, sherpa-onnx
and ONNX Runtime native libraries. It bundles both intended `bpe.vocab`
files. The English/French ONNX weights, token files and Silero VAD model
are downloaded separately rather than bundled in the APK.

Flutter also generates `assets/flutter_assets/NOTICES.Z` in the APK.
The extracted notices contain the project GPLv3 text, Apache-2.0
licences for sherpa-onnx and its Android ABI packages, and licences
for many production Dart/Flutter dependencies.

The generated notices do **not** contain a separately named ONNX Runtime
or Silero entry. This is a gap to address through supplementary
attribution, not evidence of a licensing violation. Gradle/Maven and
other native dependencies should likewise be screened for additional
notice obligations. A package listed in Flutter's licence registry
is not necessarily shipped in the Android application.

The distribution inventory and licence notices are sufficient for
the present compliance review; the issue does not require tracing
individual binaries to their upstream build archives.

## 7. Notice and attribution plan

An initial supplementary [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)
now preserves MIT licence texts for ONNX Runtime and Silero VAD, model
attribution/source links, and the independent BSD-style hclust-cpp notice.
This document remains a draft, not final release clearance. Reconcile the
following applicable items before release:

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

The README now shows project copyright and `GPL-3.0-or-later` and links to
third-party notices. **Settings → About** now links to Flutter's built-in
package licence viewer and to the locally bundled `THIRD_PARTY_NOTICES.md`.
The latter displays the complete source text offline. The app's navigation
labels are localised for English and French; statutory licence texts remain
in their original language.

## 8. Release 1.0 licensing checklist

Legacy issue 14 addresses **licence compatibility, redistribution obligations,
and accurate attribution**.

- [x] Select project licence: `GPL-3.0-or-later`.
- [x] Establish project copyright: `Copyright (C) 2026 Rhys Lewis`.
- [x] Restore the project GPLv3 licence text.
- [x] Review upstream licences for Flutter/Dart, sherpa-onnx, ONNX Runtime,
      English/French ASR models and Silero VAD: no incompatibility identified.
- [x] Review an Android release APK and Flutter-generated licence notices.
- [x] Review the actual Android runtime dependency graph for unexpected
      non-standard dependencies; standard Flutter/Kotlin/AndroidX dependencies
      rely on established licensing/notice mechanisms, rather than a bespoke
      platform-wide audit.
- [x] Check the specialist native components used by sherpa-onnx for
      copyright/NOTICE obligations; supplementary notices retained.
- [x] Confirm model and vocabulary source licensing and attribution:
      English/French ONNX and training models declare Apache-2.0; the French
      vocabulary is generated by a pinned preparation script; the English
      vocabulary was exported from its Apache-2.0 training tokenizer during
      contextual-hotwords development (see sections 12–13).
- [x] Create the initial supplementary `THIRD_PARTY_NOTICES.md` covering
      ONNX Runtime, Silero VAD, speech-model credits and hclust-cpp.
- [x] Include a full ONNX Runtime third-party notices inventory offline,
      conservatively rather than excluding unverified platform-specific entries.
      The source is a public matching-version distributor copy; direct
      comparison with the upstream Microsoft v1.28.2 tag was unavailable.
- [x] Add GPL/copyright and notice links to README, plus a practical
      Settings → About route to Flutter licences and supplementary notices.
- [x] Validate the new About navigation and offline notices on a device.
- [ ] Review the resulting notices and resolve any concrete outstanding
      licensing concerns before public release.

## 9. Practical notice work (2026-11-22)

- Upstream ONNX Runtime repository declares MIT, Copyright (c) Microsoft
  Corporation. Its own `ThirdPartyNotices.txt` needs review for relevant
  incorporated runtime components.
- The Silero VAD repository declares MIT, Copyright (c) 2020-present
  Silero Team. The project has explicitly clarified the ONNX weights'
  licensing; add the permission notice for the app-downloaded model.
- sherpa-onnx source build uses `hclust-cpp`, whose BSD-style licence
  attributes © 2011 Daniel Müllner and © 2018 Christoph Dalitz. Preserve
  the notice where applicable; no need for byte-level binary verification.
- Existing Flutter `NOTICES.Z` covers many Dart/Flutter and sherpa package
  licence texts. Do not duplicate the entire Flutter registry in
  `THIRD_PARTY_NOTICES.md`.
- The README now includes project GPL-3.0-or-later, copyright and a link to
  the supplementary notices. In-app access and outstanding licence checks
  remain open.

Sources: https://github.com/microsoft/onnxruntime/blob/main/LICENSE,
https://github.com/microsoft/onnxruntime/blob/main/ThirdPartyNotices.txt,
https://github.com/snakers4/silero-vad/blob/master/LICENSE,
https://github.com/csukuangfj/hclust-cpp/blob/master/LICENSE.

## 10. In-app licence access (2026-11-22)

- `lib/settings/about_teleprompter_screen.dart` displays project copyright,
  GPL-3.0-or-later, Flutter's `LicensePage`, and a separate page for the
  bundled supplementary notice file.
- `THIRD_PARTY_NOTICES.md` is declared in `pubspec.yaml` as a Flutter
  asset and read via `rootBundle`. It is maintained once at repository root
  and shown unmodified in app; no network access or extra dependency.
- English and French About navigation labels are added to the ARB files and
  generated localisation classes.
- `test/settings/about_teleprompter_screen_test.dart` covers navigation,
  built-in licence viewer, bundled notice availability, and French labels.
- Local `flutter analyze`, `flutter test` and Android device verification
  are pending maintainer execution. Do not mark legacy issue 14 closed until the
  outstanding dependency/notices review is also complete.

## 11. Final release dependency and asset scope review (2026-11-22)

The current branch's `pubspec.lock` contains **101 resolved entries**:
**14 direct main** (including Flutter and flutter_localizations SDK entries),
**3 direct dev**, and **84 transitive**. These are lockfile classifications,
**not** a count of components shipped in the Android APK. In particular, the
lockfile includes implementations for iOS, Linux, macOS, Windows, web and
Flutter testing. Licence screening of the Android production set must not
silently treat all 101 entries as Android runtime dependencies.

The app's `android/app/build.gradle.kts` declares the standard Flutter and
Android application plugins, but no additional application-level Maven
libraries. This does not exclude native and transitive dependencies resolved
by plugins. The resolved Android runtime dependency report already examined
in this audit remains the proper inventory to reconcile against notices.

The `pubspec.yaml` Flutter asset list contains exactly three paths:

- The project's `THIRD_PARTY_NOTICES.md` document;
- English `bpe.vocab`;
- French `bpe.vocab`.

The Android source resource tree additionally contains standard launcher
icon PNGs, launch-background XML and styles. No project-defined font family,
custom media or additional Flutter asset directories are declared in
`pubspec.yaml`. The launcher icons' source has since been confirmed by exact comparison
with the official Flutter starter template (see section 12).

### Speech vocabulary origin evidence

The French ONNX model repository declares Apache-2.0 and explicitly credits
the French icefall source model. Its published export script points at
`icefall-asr-commonvoice-fr-pruned-transducer-stateless7-streaming-2023-04-02/data/lang_bpe_500/bpe.model`.
This establishes the source-model relationship, **not yet** the precise
transformation used to create the app-bundled `bpe.vocab`.
The file-generation procedure and any necessary creator attribution remain
an open check for both languages. Relevant sources:

- https://huggingface.co/shaojieli/sherpa-onnx-streaming-zipformer-fr-2023-04-14
- https://huggingface.co/shaojieli/sherpa-onnx-streaming-zipformer-fr-2023-04-14/blob/main/export-onnx-stateless7-streaming.sh
- https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17

### Remaining verification before checkboxes can be closed

1. Classify production Android dependencies in the Gradle resolved runtime
   inventory and check their licence metadata and any special conditions.
2. Reconcile relevant notices in ONNX Runtime's upstream
   `ThirdPartyNotices.txt` and sherpa-onnx native dependencies, rather than
   blindly reproducing the full notices of unrelated build targets.
3. Confirm the source and generation route of both bundled vocabularies;
   keep the English and French model credit and Apache-2.0 attribution.
4. Confirm ownership or permitted use of launcher icons and check the
   non-applicable status of any other resources before sign-off. **Resolved:**
   the five launcher PNGs match official Flutter project-template assets.
5. Regenerate/review the Flutter notices in the final build; reflect the
   completed evidence in `THIRD_PARTY_NOTICES.md` and legacy issue 14.

The maintainer has now confirmed 156 passing Flutter tests and successful
manual Android navigation of Settings → About, package licences and offline
supplementary notices on Oppo CPH2791. The older pending-device-validation
checkbox in section 8 is therefore satisfied; see legacy issue 14 for evidence.

## 12. Upstream native notices and model evidence review (2026-11-22)

Inspected the native dependency declarations in the **v2.0.2 tag** of
sherpa-onnx, rather than relying on the repository's moving `master` branch:

- `CMakeLists.txt` references `kaldi-native-fbank`, `kaldi-native-io`,
  `kissfft`, `utf8proc`, `onnxruntime`, `simple-sentencepiece`, JSON,
  OpenFST and Kaldi-related components. It includes `hclust-cpp` under
  the **speaker diarisation** feature condition; this is a possible rather
  than established Android application runtime requirement.
- The v2.0.2 `cmake/utf8proc.cmake` names **utf8proc v2.12.0**;
  [its upstream licence](https://github.com/JuliaStrings/utf8proc/blob/v2.12.0/LICENSE.md)
  contains MIT notices for current/original contributors **and a separate
  Unicode data permission notice**. All three are now preserved verbatim
  in supplementary acknowledgements.
- The v2.0.2 `cmake/json.cmake` names **nlohmann/json 3.12.0**;
  its MIT copyright and permission text is preserved in the acknowledgements.
- KISS FFT is BSD-3-Clause, with copyright (c) 2003-2010 Mark Borgerding;
  its BSD conditions and disclaimer are preserved in acknowledgements.
- `kaldi-native-fbank`, `kaldi-native-io` and
  `simple-sentencepiece` identify Apache-2.0 upstream. The upstream
  component names are now recorded in acknowledgements, alongside the
  existing sherpa-onnx Apache-2.0 entry in Flutter's generated registry.
- `hclust-cpp` remains conservatively noticed despite speaker-diarisation
  conditional use; no binary-origin forensics are required to retain this
  licence text.

**French vocabulary is sufficiently traced for licensing purposes:**
`scripts/prepare_french_speech_vocabulary.py` downloads the French
training model's `data/lang_bpe_500/bpe.model` and the Apache-2.0 French
ONNX `tokens.txt`, validates the expected contents, generates tab-separated
SentencePiece piece/score entries, checks them against the ONNX token IDs,
and writes the committed `bpe.vocab`. This establishes the upstream Apache
source and a reproducible transformation. The earlier generic claim that
French vocabulary generation was unknown is superseded by this finding.
The English ONNX export script cites the Apache-2.0 source training model;
see section 13 for the recovered development history of its exported
vocabulary, which resolves the licence-origin concern.

**Native and Android package review remains incomplete:** ONNX Runtime's
upstream `ThirdPartyNotices.txt` spans provider-specific and platform-specific
components. Its current `main` edition cannot safely be taken as the
licence inventory for the exact sherpa/ONNX Android CPU runtime version.
A link alone does not necessarily satisfy preservation of component-specific
copyright and licence text. We must reconcile applicable notices against
an appropriately versioned upstream file and the resolved Android runtime
set, without investigating provenance of individual binaries.

The five Android launcher PNGs were inspected using base64 GitHub file reads
and **all five exactly match** the corresponding Flutter Android app-template
images at `flutter/flutter:stable/packages/flutter_tools/templates/app/android.tmpl/app/src/main/res/mipmap-*/ic_launcher.png`.
The app therefore ships standard Flutter template artwork, rather than an
unidentified original image. Flutter's existing notice mechanism covers
Flutter's licence. No separately declared Flutter fonts or illustrations
were found.

### Historical remaining release blockers for legacy issue 14

1. (Resolved for licensing: English vocabulary derived from the source-model
   Apache-2.0 tokenizer; optional future improvement is to pin the export
   script as for French.)
2. Reconcile the Android release Gradle runtime dependency report and the
   version-appropriate ONNX Runtime/sherpa native third-party notices;
   add any missing applicable licence text/attribution.
3. (Resolved: all five launcher icons are identical to the official Flutter
   template assets.)
4. Review final notice completeness, local formatting/generation changes,
   and obtain the maintainer's release sign-off.

This review has not identified a GPL-3.0-or-later licence incompatibility.
It has **not** certified unresolved items as compliant.

## 13. Version-specific ONNX Runtime and English tokenizer follow-up

The sherpa-onnx **v2.0.2** CMake declarations for Android ARM64,
ARMv7 and x86_64 select a prebuilt ONNX Runtime Android **1.28.2** package
published by `csukuangfj/onnxruntime-libs`:
https://github.com/csukuangfj/onnxruntime-libs/releases/tag/v1.28.2 .
This provides a precise upstream native runtime *version target* for notices,
without tracing individual binaries. Its upstream MIT licence is already
reproduced in our acknowledgements. The relevant ONNX Runtime third-party
notices, ideally those distributed with the matching 1.28.2 build, still
require a release-specific reconciliation: a moving `main` notices link is
not enough to demonstrate all applicable text is preserved.

The English `bpe.vocab` was introduced in commit `95b362b` together with
contextual hotword support. The original development preparation used
sherpa-onnx's `export_bpe_vocab.py` to export the matching SentencePiece
`bpe.model` from the original English icefall source model, because the
ONNX distribution does not include a `bpe.vocab`. The upstream English
ONNX export script explicitly names that Apache-2.0 training source:
https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/blob/main/export-onnx-en-20M.sh .
This supplies a reasonable **licensing and creator attribution basis** for
the derived English vocabulary. Unlike the French procedure, a pinned
English preparation script is **not present** in the current repository;
adding one would improve reproducibility but is not the same as an
unresolved licence permission.

All identified speech model cards and training sources declare Apache-2.0,
with Silero VAD's separate MIT permission. Accordingly the known
English/French model and vocabulary *licence compatibility* check is
satisfied, with creator credits preserved in `THIRD_PARTY_NOTICES.md`.
No binary provenance investigation is required.

## 14. Closing the resource audit and isolating outstanding native checks

All five Android launcher icon PNGs exactly match the Flutter template,
including mdpi, hdpi, xhdpi, xxhdpi and xxxhdpi variants. The only extra
application-declared Flutter assets are the notices and the English/French
`bpe.vocab` files. These vocabularies trace to permissively licensed
training tokenizers (see sections 12–13). The **non-code resources review is
complete**, with no incompatible or restrictive licence found.

The remaining compliance evidence is narrowly scoped to **Android runtime
libraries and their notices**, especially the version-specific ONNX Runtime
Android 1.28.2 distribution and the exact Gradle releaseRuntimeClasspath.
The prior runtime-classpath check established the presence of AndroidX,
Kotlin coroutines, Okio and other plugin dependencies, but the exact
resolved dependency names/versions were not retained in this audit file.
Without that inventory, final component-by-component licence/notice sign-off
would be an unsupported assertion.

The v2.0.2 sherpa Android native declarations identify the vendor package
`csukuangfj/onnxruntime-libs` release `v1.28.2`, including
`onnxruntime-android-1.28.2.zip`. That release is independently listed in
GitHub. The current Microsoft ONNX Runtime `main` notice inventory is
broader than the Android CPU runtime and cannot be substituted uncritically.

Next evidence needed: a saved text report of the actual Android Gradle
`releaseRuntimeClasspath`, and a corresponding licence/notice inventory for
ONNX Runtime 1.28.2 as packaged by the native vendor or a matching source
release. This is documentation/third-party-notice verification, not a
forensic exercise about individual binary files.

## 15. Focused specialist-component sign-off review (2026-11-23)

Following maintainer clarification, legacy issue 14's remaining deep review focuses
on **sherpa-onnx, ONNX Runtime and speech-model resources**, not a new
platform-wide audit of Android, Kotlin, AndroidX or Flutter. Standard platform
and framework components are handled through their established licence and
notice mechanisms, and are investigated further only if a concrete exception
appears.

- **sherpa-onnx 2.0.2:** Its Apache-2.0 licence and Android ABI package
  entries are present in the inspected Flutter `NOTICES.Z`; the native
  dependencies already identified in the v2.0.2 build declarations have
  received supplementary notices or explicit attribution in
  `THIRD_PARTY_NOTICES.md`.
- **English/French Zipformer models and vocabularies:** Apache-2.0 upstream
  model/source attribution documented; French generation script pinned;
  English vocabulary training-model derivation documented. No licence
  incompatibility identified.
- **Silero VAD:** MIT model-weight permission and complete MIT notice
  preserved offline.
- **ONNX Runtime Android 1.28.2:** Core MIT licence preserved offline, but
  the Android vendor archive's own licence/ThirdPartyNotices files have not
  been established. The sherpa-onnx v2.0.2 CMake file chooses the
  `csukuangfj/onnxruntime-libs` 1.28.2 Android distribution. A third-party
  developer independently raised the same missing-versioned-notices question
  to sherpa-onnx upstream on 2026-11-20 (issue
  https://github.com/k2-fsa/sherpa-onnx/issues/4262, for the related iOS
  binary). The maintainer's response reiterates that upstream licences
  apply; it does **not** identify the precise set of notices for the Android
  runtime. Do not treat the upstream issue's closed status as definitive
  redistribution clearance.

**Remaining specialist action:** Obtain/identify a suitable upstream ONNX
Runtime 1.28.2 third-party notice inventory, determine what is relevant to
the packaged Android CPU runtime at a reasonable project level, and preserve
applicable copyright and licence notices offline. This is not an investigation
into each native object file. If no trustworthy matching notice inventory can
be obtained, record the limitation explicitly and seek an authoritative
version-specific notice set before public binary distribution. Other
specialist-component licences are checked and no conflict has been found.

## 16. Complete specialist notice inclusion (2026-11-23)

**Decision:** Preserve the comprehensive ONNX Runtime third-party notices
rather than trying to strip it to a guessed Android CPU-only subset.
The Microsoft project's upstream notice list includes third-party code and
optional/platform-dependent entries. The project already bundles Microsoft's
MIT copyright and permission text for ONNX Runtime itself.

For version-appropriate reference, found a public copy of ONNX Runtime's
`ThirdPartyNotices.txt` distributed by
[stevyhacker/LokalBot](https://github.com/stevyhacker/LokalBot/blob/master/LICENSES/onnxruntime-ThirdPartyNotices.txt),
whose own notice inventory expressly identifies **ONNX Runtime 1.28.2**.
Copied that notice text verbatim into
`third_party/onnxruntime/ThirdPartyNotices.txt` (325,017 UTF-8
characters). The original and local Git blob IDs are identical:
`fbd9f9a95f6013d8ecaef81e02b0033e5882a675`.
This confirms the *mirror-to-our-repository* identity. Microsoft's exact
upstream tag file could not be fetched through the available sources, so we
**cannot claim** that it is byte-for-byte identical to Microsoft's v1.28.2
release-tag file. Unlike a manually curated subset, retaining the full mirror
is conservative with respect to the notices it contains; it does not prove
that every possible custom-vendor notice is covered.

Implementation:

- The comprehensive notice is committed in its original plain-text form,
  without truncation, paraphrase or translation.
- `pubspec.yaml` bundles it as a Flutter asset, accessible offline.
- The supplementary acknowledgements screen offers an additional ONNX
  Runtime notice entry. To avoid rendering 6,000+ lines in one text widget,
  the view constructs modest sections lazily.
- A widget test checks the asset is reachable through the About flow.
- `THIRD_PARTY_NOTICES.md` documents the source, mirror identity, upstream
  licensing and that other-platform entries do not imply Android inclusion.

**Current outcome:** The compatibility audit has identified no conflicting
licence for sherpa-onnx 2.0.2 (Apache-2.0), ONNX Runtime (MIT), English/French
speech models/vocabularies (Apache-2.0) or Silero VAD (MIT). Required known
specialist copyright notices are present, and a conservative comprehensive
ONNX Runtime notice is now shipped offline. The independently unverifiable
Microsoft release-tag file identity is documented explicitly, not silently
converted into a claim of upstream certification.

**Remaining acceptance work:** The maintainer must pull these commits, run
`flutter analyze` and `flutter test`, and test the new ONNX Runtime notice
navigation/offline display once on Android. If those pass and the maintainer
accepts the documented third-party notice provenance limitation, legacy issue 14
can be signed off from a practical licensing-review standpoint. A direct
version-tag hash comparison remains a desirable but currently unavailable
extra check, rather than reason to audit unrelated standard frameworks.

## 17. Flutter stable and sherpa-onnx 2.0.3 upgrade review (legacy issue 37, 2026-11-23)

This is a **dated addendum**, not a retroactive alteration of the legacy issue 14
audit above. Sections 3–16 record the older 2.0.2 baseline and evidence.

- The app was upgraded to Flutter **3.50.1** / Dart **3.14.0**,
  sherpa-onnx **2.0.3**, including its Android platform ABI packages at
  **2.0.3**, and record **7.2.0** / record_darwin **2.0.0**. These are
  confirmed by the committed `pubspec.lock`. Android tooling uses AGP
  **9.3.1**, Gradle **9.5.0** and Kotlin Gradle plugin **2.4.20**.
- The third-party acknowledgements now reference sherpa-onnx **2.0.3** and
  explicitly identify the locked record packages. The same Apache-2.0
  sherpa-onnx, MIT ONNX Runtime and Silero, and Apache-2.0 speech-model
  licences remain the basis of the known specialist attribution inventory;
  **this is not a claim that the precise native dependency set is identical
  between 2.0.2 and 2.0.3**.
- Upstream sherpa-onnx Android build scripts currently default to ONNX
  Runtime **1.28.2**, consistent with the earlier audit, but this alone does
  not prove which native runtime was packaged in the exact 2.0.3 Flutter ABI
  artefacts. Before publicly distributing a binary, reconcile that actual
  runtime and any vendor-specific obligations against version-appropriate
  notices. Retain the limitation stated in section 16: the bundled
  comprehensive notice was copied from a publicly available mirror identifying
  1.28.2, and was **not** independently verified byte-for-byte against
  Microsoft's exact release-tag notices.
- Validation evidence: Flutter analyze had **17 informational** Material/
  Cupertino import deprecations (tracked separately in Release-1 blocker
  **legacy issue 38**); **156 tests passed**; Android debug and release APK builds
  succeeded; the maintainer's comprehensive Oppo internal-mic session reported
  stable reading position through fast/slow speech and difficult technical
  vocabulary. The release APK was **133.5 MB** and the maintainer confirmed
  that licence information remained accessible in Airplane Mode. This confirms
  access, not yet a component-by-component release-registry comparison.
- Still unverified under legacy issue 37: release `NOTICES.Z` change inventory,
  exact Android `releaseRuntimeClasspath` and native runtime distribution
  metadata for the upgraded packages, iOS build/device validation, French
  device test, USB/Bluetooth mic behaviour and final production signing.
  An unresolved missing required specialist notice or licence conflict blocks
  public binary distribution; incomplete platform/device coverage must be
  identified and addressed before the relevant platform's release.

**Permanent procedure:** Follow
[RELEASE_LICENSING_CHECKLIST.md](RELEASE_LICENSING_CHECKLIST.md) for every
source and binary release, attach the verification evidence to the release
issue and obtain explicit maintainer sign-off. Historical audit results alone
do not approve a new package or release artefact.

## 18. Android obsolete-API diagnostic and compatibility decision (2026-11-23)

The maintainer ran the release-runtime dependency task with
`-Pandroid.debug.obsoleteApi=true` under AGP 9.3.1 and Gradle 9.5.0.
The task **passed**, and the additional trace identified the legacy
`kotlin-android` / `org.jetbrains.kotlin.android` Gradle plugin as the caller
of `applicationVariants`, `testVariants`, `unitTestVariants`, and
`libraryVariants` (the last is traced through Kotlin's
`KotlinAndroidSourceSets.applyKotlinAndroidSourceSetLayout`).

The checked-in `android/app/build.gradle.kts` does **not** apply the Kotlin
Android plugin directly. The project-level
`android/settings.gradle.kts` declares the plugin with `apply false`, while
third-party Flutter Android subprojects including `file_selector_android`,
`record_android`, `shared_preferences_android`, `jni`, `jni_flutter`,
`package_info_plus`, the sherpa-onnx Android ABI packages and
`wakelock_plus` still report its use.

**Decision for legacy issue 37:** Preserve the existing
`android.builtInKotlin=false` and `android.newDsl=false` compatibility flags
in `android/gradle.properties`. Flutter's official built-in Kotlin migration
instructions describe these as transitional settings for AGP 9; the project
currently has a successful release build and working Android on-device tests.
Do not suppress the warnings or modify dependency plugin Gradle build scripts
inside the pub cache simply to silence them. Before migrating, verify the
latest published plugin packages and Flutter tooling support the new Kotlin
and Android DSL mechanisms together. AGP 10 removes the legacy options; that
future migration remains tracked and should be re-evaluated at the next
Flutter/plugin/toolchain upgrade.

Official references:

- https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin
- https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers
- https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-plugin-authors
- https://developer.android.com/build/migrate-to-built-in-kotlin

This build-tool compatibility finding does **not** change the specialist
third-party licence conclusions in section 17. The separate issue of identifying
the exact shipped native ONNX Runtime binary and its complete vendor notices
remains open.

## 19. Review-policy correction: consistent reliance on upstream licences (2026-11-23)

The earlier legacy issue 14 analysis applied a proportionate approach to ordinary
Dart, Flutter, Kotlin, AndroidX and plugin dependencies: review the published
licence, compatibility and required notices, relying on the upstream
maintainers' declarations and existing notice mechanisms. By contrast, the
investigation into sherpa-onnx/ONNX Runtime continued into binary-specific
provenance and byte-for-byte upstream third-party notice verification. The
new routine-release checklist initially carried that higher standard forward
as though it were necessary for every release.

**Maintainer decision:** Apply **one consistent standard** to all upstream
dependencies, including sherpa-onnx and its native inference components.
Rely on the distributor's published licence metadata, licence texts and
third-party notices as normal evidence; assess GPL-3.0-or-later compatibility
and preserve applicable credits/notices. Review downloaded models as separate
licensed resources. Investigate deeper **only** if a concrete exception
emerges: conflicting/missing licence declarations, non-standard restrictions,
a known notice omission, a licensing dispute, or independently modified or
repackaged third-party code.

The comprehensive ONNX Runtime notices already included in the app remain
available offline. Their mirror provenance and scope are stated honestly,
but their lack of independently verified byte-for-byte identity with
Microsoft's exact version tag is **not itself a release blocker**.
Nor is independent reverse identification of the exact native runtime
embedded in sherpa-onnx 2.0.3 a routine acceptance criterion.

This corrects the prospective acceptance policy in sections 13–18;
those sections remain as a dated historical record of what was investigated
and any stated limitations, **not a mandate to repeat a binary provenance
audit**. A published top-level licence does not erase distinct third-party
terms, and this decision does not excuse missing required notices or
otherwise prevent escalation when evidence of a real discrepancy arises.

The operative procedure is
[RELEASE_LICENSING_CHECKLIST.md](RELEASE_LICENSING_CHECKLIST.md).

## 20. Final recurring-process simplification (2026-11-23)

A further review of the permanent checklist found residual steps from the
original deep audit. The checklist was simplified to a **change-based licensing
review**: record the candidate, compare against the prior release, check the
published licence/notice terms of changed components, preserve required
attribution, confirm GPL source/binary distribution obligations and sign off.

Items **removed as routine licence gates**: `flutter pub outdated`, complete
Gradle and CocoaPods dependency graph collection, model checksum/source
integrity revalidation, full `NOTICES.Z` comparisons, repeated licence viewer
device installations when the build/notices are unchanged, full functional
regression checks, and binary-level ONNX Runtime provenance reconstruction.
Those tasks may still be appropriate for a dependency upgrade, a functional
release test, or investigation of an actual licensing discrepancy; they do not
need to be repeated as a licensing audit for every release.

The operative procedure is now the shorter
[RELEASE_LICENSING_CHECKLIST.md](RELEASE_LICENSING_CHECKLIST.md).

## 21. Release 1.0 pre-production reconciliation (Issue #7, 2026-12-16)

The dependency changes since the legacy issue 37 lockfile baseline (`05ecc5d7`)
were compared against the actual committed lockfiles:

- legacy issue 38 (`639464ce`): added material_ui 1.11.1 and cupertino_ui 1.1.7.
  Their BSD-3-Clause licence declarations were reviewed in legacy issue 38.
- Issue #21 (`1f45058c`): added the development-only icons_launcher 3.1.0
  and its transitive dependencies archive 4.7.1, image 4.13.1, posix 6.5.4
  and universal_io 2.3.1. These are icon generation tooling, not application
  runtime requirements.
- legacy issue 46 (`9bbf604d`): added permission_handler 13.0.2 and its platform
  packages Android 14.1.1, Apple 9.6.5, HTML 0.1.4+1, platform interface
  4.4.1 and Windows 0.2.4. The legacy issue 46 completion record confirms review
  of distributor MIT licence files and generated Flutter notices.

No existing resolved packages were upgraded or removed in these changes.
The lockfile at archived candidate +3 (`a0981a0d`) and the Issue #7
starting revision (`8fbc2b30`) has the same Git blob SHA
`2585888d7477b1ab3566f8c5df064e4634cf9d6a`.
No new dependency was introduced by the Issue #7 application changes.
Carry forward the previously reviewed speech models, native libraries
and notices under the change-based policy in sections 19–20.

The historical Flutter starter launcher icon findings in sections 11–14
have been superseded by the project-specific artwork introduced under
Issue #21 and reused for the compact overlay restore button under Issue
legacy issue 47. See [ICONOGRAPHY.md](ICONOGRAPHY.md) for the approved source artwork,
ChatGPT-generated reference provenance and generation process.
The bundled THIRD_PARTY_NOTICES.md has been corrected on the Issue #7
branch. No new independent restore-button artwork was introduced.

This is a source-level reconciliation, not approval of a final APK.
Confirm the updated offline notices and Material/Cupertino licence entries
in the release-mode validation, and record exact-candidate licensing and
GPL corresponding-source distribution sign-off under Issue #1 before
publication.
