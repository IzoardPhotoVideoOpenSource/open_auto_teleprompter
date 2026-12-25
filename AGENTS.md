# AGENTS.md — Open Auto Teleprompter

Guidance for AI coding assistants and human contributors working in this repository. Read this file and inspect the **current code and relevant GitHub issue** before proposing or making changes. Do not treat a previous conversation or an issue's proposed design as proof of the current implementation.

## Project at a glance

- Flutter/Dart application for a speech-following teleprompter, currently developed and device-tested primarily on Android.
- Speech recognition uses sherpa-onnx streaming Zipformer with teleprompter-script-derived hotwords. Audio capture uses the Flutter `record` package.
- The app has separate concerns for audio capture and speech recognition (`lib/speech/`), teleprompter-script parsing and matching (`lib/models/`, `lib/matching/`, and related files), and presentation/scrolling (`lib/teleprompter/`).
- Silero VAD is required for speech following and speech-engine preparation. The velocity-controlled follower uses VAD to stop at pauses and to advance through stage directions at confirmed passage boundaries; it must not gate recognizer audio or directly modify the confirmed matcher position.
- Speech following uses velocity-controlled scrolling. Transport seeks and manual finger-scrolling have distinct interactions but share a word-positioning mechanism that synchronises the matcher and current-word indicator, aligning the selected word with the reading row. The design and field-validation history is retained as legacy issues 7 and 9; further architecture documentation is tracked in [Issue #4](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/4).

## Permanent project identity

- The public-facing product name is **Open Auto Teleprompter** (including spaces and capitalisation). Use this name in application labels, localised UI, notifications, user documentation and release materials. Generic descriptions such as automatic teleprompter remain appropriate.
- Use `com.izoardphoto.openautoteleprompter` for the Android application ID and our Java namespace, Apple application bundle identifiers, and Linux application ID. Use matching subordinate identifiers for test bundles and namespaced platform channels. The Dart package name is `open_auto_teleprompter`; desktop executable identifiers use the same underscore-separated form where appropriate.
- Preserve the permanent application IDs and production signing identity across public updates. Changes require explicit maintainer approval and assessment of installation/update compatibility.
- Do not rename internal classes or historical evidence solely for branding; preserve accurate historical identifiers in test records and experiment branches. The canonical GitHub repository is `IzoardPhotoVideoOpenSource/open_auto_teleprompter`. An independent replacement was created with that name on 2026-12-24 and populated with the verified rewritten history and open issues. Use current issue numbers and the canonical repository in new links. Legacy issue identifiers refer to the original private repository's historical work and are not links to current issues; preserve historical source revisions, evidence and existing branch names where necessary. Further renaming requires maintainer approval.
- See the [release plan](documentation/RELEASE_PLAN.md#product-identity-agreed-2026-12-01) for the naming decision and dated preliminary name-conflict review (legacy issue 15). Platform identifiers alone do not establish platform support or authorise publication.

## Source of truth and scope

1. Inspect the actual source files, tests, package configuration and relevant documentation before editing.
2. Read the current GitHub issue for the problem, constraints, acceptance criteria and agreed design. Keep issue-specific implementation plans in issues, not in this file.
3. Make the smallest coherent change that addresses the issue. Do not bundle unrelated refactoring, dependencies, audio-device work or UI redesigns.
4. Preserve existing behaviour and compatibility unless the issue explicitly calls for a change. When experimenting with a replacement architecture, retain a practical comparison/rollback route until it is validated.
5. Record meaningful architectural decisions and any changed user-facing behaviour in the issue and relevant documentation. Check existing user documentation for descriptions made obsolete by a change.

## Git and collaboration workflow

- Work on a **dedicated feature branch** named for its current GitHub issue. Existing pre-migration branches may retain their historical names until merged or retired. **Never commit or push directly to `main`.**
- **Default workflow: the assistant edits and commits implementation and test changes to the shared issue branch through the GitHub connection.** The maintainer fetches/pulls those commits to the Mac, reviews the diffs in VS Code, and performs local validation. Complete-file ZIP transfers are a fallback, not the normal route.
- The maintainer remains responsible for deciding what is accepted, running local and device tests, and **merging the finished branch into `main`**. The preferred completion path is a local `git merge --ff-only` from an up-to-date `main`, followed by pushing `main`, deleting the merged feature branch locally and remotely, and closing the GitHub issue as completed. Do not create or merge a pull request without an explicit request.
- The assistant may push focused fixes to the issue branch after agreeing the change with the maintainer; the maintainer may also make and push local corrections, documentation, test assets or formatting commits on that branch. **Coordinate before editing the same file concurrently**; inspect the latest branch before every remote update.
- Make **small, descriptive, reviewable commits**, preferably separating implementation, regression tests, documentation and formatting-only changes. Prefer chaining dependent terminal commands with `&&` so subsequent commands stop if an earlier step fails. Never rewrite published branch history or force-push without explicit agreement.
- In VS Code, use **Source Control Graph** to inspect a single commit's changes or compare the branch against `main` (prefer the merge base for the sum of changes introduced by the branch). Review formatting-only commits separately to avoid obscuring functional edits.
- Before pulling remote changes, run `git status`. If local edits exist, commit them if validated or **stash them before `git pull --ff-only`**. Restore a stash only after pulling and inspect for conflicts; do not discard potentially substantive local changes.
- When modifying localisation resources (`lib/l10n/*.arb`), explicitly run `flutter gen-l10n` using the project Flutter SDK. Review generated changes and commit the generated localisation files along with the resource changes (or as a follow-up commit if regeneration is performed locally). Do not treat manually approximated generated output as final.
- **Defer routine `dart format` until merge preparation.** After implementation changes, run `flutter analyze --no-fatal-infos` and `flutter test`; do not create formatting-only commits after every update. Before merging, format application and test code with `dart format lib test`, inspect the diff for unrelated changes, rerun analysis and tests, and commit the formatting separately. Format earlier only when necessary to address a specific issue.
- The assistant's remote GitHub editing environment may lack Dart and Flutter. **Do not claim formatting, static checks or tests succeeded unless they actually ran.** The maintainer reports the results; the assistant corrects errors on the feature branch, or the maintainer may make simple fixes locally.
- Do not overwrite unrelated changes, mistake a clean remote branch for the maintainer's unpushed edits, or commit ignored locally prepared models and logs.

## Documentation conventions

- For public-facing promotional graphics, videos and editorial materials, follow [branding and editorial identity](documentation/BRANDING.md) and [visual identity and iconography](documentation/ICONOGRAPHY.md). Apply progressively where practical; do not change functional application typography or distribute font files solely for branding.

- Write for the intended reader: users learning to operate the application, developers understanding or maintaining it, and contributors reproducing technical work.
- Explain the purpose of a feature, procedure or test before describing its implementation or results. Use natural technical prose, descriptive headings and tables where they make comparisons easier. Prefer readable paragraphs to compressed lists of clauses.
- Describe what the application does and the conditions it needs to work. Include exclusions, cautions and limitations when they help the reader make a decision or avoid a problem; avoid repeated defensive qualifications.
- Keep release-specific documents focused on the named release. Put roadmap decisions in the relevant planning issue. In compatibility documentation, distinguish general expectations and requirements from actual tested configurations, stating the distinction once and letting the results speak for themselves.
- Keep permanent technical information in its authoritative document. Link to it from release-specific records and repeat only the information needed to understand those records.
- Qualification documents explain the purpose, method, configurations and results of testing, with artifact identifiers and meaningful evidence where relevant. Detailed build diagnostics, experimental history, implementation discussions, outstanding tasks and approval checklists belong in the relevant GitHub issues. Record important practical limitations of a test without narrating the assistant/maintainer collaboration.
- Use GitHub issues as the source of truth for issue status and acceptance tasks. Keep durable procedures (including signing, recovery, licensing and release procedures) in the appropriate technical documentation; link to them rather than maintaining parallel task checklists.
- Use repository-relative Markdown links for local documents and files, and absolute URLs for GitHub issues, external resources and published downloads. Prefer standard Markdown that reads well in VS Code, GitHub and, for the user guide, Zensical. Use headings or separate paragraphs instead of relying on invisible trailing spaces for line breaks; preserve intentional Markdown syntax.
- In the user guide, illustrate on-screen controls with matching local Material Design icons where they help readers identify an action. Use the shared `.app-icon` style and descriptive alternative text; see [Application icons in the guide](documentation/README.md#application-icons-in-the-guide). Keep artwork and attribution current when controls change.
- Review documentation against the current code and test evidence. Check changed links and preview rendered documents where possible. Build the user guide using `python documentation/tools/build_user_guide.py` in the Zensical environment when changing its content. Use `--offline` for the separate offline build; see [documentation build instructions](documentation/README.md). Do not bypass the wrapper because it preserves and verifies the sample-script downloads.
- Use [Android release qualification and compatibility](documentation/development/android-release-qualification.md) as a reference example of the agreed explanatory style. Apply these conventions progressively when working on relevant documentation, not as an unrelated repository-wide rewrite.

## Code and architecture conventions

- Use idiomatic Dart and the existing repository patterns. Avoid introducing a framework or abstraction without a concrete need.
- **Prioritise readiness for recording.** Obtain all applicable mandatory user-granted permissions during initial application setup, before script selection or recording preparation. Avoid permission requests during time-critical presentation activities. Retain defensive permission checks at the point of use. Do not introduce support for alternative permission configurations without an explicit design decision and a demonstrated user need.
- Always use curly braces for Dart control-flow statement bodies (`if`, `else`, `for`, `while`, and `do`), including single-statement bodies and early `return`, `continue` or `break`. Check new and modified code for this convention before committing; do not suppress `curly_braces_in_flow_control_structures`.
- **Prefer non-nullable variables, fields, parameters and return types by default.** Review a nullable declaration for avoidable initialization, ownership or lifecycle ambiguity, but preserve legitimate optional values and platform/API boundaries. A `null` check is a reason to inspect the contract, not inherently a defect.
- Where absence or readiness is meaningful application state, prefer precise lifecycle or result types with valid initialized contents. Do not substitute misleading sentinels, arbitrary defaults, unchecked `!`, or unnecessary `late` declarations merely to eliminate `?`.
- Keep teleprompter-script **selection** separate from **document readiness**. A selected document carries its resolved language as a unit; a document owns its non-nullable immutable content and transitions through explicit lifecycle states. Changing the selected script creates a new session rather than replacing content under an active matcher.
- For identifiers referring to the **teleprompter script**, use explicit names such as `teleprompterScriptDocument` or `teleprompterScriptLanguage` instead of ambiguous generic `script` names. Preserve externally established interfaces when renaming would be disruptive.
- Maintain clear ownership of speech/audio processing, matching/confirmed word position, control decisions and display rendering. Keep control algorithms in separately unit-testable Dart components where practicable, rather than adding substantial logic to a large widget.
- A recognition hypothesis, a confirmed matcher position, a diagnostic estimate and a rendered scroll position are distinct concepts. Do not silently promote speculative diagnostic data to an authoritative position.
- Keep manual repositioning, start/stop, lifecycle changes, microphone selection and normal speech following well-defined. Use bounded, predictable behaviour for any autonomous scrolling or correction.
- Follow existing structured logging conventions (for example `TP_MATCH`, `TP_VAD`, `TP_FOLLOW`, `TP_SCROLL`). Add actionable diagnostic fields without flooding routine logs or printing sensitive data unnecessarily.

## Presentation architecture

- Keep the normal opaque Flutter application as the cross-platform default. Distinguish platform-specific presentation capabilities from the agreed application-wide permission readiness policy; do not request overlay permissions on platforms or devices that do not support the overlay.
- Offer additional native presentation hosts only where supported and explicitly selected. Keep platform capability checks and native window/lifecycle handling separate from shared teleprompter rendering, matching, scrolling and speech processing. Preserve a single session and microphone owner across presentation transitions.
- Represent presentation lifecycle with explicit states; distinguish intentionally visible presentations, paused or hidden presentations and terminal shutdown. Release microphone capture and stop scrolling when genuinely hidden or closed; preserve intentional pauses and script position. Do not circumvent platform permission or audio arbitration rules.
- Do not introduce duplicate renderers or substantial platform-specific functionality solely for feature parity. Record platform-specific decisions and verified compatibility in the relevant issue and documentation.

## Tests and local validation

- Add focused unit tests for new policies and regression tests for changed behaviour, especially pauses, recognition gaps, recovery, bounds and lifecycle transitions.
- **The assistant's execution environment may not have the Dart/Flutter toolchain.** Do not imply that source edits have been formatted, compiled or tested unless the corresponding commands were actually run. If a formatter is unavailable, identify the files as unverified; the maintainer formats when preparing to merge.
- After pulling assistant commits, the maintainer runs `flutter analyze --no-fatal-infos` and `flutter test` on the Mac, saving the results in the ignored `BuildLogs/flutter-analyze.log` and `BuildLogs/flutter-tests.log` files. Use `mkdir -p BuildLogs && flutter analyze --no-fatal-infos > BuildLogs/flutter-analyze.log 2>&1 && flutter test > BuildLogs/flutter-tests.log 2>&1` to capture these results. Defer routine formatting to merge preparation; use `dart format lib test`, inspect the formatter diff, commit formatting-only changes separately, and rerun checks before merging. Informational diagnostics remain visible and must be reviewed; warnings and errors remain fatal. Fix and re-run failing checks before device testing or merging.
- Device validation is performed by the maintainer on their development Mac and Android phone; results and logs are shared for review. Log captures may be kept locally under `ErrorLogs/` (ignored by Git). Use one reusable runtime log filename per development stage and device, rather than separate files for each test; retain separate captures only when comparison or investigation requires it. Include the target device and log filename in device run commands.
- Representative testing must extend beyond a single diagnostic teleprompter script. Include ordinary prose, specialist terms/initialisms, different speaking rates, short and long pauses, and available microphone paths when relevant.
- Prefer measurable behaviours (match freshness, confirmed word, VAD state, scrolling velocity/offset and recovery) alongside human assessment of whether the text remains comfortable to read.

### Fault-injection testing

- Prefer automated fault injection through production interfaces and simulated dependencies where practical.
- When device-level validation requires deliberately defective application code, isolate it on a separately named, issue-specific fault-injection branch. Record its exact production base and test commit, injected faults, build parameters, expected outcomes and observed evidence.
- **Never merge a fault-injection branch or its deliberate faults into a production branch, and never distribute binaries built from it.** Use controlled development devices and avoid valuable recordings or unsaved work during destructive tests.
- Restore and reinstall a normal build from the production branch after testing; confirm normal operation with a regression test. Record any limitations of the evidence separately from expected platform behaviour.
- Retain useful fault-injection branches as historical, reproducible test fixtures, exempt from routine merged-branch deletion. They are not maintained production branches. Review the current implementation and create a fresh isolated test branch when revalidation against newer production code is needed.

## Files, dependencies and distribution

- **Distinguish build-time SDK requirements from runtime compatibility.** Maintain Android compile, target and minimum SDK versions as separate concerns. Increasing the compile SDK to satisfy a dependency must not automatically increase the minimum or target SDK. Review changes inherited from Flutter upgrades. Document build prerequisites, feature-specific runtime requirements and verified device compatibility separately. Do not equate installability with validated support. See [Android build requirements](documentation/development/android-build-requirements.md).
- Respect `.gitignore`, existing model preparation scripts and model licensing. In particular, `assets/vad/silero_vad.onnx` is a locally prepared required model; **do not commit or redistribute it** without checking its licence and obtaining the maintainer's approval. See `assets/vad/README.md`.
- Do not replace speech models, change hotword configuration or introduce new platform-specific audio handling without issue scope and evidence.
- Treat speech-recognition and VAD models as **versioned, tested application dependencies**, not user-configurable providers. Approved model identities, source URLs, required files, checksums, recognition configuration and provenance belong in application code; changing the model or its source requires review, regression/device testing and an application release. Do not expose arbitrary model download URLs or model replacement in Advanced settings without an explicitly designed and validated extensibility feature.
- Resolve the effective teleprompter-script language tag through an **explicit many-to-one language-to-model registry**. Several language tags (for example `en-GB` and `en-US`) may share one installed recogniser model. Do not infer download URLs or file names from language tags. Keep interface localisation independent from script-recognition language and reuse language-independent VAD.
- Avoid committing test logs, generated build outputs, secrets, machine-specific paths or unnecessary large binaries.
- Documentation should distinguish the current implemented behaviour from proposed features. The main README may be incomplete; verify against code and tests.

## Project-wide release versioning

- Maintain one committed version in `pubspec.yaml`, in the form `major.minor.patch+build`. The public version identifies the intended release; the positive integer build number identifies a formal production candidate source revision. The Git commit identifies individual development revisions.
- Set the intended public version at the start of a release cycle. Allocate a new, strictly increasing project-wide build number for each distinct production candidate, regardless of public version or platform. Never reset the counter, reuse an allocated candidate number for a different source revision, or regress it when switching release branches. Coordinate allocation with the maintainer.
- Maintain a shared allocation record in the relevant release tracker, including reserved build numbers on concurrent branches. For an emergency maintenance release, branch from the affected published tag, allocate the next globally unused build number, qualify the fix and publish only with maintainer approval. Forward-port the fix into active development branches without reverting their intended public versions; allocate a fresh higher build number for their next formal candidate. Do not publish a candidate whose build number is lower than or equal to a newer already-published build for the same platform/application identity. Rebuild and requalify it with a fresh number instead. Preserve the existing no-direct-main and maintainer-controlled merge policy.
- Routine debug, profile, experimental and release-mode development builds inherit the version metadata but do not allocate a new build number. Do not automatically increment on every build. Commit version changes deliberately before producing the formal candidate. Coordinated builds for different platforms from the same candidate revision may share its number.
- Use the committed version for production candidates; do not silently override it with build flags. Verify the packaged version metadata and record the exact source revision, platform/toolchain, signer where applicable and artifact checksum. Retain candidate artifacts separately under the Git-ignored `DevelopmentResources/ReleaseCandidates/<full-version>/` directory, with checksums and build provenance, so subsequent builds cannot overwrite them. Verify the archived bytes against the checksum of the inspected APK; never overwrite a retained candidate or regenerate its recorded source revision from a later branch HEAD. See the Android signing document for the archive procedure.
- Publish the exact accepted candidate binary without rebuilding or renumbering it. Public release names, Git tags (for example `v1.0.0`) and public APK filenames omit the build suffix; technical provenance records the full version including build number. Tag the corresponding source revision only with explicit maintainer approval.
- A common monotonically increasing build sequence accommodates Android update ordering and future Apple platform builds. It does not imply support for any unqualified platform. See [release plan](documentation/RELEASE_PLAN.md) and [Android signing and qualification](documentation/development/android-release-signing.md).

## Android production signing

- The permanent Android release signing identity was established on 2026-12-01 under legacy issue 15. See [Android release signing and key custody](documentation/development/android-release-signing.md) for the public certificate fingerprint, custody policy, build interface and release acceptance gates.
- Preserve the Android application ID and production signing key across updates. Never replace the key, alter the signing identity or publish a differently signed APK under the official release identity without explicit maintainer approval and an update-compatibility assessment.
- Keep private keys, keystores, passwords and machine-specific paths outside the repository, including private branches, issues, build logs and release assets. The public certificate fingerprint is not secret. Maintain recoverable, independently protected backups of the keystore and credential; confirm recovery rather than relying on backup status alone.
- Production release builds must require explicit valid signing credentials, with no fallback to debug signing or unsigned artifacts. Use a platform-independent build interface; local password-manager integration is optional maintainer tooling, not an application or build dependency. Ordinary debug builds must remain usable without production secrets. Contributors must use their own keys, not the official private key.
- Verify the actual release APK signature, application ID, version and expected certificate fingerprint before distribution. Validate a same-key, increasing-version-code update on devices and record the exact released artifact and source revision. Key inspection alone is not release acceptance.

## Release licensing

- Before every public source or binary release, follow
  [documentation/RELEASE_LICENSING_CHECKLIST.md](documentation/RELEASE_LICENSING_CHECKLIST.md),
  reconcile updated package/native/model notices, test offline licence access
  in the release build and record maintainer sign-off for the exact commit/tag.
- Keep historic audit findings and new version-specific observations distinct.
  Downloaded speech/VAD resources require notice review even when not bundled
  in the installer. Use the same upstream-declaration-based licensing standard
  for all packages, including sherpa-onnx; investigate native binary provenance
  only where published terms or concrete evidence warrant it. Preserve required
  notices without claiming independent verification not performed.

## Communication

- Before substantial changes, briefly explain the intended approach and the existing components it affects.
- Ask about a genuinely blocking architectural choice, but otherwise make bounded, reversible progress with clearly stated assumptions.
- For repository changes, identify the **issue branch, commit hashes, changed paths and validation status**. When a direct GitHub commit is made, tell the maintainer before asking them to pull.
- Give the maintainer reproducible Mac commands and call out any uncommitted formatting changes that could block subsequent pulls. Do not assume tests have run until results are reported.
- If the maintainer explicitly requests complete replacement files instead of remote edits, provide the requested files with project-relative paths and leave the repository untouched.
