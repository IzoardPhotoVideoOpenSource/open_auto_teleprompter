# Release licensing checklist

Use this procedure for **every public source or binary release**, and repeat the affected sections whenever Flutter/Dart, direct or transitive packages, native tooling, speech models, vocabularies, VAD assets or distribution packaging change. An earlier audit is evidence, **not automatic approval of a later release**.

## Proportionate review policy

**Default: rely on the licence and attribution information published by the
upstream package, framework, native-library or model distributor.** Apply the
same standard to all dependencies, including sherpa-onnx. This is a practical
good-faith compliance process, **not** a warranty that the upstream
distribution is free of defects.

For ordinary releases:

1. Identify what the application distributes and downloads, using the locked
   package versions and platform artefacts as an inventory.
2. Read the upstream package's published licence identifier and any supplied
   `LICENSE`, `NOTICE`, model-card or third-party-attribution information.
   Confirm that the stated terms permit our intended GPL-3.0-or-later
   distribution and that we meet any applicable notice/source obligations.
3. Preserve upstream notices using Flutter's generated licence registry and
   supplementary files where that registry does not cover native libraries or
   model resources. Check that users can access them offline.
4. Record the upstream source/version and any *known* caveat. Recheck changed
   items on later releases; do not repeat an investigation of unchanged
   dependencies merely because another release is being made.

**Escalate only for a concrete trigger:** missing or contradictory licence
information, an incompatible/nonstandard term, an explicit upstream licensing
warning, missing required notices, independent repackaging or modification of
upstream components, or a known discrepancy between the delivered material and
its declared licence. Escalation can mean asking the upstream maintainer for
clarification or obtaining qualified advice. It does **not** automatically
mean reverse-engineering compiled binaries or auditing every transitive
native component. Do not infer that an upstream umbrella licence extinguishes
separately stated third-party obligations.

A package's publication and licence declaration are normally sufficient
evidence of the upstream distribution's licensing basis **absent a concrete
reason to doubt them**. Our own obligations to preserve notices and provide
GPL corresponding source where applicable remain in force.

This is the operational companion to [the Release 1 licensing audit](LICENSING_AUDIT.md) and [third-party notices](../THIRD_PARTY_NOTICES.md). Follow [AGENTS.md](../AGENTS.md) for branch, test and sign-off workflow.

## 1. Establish the release record

- [ ] Create a release issue/checklist record containing: candidate version and Git commit SHA, intended tag, date, reviewer, platforms/ABIs distributed, whether source, APK/AAB, IPA or other binaries are provided, and the location of retained evidence.
- [ ] Record Flutter and Dart versions (`flutter --version`), resolved packages (`pubspec.lock`), Android/iOS build tool versions, and any relevant toolchain exceptions (`flutter doctor -v`).
- [ ] Compare with the **previous released tag**, not just the current working tree: source changes, `pubspec.yaml`, `pubspec.lock`, native build files, model registry/download sources, checked-in vocabularies, and notice files. Document added, removed and version-changed dependencies.
- [ ] Note relevant release blockers and deferred items by issue number; do not silently treat a previous release's evidence as current.

Suggested local evidence commands (save under ignored `BuildLogs/`):

```sh
mkdir -p BuildLogs
git rev-parse HEAD > BuildLogs/release-commit.txt
git status --short > BuildLogs/release-status.txt
flutter --version > BuildLogs/release-flutter-version.txt
flutter doctor -v > BuildLogs/release-flutter-doctor.txt 2>&1
flutter pub deps --style=compact > BuildLogs/release-pub-deps.txt
flutter pub outdated > BuildLogs/release-pub-outdated.txt
git diff --stat <previous-release-tag>...HEAD > BuildLogs/release-change-stat.txt
git diff <previous-release-tag>...HEAD -- pubspec.yaml pubspec.lock android ios assets third_party THIRD_PARTY_NOTICES.md > BuildLogs/release-licensing-changes.diff
```

Replace `<previous-release-tag>` with an actual existing tag; if this is the first release, record that fact and use the designated pre-release baseline instead. `flutter pub outdated` can return non-zero when newer versions exist; inspect the report rather than assuming the command succeeded.

## 2. Inventory what is actually distributed

- [ ] Enumerate **direct and transitive Dart packages** from `pubspec.lock`; identify additions or changed licences and any unusual/nonstandard terms.
- [ ] Review the **Android release runtime dependency inventory** for new or unusual packages and ensure expected notice mechanisms cover the distribution. For this project's Kotlin Gradle setup, run from the `android/` directory:

```sh
./gradlew :app:dependencies --configuration releaseRuntimeClasspath > ../BuildLogs/release-android-runtime-dependencies.txt
```

- [ ] For iOS, review `ios/Podfile.lock`, resolved pods/frameworks and bundled native resources when iOS is being distributed; retain dependency metadata and licence/notice evidence.
- [ ] Build the intended release artefacts and inspect actual included resources and native architectures; distinguish compile-time/build-time dependencies from libraries shipped to users.
- [ ] Inspect `pubspec.yaml` Flutter assets, Android/iOS assets, and all runtime model download definitions and checksums. **Downloaded weights/tokenizers have licence obligations even if absent from APK/IPA.**
- [ ] Reconcile each runtime ASR model, tokenizer/vocabulary and Silero VAD against approved source links, model version, licence and creator credit in the model registry, preparation documentation and `THIRD_PARTY_NOTICES.md`. Document any model-source or checksum change separately from a package upgrade.

## 3. Check licence terms and attribution

- [ ] Confirm the application's `GPL-3.0-or-later` licence, copyright statement, source distribution arrangements and any binary-distribution obligations (including access to corresponding source and modification/build instructions) remain suitable. Escalate uncertainty rather than assuming compatibility.
- [ ] For **new or changed dependencies**, review the upstream package's published licence declaration and provided `LICENSE`, `NOTICE` or model card, as available. Record version/source, compatibility and any stated notice obligations. Version-specific texts are preferred; an upstream stable licence declaration is acceptable unless a particular mismatch is suspected.
- [ ] In routine cases, Flutter/Dart/AndroidX/Kotlin and standard plugin licences are covered by their package/framework notice mechanisms. Verify those mechanisms still work; do not redo a platform-wide forensic audit without an identified exception.
- [ ] Check **sherpa-onnx and its native packages, ONNX Runtime, speech models/vocabularies and Silero VAD** against their distributors' published licences/notices under the **same policy as other dependencies**. Preserve supplementary notices beyond Flutter's registry where upstream information calls for them.
- [ ] For native/vendor binaries, use the licence and third-party notices **published by their distributor**. Do not require binary-level version identification, byte-for-byte upstream notice comparison, or reconstruction of internal native build dependencies without an escalation trigger. When preserving a conservative comprehensive notice file, document its origin and avoid claiming that it is a verified exact-match list.
- [ ] Check whether an added licence conflicts with GPL distribution or creates source, advertising, attribution, patent, copyleft, commercial-use or redistribution restrictions. Stop distribution and seek appropriate qualified guidance when genuinely ambiguous; do not silently relabel third-party code.

## 4. Validate generated and bundled notices

- [ ] Verify the release build contains Flutter's generated licence notices (`NOTICES.Z` in `flutter_assets` where applicable), and compare relevant entries/changes with the last release, especially for newly added or upgraded packages.
- [ ] Review `THIRD_PARTY_NOTICES.md` and bundled `third_party/onnxruntime/ThirdPartyNotices.txt` for the required licence terms, credits, links and recorded source. Preserve supplied upstream attributions; a comprehensive notices file may conservatively include optional-platform entries. Do not make exact binary-to-notice mapping a routine release gate.
- [ ] Confirm the notice files are actually listed as bundled Flutter assets and that the application's About screen can open **Flutter licences**, **supplementary third-party acknowledgements**, and **full ONNX Runtime notices**, not merely display a website link.
- [ ] Install the **release build** on a physical target device. Disconnect the network (e.g. Airplane Mode), open Settings → About, and verify each notice screen is navigable, complete and readable, including long ONNX Runtime text.
- [ ] Record the build command, device/OS and test outcome. The release-build test must not be inferred from a successful debug run.

Useful checks after an Android APK build:

```sh
flutter build apk --release
unzip -l build/app/outputs/flutter-apk/app-release.apk | grep -E 'NOTICES.Z|THIRD_PARTY_NOTICES.md|ThirdPartyNotices.txt|lib/.+\.so'
```

Packaging layouts may change with Flutter versions; investigate an unexpected result rather than treating the example path as immutable.

## 5. Functional validation and sign-off

- [ ] Run `flutter analyze` and `flutter test`; identify accepted, issue-tracked diagnostics separately from failures.
- [ ] Build and test the actual release artefacts for each platform in scope. Exercise model download/install, offline recognition, internal and available external microphone paths, manual repositioning, pauses, fast/slow speech, technical terms and language selection. Record what **was not** tested.
- [ ] Confirm release signing/distribution configuration separately from compilation. A release APK signed with the debug key is **not** a production signing approval.
- [ ] Record any **concrete** licence contradiction, missing required notice, build-tool, iOS or device-test gap; decide and document whether each blocks the relevant release. Do not automatically block distribution because independent confirmation of upstream native binary provenance was not performed.
- [ ] Reviewer/maintainer signs off the exact commit/tag and evidence, then follows the feature-branch fast-forward merge/release workflow. Do **not** modify the checked-in licence statements or notice files after sign-off without rerunning this checklist.

### Release sign-off record (copy into release issue)

```text
Release/version:
Candidate commit and intended tag:
Date / reviewer:
Distribution platforms, ABIs and artefacts:
Previous tag or baseline:
Toolchain/dependency diff evidence:
Android release runtime dependencies:
iOS dependencies (or not tested):
Native/model licence and notice verification:
Flutter NOTICES.Z / supplementary notice checks:
Offline release-build device test:
Functional build/test/device results:
Source and binary distribution obligations:
Open exceptions, owners and blocking decisions:
Maintainer decision: APPROVED / NOT APPROVED
```

## Issue #37 upgrade reference — 2026-11-23

- Flutter **3.50.1**, Dart **3.14.0**; Android AGP **9.3.1**, Gradle **9.5.0**, Kotlin Gradle plugin **2.4.20**.
- Locked `sherpa_onnx` and Android ABI platform packages **2.0.3**, `record` **7.2.0**, `record_darwin` **2.0.0**.
- Maintainer reported 156 passing tests, Android debug/release APK builds and strong Oppo internal-microphone speech-following results. Android release APK size **133.5 MB**; the release build's licence information was accessible in Airplane Mode.
- Flutter analyzer's 17 informational deprecated Material/Cupertino imports are intentionally tracked in Release 1 blocker **#38**.
- Existing comprehensive ONNX Runtime third-party text is a documented conservative mirror associated with **1.28.2**. Its source is identified, but it has not been independently proven identical to Microsoft's release-tag notice set or the 2.0.3 vendor binary's complete dependency inventory. **Such binary-level proof is not required by our proportionate review policy absent a specific discrepancy.** Recheck the distributor's published licensing/notices if the package or published terms change.
- Not validated by this record: iOS build/device, external USB/Bluetooth microphones, French device recognition, final production signing, complete `NOTICES.Z` diff and release-runtime dependency list. These remain explicit outstanding checks, not implied passes.
