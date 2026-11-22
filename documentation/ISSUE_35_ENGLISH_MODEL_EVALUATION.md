# Issue #35 — English streaming recogniser evaluation

This document records the reproducible comparison protocol. It is not permission to replace the release model.

## Scope and baseline

- Issue: https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/35
- Dependency prerequisite #26: completed on `main`; `sherpa_onnx: 2.0.2`.
- Approved control: `sherpa-onnx-streaming-zipformer-en-20M-2023-02-17`.
- Keep `modified_beam_search`, `maxActivePaths: 8`, `numThreads: 2`, `hotwordsScore: 2.0`, VAD, matching and velocity-scrolling behaviour unchanged for the first comparison.
- The candidate installation must not replace the control's files; the default English mapping must remain the 20M model until a documented decision is accepted.

## Candidate inventory (not yet approved for installation)

| Candidate | Model repository | Quantized encoder | Additional configuration |
| --- | --- | --- | --- |
| Control (2023-02-17) | `csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17` | `encoder-epoch-99-avg-1.int8.onnx` | Existing bundled `bpe.vocab` |
| Primary (2023-06-21) | `csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-21` | `encoder-epoch-99-avg-1.int8.onnx` (~188 MB decimal) | Publisher repo does **not** list `bpe.model` or `bpe.vocab`. Locate the matching vocabulary in the original training repository and verify token IDs and hotword encoding before activation. |
| Secondary (2023-06-26) | `csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-26` | `encoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx` (~71.1 MB decimal) | Publisher includes `bpe.model`. Export matching `bpe.vocab` with sherpa-onnx's supported exporter; verify token correspondence. |

For 2023-06-26, choose **chunk-16-left-128** consistently for encoder, decoder and joiner; do not accidentally mix files from the `left-64` variant.

Publisher model pages: https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-21/tree/main and https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-26/tree/main . Both model pages currently declare Apache-2.0; record the model/data provenance and obligations with Issue #14 before distribution. Training provenance of the 2023-06-21 model includes LibriSpeech + GigaSpeech: https://k2-fsa.github.io/sherpa/onnx/pretrained_models/online-transducer/zipformer-transducer-models.html .

### Preparation gate

Before activating either model:

1. Pin the publisher repository's **full immutable commit SHA**, not `main`.
2. Record the exact filenames and bytes/SHA-256 of encoder, decoder, joiner and `tokens.txt` and retain an integrity-checked local installation.
3. Derive the exact `bpe.vocab` from the *corresponding* model's SentencePiece source. Merely constructing it from an arbitrary English model or copying the 20M vocabulary is not acceptable.
4. Compare vocabulary pieces and token ordering with the model's `tokens.txt`, including special-token conventions. Test contextual hotwords and initialisms on the device.
5. Verify attribution/licensing and whether any source model or training data introduces restrictions beyond the displayed model-card licence.
6. Only then wire a reversible, non-user-facing experimental selection; preserve the 20M default and avoid user-defined URLs and installation changes to unrelated languages.

## Field comparison matrix

Use the **same teleprompter script**, presentation settings and microphone placement for each run. Each condition should be repeated when practical; capture the test date, device, app commit, model revision, microphone, environment and deviations.

| Scenario | What to observe |
| --- | --- |
| Ordinary prose | time to first useful hypothesis; confirmed-word tracking; smoothness |
| Technical terms and initialisms (HDR, LUT, EOTF, SDR, PQ) | omissions, misrecognitions, stalled matching, hotword behaviour |
| Repeated phrases | wrong-location matches or jumps |
| Normal, slow and rapid speech | lag and catch-up, speed recovery |
| Short and long pauses | VAD transitions, unnecessary movement, correct resume |
| Stage directions and following empty lines | position drift and resumed recognition |
| Full-length ~3,800-word script | sustained stability, thermal effects, memory and responsiveness |
| Internal and USB microphones | consistency and device-path-specific failures |

Use existing local `test_teleprompter_scripts/Colour Grading HDR Teleprompter.md` where available; supplement with normal prose instead of relying on specialist text alone.

## Evidence to capture

- Log files in local ignored `ErrorLogs/` (for example `ErrorLogs/issue-35-20M-internal.log`). Preserve existing markers `TP_TIMING`, `TP_HOTWORDS`, `TP_MATCH`, `TP_VAD`, `TP_FOLLOW` and `TP_SCROLL`; do not add high-volume logs without need.
- Checks in ignored `BuildLogs/flutter-analyze.log` and `BuildLogs/flutter-tests.log`, using the commands in `AGENTS.md`.
- Counts/durations of stalls, incorrect catch-up jumps, reading-line drift, and user interventions; measured startup delay and CPU/memory/thermal behaviour where practicable.
- Model download and installed size; any difference in recogniser configuration; subjective readability notes alongside the observable counters.

**Decision rule:** adopt a larger candidate only if following improves materially and reproducibly without unacceptable resource cost. Otherwise retain 20M. Record the decision and evidence in Issue #35 before changing the release default.

## Ownership

Follow `AGENTS.md`: assistant commits on `issue-35-english-model-evaluation`; maintainer reviews, runs local Flutter and Oppo tests and decides on the merge. Defer routine `dart format` to merge preparation. No model binaries or log files are committed.
