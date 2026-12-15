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
