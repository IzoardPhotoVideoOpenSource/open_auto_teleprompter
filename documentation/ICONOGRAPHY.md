# Open Auto Teleprompter — visual identity and iconography

Design record for [issue #21](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/21) and the compact overlay restore icon decision (legacy issue 47, documented below).
Status: launcher artwork accepted on Oppo CPH2791 (full colour, alternate shapes and themed icon); icons_launcher adopted; Android debug build and overlay startup validated. Notification visual and Stop-action validation transferred to first-launch permission setup (legacy issue 46). iOS device validation, wider branding and provenance review remain pending.

For the wider editorial identity, preferred typography and promotional palette established during Issue #8, see [Branding](BRANDING.md). This document remains the authority for the existing icon artwork and platform-specific assets.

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

The candidate editable vector master is `artwork/iconography/app-icon-master.svg` (commit `234fe58`). It reproduces the reference geometry using native SVG paths, rounded rectangles and gradients, with separate named background and foreground groups. The square canvas is full bleed, with no white margin or baked-in corner mask. The finish is intentionally flatter: raster glow and fine reflections have not been reproduced. A 512 × 512 render was generated successfully using CairoSVG and visually compared against the original. The maintainer approved this master. The resulting launcher artwork was accepted by the maintainer on the Oppo, including alternative shapes and themed appearance. Keep the original PNG for comparison. Keep the editable source artwork, source PNG exports and pinned icons_launcher configuration in version control. Use deterministic local generation rather than adding an unnecessary runtime dependency. Commit required platform resources, not arbitrary build outputs.

## Asset family and priorities

| Asset | Direction / validation |
| --- | --- |
| Full-colour launcher icon | Preserve the approved visual identity; produce full-bleed background and appropriately inset foreground, without baked-in platform corner masks or white margins. |
| Android adaptive launcher icon | Separate foreground and background layers; validate geometry under different launcher masks. Provide appropriate legacy launcher resources and check manifest wiring. |
| Android themed icon | Simplified monochrome silhouette/layer that survives system tinting; keep meaningful negative space. |
| Android foreground-service notification icon | Separate, simple single-colour alpha-mask icon; check actual service notification and overlay lifecycle. Do not reuse the full-colour launcher bitmap. |
| iOS AppIcon | Prepare required asset-catalog artwork; let the platform handle masking; validate on a device when available. |
| Logo and typography | Combine the related mark with the Open Auto Teleprompter wordmark; typography and final lockups are not yet selected. |
| GitHub and documentation | Derive suitable graphics from approved artwork; avoid duplicating unrelated visual styles. |
| Soft-launch video | Develop consistent title and closing graphics, with layout and animation decisions still open. |
| Compact Android overlay restore button | Reuse the full-colour adaptive launcher icon so the floating control is recognisable as belonging to Open Auto Teleprompter. |
| In-app controls | Review navigation, transport, speech-following, display and overlay controls for clarity and consistency. Keep conventional platform icons unless there is a specific reason to change them. |

## Platform audit and derived artwork

The maintainer's 29 November 2026 local audit on the clean original issue 44 branch found five density-specific Android launcher PNGs, no adaptive or themed launcher definition, two uses of the system speech icon in OverlayService.java, and 15 existing iOS AppIcon PNGs referenced by Contents.json. No launcher_icons or native_splash configuration was found in pubspec.yaml. Issue #21 preserved the existing launcher resource name, splash resources and the then-current overlay restore-eye icon. legacy issue 47 subsequently replaced the displayed eye with the launcher artwork.

The candidate source variants are:

- `artwork/iconography/app-icon-themed.svg`: white outline, two script lines, five-bar waveform and base; transparent background. System tint determines displayed colour.
- `artwork/iconography/app-icon-notification.svg`: white outline, one script line and three-bar waveform, no base; transparent background.

The maintainer approved the monochrome small notification icon, optional full-colour large icon and cyan accent. Both existing notification builders use `R.drawable.ic_notification`, `Icon.createWithResource(this, R.mipmap.ic_launcher)` and the master active-line cyan `#08F0F4`. Notification appearance is controlled by Android; verify it after permission setup in legacy issue 46. No operational error alerts are implemented here; those are assessed in legacy issue 45.

## Reproducible generation: icons_launcher

Use [icons_launcher 3.1.0](https://pub.dev/packages/icons_launcher/versions/3.1.0), pinned as a development dependency in pubspec.yaml, with the root `icons_launcher.yaml` configuration. The approved SVG masters are the editable design sources. The five committed 1536 × 1536 PNG inputs in `artwork/iconography/exports/` are the generation inputs:

| File | Contents |
| --- | --- |
| app-icon.png | Opaque full-colour master |
| background.png | Opaque gradient background group |
| foreground.png | Transparent adaptive foreground |
| themed.png | White alpha mask for themed launcher |
| notification.png | White alpha mask for small notification |

The initial PNG exports were rendered using CairoSVG and Pillow; these are not required project dependencies. Future artwork edits can be exported using a standard SVG editor such as Inkscape. Preserve transparency and padding: adaptive foreground and themed artwork were centred by occupied bounds and fitted to a 63 dp diameter circle on the 108 dp equivalent canvas, within Android's 66 dp safe zone. Do not include the baked-in corner mask or white margin from the reference PNG.

On a clean issue branch from the repository root:

```sh
flutter pub get
dart run icons_launcher:create
```

The tool writes directly to tracked platform resource locations. Review the diff, image dimensions and alpha properties, resource XML and iOS catalogue before committing. Remove obsolete unreferenced icons only after inspecting Contents.json. Keep generated resources, source PNGs, configuration and lockfile in version control. No custom platform-generation script or Python environment is needed.

| Destination | Output |
| --- | --- |
| Android `mipmap-{density}/ic_launcher.png` | 48 dp opaque legacy icon |
| Android `mipmap-{density}/ic_launcher_{background,foreground,monochrome}.png` | 108 dp adaptive layers |
| Android `mipmap-anydpi-v26/ic_launcher.xml` | Adaptive and monochrome references |
| Android `drawable-{density}/ic_notification.png` | 24 dp alpha-mask notification icon |
| Android `android/app/src/main/ic_launcher-playstore.png` | Play Store artwork |
| iOS `Runner/Assets.xcassets/AppIcon.appiconset/` | 16 opaque PNGs and universal Contents.json |

The maintainer ran the package successfully, verified Android and iOS PNG dimensions and alpha-channel properties using macOS sips, removed four obsolete iOS template images and committed inputs, outputs and lockfile (`1f45058`). No existing package versions changed. Notification branding was committed in `8f79505`. The Android debug APK built and installed; the runtime log showed the overlay service starting and renderer attaching. The maintainer accepted normal launcher appearance, alternative shapes and themed icons. The bespoke Python generator and requirements were removed. Review development dependency licensing during normal release preparation.

## Compact Android overlay restore button

The floating restore button appears above another app while the teleprompter script is hidden. Unlike controls within the teleprompter itself, it benefits from an identifiable application mark. The maintainer accepted the existing full-colour launcher artwork in place of the eye on 2 December 2026, following the legacy issue 47 experiment on Oppo CPH2791 and Samsung SM-N986B.

Use `R.mipmap.ic_launcher` without a monochrome tint, proportionally fitted to the entire existing 56 dp square button with zero padding. Retain the dark grey rounded background and ripple; reduce image opacity to 60% while the control is disabled and restore full opacity when it is ready. The adaptive icon mask can differ by device, leaving a small amount of the background visible at the corners. This was accepted for Release 1.0. Keep launcher and notification resources unchanged; preserve the button's accessibility description, gestures, dimensions, orientation and overlay lifecycle.

See [Controlling the overlay](user/camera-overlay.md#access-controls-in-the-other-app) for the user workflow. Device evidence and acceptance were recorded under legacy issue 47; see the [Android release qualification](development/android-release-qualification.md) for the retained device evidence.

## Permissions and notification validation

The first device test did not show the app's foreground service notification in the drawer. The manifest did not declare POST_NOTIFICATIONS. Android 13+ can run a foreground service without the notification runtime grant; visibility in the notification drawer is not assured. System overlay permission warnings are distinct and cannot be branded by the app.

Maintainer decision 30 November 2026: offer and explain all applicable permissions during first-launch setup, not when the presenter is about to record. Implement and validate that workflow in legacy issue 46, including notification permission and the notification appearance/Stop action. Do not gate overlay operation on optional notification permission. Preserve both notification icons and accent. Keep actual capture error alerts in legacy issue 45. No new notification permission behaviour is implemented by this iconography branch.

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

- Notification icon appearance and Stop action after first-launch permission setup (legacy issue 46).
- Formal wordmark lockups and remaining video graphics; preferred editorial typography and palette are recorded in [Branding](BRANDING.md).
- Artwork licensing/provenance notice, if needed.
- Release 1 blocking status and final acceptance after device testing.
