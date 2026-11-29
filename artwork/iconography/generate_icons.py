#!/usr/bin/env python3
"""Generate platform icon resources from the approved SVG artwork (issue #44)."""

import argparse
import copy
import io
import json
import math
from pathlib import Path
import shutil
import xml.etree.ElementTree as ET

import cairosvg
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "artwork/iconography"
ANDROID = Path("android/app/src/main/res")
IOS = Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")
STAGE = ROOT / "BuildLogs/issue-44-iconography-assets"
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
NS = "http://www.w3.org/2000/svg"
ET.register_namespace("", NS)
RESAMPLE = Image.Resampling.LANCZOS
RENDER_SIZE = 1536


def render(svg):
    png = cairosvg.svg2png(
        bytestring=svg, output_width=RENDER_SIZE, output_height=RENDER_SIZE
    )
    with Image.open(io.BytesIO(png)) as image:
        return image.convert("RGBA")


def layer(master, name):
    tree = copy.deepcopy(master)
    groups = [child for child in tree if child.tag == f"{{{NS}}}g"]
    if {group.get("id") for group in groups} != {"background", "foreground"}:
        raise ValueError("Master must contain the named background and foreground groups")
    for group in groups:
        if group.get("id") != name:
            tree.remove(group)
    return render(ET.tostring(tree))


def alpha_radius(image):
    """Maximum occupied pixel-centre radius from the canvas centre."""
    alpha = image.getchannel("A")
    cx, cy = (image.width - 1) / 2, (image.height - 1) / 2
    radius = 0.0
    for y in range(image.height):
        bounds = alpha.crop((0, y, image.width, y + 1)).getbbox()
        if bounds:
            for x in (bounds[0], bounds[2] - 1):
                radius = max(radius, math.hypot(x - cx, y - cy))
    return radius


def adaptive_mark(image):
    """Fit the actual silhouette inside a 63 dp circle on the 108 dp layer."""
    bounds = image.getchannel("A").getbbox()
    if not bounds:
        raise ValueError("Empty foreground")
    mark = image.crop(bounds)
    scale = (RENDER_SIZE * 31.5 / 108) / alpha_radius(mark)
    size = tuple(max(1, round(n * scale)) for n in mark.size)
    mark = mark.resize(size, RESAMPLE)
    canvas = Image.new("RGBA", (RENDER_SIZE, RENDER_SIZE))
    canvas.paste(mark, ((RENDER_SIZE - mark.width) // 2,
                        (RENDER_SIZE - mark.height) // 2))
    return canvas


def export(image, size, path, opaque=False, safe=False, monochrome=False):
    output = image.resize((size, size), RESAMPLE)
    alpha = output.getchannel("A")
    if opaque:
        if alpha.getextrema() != (255, 255):
            raise ValueError(f"Unexpected transparency: {path}")
        output = output.convert("RGB")
    else:
        if alpha.getextrema() != (0, 255):
            raise ValueError(f"Expected nonempty transparency mask: {path}")
        if safe and alpha_radius(output) > size * 33 / 108 + 1:
            raise ValueError(f"Artwork exceeds adaptive safe circle: {path}")
        if monochrome:
            # Make RGB white everywhere; retain only the rendered alpha mask.
            output = Image.new("RGBA", output.size, "white")
            output.putalpha(alpha)
    path.parent.mkdir(parents=True, exist_ok=True)
    output.save(path, format="PNG")
    with Image.open(path) as check:
        if check.size != (size, size) or check.mode != ("RGB" if opaque else "RGBA"):
            raise ValueError(f"Invalid exported PNG: {path}")
        check.verify()
    print(f"{path.relative_to(STAGE)}: {size}x{size} {output.mode}")


def adaptive_xml(themed):
    lines = [
        '<?xml version="1.0" encoding="utf-8"?>',
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">',
        '    <background android:drawable="@drawable/ic_launcher_background" />',
        '    <foreground android:drawable="@drawable/ic_launcher_foreground" />',
    ]
    if themed:
        lines.append('    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />')
    lines.append('</adaptive-icon>')
    return "\n".join(lines) + "\n"


def ios_sizes():
    catalogue = json.loads((ROOT / IOS / "Contents.json").read_text())
    sizes = {}
    for entry in catalogue["images"]:
        filename = entry["filename"]
        if Path(filename).name != filename or not filename.endswith(".png"):
            raise ValueError(f"Unexpected iOS filename: {filename}")
        width, height = map(float, entry["size"].split("x"))
        scale = float(entry["scale"].removesuffix("x"))
        pixels = width * scale
        if width != height or not pixels.is_integer() or pixels <= 0:
            raise ValueError(f"Unsupported iOS icon size: {entry}")
        if filename in sizes and sizes[filename] != int(pixels):
            raise ValueError(f"Conflicting sizes: {filename}")
        sizes[filename] = int(pixels)
    return sizes


def preview(full, background, foreground, themed, notification):
    """Approximate launcher masks, not screenshots of actual platform rendering."""
    sheet = Image.new("RGB", (920, 460), "#20252d")
    draw = ImageDraw.Draw(sheet)
    tile = 160
    combined = Image.alpha_composite(background, foreground)
    # Android exposes the central 72 dp of the 108 dp layer at rest.
    inset = RENDER_SIZE // 6
    visible = (inset, inset, RENDER_SIZE - inset, RENDER_SIZE - inset)
    adaptive = combined.crop(visible).resize((tile, tile), RESAMPLE)
    themed_alpha = themed.crop(visible).getchannel("A").resize((tile, tile), RESAMPLE)
    tinted = Image.new("RGBA", (tile, tile), "#243e52")
    tinted.putalpha(themed_alpha)
    themed_tile = Image.alpha_composite(Image.new("RGBA", (tile, tile), "#b9dce6"), tinted)
    for index, (name, image, circle) in enumerate([
        ("Full colour / iOS", full.resize((tile, tile), RESAMPLE), False),
        ("Adaptive circle", adaptive, True),
        ("Adaptive rounded", adaptive, False),
        ("Themed circle", themed_tile, True),
    ]):
        x, y = 25 + index * 225, 40
        mask = Image.new("L", (tile, tile))
        shape = ImageDraw.Draw(mask)
        if circle:
            shape.ellipse((0, 0, tile - 1, tile - 1), fill=255)
        else:
            shape.rounded_rectangle((0, 0, tile - 1, tile - 1), radius=35, fill=255)
        sheet.paste(image.convert("RGB"), (x, y), mask)
        draw.text((x, y + tile + 10), name, fill="white")
    draw.text((25, 260), "Small notification icon (24, 36, 48, 72 px)", fill="white")
    for x, size in zip((25, 85, 155, 245), (24, 36, 48, 72)):
        mark = notification.resize((size, size), RESAMPLE)
        sheet.paste(mark, (x, 295), mark)
    draw.text((390, 260), "Optional large notification icon (64 px)", fill="white")
    sheet.paste(full.resize((64, 64), RESAMPLE).convert("RGB"), (390, 295))
    draw.text((25, 420), "Simulated masks and colours; actual launcher/notification appearance requires device testing.", fill="white")
    sheet.save(STAGE / "preview.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--install", action="store_true",
                        help="Copy validated staged resources into the working tree")
    args = parser.parse_args()
    STAGE.mkdir(parents=True, exist_ok=True)
    master = ET.parse(ART / "app-icon-master.svg").getroot()
    full = render(ET.tostring(master))
    background = layer(master, "background")
    foreground = adaptive_mark(layer(master, "foreground"))
    themed = adaptive_mark(render((ART / "app-icon-themed.svg").read_bytes()))
    notification = render((ART / "app-icon-notification.svg").read_bytes())
    paths = []

    def png(image, size, relative, **options):
        export(image, size, STAGE / relative, **options)
        paths.append(relative)

    for density, scale in DENSITIES.items():
        mipmap = ANDROID / f"mipmap-{density}"
        drawable = ANDROID / f"drawable-{density}"
        png(full, int(48 * scale), mipmap / "ic_launcher.png", opaque=True)
        png(background, int(108 * scale), drawable / "ic_launcher_background.png", opaque=True)
        png(foreground, int(108 * scale), drawable / "ic_launcher_foreground.png", safe=True)
        png(themed, int(108 * scale), drawable / "ic_launcher_monochrome.png",
            safe=True, monochrome=True)
        png(notification, int(24 * scale), drawable / "ic_notification_small.png",
            monochrome=True)
        png(full, int(64 * scale), drawable / "ic_notification_large.png", opaque=True)

    for api, themed_supported in ((26, False), (33, True)):
        relative = ANDROID / f"mipmap-anydpi-v{api}" / "ic_launcher.xml"
        path = STAGE / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(adaptive_xml(themed_supported), encoding="utf-8")
        ET.parse(path)
        paths.append(relative)
        print(relative)

    for filename, size in sorted(ios_sizes().items()):
        png(full, size, IOS / filename, opaque=True)

    preview(full, background, foreground, themed, notification)
    print(f"Validated {len(paths)} resources; preview: {STAGE / 'preview.png'}")
    if args.install:
        for relative in paths:
            target = ROOT / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(STAGE / relative, target)
        print("Installed validated resources in working tree.")
    else:
        print("Preview only: tracked resources unchanged. Use --install to copy outputs.")


if __name__ == "__main__":
    main()
