# Android Release 1.0 — dependency and packaged-licence evidence

**Issue:** [#14](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/14)  
**Status:** Procedure prepared; evidence not yet collected.  
**Purpose:** Capture what the *actual Android release candidate* includes, rather than infer it from `pubspec.lock` or pub.dev pages.

The maintainer runs these commands on the development Mac after pulling the current
Issue #14 branch. The commands **do not run `dart format`**, change application
source, publish an APK, or alter release signing. The existing Android release
build currently uses debug signing for local validation; it is **not** suitable
for the public release until Issue #15 sets up release signing.

## 1. Record exact source and toolchain versions

From the repository root:

```bash
mkdir -p BuildLogs/issue-14 &&
git rev-parse HEAD > BuildLogs/issue-14/git-head.txt &&
git status --short > BuildLogs/issue-14/git-status.txt &&
flutter --version --machine > BuildLogs/issue-14/flutter-version.json &&
java -version > BuildLogs/issue-14/java-version.txt 2>&1 &&
(cd android && ./gradlew --version) > BuildLogs/issue-14/gradle-version.txt 2>&1
```

Review `git-status.txt` for unexpected local changes before proceeding.
`BuildLogs/` is ignored by Git and should stay untracked.

## 2. Capture Android's resolved release runtime dependencies

```bash
(cd android && ./gradlew :app:dependencies --configuration releaseRuntimeClasspath) > BuildLogs/issue-14/release-runtime-classpath.txt 2>&1
```

The resolved dependency report is necessary for Android Java/Kotlin/AAR/Maven
components. It does **not** list every C/C++ library statically incorporated
inside the sherpa-onnx native shared libraries. Such dependencies still need
separate inspection against the native upstream build's licence inventory.

## 3. Build the actual release APK for inspection

```bash
flutter build apk --release > BuildLogs/issue-14/flutter-build-apk.log 2>&1 &&
shasum -a 256 build/app/outputs/flutter-apk/app-release.apk > BuildLogs/issue-14/apk-sha256.txt
```

If Flutter or Gradle fails, save the log and stop. Do not change dependency
versions or Gradle settings solely to make the licence audit run without first
reviewing the failure.

This build is for **evidence**, not public distribution. It currently uses
the debug signing configuration defined in `android/app/build.gradle.kts`.

## 4. Inspect the package inventory without extracting large files

```bash
python3 - <<'PY' > BuildLogs/issue-14/apk-inventory.txt
from pathlib import Path
from zipfile import ZipFile

apk = Path("build/app/outputs/flutter-apk/app-release.apk")
with ZipFile(apk) as archive:
    for item in sorted(archive.infolist(), key=lambda value: value.filename):
        if item.is_dir():
            continue
        print(f"{item.file_size:>12}  {item.filename}")
PY
```

Inspect the output for:

- `lib/<abi>/*.so`, particularly sherpa-onnx / ONNX Runtime;
- `assets/flutter_assets/NOTICES.Z` or another Flutter-generated licence asset;
- bundled English and French `bpe.vocab` assets;
- accidental inclusion of `*.onnx`, `tokens.txt` or `silero_vad.onnx`;
- any `sherpa_onnx_web` JavaScript / WASM assets.

The presence of a native library establishes distribution, **not** its
licence or provenance. Absence of an independently named ONNX Runtime `.so`
does not establish that ONNX Runtime is absent: it can be statically linked.

Sherpa upstream previously addressed unnecessarily bundled WASM assets in
https://github.com/k2-fsa/sherpa-onnx/issues/3871 ; the installed 2.0.2
package and resulting APK are the final authority for this audit.

## 5. Provide the evidence for reconciliation

Share these **text** files from `BuildLogs/issue-14/`:

1. `git-head.txt`, `git-status.txt`, `flutter-version.json`,
   `java-version.txt`, `gradle-version.txt`;
2. `release-runtime-classpath.txt`;
3. `flutter-build-apk.log`, `apk-sha256.txt`;
4. `apk-inventory.txt`.

The APK itself does not need to be uploaded initially. We will use the
inventory and dependency report to identify what additional package archives,
native metadata, licence files or binary excerpts need examination.

## 6. Follow-up licence extraction (not yet complete)

For every production package in the committed lockfile, verify the licence
file from the **locked package archive** (including applicable Android
implementation packages), not merely the licence label on pub.dev.
Capture the exact package version, licence SPDX identity, applicable copyright
and notice file, and whether Flutter's generated licence registry includes it.
Separate development-only packages from components in the release binary.

For sherpa-onnx **2.0.2**, examine all four Android ABI packages resolved
by `pubspec.lock`, including shipped `.so` libraries. Reconcile the
exact native build version with ONNX Runtime and all statically or dynamically
linked third-party components. If a notice is not surfaced by Flutter's
licence registry, provide it separately in the application's third-party
notices.

Once the package inventory, the built artifact and the model provenance
records agree, prepare `THIRD_PARTY_NOTICES.md` and determine an accessible
in-app licence/attribution presentation.

**Do not mark Issue #14 complete based solely on successful build or on the
public-facing Apache-2.0 labels for sherpa-onnx packages.**
