# Voice activity detection model (Issues #4 and #11)

The app uses Silero VAD v4 via its existing sherpa-onnx dependency. VAD
provides speech/silence measurements to the velocity-controlled scrolling
system, including pause handling, and supports diagnostic speech-gap estimates.
It never gates recognizer audio or directly changes the confirmed matcher
position.

**VAD is required for speech following.** The model binary is not committed
to the repository. To prepare a local debug build, run from the repository
root:

```bash
bash scripts/prepare_silero_vad.sh
flutter pub get
```

The script downloads `silero_vad.onnx` from the official sherpa-onnx
`vad-models` release into this folder. Flutter bundles the model from
`assets/vad/` during subsequent builds. Review the upstream model's licence
and redistribution terms before committing or redistributing the binary.

If the model is absent or fails initialization, the speech engine does not
become prepared and cannot start recognition. It reports a preparation
failure instead of silently running without VAD.

During recognition the engine records `TP_VAD` diagnostics approximately
once per second, including `speech_detected`, `speech_ms`, and
`observed_ms`. Unlike `TP_ENERGY_ACTIVITY`, these measurements come
from a speech-trained model.

Silero VAD requires 16 kHz mono samples. Multichannel PCM16 capture is
downmixed before VAD processing; a capture sample rate other than 16 kHz
causes the running session to stop and report an error. Supporting other
sample rates would require resampling.
