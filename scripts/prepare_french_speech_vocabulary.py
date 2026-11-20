#!/usr/bin/env python3
"""Prepare and inspect the French Zipformer vocabulary (development only).

Requires: python3 -m pip install sentencepiece
Run from the repository root: python3 scripts/prepare_french_speech_vocabulary.py

Downloads the *small* original training tokenizer and ONNX tokens.txt;
never downloads or commits ONNX weights. Check output before committing the
generated bpe.vocab. Runtime downloads remain the responsibility of the app.
"""

import hashlib
from pathlib import Path
from urllib.request import urlopen

import sentencepiece as spm

ROOT = Path(__file__).resolve().parent.parent
MODEL_ID = "sherpa-onnx-streaming-zipformer-fr-2023-04-14"
ASSET_DIR = ROOT / "assets" / "speech" / "fr" / MODEL_ID

ONNX_REVISION = "3db9565d9633758d6b87b9a7b3dc09ebfb6b2c73"
ONNX_BASE = (
    "https://huggingface.co/shaojieli/"
    f"{MODEL_ID}/resolve/{ONNX_REVISION}/"
)
TRAINING_BASE = (
    "https://huggingface.co/shaojieli/"
    "icefall-asr-commonvoice-fr-pruned-transducer-stateless7-streaming-2023-04-02/"
    "resolve/main/data/lang_bpe_500/"
)
TRAINING_MODEL_SHA256 = (
    "787932caf5c0adf93e850c18742279142ab33cdff5a6bd1234ad3aca2fc0b998"
)
TRAINING_MODEL_BYTES = 244624
ONNX_TOKENS_BYTES = 4819
ONNX_TOKENS_SHA256 = (
    "37fb3f2a7bcb85e5fff3f1f66be04e6fbb05077a22f56d177fe85704e945fb31"
)
FRENCH_VOCAB_SHA256 = (
    "e36bf47b0f5856f75c09073d42b06584c34ab6da32c1df3191f8def158a1bedc"
)


def retrieve(url: str) -> bytes:
    with urlopen(url, timeout=60) as response:
        return response.read()


def sha256(value: bytes) -> str:
    return hashlib.sha256(value).hexdigest()


def main() -> None:
    ASSET_DIR.mkdir(parents=True, exist_ok=True)
    training = retrieve(TRAINING_BASE + "bpe.model")
    if len(training) != TRAINING_MODEL_BYTES or sha256(training) != TRAINING_MODEL_SHA256:
        raise RuntimeError("French training bpe.model failed pinned integrity checks")

    tokens = retrieve(ONNX_BASE + "tokens.txt")
    if len(tokens) != ONNX_TOKENS_BYTES or sha256(tokens) != ONNX_TOKENS_SHA256:
        raise RuntimeError("French ONNX tokens.txt failed pinned integrity checks")
    print(f"French tokens.txt: {len(tokens)} bytes; sha256={sha256(tokens)}")
    rows = tokens.decode("utf-8").splitlines()
    by_id = {}
    for row in rows:
        piece, number = row.rsplit(" ", 1)
        index = int(number)
        if index in by_id:
            raise RuntimeError(f"Duplicate French token ID: {index}")
        by_id[index] = piece
    if sorted(by_id) != list(range(len(by_id))):
        raise RuntimeError("French token IDs are not consecutive")
    print(f"French ONNX token count: {len(by_id)}")

    # Use the upstream SentencePiece model rather than guessing BPE scores
    # or copying English's vocabulary. The generated format matches the
    # sherpa-onnx export_bpe_vocab.py script.
    temporary_model = ASSET_DIR / "bpe.model.tmp"
    try:
        temporary_model.write_bytes(training)
        processor = spm.SentencePieceProcessor(model_file=str(temporary_model))
        vocab = "".join(
            f"{processor.id_to_piece(i)}\t{processor.get_score(i)}\n"
            for i in range(processor.get_piece_size())
        )
    finally:
        temporary_model.unlink(missing_ok=True)

    vocabulary_count = processor.get_piece_size()
    if len(by_id) != vocabulary_count + 2:
        raise RuntimeError("French ONNX tokens are not vocabulary size + 2")
    for index in range(vocabulary_count):
        if by_id[index] != processor.id_to_piece(index):
            raise RuntimeError(f"French vocabulary mismatch at token {index}")
    if by_id[vocabulary_count] != "#0" or by_id[vocabulary_count + 1] != "#1":
        raise RuntimeError("French token special entries are not the expected #0/#1")
    print("French ONNX tokens match SentencePiece vocabulary and special entries")

    if sha256(vocab.encode("utf-8")) != FRENCH_VOCAB_SHA256:
        raise RuntimeError("Generated French vocabulary failed pinned integrity check")

    vocabulary_path = ASSET_DIR / "bpe.vocab"
    vocabulary_path.write_bytes(vocab.encode("utf-8"))
    print(f"French BPE vocabulary: {processor.get_piece_size()} pieces")
    print(f"Generated {vocabulary_path.relative_to(ROOT)}")
    print(f"Vocabulary SHA256: {sha256(vocab.encode('utf-8'))}")
    print("French vocabulary and token compatibility verified.")


if __name__ == "__main__":
    main()
