# Legacy issue 4 — Phase 1 speech-following baseline

This is a repeatable diagnostic passage, **not a transcription accuracy test**. Read at a natural presenting pace and allow the normal teleprompter to follow your speech. The aim is to observe whether position tracking stalls while the presenter continues.

## Procedure

1. Use the normal microphone and display settings. Record the microphone type, font size and text width.
2. Start at the beginning. Read the passage normally without deliberately correcting recognition errors.
3. If scrolling stalls, continue speaking as long as there is usable visible text. Note where you are, but avoid manual repositioning during this run.
4. Pause for approximately three seconds after the second paragraph to check that the display does not continue moving without new matching evidence.
5. Repeat the run with the same settings, retaining the complete console log. Capture the log markers `TP_AUDIO_ACTIVITY`, `TP_RECOGNITION`, `TP_MATCH`, `TP_FOLLOW`, `TP_SCROLL`, `TP_TIMING` and `TP_HOTWORDS`.

Important: `TP_AUDIO_ACTIVITY` confirms buffer delivery, **not** that speech is occurring. `TP_FOLLOW` marks intervals with no index advance, including possible deliberate pauses. Speech continuity must be judged using the recording and recognition events.

## Reading passage

Today we're looking at a straightforward way to make better looking video without having to replace any of your existing equipment. We'll start with a familiar example, then look at what happens when the camera, editing software and display use different colour systems.

The Canon EOS R5 Mark II can capture C-Log 2, while the DJI Osmo Pocket 3 offers D-Log M and HLG. A smartphone may offer Apple Log or another logarithmic recording profile. HDR footage can look flat before the correct colour transform is applied. A LUT can help, but it isn't necessarily the same thing as a colour space transform.

[Pause here for approximately three seconds before continuing.]

In DaVinci Resolve we might transform Rec.2020 into Rec.2100 HLG or use ST2084 for a PQ delivery. The EOTF, OETF and OOTF describe different stages of the signal, and confusing these terms can lead to unexpected brightness. When comparing SDR and HDR output, I usually check the scopes before making any adjustment to the image.

The important point is that the monitor and the source must agree about the intended signal. The important point is that a conversion should be deliberate, not accidental. If an HDR10 render appears too dark, we should check the whole signal path rather than simply raising the exposure.

A Rode Wireless Pro microphone connected over USB-C provides one route for capturing speech, while the DJI Mic 2 provides another. On a camera with a 3.5 millimetre input, the audio routing may differ. These product names and abbreviations are useful examples because recognition errors should not prevent the teleprompter following the words around them.

Finally, let's return to ordinary language. The aim is not to make every transcription perfect. The aim is to keep the presenter's place, even when one or two unfamiliar expressions are missed. The words before and after an unfamiliar expression often tell us enough to continue safely.

## Baseline review

For each noticeable failure, record the approximate spoken sentence, duration, whether speech continued, maximum word-index gap or recovery jump, and whether the text became unusable. Correlate timestamps from `TP_RECOGNITION` and `TP_MATCH` with `TP_SCROLL` targets/samples. The first baseline is descriptive; do not set acceptance thresholds until the first runs have been reviewed.
