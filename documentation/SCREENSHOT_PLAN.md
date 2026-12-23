# User guide screenshots — Android Release 1.0

The guide uses real Android screenshots of the accepted production candidate
1.0.0+4 (build source `9b111c8fa862364f2e1db1a0f6397126a7ae367c`).
The Oppo Find X9 Pro is the primary documentation device. Galaxy Note 9
screenshots illustrate older Android permission and file-selection behaviour.
See [release qualification](development/android-release-qualification.md).

## Authoritative screenshot collection

The 24 screenshots (20 Oppo and four Galaxy Note 9) are tracked in
`documentation/user/images/` from commit `44a1808`. This is the single
authoritative collection. The temporary `UserGuideScreenshots/` capture
directory was removed after the asset commit was pushed. The Note 9 picker
navigation screenshot was redacted before its first commit to remove a
personal account address. The redacted PNG was verified by SHA-256.
All 24 files are non-empty and have unique filenames.

Use the actual on-screen wording and controls. Prefer consistent display
settings and native-resolution images; use responsive display sizing rather
than stretching or upscaling. Retain system UI where needed to explain an
Android procedure. Inspect each image before committing it for visible
personal information, camera imagery, notifications, file paths and other
unintended content. Retake or redact publication copies if necessary.
Provide meaningful alt text and captions where useful. Avoid duplicate images
when a cross-reference is sufficient.

## Oppo Find X9 Pro

The following filenames are relative to `documentation/user/images/`.

| Filename | Guide page | Purpose |
| --- | --- | --- |
| first-launch-permissions.png | Getting started → Android | Initial permissions |
| overlay-permission-settings.png | Getting started → Android | Android overlay special access |
| first-launch-permissions-complete.png | Getting started → Android | Permissions complete |
| home-screen.png | Getting started → Android | Opening screen |
| home-menu.png | Retained, not displayed | Menu before script selection; redundant in the first-use walkthrough |
| model-download.png | Getting started → Android | Speech-model preparation |
| script-loaded.png | Getting started → Android | Script opened |
| teleprompter-running.png | Controls | Reading display and microphone status |
| application-menu.png | Controls | Menu while presenting |
| display-menu.png | Controls | Display adjustment |
| teleprompter-mirrored.png | Controls | Mirror mode |
| settings.png | Settings | Application language selection |
| teleprompter-french.png | Settings | French script with English interface |
| about.png | Settings | About and licences |
| overlay-activation.png | Controls → Android overlay controls | Starting the overlay |
| camera-overlay.png | Controls → Android overlay controls | Script over camera preview |
| overlay-opacity-menu.png | Controls → Android overlay controls | Overlay display adjustment |
| overlay-floating-restore.png | Controls → Android overlay controls | Full-colour floating app icon |
| camera-overlay-landscape.png | Controls → Android overlay controls | Landscape operation |
| camera-overlay-notification.png | Controls → Android overlay controls | Overlay notification and Stop action |

## Samsung Galaxy Note 9

The `note9-` prefix distinguishes these images from equivalent Oppo views.
Three appear in the separate earlier-Android section of Getting started → Android; the fourth is retained as a reference image.

| Filename | Purpose |
| --- | --- |
| note9-first-launch-permissions.png | Initial permissions on Android 10 |
| note9-first-launch-permissions-complete.png | Completion without overlay or runtime notification consent (retained, not displayed) |
| note9-script-picker-open-from.png | Top-level picker navigation (redacted) |
| note9-script-picker-internal-storage.png | Folder containing selectable script files |

The Note 9 picker images are a navigation pair. Neither should be captioned
as showing the **Show internal storage** menu option: the maintainer reports
that neither image displays that wording. Describe only the visible content.
Keep the previously verified conditional instruction for enabling internal
storage when available, separate from the illustrated steps. Do not document
the Note 9's tile/list-view limitation.

The Android 10 initial permissions screenshot illustrates capability-dependent
setup in the separate earlier-Android section. The primary first-use
walkthrough uses only Oppo screenshots, in procedural order. The older
Android instructions are expressed in terms of operating-system versions
rather than a particular phone.

## Integration and review

Twenty-two of the 24 screenshots are referenced once in the four guide
pages above. Retain the two unused images in the authoritative collection;
include images in the guide only when they explain a step or feature.
Use responsive portrait groups (maximum 300 CSS pixels per portrait image),
a wider landscape image, captions and links to the native-resolution PNGs.
The layout uses Markdown image links within HTML figures processed by
Zensical's `md_in_html` extension and shared stylesheet.
Build both standard and offline Zensical variants in strict mode using the
supported guide build wrapper. Review image
readability, sizing, captions and navigation on desktop and mobile before
acceptance. Do not deploy the guide or change repository visibility without
explicit maintainer approval.
