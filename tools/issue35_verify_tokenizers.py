#!/usr/bin/env python3
"""Issue #35: check publisher token IDs against candidate SentencePiece models.

Only small vocabulary files are downloaded into ignored BuildLogs/. Does not
download ONNX weights, modify Flutter assets, or change the selected model.
Requires 'sentencepiece' only for validating the BPE model itself; without
that package the script still compares candidate token IDs to our 20M model.
"""

import hashlib
import json
import sys
import urllib.request
from pathlib import Path

CACHE = Path("BuildLogs/issue-35-tokenizers")
METADATA = Path("BuildLogs/issue-35-candidate-metadata.json")
BASELINE = Path(
    "assets/speech/en/"
    "sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/bpe.vocab"
)
ORIGINAL_TRAINING_REPO = (
    "marcoyang/icefall-libri-giga-pruned-transducer-stateless7-streaming-2023-04-04"
)
ORIGINAL_BPE_PATH = "data/lang_bpe_500/bpe.model"


def fetch_bytes(url):
    request = urllib.request.Request(
        url, headers={"User-Agent": "auto-teleprompter-issue35-tokenizers/1"}
    )
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def download(url, destination, expected_size=None, expected_sha=None):
    data = fetch_bytes(url)
    if expected_size is not None and len(data) != expected_size:
        raise ValueError(f"Size mismatch: {destination} (got {len(data)})")
    if expected_sha is not None and sha256(data) != expected_sha:
        raise ValueError(f"SHA-256 mismatch: {destination}")
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(data)
    return data


def token_pieces(data):
    lines = data.decode("utf-8").splitlines()
    pieces = []
    for expected_id, line in enumerate(lines):
        try:
            piece, index = line.rsplit(" ", 1)
        except ValueError:
            raise ValueError(f"Malformed token line {expected_id + 1}") from None
        if int(index) != expected_id:
            raise ValueError(f"Nonsequential token ID on line {expected_id + 1}")
        pieces.append(piece)
    return pieces


def model_pieces(data):
    try:
        import sentencepiece
    except ImportError:
        return None
    processor = sentencepiece.SentencePieceProcessor(model_proto=data)
    return [processor.id_to_piece(index) for index in range(processor.get_piece_size())]


def main():
    metadata = json.loads(METADATA.read_text(encoding="utf-8"))
    baseline_pieces = [
        line.split("\t", 1)[0]
        for line in BASELINE.read_text(encoding="utf-8").splitlines()
        if line
    ]
    results = {"baseline_vocab_pieces": len(baseline_pieces), "candidates": []}
    upstream = json.loads(
        fetch_bytes(
            "https://huggingface.co/api/models/"
            + ORIGINAL_TRAINING_REPO
            + "?blobs=true"
        )
    )
    revision = upstream["sha"]
    if len(revision) != 40:
        raise ValueError("Invalid original training model revision")
    results["primary_training_revision"] = revision
    original = next(
        item for item in upstream["siblings"] if item["rfilename"] == ORIGINAL_BPE_PATH
    )
    original_lfs = original.get("lfs") or {}
    original_url = (
        f"https://huggingface.co/{ORIGINAL_TRAINING_REPO}/resolve/"
        f"{revision}/{ORIGINAL_BPE_PATH}"
    )
    original_bpe = download(
        original_url,
        CACHE / "2023-06-21" / "bpe.model",
        original_lfs.get("size", original.get("size")),
        original_lfs.get("sha256"),
    )
    results["primary_training_bpe"] = {
        "source": original_url,
        "bytes": len(original_bpe),
        "sha256": sha256(original_bpe),
    }

    for model in metadata:
        key = model["candidate"]
        files = {entry["name"]: entry for entry in model["files"]}
        token = files["tokens.txt"]
        token_data = download(
            token["url"], CACHE / key / "tokens.txt", token["bytes"], token["sha256"]
        )
        tokens = token_pieces(token_data)
        differences = [
            index for index, (a, b) in enumerate(zip(tokens, baseline_pieces)) if a != b
        ]
        entry = {
            "candidate": key,
            "tokens_sha256": sha256(token_data),
            "tokens_count": len(tokens),
            "baseline_token_ids_match": (
                len(tokens) == len(baseline_pieces) + 2
                and not differences
                and tokens[-2:] == ["#0", "#1"]
            ),
            "first_baseline_difference": differences[0] if differences else None,
        }
        bpe_data = original_bpe
        if key == "2023-06-26":
            bpe = files["bpe.model"]
            bpe_data = download(
                bpe["url"], CACHE / key / "bpe.model",
                bpe["bytes"], bpe["sha256"]
            )
        entry["bpe_sha256"] = sha256(bpe_data)
        pieces = model_pieces(bpe_data)
        if pieces is None:
            entry["bpe_piece_check"] = (
                "unverified (install sentencepiece in a project-local environment)"
            )
        else:
            # Compare the publisher tokenizer's exact token order against
            # the vocabulary file convention (two appended #0/#1 symbols).
            # Mismatches are reported, not silently adjusted.
            entry["bpe_piece_count"] = len(pieces)
            entry["bpe_piece_ids_match"] = (
                len(tokens) == len(pieces) + 2 and tokens[:-2] == pieces
            )
            entry["bpe_first_8_pieces"] = pieces[:8]
            entry["token_first_8_pieces"] = tokens[:8]
        results["candidates"].append(entry)

    output = CACHE / "verification.json"
    output.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(results, indent=2))
    print(f"\nReport saved to {output}")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, KeyError, StopIteration) as error:
        print(f"Tokenizer verification failed: {error}", file=sys.stderr)
        sys.exit(1)
