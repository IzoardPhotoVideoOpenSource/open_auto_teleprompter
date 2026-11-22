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
| Primary (2023-06-21) | `csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-21` | `encoder-epoch-99-avg-1.int8.onnx` (~188 MB decimal) | Publisher export repo omits `bpe.model`, but original training model `marcoyang/icefall-libri-giga-pruned-transducer-stateless7-streaming-2023-04-04` publishes `data/lang_bpe_500/bpe.model` and `tokens.txt`. Pin its revision and verify its token IDs/hotword encoding against the ONNX export before activation. |
| Secondary (2023-06-26) | `csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-26` | `encoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx` (~71.1 MB decimal) | Publisher includes `bpe.model`. Export matching `bpe.vocab` with sherpa-onnx's supported exporter; verify token correspondence. |

For 2023-06-26, choose **chunk-16-left-128** consistently for encoder, decoder and joiner; do not accidentally mix files from the `left-64` variant.

Publisher model pages: https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-21/tree/main and https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-26/tree/main . Both model pages currently declare Apache-2.0; record the model/data provenance and obligations with Issue #14 before distribution. Training provenance of the 2023-06-21 model includes LibriSpeech + GigaSpeech: https://k2-fsa.github.io/sherpa/onnx/pretrained_models/online-transducer/zipformer-transducer-models.html .

### Preparation gate

Before activating either model:

1. Pin the publisher repository's **full immutable commit SHA**, not `main`.
2. Record the exact filenames and bytes/SHA-256 of encoder, decoder, joiner and `tokens.txt` and retain an integrity-checked local installation.
3. Confirm the *corresponding* SentencePiece source. Both candidates have the same ordered 502 token IDs as the current 20M BPE vocabulary, and the original training-model BPE SHA-256 equals the 2023-06-26 model BPE SHA-256. Full SentencePiece piece-order verification remains outstanding; reusing the 20M `bpe.vocab` is justified only after confirming that mapping and live hotword behaviour.
4. Compare vocabulary pieces and token ordering with the model's `tokens.txt`, including special-token conventions. Test contextual hotwords and initialisms on the device.
5. Verify attribution/licensing and whether any source model or training data introduces restrictions beyond the displayed model-card licence.
6. Only then wire a reversible, non-user-facing experimental selection; preserve the 20M default and avoid user-defined URLs and installation changes to unrelated languages.

## Candidate source metadata captured 2026-11-22

Metadata file generated locally: `BuildLogs/issue-35-candidate-metadata.json` (ignored). Publisher LFS metadata supplies SHA-256 for ONNX and BPE files; `tokens.txt` is a small Git blob and still requires a locally calculated SHA-256.

| Candidate | Immutable export revision | Selected files size | Encoder SHA-256 |
| --- | --- | ---: | --- |
| 2023-06-21 | `9a65b6ea94c311ca770c2bf895b30f456a22d703` | 188,627,621 bytes | `32c98281c7bd8b63e3e142d007251b37f120572e8fdea9a4f5a79ce22b10ec4f` |
| 2023-06-26 | `672fbf1b30579d6585301139bb363f42a0ad4a24` | 72,899,647 bytes | `563fde436d16cf7607cf408cd6b30909819d03162652ef389c2450ced3f45ac1` |

Original training-model tokenizer location for the primary candidate: https://huggingface.co/marcoyang/icefall-libri-giga-pruned-transducer-stateless7-streaming-2023-04-04/tree/main/data/lang_bpe_500 . Training revision: `df8a1ee67abb67244b87d8011ec64ba46c6e97c0`. Its `bpe.model` has SHA-256 `c53433de083c4a6ad12d034550ef22de68cec62c4f58932a7b6b8b2f1e743fa5`, exactly matching the secondary model publisher's BPE model. The original training repo is also labelled Apache-2.0, subject to Issue #14.

### Token-ID verification from maintainer's report (2026-11-22)

The maintainer ran `tools/issue35_verify_tokenizers.py` and supplied `BuildLogs/issue-35-tokenizers/verification.json`. Both candidate `tokens.txt` files are 502 entries, with ordered token IDs exactly matching all 500 baseline `bpe.vocab` pieces plus `#0` and `#1`. Both token files have SHA-256 `49e3c2646595fd907228b3c6787069658f67b17377c60aeb8619c4551b2316fb` and both candidate BPE models have SHA-256 `c53433de083c4a6ad12d034550ef22de68cec62c4f58932a7b6b8b2f1e743fa5`.

**Still outstanding:** the report shows `bpe_piece_check: unverified` for each candidate because `sentencepiece` was not installed in the Python environment. Run the same verification utility from a dedicated ignored virtual environment with `sentencepiece` installed, and check `bpe_piece_ids_match` before enabling models. No application runtime selection has yet been changed.

**Note:** upstream sherpa documentation examples use quantized encoder/joiner but unquantized decoder in some configurations. The metadata helper selected an available quantized decoder; verify that specific configuration on device before assuming it is a supported comparison.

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
