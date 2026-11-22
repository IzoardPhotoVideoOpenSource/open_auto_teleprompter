#!/usr/bin/env python3
"""Inspect publisher metadata for Issue #35; do not download or install model weights.

Uses only Python's standard library. The resulting JSON is *research evidence*,
not an approved application model manifest. Review provenance and vocabulary
before copying any values into the production speech-model registry.
"""

import argparse
import json
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

MODELS = {
    "2023-06-21": (
        "csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-21",
        (
            "encoder-epoch-99-avg-1.int8.onnx",
            "decoder-epoch-99-avg-1.int8.onnx",
            "joiner-epoch-99-avg-1.int8.onnx",
            "tokens.txt",
        ),
    ),
    "2023-06-26": (
        "csukuangfj/sherpa-onnx-streaming-zipformer-en-2023-06-26",
        (
            "encoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx",
            "decoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx",
            "joiner-epoch-99-avg-1-chunk-16-left-128.int8.onnx",
            "tokens.txt",
            "bpe.model",
        ),
    ),
}


def inspect(model_key: str) -> dict:
    repository, filenames = MODELS[model_key]
    url = "https://huggingface.co/api/models/" + repository + "?blobs=true"
    request = urllib.request.Request(
        url,
        headers={"User-Agent": "auto-teleprompter-issue35-metadata/1"},
    )
    with urllib.request.urlopen(request, timeout=40) as response:
        payload = json.load(response)

    revision = payload.get("sha")
    if not isinstance(revision, str) or len(revision) != 40:
        raise ValueError(f"Publisher did not return an immutable commit SHA: {repository}")

    siblings = {entry["rfilename"]: entry for entry in payload.get("siblings", [])}
    files = []
    for name in filenames:
        entry = siblings.get(name)
        if entry is None:
            raise ValueError(f"Required model file not found: {repository}/{name}")
        lfs = entry.get("lfs") or {}
        checksum = lfs.get("sha256")
        size = lfs.get("size", entry.get("size"))
        if not isinstance(size, int) or size <= 0:
            raise ValueError(f"Missing exact file size for {repository}/{name}")
        # Small text files are often ordinary Git blobs, with no LFS SHA-256.
        if checksum is not None and (
            not isinstance(checksum, str)
            or len(checksum) != 64
            or any(character not in "0123456789abcdef" for character in checksum.lower())
        ):
            raise ValueError(f"Malformed SHA-256 metadata for {repository}/{name}")
        files.append(
            {
                "name": name,
                "bytes": size,
                "sha256": checksum,
                "sha256_status": "publisher-lfs" if checksum else "calculate-after-download",
                "url": f"https://huggingface.co/{repository}/resolve/{revision}/{urllib.parse.quote(name)}",
            }
        )
    return {
        "candidate": model_key,
        "repository": repository,
        "revision": revision,
        "declared_license": (payload.get("cardData") or {}).get("license"),
        "files": files,
        "status": "candidate-metadata-only-not-approved",
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--candidate", choices=tuple(MODELS) + ("all",), default="all"
    )
    parser.add_argument(
        "--output", type=Path,
        help="JSON destination; keep under ignored BuildLogs/ or ErrorLogs/"
    )
    args = parser.parse_args()
    if args.output and not (
        args.output.parts and args.output.parts[0] in {"BuildLogs", "ErrorLogs"}
    ):
        parser.error("--output must be in the repository's ignored BuildLogs/ or ErrorLogs/")
    try:
        results = [
            inspect(candidate)
            for candidate in (MODELS if args.candidate == "all" else [args.candidate])
        ]
    except (ValueError, urllib.error.URLError, TimeoutError, json.JSONDecodeError) as error:
        print(f"Model metadata inspection failed: {error}", file=sys.stderr)
        return 1
    output = json.dumps(results, indent=2, ensure_ascii=False) + "\n"
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(output, encoding="utf-8")
        print(f"Wrote candidate metadata to {args.output}")
    else:
        print(output, end="")
    return 0


if __name__ == "__main__":
    sys.exit(main())
