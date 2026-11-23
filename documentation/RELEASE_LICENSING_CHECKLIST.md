# Release licensing checklist

Use this procedure for **every public source or binary release**, and repeat the affected sections whenever Flutter/Dart, direct or transitive packages, native tooling, speech models, vocabularies, VAD assets or distribution packaging change. An earlier audit is evidence, **not automatic approval of a later release**.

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
- [ ] Inspect relevant **Android release runtime dependencies** for the exact build variant, not only debug dependencies. For this project's Kotlin Gradle setup, run from the `android/` directory:

```sh
./gradlew :app:dependencies --configuration releaseRuntimeClasspath > ../BuildLogs/release-android-runtime-dependencies.txt
```

- [ ] For iOS, review `ios/Podfile.lock`, resolved pods/frameworks and bundled native resources when iOS is being distributed; retain dependency metadata and licence/notice evidence.
- [ ] Build the intended release artefacts and inspect actual included resources and native architectures; distinguish compile-time/build-time dependencies from libraries shipped to users.
- [ ] Inspect `pubspec.yaml` Flutter assets, Android/iOS assets, and all runtime model download definitions and checksums. **Downloaded weights/tokenizers have licence obligations even if absent from APK/IPA.**
- [ ] Reconcile each runtime ASR model, tokenizer/vocabulary and Silero VAD against approved source links, model version, licence and creator credit in the model registry, preparation documentation and `THIRD_PARTY_NOTICES.md`. Document any model-source or checksum change separately from a package upgrade.

## 3. Check licence terms and attribution

- [ ] Confirm the application's `GPL-3.0-or-later` licence, copyright statement, source distribution arrangements and any binary-distribution obligations (including access to corresponding source and modification/build instructions) remain suitable. Escalate uncertainty rather than assuming compatibility.
- [ ] Use upstream release/tag `LICENSE`, `NOTICE`, package metadata and model cards for **new or changed dependencies**. Note actual versions and URLs, licence permissions, attribution requirements, copyright and required notice text. Do not substitute a repository's moving `main` branch for version-specific evidence without recording the limitation.
- [ ] In routine cases, Flutter/Dart/AndroidX/Kotlin and standard plugin licences are covered by their package/framework notice mechanisms. Verify those mechanisms still work; do not redo a platform-wide forensic audit without an identified exception.
- [ ] Give special attention to **sherpa-onnx and its ABI/native packages, ONNX Runtime, speech models/vocabularies and Silero VAD**. Preserve any supplementary native third-party licence texts required beyond Flutter's generated registry.
- [ ] Treat native vendor binaries separately from upstream source: identify the shipped ONNX Runtime version and whether the upstream/version-specific `ThirdPartyNotices.txt` and other relevant vendor notices have been reconciled. If the exact notice source cannot be independently verified, record the provenance gap as an explicit release exception; do not claim byte-for-byte upstream verification.
- [ ] Check whether an added licence conflicts with GPL distribution or creates source, advertising, attribution, patent, copyleft, commercial-use or redistribution restrictions. Stop distribution and seek appropriate qualified guidance when genuinely ambiguous; do not silently relabel third-party code.

## 4. Validate generated and bundled notices

- [ ] Verify the release build contains Flutter's generated licence notices (`NOTICES.Z` in `flutter_assets` where applicable), and compare relevant entries/changes with the last release, especially for newly added or upgraded packages.
- [ ] Review `THIRD_PARTY_NOTICES.md` and bundled `third_party/onnxruntime/ThirdPartyNotices.txt` for actual component versions, complete required texts, creator attribution, correct links and source/provenance. Avoid duplicating irrelevant text without review. If retaining comprehensive notices conservatively, say which version/source they came from and that optional-platform entries do not prove inclusion.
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
- [ ] Record any unresolved licence provenance, build-tool, native ABI, iOS or device-test gaps; assign an issue and decide whether each blocks public distribution. An unresolved licence incompatibility or missing required notice is blocking.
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
- Existing comprehensive ONNX Runtime third-party text is a documented conservative mirror associated with **1.28.2**, **not** an independently verified byte match for Microsoft's release-tag notice set or proof that the upgraded 2.0.3 vendor binary contains exactly the same dependencies. Reconfirm the actual native version/notice obligations before public binary release.
- Not validated by this record: iOS build/device, external USB/Bluetooth microphones, French device recognition, final production signing, complete `NOTICES.Z` diff and release-runtime dependency list. These remain explicit outstanding checks, not implied passes.
