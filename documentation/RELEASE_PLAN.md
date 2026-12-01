# Open Auto Teleprompter — Public Release 1.0 Plan

**Status:** Planning. This document is a working launch plan  
**Milestone:** [Public Release 1.0](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/milestone/1)  
**Parent tracker:** [Issue #13](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/13)  
**Ownership:** The maintainer approves release scope, licensing, publication and announcements.  
**Last reviewed:** 2026-12-01

## Release strategy (agreed 2026-11-28)

Release 1.0.0 is the stable Android-only public release, introduced through a soft-launch video and supporting posts. Publish the signed, installable APK as a GitHub Release asset alongside source code; 1.0.x maintenance releases may follow. Android is feature complete following #41 (main af3cb1d), with final release gates still to complete, including final candidate licensing sign-off, release logging/privacy review and Android documentation. Issue #15 production signing, Samsung/Oppo installation and update qualification passed on 2026-12-01; final publication-artifact checks remain. No beta designation or initial Google Play commitment.

Release 1.1.0 targets introduction of iOS alongside Android. Physical iPhone qualification (#30), script location (#36) and a separate PiP feasibility experiment (#43) determine the supported iOS feature set. Seek use-case parity without assuming implementation parity or promising PiP. Do not delay Android publication for iOS; defer final iOS documentation until tested. Retain App Store/TestFlight distribution decision. Use the soft launch to invite Android feedback and expressions of interest in iOS. Full development-story video and wider promotion may follow. No publication without explicit maintainer approval.

### Product identity (agreed 2026-12-01)

The public-facing name is **Open Auto Teleprompter**, following the [dated preliminary name-conflict review in Issue #15](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7302580136). No exact matching trade mark was identified in the reported UK IPO, TMview, WIPO and USPTO searches; this is not formal legal clearance. The qualified name distinguishes the project from similar software. Use `com.izoardphoto.openautoteleprompter` for Android, Apple and Linux application identifiers, the Android Java namespace and namespaced platform channels; use `open_auto_teleprompter` for the Dart package and desktop executable identifiers where appropriate. The proposed release asset is `OpenAutoTeleprompter-1.0.0.apk`. Implement and validate naming changes on the #15 branch before production signing. Changing the Android application ID creates a separate installation with separate app-private data and permissions. Preserve historical experiment branches and evidence. Repository renaming is a separate administrative task; existing repository links remain valid until that decision is executed. iOS and desktop remain outside the supported Release 1.0 scope.

### Android signing identity (agreed 2026-12-01)

The permanent Android release key has been generated and verified by the maintainer. It uses a dedicated PKCS12 keystore, 4096-bit RSA key and self-signed SHA256withRSA certificate valid from 2026-12-01 to 2076-12-01. The maintainer confirms the final key is included in backups. See [Android release signing and key custody](development/android-release-signing.md) for the public SHA-256 certificate fingerprint, portable signing design and recovery/qualification requirements. On 2026-12-01 the maintainer successfully restored the backed-up keystore and opened it using the recovered backup password; the certificate identity matched. Recovery on a different workstation/account and the specific offline backup tier have not been separately tested.

The production signing configuration now replaces temporary debug signing with explicit PKCS12 credentials and a release-only validation task. Local validation of fail-closed behaviour, debug builds and signed APK output passed on 2026-12-01; see Issue #15 signing validation and regression acceptance checkpoints. Preserve the permanent application ID and signing identity, increase the version code for updates, and test a production-signed fresh install followed by a same-key update before publication. Distribute the approved versioned APK with SHA-256 integrity information and corresponding tagged source through GitHub Releases; no automatic publication is authorised.

### Project-wide versioning (agreed 2026-12-01)

Use the committed Flutter version `major.minor.patch+build` in
`pubspec.yaml` as the single source of truth. The public version is set at
the start of a release cycle; each distinct formal production candidate
receives a new positive, monotonically increasing project-wide build number.
Do not reset the number for a new release or platform, increment it for
routine development builds, or silently override the committed values.
Coordinated platform builds from the same candidate revision may share
the build number. Git commits identify development revisions.

The signing test used `0.1.0+1`. Formal Android 1.0.0 qualification used
`1.0.0+2` for fresh installation and `1.0.0+3` for update testing;
both passed on 2026-12-01. See [qualification evidence](development/android-release-qualification.md).
Promote the exact accepted candidate binary without rebuilding it. The
public release version remains 1.0.0 regardless of the accepted build number.
Keep the full version, exact source revision and artifact checksum in
technical provenance; omit the build suffix from the public release name,
tag and APK filename. Retain verified candidates privately under
`DevelopmentResources/ReleaseCandidates/<full-version>/`, already excluded
by Git, with the original build's source revision, Flutter version and
verified artifact checksum. Use the [candidate archive procedure](development/android-release-signing.md#retaining-production-candidates)
for device qualification and final publication; back up accepted artifacts. Publication still requires explicit maintainer approval.
See [AGENTS.md](../AGENTS.md) for permanent versioning rules.

For concurrent maintenance and feature releases, reserve candidate build
numbers in the shared release tracker rather than incrementing a branch-local
value blindly. Branch emergency fixes from the affected published tag, use
the next globally unused build number and forward-port the fix to active
development. Requalify any superseded candidate with a fresh higher build
number before publication. For example, an internal 1.1.0+42 candidate can
be followed by an emergency 1.0.1+43 release and then 1.1.0+44. This does
not authorise a release or change the supported platform scope.

## 1. Purpose and success criteria

Make Open Auto Teleprompter available as a credible, usable, discoverable open-source project. Serve two overlapping audiences:

1. **Presenters, videographers and other users:** understand the benefit, install the software, set it up, use it confidently, and report problems.
2. **Flutter/Dart and speech-technology developers:** understand the architecture, reproduce a build, assess dependencies, contribute and learn from the project's engineering decisions.

Success requires: 
- a suitable open-source licence
- verified redistribution rights
- a clearly scoped, installable, tested release
- accurate feature/support claims
- a helpful README and guide
- a means to report issues
- launch material that shows the software working.

## 2. Product positioning

**Working one-sentence description:** “An open-source, multi-lingual, automatic teleprompter that follows your spoken words rather than making you keep pace with a fixed scroll speed.”

**User problem:** A traditional teleprompter makes the presenter control the speed manually. This teleprompter follows what's being said, giving presenters the freedom to start, stop and change pace at will.

**Proof:** Use real-device demonstrations showing normal speaking, slowing down, pausing, resuming and recovering/repositioning. 

**Working feature inventory — to verify against release code and devices before publication:**
- Speech-following teleprompter with smooth velocity-controlled scrolling.
- Multi-lingual support
- Android support at initial launch; iOS is a subsequent release target, not a current feature
- External microphone support via USB and Bluetooth; state specific tested models and likely support
- Local speech recognition using sherpa-onnx, with Silero VAD as part of the following system.
- Handling of technical terms/initialisms through contextual script-derived hotwords.
- Resilience when recognition is temporarily uncertain, including reading-rate-based fallback behaviour.
- Markdown and plain-text teleprompter scripts; presentation of headings and non-spoken stage directions.
- Adjustable display size/width, mirror mode and optional current-word indication.
- Manual repositioning, pause/resume and simplified distraction-free running UI.
- UI language and script-recognition language options; state exact tested language support.

These are **candidate claims**, not a final verified release feature list. 

## 3. Release blockers

### Presentation architecture — [#42](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/42) and [#41](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/41)

Normal opaque presentation is the cross-platform default. Android optional transparent overlay (#42) and application navigation (#41) are implemented and merged; Oppo release-build acceptance passed. Shared recognition session, direct header activation, hide to movable eye button and return to normal presentation are supported. Camera apps must release microphone capture for teleprompter use. Do not claim universal camera compatibility. Samsung production overlay acceptance passed under #15; final exact publication artifact remains subject to #13. iOS presentation alternatives remain open under #43; no iOS overlay or PiP claim for Android 1.0. See [fault-injection evidence](ISSUE_42_OVERLAY_FAULT_INJECTION.md).


### First-launch permission readiness — [#46](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/46)

All applicable Android permissions are mandatory at initial setup, before script selection. Overlay use remains optional, but its permission is required on supported devices. Actual OS grants determine readiness; Settings provides permission review and existing defensive recovery checks are retained. Oppo device acceptance passed, including clean installation, revocation and regrant, temporary microphone access, English/French presentation, overlay and notification appearance/Stop action (#44). The user guide documents Android's special-access settings navigation; demonstrate this in the detailed usage tutorial, rather than requiring additional implementation. Issue #46 is closed; production first-launch acceptance also passed on both reference devices under #15. Operational microphone interruption recovery and alerts were addressed in closed Issue #45.

### Licensing and third-party redistribution — [#14](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/14)

The project licence is **GPL-3.0-or-later**, with the project copyright notice `Copyright (C) 2026 Rhys Lewis`. Complete a proportionate compatibility and attribution audit for production Dart/Android dependencies, sherpa-onnx **2.0.2** and its native components, Silero VAD, and the English/French speech models and vocabularies. A release APK and generated Flutter notices have already been inspected. Address any restrictive licence or missing required notice, prepare supplementary third-party notices and user-facing attribution. **Do not make the repository public or approve Release 1.0 until this audit is complete.**

### Scope, packaging and installation — [#15](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15)

Production signing, key recovery inspection, versioned candidate archiving, fresh installation and same-key updates are qualified on Oppo Android 17 and Samsung Android 13 (ARM64). Both devices passed 19 fresh-install and 15 update functional checks (68/68 combined); ordinary Android package-installer fresh installation and update passed on Samsung. See [qualification and support matrix](development/android-release-qualification.md) and [installation, updates and first-run instructions](user/getting-started.md). Maintainer documentation approval and issue closure remain; final publication artifact, tagged source and public release require separate #13 approval.

### README and feature summary — [#16](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/16)

Replace the placeholder root README. Lead with a plain-language benefit statement and strong physical-setup visual or real demo. Include a short verified feature list, current platform/language support, installation, quick start, documentation link, privacy summary, licence, known limitations, help and contributions. Reuse wording consistently across launch copy.

### User guide and screenshots — [#17](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/17)

Reuse the existing guide in `documentation/user/`, `mkdocs-user.yml` and `documentation/SCREENSHOT_PLAN.md`. Review accuracy against the final UI, especially revised navigation/menu flows. Add consistent real screenshots, build and preview MkDocs, publish a web-accessible guide (GitHub Pages is a candidate) and verify links/mobile usability. Keep the local offline build available.

### Contributor/privacy/repository readiness — [#18](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/18)

Provide clear reproducible developer setup, `CONTRIBUTING.md`, issue reporting conventions, credit/attribution and a privacy statement verified against real app behaviour (audio, telemetry, model downloads, network activity). Check tracked files and history as appropriate for secrets, logs, private assets or other publication hazards. Add security/reporting guidance appropriate to project scale.

## 4. Launch enhancements (not automatically release blockers)

### Product demonstration — [#19](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/19)

Android 1.0 soft-launch video; duration to be decided during planning. Announce GitHub and APK, invite feedback and iOS interest. Multicamera brief: studio teleprompter setup filmed with Pocket 4P; demonstrate teleprompter over OpenCine on Pocket 4P and Note 20, filmed with Pocket 3. Available cameras: Canon R5 Mk II, Pocket 4P, Pocket 3 and Oppo. Confirm exact camera/host combinations and audio routing in shot planning. Start with a camera/physical teleprompter demonstration and the voice-following benefit. Then show script loading, pacing/pauses, controls, display adjustment, installation and guide links. Produce a captioned 20–30 second excerpt usable on the README and for announcements. Capture at least one strong still photograph of the complete camera/teleprompter setup.

### Development story — [#20](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/20)

A separate developer-facing video: initial problem; why Flutter/on-device ASR; acronym/hotword failures; matching robustness; VAD; reading-rate fallback; non-spoken passages; shift to velocity-controlled scrolling; tests and trade-offs. Illustrate with code excerpts, logs, diagrams and real demonstrations where relevant. Credit software/model projects. Explain tested results and known limitations honestly.

### Announcements and distribution — [#21](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/21)

**Canonical destination:** public GitHub repository, polished README, hosted guide and release downloads.

**Candidate user audiences:** YouTube viewers and relevant video-production, filmmaking and creator communities. User-facing copy should focus on the problem and visible benefit, not a wall of technical features.

**Candidate developer audiences:** Flutter/Dart communities and forums, appropriate open-source channels, and perhaps Show HN (subject to applicable rules at the time). The development-story video is the strongest technical outreach asset.

**Possible later distribution:** assess F-Droid eligibility, reproducible builds, licences and model/dependency inclusion. Do not imply listing is guaranteed.

For every channel, check current submission/self-promotion rules immediately before posting. Prepare a reusable short post, a more detailed launch announcement, a feature summary and links. Avoid simultaneous copy-paste announcements that ignore each community's interests.

## 5. Post-release work — [#22](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/22)

Before launch, establish a feedback entry point and means to express iOS interest. Prepare bug-report guidance and an issue triage approach; collect installation difficulties, device compatibility reports and tracking failures; update known limitations and the guide; review what merits a patch release or a subsequent roadmap issue. Avoid promising unsupported support response times.

## 6. Dependencies and recommended sequence

1. **First:** resolve licensing/permissions (#14) and establish exact support/release distribution scope (#15).
2. Build the reusable public-facing foundation: feature inventory and README (#16), guide and screenshots (#17), repository and contributor/privacy readiness (#18).
3. Prepare the Android soft-launch product demo (#19); this can begin immediately in parallel with release preparation. The development-story video (#20) is valuable, but should not hold up a safe, usable release.
4. Finalise launch announcements and audience-specific links (#21).
5. With **explicit maintainer approval**, change repository visibility and publish the tagged release, documentation and approved announcements. No automatic publication is authorised by this plan.
6. Maintain feedback/triage (#22).

Tasks can overlap where helpful. Keep unresolved decisions as checkboxes in their issues. Record changes to strategy here, and implementation detail in the corresponding issue.

## 7. Release checklist

- [ ] Project licence selected and published; redistribution audit complete.
- [ ] Third-party notices and model/source rights accounted for.
- [ ] Approve the [supported/tested/untested matrix](development/android-release-qualification.md) and recheck claims against the final candidate. SDK and ABI evidence recorded; compile-time prerequisites are separate in [Android build requirements](development/android-build-requirements.md).
- [x] Versioned production qualification APKs tested by a non-developer install/update workflow on Samsung.
- [x] Production key creation, backup recovery inspection, fail-closed signing, candidate signature/metadata and device installation/update mechanism qualified. See [signing policy](development/android-release-signing.md).
- [ ] Confirm key backup continuity and qualify the final exact publication APK, including signature, metadata, checksum, source revision, toolchain, installation/update and relevant regression checks; preserve and publish the exact accepted bytes.
- [ ] Review [installation/update and first-run instructions](user/getting-started.md) against the tested workflow and final UI. Installation, first-run model acquisition and update tested on Samsung; wording and final guide review remain.
- [ ] README and verified feature list complete.
- [ ] Hosted user guide and screenshots complete.
- [ ] Contributor guidance, privacy statement and repository audit complete.
- [ ] Publication and announcement texts approved.
- [ ] Maintainer explicitly approves public visibility and launch.

## 8. Decision log

| Date | Decision or open question | Status |
| --- | --- | --- |
| 2026-11-19 | Manage the launch with master issue #13, linked issues #14–#22 and this plan | Agreed |
| 2026-11-19 | Treat licensing, usable distribution and honest support/documentation as release gates; videos as enhancements | Working plan |
| 2026-11-19 | Use the existing MkDocs user guide as a starting point rather than rewriting it from scratch | Working plan |
| 2026-11-19 | Platform coverage, model redistribution evidence, package signing and public launch date | Open |
| 2026-11-19 | Consider a GitHub milestone named “Public Release 1.0”; connector cannot create milestones | Optional manual setup |
| 2026-11-22 | License original project code under `GPL-3.0-or-later`; use `Copyright (C) 2026 Rhys Lewis` | Agreed |
| 2026-11-22 | Restart Issue #14 from current `main`; preserve the old diverged audit branch and re-audit sherpa-onnx 2.0.2, both speech models and the actual Android release binary | Agreed |
| 2026-11-24 | Issue #40 device tests: English recognition passed on Oppo built-in, RØDE Wireless PRO USB, DJI Mic 2 USB and direct Bluetooth; French passed with RØDE USB (log verified) and both DJI paths (maintainer field tests). Scope evidence to Oppo Find X9 Pro Android 17, not all Android hardware. USB receiver disconnect/recovery is out of scope. | Validated; documentation on #40 branch, awaiting merge |

| 2026-11-24 | Select optional Android transparent overlay (#42), normal opaque default on both platforms, capability-aware menu (#41); discontinue PiP (#27) for Release 1 | Agreed; production validation pending |

| 2026-11-28 | Stable Android 1.0.0 via GitHub APK soft launch; iOS targets 1.1.0 with PiP experiment #43; no dependency on iOS for Android publication | Agreed; release preparation pending |

| 2026-12-01 | Adopt permanent Android signing key and portable signing interface; preserve official signing identity across updates | Key verified and backup recovery inspection passed; signing mechanism accepted; device qualification pending |

| 2026-12-01 | Adopt a single increasing production candidate build number across releases and platforms; promote exact accepted artifact | Agreed; first formal candidate 1.0.0+2 |

| 2026-12-01 | Complete #15 production fresh-install and update qualification on both reference phones; verify consumer installer on Samsung | 68/68 device functional checks passed; consumer install/update accepted; documentation approval and final publication qualification remain |

## 9. Working practices

Follow `AGENTS.md`: dedicated issue branches; avoid direct pushes to `main`; the maintainer reviews and merges locally. The release plan is descriptive coordination material, not an exception to development or publication approvals. Every completed issue should record outcomes and update this plan if any assumptions or decisions changed.
