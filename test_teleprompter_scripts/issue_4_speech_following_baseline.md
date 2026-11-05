# Issue 4: Speech-following resilience baseline

Today we're looking at a straightforward way to make better looking video without having to replace any of your existing equipment. We'll start with a familiar example, then look at what happens when the camera, editing software and display use different colour systems.

The Canon EOS R5 Mark II can capture C-Log 2, while the DJI Osmo Pocket 3 offers D-Log M and HLG. A smartphone may offer Apple Log or another logarithmic recording profile. HDR footage can look flat before the correct colour transform is applied. A LUT can help, but it isn't necessarily the same thing as a colour space transform.

:::stage
Pause here for approximately three seconds before continuing.
:::

In DaVinci Resolve we might transform Rec.2020 into Rec.2100 HLG or use ST2084 for a PQ delivery. The EOTF, OETF and OOTF describe different stages of the signal, and confusing these terms can lead to unexpected brightness. When comparing SDR and HDR output, I usually check the scopes before making any adjustment to the image.

The important point is that the monitor and the source must agree about the intended signal. The important point is that a conversion should be deliberate, not accidental. If an HDR10 render appears too dark, we should check the whole signal path rather than simply raising the exposure.

A Rode Wireless Pro microphone connected over USB-C provides one route for capturing speech, while the DJI Mic 2 provides another. On a camera with a 3.5 millimetre input, the audio routing may differ. These product names and abbreviations are useful examples because recognition errors should not prevent the teleprompter following the words around them.

Finally, let's return to ordinary language. The aim is not to make every transcription perfect. The aim is to keep the presenter's place, even when one or two unfamiliar expressions are missed. The words before and after an unfamiliar expression often tell us enough to continue safely.
