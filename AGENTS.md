# AGENTS.md — auto_teleprompter

Guidance for AI coding assistants and human contributors working in this repository. Read this file and inspect the **current code and relevant GitHub issue** before proposing or making changes. Do not treat a previous conversation or an issue's proposed design as proof of the current implementation.

## Project at a glance

- Flutter/Dart application for a speech-following teleprompter, currently developed and device-tested primarily on Android.
- Speech recognition uses sherpa-onnx streaming Zipformer with teleprompter-script-derived hotwords. Audio capture uses the Flutter `record` package.
- The app has separate concerns for audio capture and speech recognition (`lib/speech/`), teleprompter-script parsing and matching (`lib/models/`, `lib/matching/`, and related files), and presentation/scrolling (`lib/teleprompter/`).
- Silero VAD supplies optional speech-activity measurements. The velocity-controlled follower uses VAD to stop at pauses and to advance through stage directions at confirmed passage boundaries; it must not gate recognizer audio or directly modify the confirmed matcher position.
- Speech following uses velocity-controlled scrolling, while transport seeks and manual repositioning remain separate. See GitHub Issue #7 for the design and field-validation history.

## Source of truth and scope

1. Inspect the actual source files, tests, package configuration and relevant documentation before editing.
2. Read the current GitHub issue for the problem, constraints, acceptance criteria and agreed design. Keep issue-specific implementation plans in issues, not in this file.
3. Make the smallest coherent change that addresses the issue. Do not bundle unrelated refactoring, dependencies, audio-device work or UI redesigns.
4. Preserve existing behaviour and compatibility unless the issue explicitly calls for a change. When experimenting with a replacement architecture, retain a practical comparison/rollback route until it is validated.
5. Record meaningful architectural decisions and any changed user-facing behaviour in the issue and relevant documentation. Check existing user documentation for descriptions made obsolete by a change.

## Git and collaboration workflow

- Work on a **dedicated feature branch** named for its GitHub issue. Do not commit or push directly to `main`.
- The project maintainer owns local device testing, review, pull-request merges and the final decision to update `main`.
- An authorised assistant may inspect the repository and commit/push coherent changes to the **agreed feature branch**. Check the branch before writing; do not switch branches, merge or rewrite published history without agreement.
- Prefer small, descriptive commits that are easy to review. Report changed files, relevant commit SHA(s), limitations and what the maintainer should test.
- Do not commit unrelated local changes or assume the remote copy includes changes not yet pushed from the maintainer's Mac. Respect existing worktree changes and the maintainer's control of commits.
- Do not create a pull request until the implementation is ready for the maintainer's review, unless asked.

## Code and architecture conventions

- Use idiomatic, formatted Dart and the existing repository patterns. Avoid introducing a framework or abstraction without a concrete need.
- For identifiers referring to the **teleprompter script**, use explicit names such as `teleprompterScriptDocument` or `teleprompterScriptLanguage` instead of ambiguous generic `script` names. Preserve externally established interfaces when renaming would be disruptive.
- Maintain clear ownership of speech/audio processing, matching/confirmed word position, control decisions and display rendering. Keep control algorithms in separately unit-testable Dart components where practicable, rather than adding substantial logic to a large widget.
- A recognition hypothesis, a confirmed matcher position, a diagnostic estimate and a rendered scroll position are distinct concepts. Do not silently promote speculative diagnostic data to an authoritative position.
- Keep manual repositioning, start/stop, lifecycle changes, microphone selection and normal speech following well-defined. Use bounded, predictable behaviour for any autonomous scrolling or correction.
- Follow existing structured logging conventions (for example `TP_MATCH`, `TP_VAD`, `TP_FOLLOW`, `TP_SCROLL`). Add actionable diagnostic fields without flooding routine logs or printing sensitive data unnecessarily.

## Tests and local validation

- Add focused unit tests for new policies and regression tests for changed behaviour, especially pauses, recognition gaps, recovery, bounds and lifecycle transitions.
- Use `dart format`, `flutter analyze` and `flutter test` as appropriate. Never claim these checks passed unless they were actually run; if working through GitHub only, explicitly say local Flutter checks remain for the maintainer.
- Device validation is performed by the maintainer on their development Mac and Android phone; results and logs are shared for review. Log captures may be kept locally under `ErrorLogs/` (ignored by Git).
- Representative testing must extend beyond a single diagnostic teleprompter script. Include ordinary prose, specialist terms/initialisms, different speaking rates, short and long pauses, and available microphone paths when relevant.
- Prefer measurable behaviours (match freshness, confirmed word, VAD state, scrolling velocity/offset and recovery) alongside human assessment of whether the text remains comfortable to read.

## Files, dependencies and distribution

- Respect `.gitignore`, existing model preparation scripts and model licensing. In particular, `assets/vad/silero_vad.onnx` is a locally prepared optional model; **do not commit or redistribute it** without checking its licence and obtaining the maintainer's approval. See `assets/vad/README.md`.
- Do not replace speech models, change hotword configuration or introduce new platform-specific audio handling without issue scope and evidence.
- Avoid committing test logs, generated build outputs, secrets, machine-specific paths or unnecessary large binaries.
- Documentation should distinguish the current implemented behaviour from proposed features. The main README may be incomplete; verify against code and tests.

## Communication

- Before substantial changes, briefly explain the intended approach and the existing components it affects.
- Ask about a genuinely blocking architectural choice, but otherwise make bounded, reversible progress with clearly stated assumptions.
- Prefer providing whole replacement files or making direct commits on the authorised feature branch over asking the maintainer to apply many small manual edits.
- Keep explanations and test instructions specific enough to reproduce on the maintainer's Mac. The maintainer controls merging to `main`.
