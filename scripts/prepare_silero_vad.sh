#!/usr/bin/env bash
set -euo pipefail

# Run from the repository root. The bundled model is used completely offline
# at runtime; this download is only a development-time preparation step.
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
destination="$root/assets/vad/silero_vad.onnx"
url="https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad.onnx"

mkdir -p "$(dirname "$destination")"
if [[ -s "$destination" ]]; then
  echo "Silero VAD model already present: $destination"
  exit 0
fi

temporary="${destination}.download"
trap 'rm -f "$temporary"' EXIT
curl --fail --location --show-error --silent "$url" --output "$temporary"
[[ -s "$temporary" ]] || { echo "Silero VAD download was empty" >&2; exit 1; }
mv "$temporary" "$destination"
echo "Installed: $destination"
echo "Run flutter pub get, then flutter analyze && flutter test."
echo "Review licensing/provenance before committing the binary asset."
