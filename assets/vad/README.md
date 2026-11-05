# Voice activity detection model (Issue #4)

The app uses the existing sherpa-onnx dependency with Silero VAD v4 as a
**diagnostic-only** speech activity signal. It neither gates audio to the
recognizer nor changes the teleprompter position.

The model binary is not included yet. To enable the detector in your local
debug build, run from the repository root:

```bash
bash scripts/prepare_silero_vad.sh
flutter pub get
```

The script downloads `silero_vad.onnx` from the official sherpa-onnx
`vad-models` release into this folder. Flutter bundles the file from
`assets/vad/` during the subsequent build. Review the upstream model's
license and redistribution terms before committing the downloaded binary.

If the asset is absent, the app continues without VAD and logs
`TP_VAD|event=prepared|available=false`.

If present, it emits `TP_VAD` diagnostics approximately once per second,
including `speech_detected`, `speech_ms`, and `observed_ms`.
Unlike the existing `TP_ENERGY_ACTIVITY`, this uses a speech-trained model.

Silero VAD expects 16 kHz mono input. Other capture rates disable VAD
observation for that session (ASR is unaffected). Long-term we should
handle resampling where required.

This first implementation deliberately does not change scrolling.
