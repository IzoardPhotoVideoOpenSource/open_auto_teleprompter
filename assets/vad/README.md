# Silero VAD — runtime model installation

Legacy issue 23 replaces build-time embedding of `silero_vad.onnx` with a verified
runtime download. The application obtains the required Silero VAD v4 model from
the fixed sherpa-onnx release URL defined in application code. Changing the
model source requires a tested application release.

The model is checked against an expected size of 643854 bytes and a fixed
SHA-256 digest:
`9e2449e1087496d8d4caba907f23e0bd3f78d91fa552479bb9c23ac09cbb1fd6`.

Both speech-recognition and VAD files must be installed before the teleprompter
can begin speech following. Downloads require network access; recognition
continues to run entirely offline after installation.

The old developer-only `scripts/prepare_silero_vad.sh` is no longer
required for builds after this issue is merged. An existing previously bundled
VAD file in the app support directory can be reused if its hash matches.
See `documentation/user/settings.md` for model download behaviour.

The Silero VAD weights are copyright their original authors and subject to
the MIT licence; see the attribution inventory in
`documentation/LICENSING_AUDIT.md` (legacy issue 14).
