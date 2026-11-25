# Auto Teleprompter — Public Release 1.0 Plan

**Status:** Planning. This document is a working launch plan  
**Milestone:** [Public Release 1.0](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/milestone/1)  
**Parent tracker:** [Issue #13](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/13)  
**Ownership:** The maintainer approves release scope, licensing, publication and announcements.  
**Last reviewed:** 2026-11-25

## 1. Purpose and success criteria

Make Auto Teleprompter available as a credible, usable, discoverable open-source project. Serve two overlapping audiences:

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
- Cross platform support; state specific, tested platforms for initial launch, likely to be Android and iOS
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

Normal opaque presentation is the default on Android and iOS. Optional full-screen transparent Android presentation is a Release 1 blocker, subject to production hardening and device validation. Use a shared session and renderer; hide to a compact restore control for camera access. Camera apps must release the microphone when audio is disabled. Complete #42 before #41 application-level navigation, including capability-aware controls and persistent display preferences. No PiP or integrated camera recording in Release 1; preserve the unmerged #27 experiment. Do not claim iOS overlay support or universal camera compatibility.

As of 25 November, overlay functionality, opacity, localisation, normal lifecycle and injected shutdown failures have been validated on the reference Oppo. User-guide overlay and privacy drafts are in place; final sustained recording, external microphone, French recognition, orientation, screen-lock and release-build qualification remain open. Review navigation and screenshots after #41 and complete the publication privacy review under #18. See [fault-injection evidence](ISSUE_42_OVERLAY_FAULT_INJECTION.md).


### Licensing and third-party redistribution — [#14](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/14)

The project licence is **GPL-3.0-or-later**, with the project copyright notice `Copyright (C) 2026 Rhys Lewis`. Complete a proportionate compatibility and attribution audit for production Dart/Android dependencies, sherpa-onnx **2.0.2** and its native components, Silero VAD, and the English/French speech models and vocabularies. A release APK and generated Flutter notices have already been inspected. Address any restrictive licence or missing required notice, prepare supplementary third-party notices and user-facing attribution. **Do not make the repository public or approve Release 1.0 until this audit is complete.**

### Scope, packaging and installation — [#15](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15)

Decide what Release 1.0 promises (Android device/OS coverage; interface and recognition languages; microphone paths; tested versus experimental configurations). Produce a versioned, reproducible GitHub Release with a build users can install without setting up Flutter; establish APK signing/key custody and release tests. Document how required models are obtained, network requirements and first-run setup.

### README and feature summary — [#16](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/16)

Replace the placeholder root README. Lead with a plain-language benefit statement and strong physical-setup visual or real demo. Include a short verified feature list, current platform/language support, installation, quick start, documentation link, privacy summary, licence, known limitations, help and contributions. Reuse wording consistently across launch copy.

### User guide and screenshots — [#17](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/17)

Reuse the existing guide in `documentation/user/`, `mkdocs-user.yml` and `documentation/SCREENSHOT_PLAN.md`. Review accuracy against the final UI, especially revised navigation/menu flows. Add consistent real screenshots, build and preview MkDocs, publish a web-accessible guide (GitHub Pages is a candidate) and verify links/mobile usability. Keep the local offline build available.

### Contributor/privacy/repository readiness — [#18](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/18)

Provide clear reproducible developer setup, `CONTRIBUTING.md`, issue reporting conventions, credit/attribution and a privacy statement verified against real app behaviour (audio, telemetry, model downloads, network activity). Check tracked files and history as appropriate for secrets, logs, private assets or other publication hazards. Add security/reporting guidance appropriate to project scale.

## 4. Launch enhancements (not automatically release blockers)

### Product demonstration — [#19](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/19)

A short user-facing video (working target 4–6 minutes). Start with a camera/physical teleprompter demonstration and the voice-following benefit. Then show script loading, pacing/pauses, controls, display adjustment, installation and guide links. Produce a captioned 20–30 second excerpt usable on the README and for announcements. Capture at least one strong still photograph of the complete camera/teleprompter setup.

### Development story — [#20](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/20)

A separate developer-facing video: initial problem; why Flutter/on-device ASR; acronym/hotword failures; matching robustness; VAD; reading-rate fallback; non-spoken passages; shift to velocity-controlled scrolling; tests and trade-offs. Illustrate with code excerpts, logs, diagrams and real demonstrations where relevant. Credit software/model projects. Explain tested results and known limitations honestly.

### Announcements and distribution — [#21](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/21)

**Canonical destination:** public GitHub repository, polished README, hosted guide and release downloads.

**Candidate user audiences:** YouTube viewers and relevant video-production, filmmaking and creator communities. User-facing copy should focus on the problem and visible benefit, not a wall of technical features.

**Candidate developer audiences:** Flutter/Dart communities and forums, appropriate open-source channels, and perhaps Show HN (subject to applicable rules at the time). The development-story video is the strongest technical outreach asset.

**Possible later distribution:** assess F-Droid eligibility, reproducible builds, licences and model/dependency inclusion. Do not imply listing is guaranteed.

For every channel, check current submission/self-promotion rules immediately before posting. Prepare a reusable short post, a more detailed launch announcement, a feature summary and links. Avoid simultaneous copy-paste announcements that ignore each community's interests.

## 5. Post-release work — [#22](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/22)

Prepare bug-report guidance and an issue triage approach; collect installation difficulties, device compatibility reports and tracking failures; update known limitations and the guide; review what merits a patch release or a subsequent roadmap issue. Avoid promising unsupported support response times.

## 6. Dependencies and recommended sequence

1. **First:** resolve licensing/permissions (#14) and establish exact support/release distribution scope (#15).
2. Build the reusable public-facing foundation: feature inventory and README (#16), guide and screenshots (#17), repository and contributor/privacy readiness (#18).
3. Prepare the product demo (#19). The development-story video (#20) is valuable, but should not hold up a safe, usable release.
4. Finalise launch announcements and audience-specific links (#21).
5. With **explicit maintainer approval**, change repository visibility and publish the tagged release, documentation and approved announcements. No automatic publication is authorised by this plan.
6. Maintain feedback/triage (#22).

Tasks can overlap where helpful. Keep unresolved decisions as checkboxes in their issues. Record changes to strategy here, and implementation detail in the corresponding issue.

## 7. Release checklist

- [ ] Project licence selected and published; redistribution audit complete.
- [ ] Third-party notices and model/source rights accounted for.
- [ ] Supported and untested configurations clearly labelled.
- [ ] Versioned installable release tested by a non-developer workflow.
- [ ] Signed package and keys handled appropriately.
- [ ] Install/model-download and first-run instructions tested.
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

## 9. Working practices

Follow `AGENTS.md`: dedicated issue branches; avoid direct pushes to `main`; the maintainer reviews and merges locally. The release plan is descriptive coordination material, not an exception to development or publication approvals. Every completed issue should record outcomes and update this plan if any assumptions or decisions changed.
