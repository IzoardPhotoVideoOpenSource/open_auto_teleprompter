# Building the Open Auto Teleprompter User Guide

The guide is authored in Markdown under `documentation/user/` and uses
Zensical with the Classic theme. The native configuration is `zensical.toml`.
Issue #17's online evaluation of Zensical 0.1.6 passed strict building,
download integrity and maintainer browser review. The maintainer chose to
adopt Zensical on 17 December 2026. The permanent native-TOML build passed
strict validation and all four sample-file integrity checks. The maintainer
also accepted the offline guide, including navigation and search with
networking disabled, on 17 December 2026.

## One-time development environment setup

Use Python 3.11 or later. Python 3.13 is the version used for development
and validation on macOS. Create a dedicated virtual environment called
`.venv` in the repository root. It contains the local Python interpreter
configuration, installed packages and commands. The directory is ignored
by Git and must be created separately on each development machine.

The project shares `documentation/requirements.txt`, which pins Zensical,
rather than the installed virtual environment. Keeping `.venv` outside
`build/` means it survives removal of generated output, including
`flutter clean`. No MkDocs installation is required.

### macOS and Linux

From the repository root, create the environment using an appropriate
Python installation. For example, on an Apple Silicon Mac with Homebrew
Python 3.13:

```bash
/opt/homebrew/bin/python3.13 -m venv .venv
source .venv/bin/activate
python --version
python -m pip install -r documentation/requirements.txt
zensical --version
```

On other macOS or Linux installations, substitute the path or command
for your chosen Python 3.11-or-later interpreter, for example
`python3.13 -m venv .venv`.

If `.venv` already exists for a different Python version or project,
rename it or remove it when no longer needed and create a fresh
environment. Do not create a new environment over an existing one:
old executable links and packages can remain. Earlier documentation
environments under `build/zensical-venv/` or `.venv-docs/` can be
removed when no longer needed.

### Other development systems

Use an appropriate Python installation for your operating system. For
example, on Windows with Python 3.13 and the Python launcher, the
equivalent setup in PowerShell is:

```powershell
py -3.13 -m venv .venv
.\.venv\Scripts\python.exe --version
.\.venv\Scripts\python.exe -m pip install -r documentation/requirements.txt
.\.venv\Scripts\zensical.exe --version
```

The documentation build and browser acceptance described here have
been validated on macOS. On other systems, use the corresponding
virtual-environment executable paths and open the generated site
in your browser.

### Using the environment

In a new macOS or Linux terminal, activate the environment with
`source .venv/bin/activate`, or run the interpreter directly, without
activation:

```bash
.venv/bin/python documentation/tools/build_user_guide.py
```

On Windows, the corresponding executable is
`.venv\Scripts\python.exe`. Direct invocation uses the intended
interpreter regardless of the shell's current Python selection.

### Optional VS Code integration

If you use VS Code, install the Microsoft Python extension
(`ms-python.python`) and enable it in the workspace. Open a Python
file, run **Python: Select Interpreter** from the Command Palette
and select the interpreter in the repository's `.venv` directory
(`.venv/bin/python` on macOS/Linux). With terminal auto-activation
enabled, new VS Code integrated terminals automatically use this
environment. Check with `python --version` and `zensical --version`.

If activation is disabled, set `python-envs.terminal.autoActivationType`
to `command` in VS Code's Python Environments settings, or enable
`python.terminal.activateEnvironment` for older Python extensions.
Automatic activation applies to VS Code terminals; an external shell
still needs explicit activation or direct interpreter invocation.

The repository includes [shared VS Code workspace settings](../.vscode/settings.json)
that automatically trim trailing whitespace when saving Markdown files. This
setting applies only to Markdown, regardless of the contributor's operating
system or Python environment. Use separate paragraphs or explicit Markdown
formatting rather than two trailing spaces for line breaks. Contributors using
other editors should configure equivalent behaviour where available. Run
`git diff --check` before committing; the documentation build itself does
not modify source files.

## Build and preview the normal static site

From the repository root:

```bash
source .venv/bin/activate
python documentation/tools/build_user_guide.py
python -m http.server 8001 --bind 127.0.0.1 --directory build/user-guide
```

Open http://127.0.0.1:8001/ in a browser. Stop the server with Ctrl-C.
Re-run the build after editing the source. The wrapper runs a clean, strict
Zensical build and verifies the sample downloads before replacing the previous
generated website. Always use this wrapper rather than invoking
`zensical build` or `zensical serve` directly on the source tree, because
glossary tooltips and raw Markdown downloads need the additional staging
steps described below.

## Build the offline version

```bash
source .venv/bin/activate
python documentation/tools/build_user_guide.py --offline
open build/user-guide-offline/index.html
```

The separate offline build enables native offline search, file-system links
and privacy asset localisation. It may need Internet access at build time
for the worker shim. Verify navigation, search, images and sample downloads
with networking disabled and a fresh browser session. The maintainer confirmed offline navigation and search on 17 December 2026.
Review any bundled external asset's provenance and licensing before distribution;
functional acceptance does not replace redistribution checks.

## Sample-script downloads

The authoritative sample scripts remain in `user/downloads/sample-scripts/`.
Zensical 0.1.6 treats Markdown as documentation pages and has no documented
native option to copy selected Markdown files unchanged as static assets.
It does not run custom MkDocs hooks. The supported build wrapper stages
the guide in `build/zensical-work/`, temporarily treats the two Markdown
scripts as non-Markdown assets, and restores the original download names
in the generated site. All four downloads are checked byte-for-byte against
their source files, with SHA-256 checksums printed, and the rendered download
links are verified. No source file is modified by building the guide.

The rendered links use the standard HTML `download` attribute, without custom
JavaScript. Browser behaviour can differ between HTTP(S) and local `file://`
URLs because of origin restrictions and download handling. During acceptance,
the online downloads worked and the offline links opened the raw script text.
The maintainer accepted this behaviour: offline readers already have the
original files in the generated guide's `downloads/sample-scripts/` directory
and can copy them directly or use their browser's save function. No additional
JavaScript, archive or offline-only download workaround is required. Revisit
the staging workaround if Zensical introduces native raw Markdown asset support.

## Glossary links and tooltips

The glossary in `user/glossary.md` is the single source of definitions.
Each term has its own second-level heading (letters, digits, spaces or
hyphens) followed by one plain-text paragraph. Keep heading names stable
so existing links continue to work.

Link to the appropriate heading using ordinary relative Markdown links.
For example, from the home page:

```markdown
[teleprompter device](glossary.md#teleprompter-device)
```

From a page one directory deeper, use `../glossary.md#teleprompter-device`.
The build wrapper adds the current definition as a standard Markdown link
title in the staged copy; the original link stays usable in source previews.
Zensical's native `content.tooltips` feature displays the definition on hover,
and the link opens the corresponding glossary entry when selected. This
requires no project-specific JavaScript or duplicated definitions and applies
to both online and offline builds. Only explicit links are annotated, so
authors choose appropriate occurrences in the prose.

Link specialist terms where their definitions help the reader, including in
separate sections of longer pages when useful. Link common words such as
"script" sparingly. Leave headings, button names, existing navigation links
and code examples unchanged. The maintainer accepted the tooltip, glossary
navigation and back navigation experiment in both guide variants. When
adding glossary links, build and review both variants.

## Publishing

The normal static output is intended for GitHub Pages. Use the project's
[User guide workflow](../.github/workflows/user-guide.yml) to build and publish it.
The workflow uses Python 3.13, the pinned documentation requirements and the same
build wrapper as local development. It uploads only `build/user-guide/`, not the
repository's source tree, build logs or application binaries.

### Build without publishing

The workflow is manually dispatched from the repository's **Actions** tab once
the workflow file is in the default branch. Select **User guide**, choose
**Run workflow**, leave **publish** unchecked and run it. The build runs the
strict online build and verifies the four sample downloads. The generated
`github-pages` artifact is available to authorised repository users. No Pages
deployment or visibility change is made. The offline guide remains a separate
local build and is not uploaded by this workflow.

Alternatively, from the repository checkout, use an authenticated GitHub CLI
(`gh auth status`) to run the workflow:

```bash
gh workflow run user-guide.yml --ref main -f publish=false
```

The command returns the workflow run URL and ID. To monitor an active run, or
inspect a run that has already finished, use the following commands, replacing
`RUN_ID` with the returned run ID:

```bash
gh run watch RUN_ID --exit-status
gh run view RUN_ID
```

A successful build-only run has a successful build job and a skipped deploy job.

### Publish the user guide

Do not deploy or change repository visibility without explicit maintainer
approval. The workflow rejects publication from private repositories or from
branches other than `main`; merging or pushing code does not trigger it.

After approval, in the public repository's **Settings → Pages**, choose
**GitHub Actions** as the publishing source. Restrict the `github-pages`
environment to the default branch. Run the **User guide** workflow on
`main`, explicitly selecting **publish**. A successful deployment records
the hosted URL in the workflow environment. Subsequent updates use the same
manual process.

When the repository is public and Pages is configured, the command-line
equivalent of explicitly selecting **publish** is:

```bash
gh workflow run user-guide.yml --ref main -f publish=true
```

Use the same run monitoring commands described above, and check that both the
build and deploy jobs succeed.

The agreed permanent user guide URL is
[https://izoardphotovideoopensource.github.io/open_auto_teleprompter/](https://izoardphotovideoopensource.github.io/open_auto_teleprompter/).
It is configured as the canonical site URL for the online build; the offline
build omits it. The URL will become live only after the approved first
deployment. Use it consistently in the README and launch materials. Avoid
changing the organisation or repository name after linking to the guide
without planning redirects.

After the first deployment, verify the hosted guide from a signed-out browser
and on a phone, including navigation, search, glossary tooltips, full-size
screenshots, all four sample script downloads and the release links. Verify
the downloads against the official hashes.

## Documentation scope

The end-user guide is the content published by the user-guide Zensical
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
