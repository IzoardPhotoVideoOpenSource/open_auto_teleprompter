# Android release qualification and compatibility

**Evidence date:** 2026-12-01  
**Tracker:** [Issue #15](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15), parent [#13](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/13)  
**Status:** Packaging mechanism and reference-device qualification passed.
Support claims and documentation await maintainer approval. No publication
or final publication-artifact acceptance is implied.

## Release 1.0 support matrix

Release 1.0 is stable Android-only, distributed as an official signed APK
through GitHub Releases. iOS is a Release 1.1 target subject to qualification.
macOS, Linux, Windows and standalone studio devices are outside Release 1.0.

| Area | Implemented / eligible | Tested and limitations |
| --- | --- | --- |
| Android OS | minSdk 24; targetSdk 36; compileSdk 37 | Android 13/API 33 and Android 17/API 37 qualified; other OS versions untested. Target SDK is not a maximum; compile SDK is a developer requirement. |
| Devices | Android phones meeting runtime requirements | Oppo Find X9 Pro CPH2791 and Samsung Galaxy Note 20 Ultra 5G SM-N986B. |
| Native ABI | arm64-v8a, armeabi-v7a, x86_64 in APK | Both devices ARM64; other packaged ABIs untested. |
| Opaque teleprompter | Default presentation | Both reference phones qualified. |
| Transparent overlay | Android 11/API 30 or later, non-low-RAM device, special access granted | Both reference phones qualified for overlay, hide/restore, rotation and mic interruption. Camera app must release microphone; no universal camera compatibility claim. |
| Interface language | English and French | Both tested on both phones. |
| Recognition language | English (en-GB), French (fr-FR) | Both tested on both phones; registry also maps en-US to the same English model, not a separate selectable/qualified language. |
| Model acquisition | Internet for first use of each language; local processing after model installation | English/French download/use and retention checked; offline use reported by maintainer. |
| Permissions | Microphone, applicable overlay and notification consent; Internet manifest permission | Mandatory initial readiness tested on both; notification consent from API 33. |
| Distribution | Same official signer, increasing Android version code | ADB fresh install/update on both; normal Android installer fresh install/update on Samsung. GitHub download itself awaits publication. |

See [installation and update instructions](../user/getting-started.md),
[overlay configurations](../user/camera-overlay.md) and
[build requirements](android-build-requirements.md). Installation eligibility
is not a blanket support guarantee for all Android releases, devices or ABIs.

### Microphone configurations

Issue #40 evidence is specific to the Oppo Android 17 reference device.
The later #15 English and French speech tests are functional acceptance,
not a new instrumented matrix of individual input routes.

| Input | Connection | English | French |
| --- | --- | --- | --- |
| Oppo internal microphone | Internal | Pass | Not separately route-qualified in #40 |
| RØDE Wireless PRO | USB-C receiver, Merged mode | Pass | Pass |
| DJI Mic 2 | USB receiver | Pass | Pass (maintainer field test) |
| DJI Mic 2 | Direct Bluetooth transmitter | Pass | Pass (maintainer field test) |

See [Issue #40](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/40)
and [Getting started](../user/getting-started.md#microphones-on-android).
Later microphone interruption/recovery observations are separately scoped
under #45 and in the user guide. No general USB/Bluetooth compatibility or
continuous restoration of a particular route is inferred.

## Production signing and artifacts

The permanent application ID is `com.izoardphoto.openautoteleprompter`.
Key custody and recovery inspection, the signing interface, four expected
negative credential tests, credential-free debug build and positive signing
test are recorded in [signing and key custody](android-release-signing.md).
The signing test used `0.1.0+1` (build 1 consumed). Both formal candidates
were built from clean source, verified with apksigner and aapt, and archived
under the ignored `DevelopmentResources/ReleaseCandidates/` directory with
SHA256SUMS, SOURCE_COMMIT.txt and FLUTTER_VERSION.txt.

| Property | Fresh-install candidate | Update candidate |
| --- | --- | --- |
| Full version | 1.0.0+2 | 1.0.0+3 |
| Source commit | `3814965dc5cec664f8b0046393aa1c4cb5ee5d83` | `a0981a0dbba1c4e5042aa6ec9befe281484d30a2` |
| APK SHA-256 | `2ce58df13bed3cfe9ef003692876d00127d251bada8311cba40153fb3eec9b10` | `dd872108a77bc79e8950167bcf472f8629a9c091c89089974dc5cc7ddfcef60a` |
| Build output | 134.1 MB, 34.3 s | 134.1 MB, 32.2 s |
| Version name/code | 1.0.0 / 2 | 1.0.0 / 3 |
| Evidence | [APK inspection](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7316595940) | [APK inspection](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7318945306) |

Both APKs verified one RSA 4096 signer, APK Signature Scheme v2 and the
expected certificate SHA-256 (not the APK hash):
`99ffcc1878867c04092bbedf330e7bd68e248818d114b35c02d9d751fd9397dc`.
Both have minSdk 24, targetSdk 36, compileSdk 37 and the three ABIs above.
Candidate 3 changes version allocation and intervening archive documentation
relative to candidate 2, not application behaviour. Analyzer and automated
test logs for candidate 3 showed two known informational generated-localization
deprecations and 202 passing tests. Exact build toolchain records are retained
locally in the candidate archives; they are not reproduced from memory here.

## Device acceptance

| Test | Oppo CPH2791, API 37 | Samsung SM-N986B, API 33 |
| --- | --- | --- |
| Fresh installation of +2 | Pass | Pass |
| First launch and permissions | 4/4 | 4/4 |
| Speech recognition | 5/5 | 5/5 |
| Camera overlay | 5/5 | 5/5 |
| Settings/persistence | 5/5 | 5/5 |
| In-place ADB update +2 to +3 | Pass | Pass |
| Application data retention | 4/4 | 4/4 |
| Offline recognition | 4/4 | 4/4 |
| Functional regression | 7/7 | 7/7 |
| Total functional checks | 34/34 | 34/34 |

Fresh-install checks: launcher name/icon; mandatory setup; Continue disabled
until required grants; setup completion; English script/model acquisition;
varying pace; pause/resume; slow/fast manual repositioning; French recognition;
camera overlay; hide/restore; portrait/landscape; microphone interruption/recovery;
notification Stop; English/French UI; offline licence/notices; changed settings;
settings persist after relaunch; downloaded models usable offline.

Update checks: launch; no repeated mandatory setup; customised display and
other settings retained; English and French models present without download
and recognition works for each; pause/resume; manual repositioning; overlay;
hide/restore; mic interruption/recovery; notification Stop; licence/notices.

Package inspection verified fresh installation of code 2 without DEBUGGABLE,
initial microphone and notification grants absent, then successful code 3
update with original first-install time unchanged and last-update time advanced.

| Package evidence (2026-12-01, device local time) | Oppo | Samsung |
| --- | --- | --- |
| First install time retained | 16:01:26 | 16:39:22 |
| Last update time | 17:18:08 | 17:29:03 |
| RECORD_AUDIO / POST_NOTIFICATIONS | Granted before and after | Granted before and after |
| SYSTEM_ALERT_WINDOW AppOps | allow before and after | allow before and after |

Samsung's package listing reported SYSTEM_ALERT_WINDOW granted=false before
and after, while AppOps remained allow and the functional overlay worked.
Use actual capability and special-access behaviour rather than interpreting
the package permission listing alone.

Evidence: [Oppo fresh installation](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7317208971),
[Samsung fresh installation](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7318582528),
[Oppo update](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7319252013),
[Samsung update](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7319516471).
Package/signature evidence was reviewed from maintainer terminal output;
functional observations (68/68 total) were maintainer-reported rather than
independently runtime-log-reviewed. The exact network-disable procedure
during offline checks was not separately recorded.

### Consumer installation and update

On Samsung, APK files transferred by MacDroid were installed through the normal
Android package installer. Fresh +3 installation displayed expected
unknown-source warnings and permission override; first launch, model
downloads and English speech following worked. The maintainer subsequently
uninstalled +3, installed +2, smoke-tested, stopped the teleprompter and
installed +3 over +2 using the ordinary installer. Android recognised the
operation as an update; it completed normally with models and settings
retained. No ADB or Flutter was used for installation or update.

[Fresh installer evidence](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7319901522);
[consumer update evidence](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7320083056).
Exact dialog wording, network isolation and post-update permission inspection
were not separately recorded for this consumer exercise. Actual GitHub
download links can only be exercised when the release is available.

## Final candidate and publication checklist (Issue #13)

These results establish the packaging mechanism and baseline behaviour.
They are not a sign-off of a later APK containing changes.

- [ ] Complete remaining release blockers and approve support matrix and guide.
- [ ] Review key backup continuity; keep credentials and keys out of Git.
- [ ] Allocate the next globally unused formal build number in the release tracker
  if the publication source differs from an accepted candidate.
- [ ] Record clean source revision, committed full version, toolchain and build
  logs; run analyzer, tests and production build using the official key.
- [ ] Verify APK signature, permanent signer, application ID, version code/name,
  SDK values, ABIs and SHA-256 checksum. Archive exact verified bytes.
- [ ] Qualify the exact final candidate on agreed devices (fresh install, update
  from an eligible earlier same-key build, model/permission/settings retention,
  relevant regression and consumer installation path); record any untested
  combinations or changes in scope. Review final user instructions.
- [ ] Complete exact-candidate [licensing checklist](../RELEASE_LICENSING_CHECKLIST.md)
  and privacy/logging review.
- [ ] Obtain explicit maintainer approval for source tag, publication and visibility.
  Tag the matching source revision (planned tag `v1.0.0`).
- [ ] Copy accepted APK bytes to `OpenAutoTeleprompter-1.0.0.apk`, prepare
  SHA-256 checksum with public filename, verify unchanged digest and signer,
  and attach to approved GitHub Release with corresponding source.
  Record full version and source/toolchain provenance in release evidence.
- [ ] Verify published download, checksum and release/guide links. Do not
  rebuild, renumber or re-sign the accepted artifact for publication.

Refer to [signing policy](android-release-signing.md) for commands and
archive procedure and [release plan](../RELEASE_PLAN.md) for launch
coordination. Reproducible process does not imply byte-identical rebuilds.
