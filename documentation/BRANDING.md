# Open Auto Teleprompter — branding and editorial identity

Decision record: 13 December 2026, developed during the Android 1.0 soft-launch video ([Issue #19](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/19)). The maintainer selected Bodoni 72 Smallcaps for the product-name line and Baskerville for the remaining title text to align with the existing Izoard Photo Video typography. Extend this visual language to other Open Auto Teleprompter materials where practical.

This is the project-wide editorial branding reference, not a specification for changing the application UI. See [visual identity and iconography](ICONOGRAPHY.md) for the approved mark, platform icons, source artwork and generation procedure. Existing app artwork and functional controls are unchanged. This document does not define a corporate identity for other Izoard Photo Video projects.

## Naming and message

Use **Open Auto Teleprompter** as the public product name, with these spaces and capitalisation in prose. Display small capitals may be used in editorial graphics. Keep existing GitHub URLs and technical identifiers until any separately approved migration.

The central benefit is that the teleprompter follows the presenter, not the other way round. Lead with natural delivery, rather than implementation or a list of features. The principal launch message is “A free teleprompter that follows your voice”. Free and open source are complementary claims: the software is GPL-3.0-or-later. Android is the supported Release 1.0 platform; do not imply currently available iOS support or promise iOS dates, PiP or parity. Platform lines should reflect the applicable release.

## Typography

| Role | Preferred treatment |
| --- | --- |
| Product name / editorial brand line | Bodoni 72 Smallcaps |
| Main headlines and benefit statements | Baskerville |
| Supporting lines and editorial copy | Baskerville |
| Functional UI, code and technical controls | Retain suitable platform and existing accessible typography |

The first two typefaces are the maintainer's selection for the opening video title, replacing the earlier proposed sans-serif treatments. Use them for editorial assets wherever legible and available. Choose compatible serif fallbacks (for example Georgia or a generic serif for body copy, and a suitable small-cap display treatment for the brand line) on platforms without these fonts; exact fallback choices are provisional. Do not assume macOS fonts are installed on Android, Windows or other viewers. Do not bundle, redistribute or embed font files without checking the applicable licence and permissions. Rendered graphics may be used where appropriate; keep accessible text alternatives for essential information. Maintain legible text sizes and weights, especially on mobile and in long-form documentation. No application font change is authorised by this document.

## Promotional colour palette

The following sRGB hex values are the preferred design starting point developed during title-card planning. The exact final graded title colours and opacity have not been sampled from the maintainer's edited video. These are editorial colours, not replacements for the icon master's own palette.

| Role | Hex | RGB (0–255) | Use |
| --- | --- | --- | --- |
| Deep navy | #111827 | 17, 24, 39 | Dark backgrounds and scrims |
| Cyan | #38BDF8 | 56, 189, 248 | Brand line, vertical accent, selective highlights |
| White | #FFFFFF | 255, 255, 255 | Principal message |
| Soft white | #D7E2EA | 215, 226, 234 | Supporting text |
| Muted blue-grey | #A9BAC7 | 169, 186, 199 | Optional secondary information |

Earlier explorations included #0F1722 navy and #5EE6FF cinematic cyan; retain them as optional alternatives, not additional mandatory colours. Prefer the core navy/cyan family for consistency. Preserve the approved icon artwork as supplied; do not change its active-line cyan or notification colour to match the promotional cyan.

Ensure adequate contrast against actual images and backgrounds. Do not rely on colour alone to convey functional state.

## Composition and imagery

Prefer a restrained editorial style consistent with The Considered Video and Izoard Photo Video. Use real photography and genuine device demonstrations where possible. A strong studio-rig photograph can establish the context, but other imagery should also represent compact and phone-only workflows; the product does not require a physical teleprompter.

The video title treatment uses a left-aligned hierarchy, generous spacing, a slim cyan vertical bar and an appropriately darkened photographic background. The proposition should be more prominent than the product name; supporting text is smaller and quieter. Use the middle dot (U+00B7) with spaces as a separator where appropriate. Prefer simple fades and dissolves over elaborate logo animation. Adapt composition and line breaks to the actual image and medium; preserve readability at small sizes. Exact dimensions, tracking, font weights, scrim opacity and timing remain asset-specific, not universal design rules.

## Soft-launch opening title

Proposed wording from Issue #19:

```text
OPEN AUTO TELEPROMPTER
A free teleprompter
that follows your voice
Free · Open source · Android
```

Use the studio-rig still as the photographic background and dissolve into the existing opening piece to camera. The product-name line uses Bodoni 72 Smallcaps; the remainder uses Baskerville. The final edit, actual typography sizes, colours, timing and approved frame should be verified before treating those as a reproducible asset specification.

For this video the maintainer found cyan became white when graphics were embedded in the photograph's Fusion composition. Separate standard Edit-page text titles above the graded photograph gave a good-looking result. Keep graphic layers independent of the photograph's clip-level CST/grade where practical; use a separate solid-colour generator for the bar. This is a recorded workflow preference, not a universal Resolve colour-management rule.

The video uses a manual DaVinci YRGB workflow with DaVinci Wide Gamut/Intermediate timeline and Rec.2020 ST2084 HDR output. Hex values describe intended SDR design appearance, not PQ code values or absolute luminance. Verify actual HDR graphics brightness, saturation and SDR conversion against the finished picture; a suggested 203-nit graphics-white starting point is not a measured final setting. Do not assume a simple RGB conversion alone ensures matching appearance.

## Applying the identity

| Material | Application |
| --- | --- |
| Launch and subsequent videos | Preferred title typography, palette, accents and photographic approach; keep real demonstrations and accessible captions |
| Thumbnails, excerpt and announcement imagery | Adapt hierarchy and text density for small screens; retain the product name and clear user benefit |
| GitHub README, release notes and project graphics | Use approved icon assets, consistent naming and benefit-led messaging; use styled artwork rather than forcing fonts into Markdown |
| User guide and web materials | Apply palette and editorial typography where feasible and licensed; preserve readability, responsive layout, offline support and functional icons |
| Application and platform assets | Preserve approved icons and normal functional UI; consider any branding changes separately with accessibility and platform validation |

Apply progressively as materials are created or revised. No retrospective redesign of all existing documentation, application UI or assets is required. Link back to this document rather than duplicating the palette and typography in release-specific plans.

## Outstanding decisions

- Inspect a final title frame and record its actual settings or approved visual reference, if useful for future reproduction.
- Approve reusable logo/wordmark lockups, including clear space, minimum sizes and light-background alternatives.
- Confirm web/guide font availability, licensing and fallback choices before implementation.
- Develop matching closing graphics, thumbnail and supporting launch assets as needed; review their actual appearance and approval status individually.

Publication and release approval remain with the maintainer.
