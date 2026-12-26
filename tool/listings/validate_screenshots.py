#!/usr/bin/env python3
"""Check what is on the screenshots: caption band, content to the edge, no price.

tool/validate_store_listings.dart checks the files: names, sizes and alpha.
"""

from __future__ import annotations

import re

from PIL import Image, ImageChops, ImageColor

from compose_screenshots import HERE, Shot, all_shots, load_json

MAX_BAND = 0.20
BOTTOM = 0.10
# Share of the pixels in the bottom strip that must stand out from its background.
MIN_CONTENT = 0.005
PRICE = re.compile(r"\bfree\b|免费|\bprices?\b|价格|[$€£¥]\s*\d", re.IGNORECASE)


def content_share(strip: Image.Image) -> float:
    """Return how much of the strip stands out from its most common colour."""
    colours = strip.getcolors(strip.width * strip.height)
    background = Image.new("RGB", strip.size, max(colours)[1])
    difference = ImageChops.difference(strip, background).convert("L")
    return sum(difference.histogram()[25:]) / (strip.width * strip.height)


def problems(shot: Shot, settings: dict) -> list[str]:
    profile = settings["profiles"][shot.profile]
    band = profile["bandHeight"]
    with Image.open(shot.output_path) as image:
        screenshot = image.convert("RGB")
    width, height = screenshot.size

    found = []
    if band >= MAX_BAND * height:
        found.append(f"the caption band is {band / height:.1%} of the height")
    if screenshot.crop((0, 0, width, 1)).getcolors() != [
        (width, ImageColor.getrgb(settings["band"]))
    ]:
        found.append("there is no caption band at the top")
    # On a wide screen the main menu keeps an empty dock for its add button.
    dock = profile.get("emptyDock", 0) if shot.scene in settings["mainMenuScenes"] else 0
    bottom = height - dock
    top = bottom - round((height - band) * BOTTOM)
    # The sides only: the add button in the middle is there on an empty page too.
    side = width * 2 // 5
    share = max(
        content_share(screenshot.crop((left, top, left + side, bottom)))
        for left in (0, width - side)
    )
    if share < MIN_CONTENT:
        found.append(f"the lowest {BOTTOM:.0%} of the screen is empty ({share:.2%})")
    return found


def main() -> None:
    settings = load_json("profiles.json")
    shots = all_shots()
    errors = [
        f"{shot.output_path.name}: {problem}"
        for shot in shots
        for problem in problems(shot, settings)
    ]
    for path in (HERE / "captions.json", *sorted((HERE / "fixtures").glob("*.json"))):
        for match in PRICE.finditer(path.read_text("utf-8")):
            errors.append(f"{path.name}: \"{match.group()}\" must not be on a screenshot")
    if errors:
        raise SystemExit("\n".join(errors))
    print(f"{len(shots)} screenshots have a caption band and content down to the edge.")


if __name__ == "__main__":
    main()
