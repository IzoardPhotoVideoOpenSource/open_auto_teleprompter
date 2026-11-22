# Issue #14 — sherpa-onnx 2.0.2 Android native dependency investigation

**Date:** 2026-11-22  
**Status:** Upstream source trace established; exact binary matching is optional supply-chain work and **not a Release 1.0 licensing blocker**.

This is release-licensing evidence, not final legal clearance. It distinguishes the
upstream v2.0.2 build recipe from the exact binary currently packaged in the
Auto Teleprompter APK.

## 1. Binary evidence from the maintainer's corrected APK

The rebuilt `app-release.apk`, SHA-256
`9273f4d9a43499313ac499af859d833bedc2517f66e47f8d0abd5567529729c8`,
contains, for **each** of `arm64-v8a`, `armeabi-v7a` and `x86_64`:

- `libonnxruntime.so`
- `libsherpa-onnx-c-api.so`
- `libsherpa-onnx-cxx-api.so`
- `libapp.so`
- `libflutter.so`
- `libdartjni.so`
- `libdatastore_shared_counter.so`

The fourth declared Android sherpa package, x86 (32-bit), does **not**
correspond to a packaged x86 ABI in this APK. Flutter's `NOTICES.Z`
contains named Apache-2.0 notices for sherpa-onnx and Android ABI packages,
but no named ONNX Runtime entry was identified in the extracted notices.

## 2. Exact upstream version and runtime source

The upstream tag
[`k2-fsa/sherpa-onnx@v2.0.2`](https://github.com/k2-fsa/sherpa-onnx/tree/v2.0.2)
resolves to commit
`5d2bd37de78b223a2e8e00e25483d12c5b164299`.

At that tag, all three **shared-library** Android CMake files specify:

| Field | Upstream v2.0.2 |
| --- | --- |
| Runtime | ONNX Runtime **1.28.2** |
| Archive | `onnxruntime-android-1.28.2.zip` |
| Release | https://github.com/csukuangfj/onnxruntime-libs/releases/tag/v1.28.2 |
| Archive SHA-256 | `01518867f78241138b6aa25925802e843a4fa9085af8d303d49e35bbb52aff4d` |
| ABI paths | `jni/arm64-v8a/`, `jni/armeabi-v7a/`, `jni/x86_64/` |

Evidence:

- https://github.com/k2-fsa/sherpa-onnx/blob/v2.0.2/cmake/onnxruntime-android-aarch64.cmake
- https://github.com/k2-fsa/sherpa-onnx/blob/v2.0.2/cmake/onnxruntime-android-arm.cmake
- https://github.com/k2-fsa/sherpa-onnx/blob/v2.0.2/cmake/onnxruntime-android-x86_64.cmake
- https://github.com/k2-fsa/sherpa-onnx/blob/v2.0.2/build-android-arm64-v8a.sh

The matching SHA-256 is independently published as the release asset
`digest` by the GitHub Releases API for
`csukuangfj/onnxruntime-libs@v1.28.2`. The source recipe
defaults `SHERPA_ONNX_ONNXRUNTIME_VERSION` to 1.28.2 but allows an override;
thus it is **not sufficient alone to prove** the version within the pub.dev
Flutter Android `.so` files.

ONNX Runtime upstream declares **MIT**, © Microsoft Corporation:
https://github.com/microsoft/onnxruntime/blob/main/LICENSE
The prebuilt runtime's **own** bundled third-party notices and build
configuration still require review.

## 3. Other native code referenced by the v2.0.2 build

The v2.0.2 CMake scripts fetch the following **pinned source inputs**.
These are **build-recipe dependencies**, not a definitive list of
object code present in this app's three shipped shared libraries.

| Source input | Version or revision in CMake | Initial licence evidence |
| --- | --- | --- |
| `kaldi-native-fbank` | `v1.23.1` | Upstream Apache-2.0 LICENSE |
| `kaldi_native_io` | `v1.23.2` | Upstream Apache-2.0 LICENSE |
| `kaldifst` | `v1.9.0` | Upstream Apache-2.0 LICENSE |
| `kaldi-decoder` | `v0.4.0` | Upstream Apache-2.0 LICENSE |
| `kaldi-hmm-gmm` | `v1.2.1` | Upstream Apache-2.0 LICENSE |
| `simple-sentencepiece` | `v0.7` | Upstream Apache-2.0 LICENSE |
| `utf8proc` | `v2.12.0` | Upstream MIT-style licence (verify pinned release) |
| `kissfft` | `febd4caeed32e33ad8b2e0bb5ea77542c40f18ec` | Verify pinned source file notices |
| `hclust-cpp` | `2026-02-25` | Mixed third-party notices; inspect exact tagged archive |
| `nlohmann/json` | `v3.12.0` | Verify pinned source licence |
| `Eigen` | `5.0.1` | Verify pinned source licences and applicable file set |
| `OpenFst` fork | `v1.8.5-2026-07-09` | Verify pinned source licence and attribution |
| `asio` | `asio-1-24-0` | WebSocket option; determine whether included in Android |
| `websocketpp` | commit `b9aeec6eaf3d5610503439b4fae3581d9aff08e8` | WebSocket option; determine whether included in Android |
| `portaudio` | `pa_stable_v190700_20210406` | Android build script disables portaudio |

Upstream recipe files are under
https://github.com/k2-fsa/sherpa-onnx/tree/v2.0.2/cmake
and the root `CMakeLists.txt`. The Android shell build disables PortAudio,
unit tests, Python and standalone binary tools. Some dependencies may be
brought in transitively; only a reproducible native build manifest or
comparison against published binaries can establish which ones were linked.

For `hclust-cpp`, the repository licence includes credits to
Daniel Müllner and Christoph Dalitz and must not be reduced to the top-level
sherpa Apache-2.0 designation.

## 4. Follow-up checks (licensing vs optional provenance)

**Scope decision (2026-11-22):** The maintainer confirmed the practical
release-licensing approach: screen for incompatible/restrictive licences,
retain required native/model notices and provide user-facing attribution.
The unchecked package SHA comparisons and embedded-version proof below are
*optional supply-chain work*. Their unchecked status must not block Issue #14.


- [x] Establish v2.0.2 upstream tag and commit.
- [x] Establish v2.0.2 Android source build's default ONNX Runtime version.
- [x] Cross-check ONNX Runtime archive SHA-256 with GitHub release asset digest.
- [x] Establish named native `.so` files and Flutter notice-bundle coverage
      of the corrected APK.
- [ ] **Optional:** Verify published **`sherpa_onnx_android_{arm64,armeabi,x86_64}`
      2.0.2 package archive** `.so` hashes match the APK `.so` payloads.
- [ ] **Optional:** Independently determine embedded `libonnxruntime.so` version, using
      `OrtGetVersionString` at runtime or safe binary analysis. Do not assume
      upstream default proves published-binary version.
- [ ] **Optional:** Compare published ONNX Runtime 1.28.2 archive's ABI `.so` digests
      to the sherpa packages or the APK, if provenance remains unclear.
- [ ] Inspect ONNX Runtime 1.28.2 prebuilt distribution for its own complete
      third-party NOTICE and licences, including any code statically linked
      into `libonnxruntime.so`.
- [ ] Reconcile sherpa-onnx linked native components with *their own*
      upstream licence/copyright notices (not just Apache-2.0 of sherpa).
- [ ] Check Flutter's licence UI and Android Gradle/Maven notices separately.
- [ ] Add complete, readable supplementary notices and preserve required
      source access / copyright disclaimers before Release 1.0.

### Optional exact-binary checks (not required for Release 1.0 licensing)

On the Mac, use `unzip -p` to extract each of the three
`lib/<abi>/libonnxruntime.so` files from the APK and
`shasum -a 256` each; do the same for the sherpa C/C++ native libraries.
Optionally inspect version strings with `strings`. **Do not** execute an
Android `.so` on macOS. A verified version string and comparison against
the published archive offers stronger evidence than filename matching alone.

**Licensing sign-off requires** checking compatibility and retaining any
required native dependency notices. **Published-binary identity is optional**
for this issue and does not prevent release once licence obligations are met.

## 5. Native file SHA-256 fingerprints from rebuilt APK

On 2026-11-22, the maintainer computed SHA-256 on each relevant `.so`
read directly from the rebuilt APK's ZIP payload. This establishes an
exact binary fingerprint, but **does not** by itself establish correspondence
to upstream's ONNX Runtime v1.28.2 archive.

| ABI | Library | SHA-256 |
| --- | --- | --- |
| arm64-v8a | libonnxruntime.so | `7a2fb92eb67037837c3f0e428bd732fd0d05ced0546d9e740090c07573d8249a` |
| arm64-v8a | libsherpa-onnx-c-api.so | `b3dfbc28e69a5876a44a6e66da7dc41af3a28d6bd3c3e8dd78efc501f1634d7e` |
| arm64-v8a | libsherpa-onnx-cxx-api.so | `5664ac40f1f7050192ecb3a37fb74ba74430a2dadcabedd807c9f8d8a58fb1ce` |
| armeabi-v7a | libonnxruntime.so | `a89d118bd479b94180badbac6d1554d6cec7565c3dd61d7c97dc6fb7dac4780f` |
| armeabi-v7a | libsherpa-onnx-c-api.so | `d6fa1130428367624304ee9281dec796301c4829727021d711cd3935069bc821` |
| armeabi-v7a | libsherpa-onnx-cxx-api.so | `e9e6018992c73d615ce2efd3d26a4585da09b15e6994871b2beba2a2d1af9554` |
| x86_64 | libonnxruntime.so | `b626c070616d88bd643a6e63dc996d8d478d061176b056d52ce44c961bd355aa` |
| x86_64 | libsherpa-onnx-c-api.so | `796d73b5ff941fabf9415b6dad2c7ee2604c0d35b4e44a7b7b4ce4e3142bc493` |
| x86_64 | libsherpa-onnx-cxx-api.so | `b8c6f0ed63e1406ec4402abefcc2145fda94ea23ab8ffdb22048ab1443764cfe` |

**Optional provenance verification (not required by Issue #14):** Download the upstream
`onnxruntime-android-1.28.2.zip` archive, verify its complete SHA-256
`01518867f78241138b6aa25925802e843a4fa9085af8d303d49e35bbb52aff4d`,
then hash the three `jni/<abi>/libonnxruntime.so` entries in that
archive and compare with this table. Matching hashes would confirm
byte identity with this upstream v1.28.2 archive.

The binary download was not available in the assistant's environment, so
that comparison has deliberately been deferred; do not request a maintainer-side download merely to close Issue #14. The three
sherpa shared-library hashes are captured for a later direct comparison
against the locked pub.dev packages.

