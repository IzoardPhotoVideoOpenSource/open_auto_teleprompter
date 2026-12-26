# Open Auto Teleprompter — Public Release 1.0 Plan

**Status:** Planning. This document is a working launch plan  
**Milestone:** [Public Release 1.0](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/milestone/1)\
**Parent tracker:** [Issue #1](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/1)\
**Ownership:** The maintainer approves release scope, licensing, publication and announcements.  
**Last reviewed:** 2026-12-03; issue references reconciled 2026-12-24

## Release strategy (agreed 2026-11-28)

Release 1.0.0 is the stable Android-only public release, introduced through a soft-launch video and supporting posts. Publish the signed, installable APK as a GitHub Release asset alongside source code; 1.0.x maintenance releases may follow. Android is feature complete following legacy issue 41 (main af3cb1d), with final release gates still to complete, including final candidate licensing sign-off, release logging/privacy review and Android documentation. legacy issue 15 production signing, Samsung/Oppo installation and update qualification passed on 2026-12-01; final publication-artifact checks remain. No beta designation or initial Google Play commitment.

Release 1.1.0 targets introduction of iOS alongside Android. Physical iPhone qualification (#13), script location (#18) and a separate PiP feasibility experiment (#20) determine the supported iOS feature set. Seek use-case parity without assuming implementation parity or promising PiP. Do not delay Android publication for iOS; defer final iOS documentation until tested. Retain App Store/TestFlight distribution decision. Use the soft launch to invite Android feedback and expressions of interest in iOS. Full development-story video and wider promotion may follow. No publication without explicit maintainer approval.

### Product identity (agreed 2026-12-01)

The public-facing name is **Open Auto Teleprompter**, following the dated preliminary name-conflict review in legacy issue 15. No exact matching trade mark was identified in the reported UK IPO, TMview, WIPO and USPTO searches; this is not formal legal clearance. The qualified name distinguishes the project from similar software. Use `com.izoardphoto.openautoteleprompter` for Android, Apple and Linux application identifiers, the Android Java namespace and namespaced platform channels; use `open_auto_teleprompter` for the Dart package and desktop executable identifiers where appropriate. The proposed release asset is `OpenAutoTeleprompter-1.0.0.apk`. Implement and validate naming changes on the legacy issue 15 branch before production signing. Changing the Android application ID creates a separate installation with separate app-private data and permissions. Preserve historical experiment branches and evidence. The repository was renamed to `IzoardPhotoVideoOpenSource/open_auto_teleprompter` on 2026-12-23, then an independent replacement using that canonical name was created on 2026-12-24. The verified rewritten history and open issues were migrated; the original repository remains a private safeguard. Application identifiers and accepted production candidate bytes were unchanged. Issue links in this plan use the replacement repository; legacy issue identifiers describe completed historical work. iOS and desktop remain outside the supported Release 1.0 scope.

### Android signing and versioning

Official APKs use the permanent Android signing identity. Each formal
production candidate has a unique increasing build number. Publish the
exact qualified APK with its SHA-256 checksum and corresponding tagged source.
The procedures are described in [Android release signing](development/android-release-signing.md)
and [project-wide release versioning](../AGENTS.md#project-wide-release-versioning).
The Release 1.0 test results and candidate provenance are in
[Android release qualification](development/android-release-qualification.md).

## 1. Purpose and success criteria

Make Open Auto Teleprompter available as a credible, usable, discoverable open-source project. Serve two overlapping audiences:

1. **Presenters, videographers and other users:** understand the benefit, install the software, set it up, use it confidently, and report problems.
2. **Flutter/Dart and speech-technology developers:** understand the architecture, reproduce a build, assess dependencies, provide feedback and learn from the project's engineering decisions.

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
- Compatible USB microphones, including wireless microphones with USB receivers; direct Bluetooth microphones on compatible Android 12+ devices. State specific tested models and operating-system versions.
- Local speech recognition using sherpa-onnx, with Silero VAD as part of the following system.
- Handling of technical terms/initialisms through contextual script-derived hotwords.
- Resilience when recognition is temporarily uncertain, including reading-rate-based fallback behaviour.
- Markdown and plain-text teleprompter scripts; presentation of headings and non-spoken stage directions.
- Adjustable display size/width, mirror mode and optional current-word indication.
- Manual repositioning, pause/resume and simplified distraction-free running UI.
- UI language and script-recognition language options; state exact tested language support.

These are **candidate claims**, not a final verified release feature list. 

## 3. Release blockers

### Presentation architecture — legacy issue 42 and legacy issue 41

Normal opaque presentation is the cross-platform default. Android optional transparent overlay (legacy issue 42) and application navigation (legacy issue 41) are implemented and merged; Oppo release-build acceptance passed. Shared recognition session, direct header activation, hide to a movable floating application icon (accepted in legacy issue 47) and return to normal presentation are supported. Camera apps must release microphone capture for teleprompter use. Do not claim universal camera compatibility. Samsung production overlay acceptance passed under legacy issue 15; final exact publication artifact remains subject to #1. iOS presentation alternatives remain open under #20; no iOS overlay or PiP claim for Android 1.0. See [fault-injection evidence](ISSUE_42_OVERLAY_FAULT_INJECTION.md).


### First-launch permission readiness — legacy issue 46

All applicable Android permissions are mandatory at initial setup, before script selection. Overlay use remains optional, but its permission is required on supported devices. Actual OS grants determine readiness; Settings provides permission review and existing defensive recovery checks are retained. Oppo device acceptance passed, including clean installation, revocation and regrant, temporary microphone access, English/French presentation, overlay and notification appearance/Stop action (#21). The user guide documents Android's special-access settings navigation; demonstrate this in the detailed usage tutorial, rather than requiring additional implementation. legacy issue 46 is closed; production first-launch acceptance also passed on both reference devices under legacy issue 15. Operational microphone interruption recovery and alerts were addressed in closed legacy issue 45.

### Licensing and third-party redistribution — legacy issue 14

The project licence is **GPL-3.0-or-later**, with the project copyright notice `Copyright (C) 2026 Rhys Lewis`. Complete a proportionate compatibility and attribution audit for production Dart/Android dependencies, sherpa-onnx **2.0.2** and its native components, Silero VAD, and the English/French speech models and vocabularies. A release APK and generated Flutter notices have already been inspected. Address any restrictive licence or missing required notice, prepare supplementary third-party notices and user-facing attribution. **Do not make the repository public or approve Release 1.0 until this audit is complete.**

### Scope, packaging and installation — legacy issue 15

Production signing, key recovery inspection, versioned candidate archiving, fresh installation and same-key updates are qualified on the Oppo Find X9 Pro (Android 17) and Samsung Galaxy Note 20 Ultra 5G (Android 13), both ARM64. Both devices passed 19 fresh-install and 15 update functional checks (68/68 combined); ordinary Android package-installer fresh installation and update passed on the Galaxy Note 20 Ultra 5G.

Additional acceptance on 2026-12-03 used the archived signed 1.0.0+3 candidate on a Samsung Galaxy Note 9 (SM-N960F), Android 10/API 29, ARM64. All 36 applicable manual checks passed; English and French model acquisition, speech following, rotation and offline operation were validated. The transparent overlay is unavailable by design, and its permissions and controls were correctly omitted. External microphones were not tested during this +3 acceptance session. Subsequent +4 qualification confirmed operation and recovery with the built-in microphone, RØDE Wireless PRO and DJI Mic 2 USB receivers. The 2026-12-23 supplementary direct Bluetooth test paired the DJI Mic 2 but did not deliver usable microphone audio on the Note 9. Release 1.0.0 direct Bluetooth support is scoped to compatible Android 12+ devices (verified on Android 13 and 17); investigation of legacy Android Bluetooth routing is deferred to [#25](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/25). Android 7–9 remain outside physical-device test evidence; the minimum installation SDK remains 24. See [qualification and support matrix](development/android-release-qualification.md) and [installation, updates and first-run instructions](user/getting-started/android.md). The release tracker records the remaining acceptance and publication tasks.

### README and feature summary — [#5](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/5)

Replace the placeholder root README. Lead with a plain-language benefit statement and strong physical-setup visual or real demo. Include a short verified feature list, current platform/language support, installation, quick start, documentation link, privacy summary, licence, known limitations, help and contributions. Reuse wording consistently across launch copy.

### User guide and screenshots — [#6](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/6)

Reuse the existing guide in `documentation/user/` and `documentation/SCREENSHOT_PLAN.md`. Zensical is the supported generator (`zensical.toml` and `documentation/tools/build_user_guide.py`), following the accepted online and offline evaluations under #6. The maintainer confirmed offline navigation and search without networking and accepted the browser's raw-text display of local sample downloads. Review accuracy against the final UI, build and preview the guide, publish a web-accessible guide (GitHub Pages) after approval and verify links/mobile usability. Review bundled external documentation assets for redistribution before distribution.

The [2 December script-picker investigation](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/6#issuecomment-8040069653) reproduced empty Android system picker directories independently of the app during concurrent MacDroid storage access on the Oppo. After disconnecting MacDroid and restoring picker access, all nine soft-launch scripts loaded and followed speech successfully. The underlying mechanism was not established; no application change or new candidate was indicated. The guide explains safe unmounting, retrying and restarting the phone if necessary. Separate older-Android picker guidance explains enabling Show internal storage, validated on the Note 9.

### Contributor/privacy/repository readiness — [#7](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/7)

Provide clear reproducible developer setup, issue reporting conventions, credit/attribution and a privacy statement verified against real app behaviour (audio, telemetry, model downloads, network activity).

For the initial public release, development of the official repository remains maintainer-controlled. Keep GitHub Issues enabled for bug reports and constructive feedback, leave Discussions disabled, restrict pull request creation to collaborators with authorised write access or higher, and do not invite external contributors. Public forking and modification under the project licence remain permitted. Explain this policy in the root README. Defer a full contributor guide and community contribution process until the maintainer explicitly decides to open contributions. Before changing visibility, verify repository access and feature settings under #7; this policy does not authorise publication. Check tracked files and history as appropriate for secrets, logs, private assets or other publication hazards. Add security/reporting guidance appropriate to project scale.

## 4. Launch enhancements (not automatically release blockers)

### Product demonstration — [#8](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/8)

Android 1.0 soft-launch video; duration to be decided during planning. Announce GitHub and APK, invite feedback and iOS interest. Multicamera brief: studio teleprompter setup filmed with Pocket 4P; demonstrate teleprompter over OpenCine on Pocket 4P and Note 20, filmed with Pocket 3. Available cameras: Canon R5 Mk II, Pocket 4P, Pocket 3 and Oppo. Confirm exact camera/host combinations and audio routing in shot planning. Start with a camera/physical teleprompter demonstration and the voice-following benefit. Then show script loading, pacing/pauses, controls, display adjustment, installation and guide links. Produce a captioned 20–30 second excerpt usable on the README and for announcements. Capture at least one strong still photograph of the complete camera/teleprompter setup.

### Development story — [#9](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/9)

A separate developer-facing video: initial problem; why Flutter/on-device ASR; acronym/hotword failures; matching robustness; VAD; reading-rate fallback; non-spoken passages; shift to velocity-controlled scrolling; tests and trade-offs. Illustrate with code excerpts, logs, diagrams and real demonstrations where relevant. Credit software/model projects. Explain tested results and known limitations honestly.

### Announcements and distribution — [#10](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/10)

**Canonical destination:** public GitHub repository, polished README, hosted guide and release downloads.

**Phase 1 — initial public release (agreed 2026-12-26):** Proceed during the holiday period once the maintainer explicitly approves publication, without waiting for a wider January promotional campaign. Under #1, make the canonical repository public, publish the exact qualified Android release and deploy the user guide. Verify public access, corresponding source, APK and checksums, sample downloads and guide links before promoting the application. Then make the accepted full YouTube demonstration public, followed by the accepted 43-second Short; verify their destinations and the Short's Related video link. Publish the same vertical SDR master as a Reel on the public Izoard Photo Video Facebook profile. Do not use the maintainer's personal Facebook profile. Observe early feedback and address any distribution or installation issues before widening promotion. No date, scheduled publication or visibility change is authorised by this decision.

**Phase 2 — wider promotion:** In early January 2027, review initial feedback and select relevant video-production, filmmaking, camera-specific and creator communities, including suitable Facebook groups and forums. Tailor the wording to each audience, check current rules and obtain any required moderator approval before posting. YouTube Community posts are optional later outreach, not a Phase 1 requirement. Consider French-language outreach where appropriate. User-facing copy should focus on the problem and demonstrated benefit, not a wall of technical features.

**Candidate developer audiences:** Flutter/Dart communities and forums, appropriate open-source channels, and perhaps Show HN (subject to applicable rules at the time). The development-story video is the strongest technical outreach asset.

**Possible later distribution:** assess F-Droid eligibility, reproducible builds, licences and model/dependency inclusion. Do not imply listing is guaranteed.

For every channel, check current submission/self-promotion rules immediately before posting. Reuse the approved main-film wording and the proposed Facebook Reel copy in [Android 1.0 launch assets](production/android-1.0-soft-launch/LAUNCH_ASSETS.md), adapting the message and links to each audience. Avoid simultaneous copy-paste announcements that ignore each community's interests. Track publication tasks, rule checks, post links and feedback in #10; technical publication gates remain in #1.

## 5. Post-release work — [#11](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/11)

Before launch, establish a feedback entry point and means to express iOS interest. Prepare bug-report guidance and an issue triage approach; collect installation difficulties, device compatibility reports and tracking failures; update known limitations and the guide; review what merits a patch release or a subsequent roadmap issue. Avoid promising unsupported support response times.

## 6. Dependencies and recommended sequence

1. **First:** resolve licensing/permissions (legacy issue 14) and establish exact support/release distribution scope (legacy issue 15).
2. Build the reusable public-facing foundation: feature inventory and README (#5), guide and screenshots (#6), repository and contributor/privacy readiness (#7).
3. Prepare the Android soft-launch product demo (#8); this can begin immediately in parallel with release preparation. The development-story video (#9) is valuable, but should not hold up a safe, usable release.
4. Finalise launch announcements and audience-specific links (#10).
5. With **explicit maintainer approval**, change repository visibility and publish the tagged release, documentation and approved announcements. No automatic publication is authorised by this plan.
6. Maintain feedback/triage (#11).

Tasks can overlap where helpful. Keep unresolved decisions as checkboxes in their issues. Record changes to strategy here, and implementation detail in the corresponding issue.

## 7. Release acceptance

[Issue #1](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/1)
tracks the release blockers, final candidate checks and publication approval.
Use the linked issues for individual acceptance tasks and the
[licensing procedure](RELEASE_LICENSING_CHECKLIST.md) for release licence review.

## 8. Decision log

Issue identifiers in the dated entries below refer to the original development repository and are retained for historical context.

| Date | Decision or open question | Status |
| --- | --- | --- |
| 2026-11-19 | Manage the launch with master legacy issue 13, linked legacy issues 14–22 and this plan | Agreed |
| 2026-11-19 | Treat licensing, usable distribution and honest support/documentation as release gates; videos as enhancements | Working plan |
| 2026-11-19 | Use the existing MkDocs user guide as a starting point rather than rewriting it from scratch | Working plan |
| 2026-12-17 | Adopt Zensical 0.1.6 with the Classic theme after successful online evaluation; preserve existing guide content and downloads | Accepted; online and offline functional qualification passed 2026-12-17 |
| 2026-11-19 | Platform coverage, model redistribution evidence, package signing and public launch date | Open |
| 2026-11-19 | Consider a GitHub milestone named “Public Release 1.0”; connector cannot create milestones | Optional manual setup |
| 2026-11-22 | License original project code under `GPL-3.0-or-later`; use `Copyright (C) 2026 Rhys Lewis` | Agreed |
| 2026-11-22 | Restart legacy issue 14 from current `main`; preserve the old diverged audit branch and re-audit sherpa-onnx 2.0.2, both speech models and the actual Android release binary | Agreed |
| 2026-11-24 | Legacy issue 40 device tests: English recognition passed on Oppo built-in, RØDE Wireless PRO USB, DJI Mic 2 USB and direct Bluetooth; French passed with RØDE USB (log verified) and both DJI paths (maintainer field tests). Scope evidence to Oppo Find X9 Pro Android 17, not all Android hardware. USB receiver disconnect/recovery is out of scope. | Validated; documentation on legacy issue 40 branch, awaiting merge |

| 2026-11-24 | Select optional Android transparent overlay (legacy issue 42), normal opaque default on both platforms, capability-aware menu (legacy issue 41); discontinue PiP (legacy issue 27) for Release 1 | Agreed; production validation pending |

| 2026-11-28 | Stable Android 1.0.0 via GitHub APK soft launch; iOS targets 1.1.0 with PiP experiment legacy issue 43; no dependency on iOS for Android publication | Agreed; release preparation pending |

| 2026-12-01 | Adopt permanent Android signing key and portable signing interface; preserve official signing identity across updates | Key verified and backup recovery inspection passed; signing mechanism accepted; device qualification pending |

| 2026-12-01 | Adopt a single increasing production candidate build number across releases and platforms; promote exact accepted artifact | Agreed; first formal candidate 1.0.0+2 |

| 2026-12-01 | Complete legacy issue 15 production fresh-install and update qualification on both reference phones; verify consumer installer on Samsung | 68/68 device functional checks passed; consumer install/update accepted; documentation approval and final publication qualification remain |

## 9. Working practices

Follow `AGENTS.md`: dedicated issue branches; avoid direct pushes to `main`; the maintainer reviews and merges locally. The release plan is descriptive coordination material, not an exception to development or publication approvals. Every completed issue should record outcomes and update this plan if any assumptions or decisions changed.
