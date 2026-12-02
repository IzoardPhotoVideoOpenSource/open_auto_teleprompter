# Studio multicamera rehearsal — 3 December 2026

Status: proposed practical rehearsal, not principal photography. Configuration A only. Establish a reproducible setup and produce a short test edit from genuine simultaneous footage. Retain promising footage but do not assume it is approved launch material.

## Equipment and signal paths

- R5 Mark II: locked-off main presentation camera, shooting through the physical teleprompter.
- Pocket 4P: simultaneous coverage of presenter, camera, glass and Oppo; use a stable mount for repeatable proof shots, then move it for inserts.
- Oppo: current normal production UI, conventional opaque presentation, Mirror enabled, English model already downloaded. Confirm actual installed build and record it in the log; do not overwrite an archived candidate or allocate a candidate number for this rehearsal.
- RØDE Wireless PRO lav: receiver analogue output to R5 II, onboard transmitter recording enabled and checked. Pocket scratch sound for waveform sync; visible clap at the beginning of each take. Use internal Oppo mic initially; compare RØDE receiver USB-C input while retaining analogue camera feed if feasible. Check actual routing, cable clearance, receiver mode and levels; do not assume dual output in this complete rig until tested.
- Pocket 3 not required. Optional silent screen capture on Oppo only after confirming it does not interfere with speech following; mirrored capture may need horizontal correction in post.

## Suggested starting setup (adjust to actual room)

Set R5 lens at natural eye height; align teleprompter reflection with lens axis, secure the phone and shade stray light from the glass. Set presenter position and mark floor. Begin with a medium close-up and comfortable font size/width; reduce width until eye scanning is unobtrusive without sacrificing reading comfort. Keep the primary camera and presenter position fixed during coverage comparisons.

Start with soft key light about 30–45 degrees to one side and slightly above eye level, with fill/background as appropriate. Inspect glass reflections from both cameras. Flag or move lights rather than compromising the main image. Compare phone brightness and Pocket exposure for readable glass; avoid clipping the lettering. Check glasses reflections if applicable.

Use the same frame rate on both cameras for the first test (25 fps and 1/50 s suggested in the UK), fixed white balance and exposure where practical, and a common framing/colour-management approach. 4K landscape is a useful starting point. Choose your usual recording profiles and note them; exact codec, focal length, ISO, HDR/SDR and lighting settings are not mandated. Review a short clip for flicker, moiré, reflections and focus before full takes. Record audio at 48 kHz if available; aim for clean headroom and monitor R5 sound, avoid clipping. Record room tone.

## Repeatable shot plan

| ID | Main R5 | Pocket 4P | Script / action | Purpose |
| --- | --- | --- | --- | --- |
| A00 | Medium close-up | Three-quarter wide | Short slate, clap, few lines | Check exposure, focus, sync, audio, reading comfort |
| A01 | Same framing | Three-quarter side, presenter and rig | 01 cold open, complete | Baseline presentation and reveal |
| A02 | Same framing | Over shoulder from presenter side, reflected script readable if possible | Repeat 01 | Compare legibility and eye line; maintain continuous simultaneous coverage |
| A03 | Same framing | Best proof angle from A01/A02 | 03 speech following, complete | Show actual slow/fast passage, pause and restart |
| A04 | Same framing | Best proof angle | Repeat relevant 03 passage; manually reposition, then resume | Test manual recovery; avoid touching rig while main camera is recording if unsafe |
| A05 | Same framing | Best proof angle | Repeat 01 or same selected passage from 03 with alternate recognition input | Compare internal mic vs RØDE USB; keep other variables fixed |
| A06 | Medium close-up | Wide/medium rig coverage | 04 in the studio, complete | Explain actual physical arrangement and audio |
| A07 | Medium close-up | Best continuous coverage angle | 02 the problem, complete (optional) | Longer natural delivery, edit continuity |
| A08 | Locked or idle | Close-ups and stills | Lens/glass, phone mounting, reflected text, mirror setting, lav, receiver, complete rig | Supporting B-roll and README candidates; avoid presenting recreated inserts as simultaneous proof |

If one Pocket angle cannot show both face and readable text, capture separate angles across repeated takes. Use a continuous synchronised angle for any proof of speech following. Do not use a later take's moving text as evidence of an earlier take. Preserve real silence in the edit.

## Procedure

1. Before recording: charge devices, check storage, clean lens/glass, disable interruptions, load scripts 01–04, confirm mirror mode, font and microphone status. Verify the app is the intended current build; no fresh installation required for this test.
2. Record A00 and play it back on a larger screen if possible. Verify R5 framing, glass reflection, legibility, both audio tracks and onboard file.
3. Run A01/A02 with same script, lights and R5 settings; compare Pocket positions. For a solo operator set Pocket on a stable support and start both cameras before returning to the presenter mark.
4. Select best coverage angle. Record A03/A04; include a genuine pause within ordinary spoken text, a stage-direction boundary, pace variation and manual repositioning. The display may advance through non-spoken material before stopping; do not mistake that for failure.
5. Run A05 with alternate input, checking microphone indicator and actual following; verify camera audio still works. Fall back to internal recognition + independent RØDE programme audio if USB routing is inconvenient.
6. Adjust one variable at a time (light, phone brightness, text width, coverage angle); repeat a short passage and log it. Capture A06/A07 and inserts only after a satisfactory baseline.
7. Import one pair of clips and the onboard audio into Resolve. Synchronise using clap/waveform, check drift near end, compare camera colour and audio, cut R5 → genuine Pocket reveal → R5 and preserve a real pause. Test a split screen if text is too small in the wide shot.

## Take log

Copy this row for each take. Store media outside Git; retain only non-sensitive notes and selected approved assets.

| Take | Script | Pocket position | R5/Pocket settings | Lighting | Phone brightness / text size / width | Recognition input | Programme audio / sync | Observations / preferred setup |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A01-01 | 01 | | | | | | | |

## Success criteria

- [ ] Main image looks like a normal polished presentation; eye movement and reflections acceptable.
- [ ] Pocket coverage reveals how the rig works and provides at least one readable real-time view of the script.
- [ ] Pace changes, natural silence and resumption apparent in simultaneous footage.
- [ ] Reliable recognition input identified, with clean R5 audio and verified onboard backup.
- [ ] Clips sync and colour match sufficiently for a short multicamera edit.
- [ ] Record preferred placement, lighting, display and audio settings plus issues to resolve before principal photography.

Use scripts/01-cold-open.md, scripts/03-speech-following.md, scripts/04-studio.md and optionally scripts/02-the-problem.md. These are working editorial drafts. No need to film release announcement, overlay or installation tomorrow.
