# Speech models: preparation, installation and verification

This document explains how speech-model files are selected and prepared by
maintainers, and how Open Auto Teleprompter installs and uses them at runtime. It
covers the English and French recognition models qualified for Android
Release 1.0. Both languages passed model acquisition, speech following and
offline recognition checks on the exact production candidate 1.0.0+4; see
[Android release qualification](android-release-qualification.md).

## Two distinct workflows

**Development-time preparation** is performed occasionally by a maintainer when
adding or updating an approved model. It establishes the exact upstream model
revision, file names, sizes, SHA-256 digests, tokenisation and licensing; where
needed, it also creates a small vocabulary asset for the application release.
These preparation scripts are **not run on users' phones**.

**Runtime installation** is performed by the Flutter application on the phone
when a required approved model is missing. The application downloads its ONNX
weights and tokens from the source defined by the release, validates the
downloaded files and installs them in application-private storage. Installed
models can be reused offline. The runtime does not need Python or
SentencePiece.

We do not train or quantise a recogniser with these scripts. The selected
model weights are provided by the original publisher.

## What the files mean

| File | Role | Delivery |
| --- | --- | --- |
| `encoder*.onnx` | Neural encoder of the streaming speech recogniser | Downloaded on device |
| `decoder*.onnx` | Neural decoder; precision and filename vary by model | Downloaded on device |
| `joiner*.onnx` | Combines encoder and decoder representations | Downloaded on device |
| `tokens.txt` | Maps the recogniser's output IDs to token pieces | Downloaded and verified on device |
| `bpe.model` | Original SentencePiece tokeniser from the model training project | Used by maintainers during vocabulary preparation; not a runtime dependency |
| `bpe.vocab` | Vocabulary entries and scores exported from SentencePiece for sherpa-onnx BPE contextual hotwords | Small bundled Flutter asset |
| `silero_vad.onnx` | Separate voice-activity detection model; indicates speech versus silence | Downloaded once on device, shared between recognition languages |

`bpe.model`, `bpe.vocab` and `tokens.txt` are **not interchangeable**.
A recogniser can load ONNX weights and still have incorrect contextual
hotword tokenisation if its vocabulary does not match the model's output IDs.

## Runtime flow

1. The chosen teleprompter script has an effective language tag: a declared
   language overrides the default language. Script language is independent
   of the application interface language.
2. `TeleprompterSpeechModelRegistry` maps `en-GB` and `en-US` to the
   same approved English model and `fr-FR` to the approved French model.
   Each model has a pinned upstream revision, file manifest, model
   configuration and bundled vocabulary path.
3. `SherpaModelManager` checks for a verified installation under
   `models/<model-id>` in app support storage. If missing, it downloads the
   model's individual ONNX files and `tokens.txt` into a staging directory,
   validates the downloaded contents, then installs the complete directory
   transactionally. A failed or interrupted installation must not replace
   a previously verified installation with partially downloaded files.
4. Expected model sizes and SHA-256 values come from the application code,
   **not from the download server**. For the English `tokens.txt`, whose
   manifest does not have a SHA-256 digest, the downloader compares its
   precise contents and token ordering with the bundled English BPE
   vocabulary. The French `tokens.txt` has a pinned SHA-256 digest.
   A verification marker avoids rehashing all large ONNX weights at each
   ordinary start.
5. `SherpaBpeVocab.ensureInstalled()` copies the small bundled
   `bpe.vocab` to a native-readable path under
   `speech_resources/<model-id>/`; Flutter asset files are not ordinary
   filesystem paths. sherpa-onnx opens the ONNX files, `tokens.txt` and
   BPE vocabulary to construct the streaming recogniser.
6. The independent shared Silero VAD model is also required before speech
   following starts. After successful installation, recognition operates
   offline. Starting another session reuses the installed model and the
   initialised recogniser as appropriate.

The model manager, bundled-vocabulary installer and speech engine carry
the resolved model identity through installation checks, download, recogniser
construction and reuse. A prepared recogniser cannot be used for a different
model, and model switching requires stopping recognition first. Both approved
models are enabled in `TeleprompterSpeechModelRegistry.byLanguageTag`. Model
identities and download sources are controlled by the application release,
not user-configurable.

## Upstream procedure for BPE contextual hotwords

The `bpe.vocab` export is **not an Open Auto Teleprompter invention**.
It follows the sherpa-onnx procedure for using contextual hotwords with
recognisers that use BPE tokenisation. The model's ordinary speech-recognition
path uses the ONNX files and `tokens.txt`; the additional vocabulary lets
sherpa-onnx tokenise *hotword text* consistently with the recogniser.

Original upstream references:

- [sherpa-onnx: Hotwords](https://k2-fsa.github.io/sherpa/onnx/hotwords/)
  — contextual-hotword configuration and BPE vocabulary requirements.
- [sherpa-onnx: `export_bpe_vocab.py`](https://github.com/k2-fsa/sherpa-onnx/blob/master/scripts/export_bpe_vocab.py)
  — official SentencePiece `bpe.model` to `bpe.vocab` export utility.

Our `scripts/prepare_french_speech_vocabulary.py` implements the same
vocabulary export and adds pinned downloads, SHA-256 checks, and exact
token-ID compatibility verification. These additional checks are our
release-integrity safeguards, not alternative tokenisation rules.
This procedure applies specifically to BPE recognisers using sherpa-onnx
contextual hotwords; other model families may have different requirements.

## French development-time vocabulary preparation

Approved model: `sherpa-onnx-streaming-zipformer-fr-2023-04-14`. The published
French ONNX variant uses an **INT8 encoder**, **FP32 decoder** and **INT8
joiner**. Do not assume another language's filenames or ONNX precisions
match English.

The ONNX model repository provides `tokens.txt` but not the `bpe.vocab`
required for our contextual-hotword configuration. The original training
repository provides `data/lang_bpe_500/bpe.model`. The script
`scripts/prepare_french_speech_vocabulary.py`:

1. Downloads the small original `bpe.model` and verifies its pinned size
   and SHA-256.
2. Downloads French `tokens.txt` from a pinned ONNX repository revision and
   verifies its size and SHA-256.
3. Uses the Python `sentencepiece` library to export all BPE pieces and
   scores, in sherpa-onnx's text vocabulary format, to
   `assets/speech/fr/sherpa-onnx-streaming-zipformer-fr-2023-04-14/bpe.vocab`.
4. Verifies the exact token ID ordering between the exported SentencePiece
   vocabulary and recogniser tokens, including the two additional
   `#0`/`#1` entries, and checks the generated vocabulary's pinned hash.

The preparation script downloads **small tokenisation resources only**,
not the French ONNX weights. The generated `bpe.vocab` is bundled with the
application; it is not an installed recogniser.

To prepare/recheck the French vocabulary on a developer Mac, from the
repository root:

```bash
python3 -m venv .venv
source .venv/bin/activate
python3 -m pip install sentencepiece
python3 scripts/prepare_french_speech_vocabulary.py
```

Python and `sentencepiece` are developer tools; they are not Flutter
dependencies. Inspect the generated file and script output before adding an
approved asset to version control. The model and vocabulary were reviewed
for Release 1.0 in the [licensing audit](../LICENSING_AUDIT.md). Future
changes require licensing and regression review.

### Pinned French vocabulary inputs and output

- French ONNX revision:
  `3db9565d9633758d6b87b9a7b3dc09ebfb6b2c73`
- Training `bpe.model`: **244624 bytes**; SHA-256
  `787932caf5c0adf93e850c18742279142ab33cdff5a6bd1234ad3aca2fc0b998`
- French `tokens.txt`: **4819 bytes**, **502 tokens**; SHA-256
  `37fb3f2a7bcb85e5fff3f1f66be04e6fbb05077a22f56d177fe85704e945fb31`
- Generated French `bpe.vocab`: **500 pieces**; SHA-256
  `e36bf47b0f5856f75c09073d42b06584c34ab6da32c1df3191f8def158a1bedc`

The 502 versus 500 difference is expected for this model's two additional
special tokens. **Matching counts alone is insufficient**: the preparation
script's exact ID and digest checks must pass before accepting the asset.

## Release qualification and future model changes

Release 1.0 uses the English streaming Zipformer 20M model
(`sherpa-onnx-streaming-zipformer-en-20M-2023-02-17`) and the French model
identified above. Both were validated in the production candidate 1.0.0+4 on
the Oppo Find X9 Pro, Samsung Galaxy Note 20 Ultra and Samsung Galaxy Note 9,
including model installation, speech following and offline operation.
See [Android release qualification](android-release-qualification.md) for
results, supported configurations and licensing acceptance.

A future change to a model, its source or vocabulary requires review of
pinned files and token compatibility, licence and notice obligations, and
regression testing of speech following, hotwords, model switching and offline
operation. See the [release licensing checklist](../RELEASE_LICENSING_CHECKLIST.md).

## Historical Silero preparation script

`scripts/prepare_silero_vad.sh` predates runtime model downloads. It
locally downloads `assets/vad/silero_vad.onnx` for the former bundled
model workflow. **It is not required to build or run the current app.**
At runtime, Silero VAD is obtained and checked by the application and
shared across supported recognition models. Do not commit generated or
downloaded model binaries without explicit licence and release review;
see `assets/vad/README.md`.

## Where the implementation lives

- `lib/speech/teleprompter_speech_model_registry.dart` — approved
  language-to-model mapping, source revisions, expected files and hashes.
- `lib/speech/sherpa_model_manager.dart` — ASR download, verification,
  transactional installation and reuse.
- `lib/speech/sherpa_bpe_vocab.dart` — make the bundled text vocabulary
  accessible to the native recogniser.
- `lib/speech/sherpa_speech_engine.dart` — sherpa-onnx recogniser setup.
- `assets/vad/README.md` — shared Silero VAD installation.
- [User settings](../user/settings.md) — user-facing model download behaviour.
- [Licensing audit](../LICENSING_AUDIT.md) — historical model and vocabulary review.
- [Android release qualification](android-release-qualification.md) — tested
  release configurations and results.
