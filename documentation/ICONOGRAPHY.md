# AutoTeleprompter — visual identity and iconography

Design record for [issue #44](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/44).
Status: visual direction agreed 29 November 2026; reference preserved; vector master approved by maintainer; monochrome variants accepted for experimentation; existing Python generator suspended; trial of icons_launcher 3.1.0 configured; package generation and PNG metadata checks passed; generated resources committed; notification branding integrated; build and device validation pending.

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

The candidate editable vector master is `artwork/iconography/app-icon-master.svg` (commit `234fe58`). It reproduces the reference geometry using native SVG paths, rounded rectangles and gradients, with separate named background and foreground groups. The square canvas is full bleed, with no white margin or baked-in corner mask. The finish is intentionally flatter: raster glow and fine reflections have not been reproduced. A 512 × 512 render was generated successfully using CairoSVG and visually compared against the original. The maintainer approved this master. It is not yet a final launcher asset; mask safety and device appearance remain unverified. Keep the original PNG for comparison. Store editable source artwork, any variants, the generation script and its documented dependencies together or in the repository's established tooling locations. Record exact output locations, export dimensions and the generation command once implemented. Use deterministic local generation rather than adding an unnecessary runtime dependency. Commit required platform resources, not arbitrary build outputs.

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

## Platform audit and derived artwork

The maintainer's 29 November 2026 local audit on the clean Issue 44 branch found five density-specific Android launcher PNGs, no adaptive or themed launcher definition, two uses of the system speech icon in OverlayService.java, and 15 existing iOS AppIcon PNGs referenced by Contents.json. No launcher_icons or native_splash configuration was found in pubspec.yaml. Preserve the existing launcher resource name, splash resources and overlay restore-eye icon.

The candidate source variants are:

- `artwork/iconography/app-icon-themed.svg`: white outline, two script lines, five-bar waveform and base; transparent background. System tint determines displayed colour.
- `artwork/iconography/app-icon-notification.svg`: white outline, one script line and three-bar waveform, no base; transparent background.

The maintainer accepted the monochrome notification approach and agreed to experiment with an optional full-colour large notification icon and a cyan accent. Neither notification variant is wired into the app yet. Validate the notification silhouette at small sizes and the themed glyph under launcher masks before final acceptance.

Generate the full-colour adaptive layers directly from the named groups in the approved master, rather than maintain duplicate SVG geometry. Android requires 108 dp layers and a central 66 dp safe zone (see [Android adaptive icon guidance](https://developer.android.com/develop/ui/compose/system/icon_design_adaptive)); centre and scale the foreground and themed glyph to fit the safe zone. Provide legacy launcher PNGs at 48, 72, 96, 144 and 192 px. Keep the existing iOS Contents.json and generate opaque RGB PNGs at the exact sizes listed there. Use a standalone, documented generation tool; no Flutter runtime dependency. Replace both system small-icon references in OverlayService.java only after the notification resource exists.

## Preferred generation trial: icons_launcher

Following a review of existing Flutter/Dart tools, the maintainer agreed to evaluate [icons_launcher 3.1.0](https://pub.dev/packages/icons_launcher/versions/3.1.0) before using bespoke platform-generation code. The exact version is pinned in dev_dependencies and configuration lives in the root `icons_launcher.yaml`. No additional runtime dependency is intended. The original SVG artwork remains authoritative.

Five 1536 × 1536 PNG exports are required in `artwork/iconography/exports/`: `app-icon.png` (opaque full-colour master), `background.png` (opaque background group), `foreground.png` (transparent foreground group), `themed.png` (white alpha glyph), and `notification.png` (white alpha glyph). For the initial trial these were rendered from the approved master and committed variant geometry using CairoSVG 2.8.2 and Pillow 12.3.0 in the assistant environment. The adaptive foreground and themed mark are centred by occupied bounds and fitted to a 63 dp diameter circle on a 108 dp equivalent canvas. The maintainer will import the five exports into the repository. Future revisions can export from the SVGs using a standard SVG editor such as Inkscape, retaining the same geometry, transparency and padding; no platform-specific Python code is required.

On a clean issue branch, after the exports are present, run:

```sh
flutter pub get
dart run icons_launcher:create
```

The package writes to the working tree directly, including the iOS asset catalogue. Review the diff, actual adaptive dimensions/padding and XML, notification resource name and alpha mask, iOS image dimensions/opacity and catalogue references, dependency lockfile, and any other changed files before accepting. No assumption is made that its generated resource names, filenames or catalogue structure match those of the suspended generator. The package's published implementation uses universal iOS entries and may leave obsolete files; review and remove only unreferenced obsolete icons if appropriate. Both Android notification builders now use the actual generated small-icon resource, `R.drawable.ic_notification`, and a cyan accent matching the master active line (`#08F0F4`). For the optional large icon, the trial uses `Icon.createWithResource(this, R.mipmap.ic_launcher)` via the platform's Icon overload, avoiding a duplicate bitmap and allowing the system to resolve the appropriate launcher drawable. Verify the adaptive drawable actually renders acceptably in the notification panel; if not, omit the optional large icon or use a dedicated bitmap. Review development dependency licensing in the normal release process.

If the trial meets the requirements, delete `generate_icons.py` and `requirements.txt`, remove the superseded generation instructions below, and document the accepted workflow. Do not install or run the Python generator in parallel. Do not delete the SVG masters, reference PNG or five package input exports. Keep generated app resources and the resolved lockfile in version control. The maintainer ran the package successfully, verified the dimensions and alpha-channel properties of the Android and 16 iOS PNGs with macOS sips, removed four unreferenced iOS template PNGs, and committed the inputs, outputs and lockfile (`1f45058`). No existing dependency versions changed. Actual pixel-level mask appearance and platform compilation remain unverified. Notification wiring was committed separately (`8f79505`).

## Suspended Python generation (fallback only, pending trial)

Run the standalone Python 3.10+ generator from the repository root. It requires CairoSVG, Pillow and a system Cairo library, not a Flutter dependency. Direct Python dependency versions are recorded in `artwork/iconography/requirements.txt`. Rendering may differ slightly across versions of native Cairo; reproducibility here means regeneration from the same sources and settings, not a guarantee of identical bytes across operating systems.

On macOS with Homebrew (install Cairo if it is not already installed):

```sh
brew install cairo
mkdir -p BuildLogs
python3 -m venv BuildLogs/iconography-venv
source BuildLogs/iconography-venv/bin/activate
export DYLD_FALLBACK_LIBRARY_PATH="$(brew --prefix)/lib:${DYLD_FALLBACK_LIBRARY_PATH:-/usr/local/lib:/usr/lib}"
python -m pip install -r artwork/iconography/requirements.txt
python artwork/iconography/generate_icons.py > BuildLogs/issue-44-iconography-generation.log 2>&1
```

Default mode generates and validates 47 resources in `BuildLogs/issue-44-iconography-assets/`, mirroring repository-relative paths. It leaves tracked app assets untouched. Review `preview.png` within that directory: it shows approximate circle/rounded launcher masks, themed tint, and small/large notification icons. These are simulations, not device screenshots.

After approval, rerun with `--install` to generate again and copy the validated resources into the working tree. Review and commit the resource changes separately. The generator itself never commits or pushes.

| Destination | Output |
| --- | --- |
| Android `mipmap-{density}/ic_launcher.png` | 48 dp legacy launcher, full-colour RGB |
| Android `drawable-{density}/ic_launcher_background.png` | 108 dp full-bleed RGB background |
| Android `drawable-{density}/ic_launcher_foreground.png` | 108 dp transparent foreground |
| Android `drawable-{density}/ic_launcher_monochrome.png` | 108 dp white alpha mask |
| Android `mipmap-anydpi-v26/ic_launcher.xml` | Adaptive foreground/background |
| Android `mipmap-anydpi-v33/ic_launcher.xml` | Adaptive icon plus themed layer |
| Android `drawable-{density}/ic_notification_small.png` | 24 dp white alpha mask |
| Android `drawable-{density}/ic_notification_large.png` | 64 dp optional full-colour RGB artwork |
| Existing iOS AppIcon catalogue | 15 opaque RGB PNGs, generated from Contents.json sizes |

Foreground and themed artwork are centred by their occupied bounds and fitted to a 63 dp diameter circle within the 66 dp safe zone, allowing for resampling. The script checks dimensions, alpha extrema, safe-zone radius (one-pixel sampling tolerance), PNG integrity and XML well-formedness. Android resource compilation and iOS asset catalogue compilation are separate validation steps. The notification artwork and accent will be wired into both existing notification builders after generated resources are installed. Do not change overlay lifecycle, notification actions or splash assets.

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

- Platform-specific scaling and any refinements required by device testing.
- Approval and small-size validation of candidate monochrome and notification variants.
- Wordmark typography, branding lockups and video graphics.
- Artwork licensing/provenance notice, if needed.
- Release 1 blocking status and final acceptance after device testing.
