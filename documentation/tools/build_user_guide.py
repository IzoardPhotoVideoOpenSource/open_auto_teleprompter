"""Build the Zensical user guide and verify its downloadable scripts."""

import argparse
import hashlib
from html import escape
from html.parser import HTMLParser
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tomllib
from urllib.parse import unquote, urlsplit


ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "documentation/user"
SAMPLES = (
    "first-reading-en.txt",
    "first-reading-fr.txt",
    "weather-en.md",
    "weather-fr.md",
)
DOWNLOADS = Path("downloads/sample-scripts")


class DownloadLinks(HTMLParser):
    """Find actual download links and their filenames in the rendered page."""

    def __init__(self):
        super().__init__()
        self.links = {}

    def handle_starttag(self, tag, attrs):
        values = dict(attrs)
        if tag == "a" and "download" in values and "href" in values:
            self.links[values["download"]] = values["href"]


def stage_glossary_tooltips(docs):
    """Add canonical glossary definitions as Markdown link titles in staging."""
    glossary = docs / "glossary.md"
    sections = re.split(r"^## (.+)$", glossary.read_text(encoding="utf-8"), flags=re.M)
    definitions = {}
    for heading, body in zip(sections[1::2], sections[2::2]):
        anchor = heading.lower().replace(" ", "-")
        definition = body.strip()
        if (
            not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", anchor)
            or anchor in definitions
            or not definition
            or re.search(r"\n\s*\n", definition)
        ):
            raise ValueError(f"Expected a unique glossary heading and one paragraph: {heading}")
        definitions[anchor] = " ".join(definition.split())

    # Keep ordinary relative Markdown links in source. Only links to a
    # glossary heading get a title, and neither code nor sample files change.
    links = re.compile(
        r"(?P<code>`+[^\n]*?`+)|"
        r"\[(?P<label>[^\]\n]+)\]\((?P<path>(?:\.\./)*glossary\.md)"
        r"#(?P<anchor>[a-z0-9-]+)\)"
    )
    for page in docs.rglob("*.md"):
        if page == glossary or DOWNLOADS in page.relative_to(docs).parents:
            continue

        def with_title(match):
            if (
                match.group("code")
                or (page.parent / match["path"]).resolve() != glossary.resolve()
            ):
                return match[0]
            anchor = match["anchor"]
            if anchor not in definitions:
                raise ValueError(f"Unknown glossary entry in {page}: {anchor}")
            title = escape(definitions[anchor], quote=True)
            return match[0][:-1] + f' "{title}")'

        source = page.read_text(encoding="utf-8")
        lines = []
        fence = None
        for line in source.splitlines(keepends=True):
            marker = re.match(r"^\s*(`{3,}|~{3,})", line)
            if marker:
                token = marker[1]
                if fence is None:
                    fence = token
                elif token[0] == fence[0] and len(token) >= len(fence):
                    fence = None
            elif fence is None:
                line = links.sub(with_title, line)
            lines.append(line)
        staged = "".join(lines)
        if staged != source:
            page.write_text(staged, encoding="utf-8")


def build(offline):
    variant = "offline" if offline else "online"
    work = ROOT / "build/zensical-work" / variant
    destination = ROOT / ("build/user-guide-offline" if offline else "build/user-guide")
    docs = work / "docs"
    site = work / "site"
    work.mkdir(parents=True, exist_ok=True)
    for directory in (docs, site):
        if directory.exists():
            shutil.rmtree(directory)
    shutil.copytree(SOURCE, docs)
    stage_glossary_tooltips(docs)

    # Give only the
    # staged Markdown scripts a temporary non-Markdown extension so they
    # are copied as assets and link validation can see their actual paths.
    sample_page = docs / "sample-scripts.md"
    page = sample_page.read_text(encoding="utf-8")
    temporary_names = {}
    for name in SAMPLES:
        if not name.endswith(".md"):
            continue
        temporary = name + ".txt"
        source = docs / DOWNLOADS / name
        source.rename(source.with_name(temporary))
        link = f"({DOWNLOADS.as_posix()}/{name})"
        if page.count(link) != 1:
            raise ValueError(f"Expected one sample link for {name}")
        page = page.replace(link, f"({DOWNLOADS.as_posix()}/{temporary})")
        temporary_names[name] = temporary
    sample_page.write_text(page, encoding="utf-8")

    # Stage the native configuration beside the staged source. Keep a single
    # canonical configuration; only the build paths and offline settings vary.
    config = (ROOT / "zensical.toml").read_text(encoding="utf-8")
    replacements = {
        'docs_dir = "documentation/user"': 'docs_dir = "docs"',
        'site_dir = "build/user-guide"': 'site_dir = "site"',
    }
    if offline:
        replacements["use_directory_urls = true"] = "use_directory_urls = false"
        # The offline guide is opened from disk, not the hosted site URL.
        config = re.sub(r"^site_url\s*=.*\n", "", config, flags=re.MULTILINE)
    for original, replacement in replacements.items():
        if config.count(original) != 1:
            raise ValueError(f"Expected one configuration setting: {original}")
        config = config.replace(original, replacement)
    if offline:
        config += (
            "\n[project.plugins.offline]\n"
            "\n[project.plugins.privacy]\n"
            "links = false\n"
        )
    # Validate the staged TOML before invoking the generator.
    tomllib.loads(config)
    config_path = work / "zensical.toml"
    config_path.write_text(config, encoding="utf-8")

    executable = Path(sys.executable).with_name("zensical")
    subprocess.run(
        [str(executable), "build", "--strict", "--clean", "-f", str(config_path)],
        cwd=work,
        check=True,
    )

    # Restore the public download names in the generated site only.
    # The original files and the committed sample page remain untouched.
    rendered = site / (
        "sample-scripts.html" if offline else "sample-scripts/index.html"
    )
    html = rendered.read_text(encoding="utf-8")
    for name, temporary in temporary_names.items():
        asset = site / DOWNLOADS / temporary
        original = SOURCE / DOWNLOADS / name
        if asset.read_bytes() != original.read_bytes():
            raise ValueError(f"Zensical altered the staged asset: {name}")
        if temporary not in html:
            raise ValueError(f"Rendered page has no link to {temporary}")
        asset.rename(asset.with_name(name))
        html = html.replace(temporary, name)
    rendered.write_text(html, encoding="utf-8")

    links = DownloadLinks()
    links.feed(html)
    for name in SAMPLES:
        original = SOURCE / DOWNLOADS / name
        output = site / DOWNLOADS / name
        data = output.read_bytes()
        if data != original.read_bytes():
            raise ValueError(f"Download differs from source: {name}")
        href = urlsplit(links.links[name])
        target = (rendered.parent / unquote(href.path)).resolve()
        if href.scheme or href.netloc or target != output.resolve():
            raise ValueError(f"Incorrect rendered download target: {name}")
        print(f"PASS {name}  {hashlib.sha256(data).hexdigest()}")

    # Replace the previous generated guide only after the new build and
    # all download checks have succeeded. Nothing outside build/ is changed.
    if destination.exists():
        shutil.rmtree(destination)
    site.rename(destination)
    print(f"{variant.capitalize()} user guide: {destination}")
    if offline:
        print("Open index.html directly and test with networking disabled.")
    else:
        print("Serve the site using python -m http.server --bind 127.0.0.1.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--offline", action="store_true")
    build(parser.parse_args().offline)
