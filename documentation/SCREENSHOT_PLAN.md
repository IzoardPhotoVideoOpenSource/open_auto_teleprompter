# User guide screenshots — Android Release 1.0

The guide uses real Android screenshots of the accepted production candidate
1.0.0+4 (build source `9b111c8fa862364f2e1db1a0f6397126a7ae367c`).
The Oppo Find X9 Pro is the primary documentation device. Galaxy Note 9
screenshots illustrate older Android permission and file-selection behaviour.
See [release qualification](development/android-release-qualification.md).

## Originals and publication copies

The maintainer's local `UserGuideScreenshots/` collection contains 24 PNGs
(20 Oppo and four Galaxy Note 9), according to the inventory supplied during
#17 on 16 December 2026. Retain the originals unchanged and outside tracked
documentation. Copy only reviewed images to `documentation/user/images/`.
The inventory below proposes placement; it does not establish that the images
have been visually reviewed or incorporated in the guide.

Use the actual on-screen wording and controls. Prefer consistent display
settings and native-resolution images; use responsive display sizing rather
than stretching or upscaling. Retain system UI where needed to explain an
Android procedure. Inspect each image before committing it for visible
personal information, camera imagery, notifications, file paths and other
unintended content. Retake or redact publication copies if necessary.
Provide meaningful alt text and captions where useful. Avoid duplicate images
when a cross-reference is sufficient.

## Oppo Find X9 Pro

The source directory is `UserGuideScreenshots/Oppo/`. Keep the filenames
below for reviewed publication copies.

| Original filename | Proposed guide page | Purpose |
| --- | --- | --- |
| first-launch-permissions.png | Getting started | Initial permissions |
| overlay-permission-settings.png | Getting started | Android overlay special access |
| first-launch-permissions-complete.png | Getting started | Permissions complete |
| home-screen.png | Getting started | Opening screen |
| home-menu.png | Getting started | Menu before script selection |
| model-download.png | Getting started | Speech-model preparation |
| script-loaded.png | Getting started | Script opened |
| teleprompter-running.png | Controls / Getting started | Reading display and microphone status |
| application-menu.png | Controls | Menu while presenting |
| display-menu.png | Controls | Display adjustment |
| teleprompter-mirrored.png | Controls | Mirror mode |
| settings.png | Settings | Application and script language preferences |
| teleprompter-french.png | Settings | French-language example; confirm actual UI and script language |
| about.png | Settings | About and licences |
| overlay-activation.png | Recording with a phone camera | Starting the overlay |
| camera-overlay.png | Recording with a phone camera | Script over camera preview |
| overlay-opacity-menu.png | Recording with a phone camera | Overlay display adjustment |
| overlay-floating-restore.png | Recording with a phone camera | Full-colour floating app icon |
| camera-overlay-landscape.png | Recording with a phone camera | Landscape operation |
| camera-overlay-notification.png | Recording with a phone camera | Overlay notification and Stop action |

## Samsung Galaxy Note 9

The source directory is `UserGuideScreenshots/GalaxyNote9/`. Prefix the
publication filenames with `note9-` to distinguish them from the Oppo images.

| Original filename | Publication filename | Proposed purpose |
| --- | --- | --- |
| first-launch-permissions.png | note9-first-launch-permissions.png | Initial permissions on Android 10 |
| first-launch-permissions-complete.png | note9-first-launch-permissions-complete.png | Completion without overlay or runtime notification consent |
| script-picker-open-from.png | note9-script-picker-open-from.png | Top-level picker navigation |
| script-picker-internal-storage.png | note9-script-picker-internal-storage.png | Folder containing selectable script files |

The Note 9 picker images are a navigation pair. Neither should be captioned
as showing the **Show internal storage** menu option: the maintainer reports
that neither image displays that wording. Describe only the visible content.
Keep the previously verified conditional instruction for enabling internal
storage when available, separate from the illustrated steps. Do not document
the Note 9's tile/list-view limitation.

Use the two permissions images as an optional comparison if they make the
capability-dependent setup clearer without duplicating the primary workflow.

## Integration and review

Replace obsolete screenshot placeholders with reviewed image references
where the images help the reader complete the relevant action. Confirm that
the hamburger navigation, current-word indicator and floating restore icon
match the final application; do not use historical transport-control callouts.
Build both standard and offline MkDocs variants in strict mode. Review image
readability, sizing, captions and navigation on desktop and mobile before
acceptance. Do not deploy the guide or change repository visibility without
explicit maintainer approval.
