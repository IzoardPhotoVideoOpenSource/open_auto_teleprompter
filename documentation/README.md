# Building the Open Auto Teleprompter User Guide

The user guide is authored in Markdown under `documentation/user/` and uses
`mkdocs-user.yml`.

## One-time setup on macOS

From the project root:

```bash
python3 -m venv .venv-docs
source .venv-docs/bin/activate
python -m pip install --upgrade pip
python -m pip install -r documentation/requirements.txt
```

The virtual environment is local tooling only and should not be committed.

## Preview while editing

```bash
source .venv-docs/bin/activate
mkdocs serve -f mkdocs-user.yml
```

MkDocs will print the local URL to open in a browser.

## Build the normal static site

```bash
source .venv-docs/bin/activate
mkdocs build -f mkdocs-user.yml
```

Output is written to `build/user-guide/`.

## Build the offline version

```bash
source .venv-docs/bin/activate
OFFLINE=true mkdocs build -f mkdocs-user.yml --clean
```

Then open `build/user-guide/index.html` directly in a browser.

## Sample-script downloads

The original sample scripts live in `user/downloads/sample-scripts/`.
The local `hooks/sample_downloads.py` MkDocs hook treats the Markdown scripts
as downloadable files rather than documentation pages. Both normal and offline
builds preserve the original files under `downloads/sample-scripts/` in the
site output. No separate packaging step is required.

## Zensical evaluation (Issue #17)

Evaluate Zensical alongside the existing MkDocs build before deciding whether
to migrate. No production deployment or repository visibility change is part
of this experiment. Use Python 3.11 or newer and a separate environment under
the ignored `build/` directory. From the repository root:

```bash
python3 -m venv build/zensical-venv
source build/zensical-venv/bin/activate
python -m pip install "zensical==0.1.6" "PyYAML==6.0.3"
zensical --version
python documentation/tools/evaluate_zensical.py
```

The evaluation script derives a separate configuration from `mkdocs-user.yml`,
uses the Classic theme and builds a temporary copy of the existing guide.
It does not modify the MkDocs environment, guide source, screenshots or original
sample scripts. The temporary copy avoids rendering downloadable Markdown
scripts as pages; after the build the script restores the original download
filenames, checks the rendered download links and compares all four assets
byte-for-byte with their sources.

Preview the actual completed static site, including its processed downloads:

```bash
python -m http.server 8001 --bind 127.0.0.1 \
  --directory build/zensical-evaluation/online/site
```

Open http://127.0.0.1:8001/ in a browser. Stop the server with Ctrl-C.
To evaluate the file-system build separately:

```bash
python documentation/tools/evaluate_zensical.py --offline
open build/zensical-evaluation/offline/site/index.html
```

The offline build enables native offline search and the privacy plugin to
localise external browser assets. It may need an Internet connection during
the build to retrieve the worker shim. Verify offline search and navigation
with the network disabled and a fresh browser session; the existence of the
build alone does not establish offline operation. Review any bundled external
asset's provenance and licensing before adoption or distribution.

Compare both variants with the established MkDocs guide: strict build status,
navigation and search, responsive images and full-resolution links, inline
icons, internal links and anchors, and the four exact sample downloads. Check
desktop and mobile layouts, and test the offline variant directly from the
file system. The evaluation outputs and environment remain Git-ignored.
The existing MkDocs commands remain the supported build method until the
maintainer accepts the results.

References: [migration](https://zensical.org/docs/compatibility/mkdocs/migration/),
[plugin compatibility](https://zensical.org/docs/compatibility/mkdocs/plugins/),
[offline usage](https://zensical.org/docs/setup/offline/).

## Documentation scope

The end-user guide is the content published by the user-guide MkDocs
configuration. Developer and release-maintainer documentation is maintained
separately in this repository:

- [Android build requirements and runtime compatibility](development/android-build-requirements.md)
- [Android release signing and key custody](development/android-release-signing.md)
- [Android release qualification and compatibility evidence](development/android-release-qualification.md)
- [Speech model preparation](development/speech-model-preparation.md)
- [Public release plan](RELEASE_PLAN.md)

Open the developer documents directly in VS Code's Markdown preview or on GitHub.

## Application icons in the guide

The guide uses local SVG copies of the Google Material Design Icons (filled or outlined to match the app) to match the corresponding Flutter controls. Use relative Markdown image links with descriptive alternative text, for example:

```markdown
![Hide teleprompter](images/icons/visibility-off.svg){ .app-icon width="24" }
```

The icon files, source attribution and Apache 2.0 licence are in [user/images/icons](user/images/icons/NOTICE.txt). They are included with the guide for offline use. The `.app-icon` class in `user/stylesheets/extra.css` scales icons with the surrounding text and aligns them vertically. Use the icons alongside the corresponding control names when they help readers locate an action. Keep icons consistent with the application when controls change.
