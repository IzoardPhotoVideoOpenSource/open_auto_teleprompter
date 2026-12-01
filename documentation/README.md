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

## Documentation scope

At this stage only the end-user guide is being maintained. Developer
documentation will be added later, when the application architecture and
dependencies are more stable.
