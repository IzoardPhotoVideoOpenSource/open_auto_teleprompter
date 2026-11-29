# AutoTeleprompter — visual identity and iconography

Design record for [issue #44](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/44).
Status: visual direction agreed 29 November 2026; reference preserved and candidate vector master created; approval, platform assets and device validation pending.

## Purpose

The identity should communicate two things: a teleprompter, and a teleprompter that follows the presenter's speech rather than scrolling only at a fixed rate. It should feel like a professional creative tool, remain recognisable at small sizes, and work across Android, iOS, documentation and video. It must not imply that separate teleprompter hardware or audio recording is required.

## Design evolution

1. Initial concept: a tapered teleprompter screen on a dark blue/purple background, steel-blue script lines, a cyan highlighted line and a white waveform in an overlapping circular arrow, with a tripod. The highlighted line indicates awareness of script position; the waveform implies active speech processing rather than recording. The arrow originally represented automation, but could be mistaken for repeat or synchronisation. The tripod suggested unnecessary dependence on physical hardware.
2. First evolution: integrate the waveform into the lower part of the teleprompter screen, remove the circular arrow and tripod, retain a short screen base, and use cyan curved accents around the waveform. This makes the artwork a single coherent symbol.
3. Preferred reference: reduce glass reflections, eliminating the prominent diagonal reflection. Retain the integrated waveform, active line, blue/cyan colour family, tapered screen and subtle depth. The maintainer preferred this iteration. Final acceptance is subject to actual launcher and notification tests.

## Visual language

- Tapered screen: references traditional teleprompting without requiring a literal camera or tripod.
- Script bars: suggest a readable script; a cyan active line represents speech-following position. It is a symbolic design, not an exact depiction of the application's word indicator.
- White waveform: speech analysis, not a recording control. Curved cyan accents visually connect it to the script.
- Dark navy: cinematic, technical foundation. Steel blue: secondary elements and depth. Cyan: activity and current position. Soft white: high contrast.
- Indicative concept colours (not a sampled or final production palette): navy `#101C40`, steel blue `#456FA8`, cyan `#16D9EF`, soft white `#F5F8FC`. Gradients in the reference include blue and purple; production colours may be refined for contrast and platform fit.
- Avoid unnecessary reflections, outlines, detail, lettering within the launcher icon or symbols that suggest unrelated functionality.
- Prefer conventional Material/Cupertino controls for familiar navigation, playback and other standard operations. Custom symbols should have a concrete functional purpose, consistent stroke and meaningful accessibility labels.

## Source artwork and derived assets

Proposed source directory: `artwork/iconography/` (outside Flutter runtime assets). Preserve the approved original, unchanged, as `artwork/iconography/app-icon-reference.png`.

The original is a ChatGPT-generated RGB PNG, 1254 × 1254 pixels, 1,382,105 bytes, dated 29 November 2026.
SHA-256: `c948e572d3bb0b0a280987c282e253133e2559e5f6c9af2e6cd24eb7833583e5`.
The source image has white space surrounding a pre-rounded square. It is a visual reference, not a platform-ready icon; do not simply resize the entire image to each platform's icon dimensions.

The original PNG was preserved in commit `8b56827`. The maintainer verified the SHA-256 checksum before committing.

The candidate editable vector master is `artwork/iconography/app-icon-master.svg` (commit `234fe58`). It reproduces the reference geometry using native SVG paths, rounded rectangles and gradients, with separate named background and foreground groups. The square canvas is full bleed, with no white margin or baked-in corner mask. The finish is intentionally flatter: raster glow and fine reflections have not been reproduced. A 512 × 512 render was generated successfully using CairoSVG and visually compared against the original. This is a candidate master, not a final launcher asset; mask safety, simplified variants and device appearance remain unverified. Keep the original PNG for comparison. Store editable source artwork, any variants, the generation script and its documented dependencies together or in the repository's established tooling locations. Record exact output locations, export dimensions and the generation command once implemented. Use deterministic local generation rather than adding an unnecessary runtime dependency. Commit required platform resources, not arbitrary build outputs.

## Asset family and priorities

| Asset | Direction / validation |
| --- | --- |
| Full-colour launcher icon | Preserve the approved visual identity; produce full-bleed background and appropriately inset foreground, without baked-in platform corner masks or white margins. |
| Android adaptive launcher icon | Separate foreground and background layers; validate geometry under different launcher masks. Provide appropriate legacy launcher resources and check manifest wiring. |
| Android themed icon | Simplified monochrome silhouette/layer that survives system tinting; keep meaningful negative space. |
| Android foreground-service notification icon | Separate, simple single-colour alpha-mask icon; check actual service notification and overlay lifecycle. Do not reuse the full-colour launcher bitmap. |
| iOS AppIcon | Prepare required asset-catalog artwork; let the platform handle masking; validate on a device when available. |
| Logo and typography | Combine the related mark with the AutoTeleprompter wordmark; typography and final lockups are not yet selected. |
| GitHub and documentation | Derive suitable graphics from approved artwork; avoid duplicating unrelated visual styles. |
| Soft-launch video | Develop consistent title and closing graphics, with layout and animation decisions still open. |
| In-app controls | Review navigation, transport, speech-following, display and overlay controls for clarity and consistency. Keep conventional platform icons unless there is a specific reason to change them. |

## Implementation and validation

1. Preserve and verify the approved reference PNG (complete).
2. Inspect existing Android/iOS resource configuration, notification implementation and relevant in-app icons before editing.
3. Build the vector master and simplified variants; compare against the reference at large and small sizes, including actual launcher masks.
4. Generate and commit Android and iOS assets with a reproducible procedure. Verify platform requirements against current official documentation at implementation time.
5. Install a normal test build on Oppo CPH2791. Inspect launcher, themed icon where supported, app identity and foreground service notification. Verify that the overlay and ordinary presentation remain functional. Check legibility at small sizes and on light/dark backgrounds.
6. Review iOS assets now; defer device validation until hardware is available. Do not claim an iOS test has been performed.
7. Develop and separately approve typography and additional branding. Review provenance and licensing/distribution treatment before release; do not claim trademark clearance or exclusive rights to generated artwork.
8. Follow AGENTS.md for issue-branch review, local checks and merge. Do not introduce unrelated UI, runtime or speech-following changes.

## Open decisions

- Exact vector geometry, final palette and degree of shading.
- Simplified monochrome and notification variants.
- Wordmark typography, branding lockups and video graphics.
- Artwork licensing/provenance notice, if needed.
- Release 1 blocking status and final acceptance after device testing.
