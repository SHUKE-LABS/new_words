#!/usr/bin/env python3
"""Put the caption band above every raw capture.

The app pixels are never scaled or cropped: the capture test renders each screen
at the size that is left below the band. A contact sheet per set is for review.
"""

from __future__ import annotations

import json
import os
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import Iterator, NamedTuple

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
WORK = HERE / "out"
SCREENSHOTS = REPO / "listings/screenshots"
LATIN_FONT = REPO / "assets/fonts/Baloo2-ExtraBold.ttf"
SIMPLIFIED_CHINESE_FACE = 2
CORNER_RADIUS = 48
SHEET_WIDTH = 400


class Shot(NamedTuple):
    """One screenshot of the listing."""

    profile: str
    language: str
    number: int
    scene: str
    caption: str

    @property
    def raw_path(self) -> Path:
        return WORK / "raw" / f"{self.profile}-{self.language}-{self.scene}.png"

    @property
    def output_path(self) -> Path:
        name = f"{self.profile}-{self.language}-{self.number}-{self.scene}.png"
        return SCREENSHOTS / name


def load_json(name: str) -> dict:
    return json.loads((HERE / name).read_text("utf-8"))


def all_shots() -> list[Shot]:
    return [
        Shot(profile, language, number, scene, caption)
        for profile in load_json("profiles.json")["profiles"]
        for language, scenes in load_json("captions.json").items()
        for number, (scene, caption) in enumerate(scenes.items(), 1)
    ]


def caption_font(text: str, size: int) -> ImageFont.FreeTypeFont:
    if text.isascii():
        return ImageFont.truetype(str(LATIN_FONT), size)
    return ImageFont.truetype(
        os.environ["LISTING_CJK_FONT"], size, index=SIMPLIFIED_CHINESE_FACE
    )


def split_lines(text: str) -> Iterator[str]:
    """Yield the text on one line, then every way to break it in two."""
    yield text
    for index in range(1, len(text)):
        if text[index - 1] == " " or text[index - 1] in "，。、；：？":
            yield f"{text[:index].rstrip()}\n{text[index:]}"


def draw_caption(canvas: Image.Image, text: str, band_height: int) -> None:
    """Centre the caption in the band, as large as it fits, in even lines."""
    draw = ImageDraw.Draw(canvas)
    max_width = canvas.width * 0.88
    max_height = band_height * 0.68
    for size in range(band_height // 4, 0, -2):
        font = caption_font(text, size)
        spacing = 0 if text.isascii() else size // 4
        fits = []
        for lines in split_lines(text):
            box = draw.multiline_textbbox((0, 0), lines, font=font, spacing=spacing, align="center")
            if box[2] - box[0] <= max_width and box[3] - box[1] <= max_height:
                fits.append((box[2] - box[0], box, lines))
        if fits:
            _, box, lines = min(fits)
            x = (canvas.width - box[0] - box[2]) / 2
            y = (band_height - box[1] - box[3]) / 2
            draw.multiline_text(
                (x, y), lines, font=font, spacing=spacing, align="center", fill="white"
            )
            return


def compose(shot: Shot) -> Image.Image:
    """Write the captioned screenshot and return a thumbnail of it."""
    settings = load_json("profiles.json")
    profile = settings["profiles"][shot.profile]
    width, height, band = profile["width"], profile["height"], profile["bandHeight"]
    with Image.open(shot.raw_path) as raw:
        screen = raw.convert("RGB")
    if screen.size != (width, height - band):
        raise SystemExit(f"{shot.raw_path} must be {width}x{height - band}, got {screen.size}")

    canvas = Image.new("RGB", (width, height), settings["band"])
    mask = Image.new("L", screen.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, width - 1, screen.height + CORNER_RADIUS), CORNER_RADIUS, fill=255
    )
    canvas.paste(screen, (0, band), mask)
    draw_caption(canvas, shot.caption, band)
    canvas.save(shot.output_path, optimize=True)
    return canvas.resize((SHEET_WIDTH, round(height * SHEET_WIDTH / width)))


def contact_sheet(name: str, thumbnails: list[Image.Image]) -> None:
    columns, gap = 4, 16
    height = thumbnails[0].height
    rows = -(-len(thumbnails) // columns)
    size = (columns * (SHEET_WIDTH + gap) + gap, rows * (height + gap) + gap)
    sheet = Image.new("RGB", size, "#C9CBD6")
    for index, thumbnail in enumerate(thumbnails):
        row, column = divmod(index, columns)
        sheet.paste(thumbnail, (gap + column * (SHEET_WIDTH + gap), gap + row * (height + gap)))
    path = WORK / f"sheet-{name}.jpg"
    sheet.save(path, quality=85)
    print(f"contact sheet: {path.relative_to(REPO)}")


def main() -> None:
    shots = all_shots()
    missing = [str(shot.raw_path) for shot in shots if not shot.raw_path.is_file()]
    if missing:
        raise SystemExit("missing captures, run without --compose-only:\n" + "\n".join(missing))

    with ProcessPoolExecutor(max_workers=min(8, os.cpu_count() or 1)) as pool:
        thumbnails = list(pool.map(compose, shots))
    sets: dict[str, list[Image.Image]] = {}
    for shot, thumbnail in zip(shots, thumbnails):
        sets.setdefault(f"{shot.profile}-{shot.language}", []).append(thumbnail)
    for name, images in sets.items():
        contact_sheet(name, images)


if __name__ == "__main__":
    main()
