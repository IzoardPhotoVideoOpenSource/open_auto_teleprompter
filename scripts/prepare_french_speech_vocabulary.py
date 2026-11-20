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

    vocabulary_path = ASSET_DIR / "bpe.vocab"
    vocabulary_path.write_text(vocab, encoding="utf-8", newline="\n")
    print(f"French BPE vocabulary: {processor.get_piece_size()} pieces")
    print(f"Generated {vocabulary_path.relative_to(ROOT)}")
    print(f"Vocabulary SHA256: {sha256(vocab.encode('utf-8'))}")
    print("Confirm the token file's integrity digest and tokenizer compatibility")
    print("before adding the French model to the active language registry.")


if __name__ == "__main__":
    main()
