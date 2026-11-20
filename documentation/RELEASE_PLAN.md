# Auto Teleprompter — Public Release 1.0 Plan

**Status:** Planning. This document is a working launch plan  
**Milestone:** [Public Release 1.0](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/milestone/1)  
**Parent tracker:** [Issue #13](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/13)  
**Ownership:** The maintainer approves release scope, licensing, publication and announcements.  
**Last reviewed:** 2026-11-20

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

### Licensing and third-party redistribution — [#14](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/14)

The selected project licence is **GPL-3.0-or-later**, pending final compliance review and publication. Issue #23 is complete: both ONNX models download at runtime, with pinned checksums; the small `bpe.vocab` remains bundled. Audit first- and third-party assets, code and transitive dependencies, particularly sherpa-onnx, Silero VAD, the specific streaming Zipformer model and vocabulary, downloadable weights and any fonts/media. See [licensing audit](LICENSING_AUDIT.md). Document attribution, source links, copyright notices and whether models may be bundled or downloaded. **Do not make the repository public or redistribute models on assumptions.**

### Multilingual speech recognition — [#24](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/24)

**Release blocker and next implementation issue.** Establish a language-to-model registry, preserve English operation, and integrate and field-test a French streaming ASR model. The release goal is **English and French speech following for teleprompter scripts**, independently of the application's interface languages. Reuse the language-independent Silero VAD. Complete this before the final model provenance and redistribution sign-off under #14; #14 remains open while #24 is implemented.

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

1. **First:** implement language-aware speech recognition and French model support (#24), then finish the licensing/permissions audit of both actual models (#14), and establish exact distribution/support scope (#15).
2. Build the reusable public-facing foundation: feature inventory and README (#16), guide and screenshots (#17), repository and contributor/privacy readiness (#18).
3. Prepare the product demo (#19). The development-story video (#20) is valuable, but should not hold up a safe, usable release.
4. Finalise launch announcements and audience-specific links (#21).
5. With **explicit maintainer approval**, change repository visibility and publish the tagged release, documentation and approved announcements. No automatic publication is authorised by this plan.
6. Maintain feedback/triage (#22).

Tasks can overlap where helpful. Keep unresolved decisions as checkboxes in their issues. Record changes to strategy here, and implementation detail in the corresponding issue.

## 7. Release checklist

- [ ] English and French teleprompter-script speech recognition implemented and validated independently of interface language (#24).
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
| 2026-11-19 | Selected GPL-3.0-or-later for original application code; release-specific attribution and compatibility audit #14 still in progress | Agreed, audit open |
| 2026-11-19 | Both ASR and Silero VAD models download at runtime with pinned integrity checks and configurable HTTPS sources (issue #23); clean-install/device validation passed | Implemented; final APK licence/provenance audit outstanding |
| 2026-11-20 | Require English and French teleprompter-script speech recognition in 1.0; implement model registry under #24 before completing #14; UI language is a separate capability | Agreed; implementation open |
| 2026-11-19 | Platform coverage, package signing and public launch date | Open |
| 2026-11-19 | Created the Public Release 1.0 milestone and assigned release issues | Completed |

## 9. Working practices

Follow `AGENTS.md`: dedicated issue branches; avoid direct pushes to `main`; the maintainer reviews and merges locally. The release plan is descriptive coordination material, not an exception to development or publication approvals. Every completed issue should record outcomes and update this plan if any assumptions or decisions changed.
