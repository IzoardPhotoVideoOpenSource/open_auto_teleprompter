"""Keep downloadable Markdown scripts as files, not rendered guide pages."""

from mkdocs.structure.files import File


class SampleScriptFile(File):
    """A Markdown source file that MkDocs should copy as a static asset."""

    def is_documentation_page(self):
        return False


def on_files(files, config):
    for file in list(files):
        if (
            file.src_uri.startswith("downloads/sample-scripts/")
            and file.src_uri.endswith(".md")
        ):
            files.remove(file)
            files.append(
                SampleScriptFile(
                    file.src_uri,
                    config.docs_dir,
                    config.site_dir,
                    config.use_directory_urls,
                    inclusion=file.inclusion,
                )
            )
    return files
