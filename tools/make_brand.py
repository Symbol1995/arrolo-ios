#!/usr/bin/env python3
"""App icon, launch mark, and soft sound effects for Arrolo."""

import math
import struct
import wave
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
EDGE = (14, 76, 86)  # #0E4C56, also the launch screen


def background(size: int) -> Image.Image:
    im = Image.new("RGB", (size, size), EDGE)
    px = im.load()
    cx = cy = (size - 1) / 2
    maxr = size * 0.72
    for y in range(size):
        for x in range(size):
            t = max(0.0, 1 - math.hypot(x - cx, y - cy) / maxr)
            t = t * t
            px[x, y] = (
                int(EDGE[0] + t * 30),
                int(EDGE[1] + t * 46),
                int(EDGE[2] + t * 34),
            )
    return im


def arrow_sprite(color: tuple[int, int, int], size: int = 512) -> Image.Image:
    canvas = size * 4
    im = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)
    cx = canvas // 2
    top = int(canvas * 0.10)
    bot = int(canvas * 0.90)
    head_h = int(canvas * 0.36)
    head_w = int(canvas * 0.72)
    shaft_w = int(canvas * 0.30)
    neck = top + head_h
    draw.polygon([(cx, top), (cx + head_w // 2, neck), (cx - head_w // 2, neck)], fill=color + (255,))
    draw.rounded_rectangle(
        [cx - shaft_w // 2, neck - shaft_w // 5, cx + shaft_w // 2, bot],
        radius=shaft_w // 2,
        fill=color + (255,),
    )
    return im.resize((size, size), Image.Resampling.LANCZOS)


def paste_center(base: Image.Image, sprite: Image.Image, center: tuple[int, int], scale: float, angle: float) -> None:
    side = int(min(base.size) * scale)
    glyph = sprite.resize((side, side), Image.Resampling.LANCZOS).rotate(angle, expand=True, resample=Image.Resampling.BICUBIC)
    x = int(center[0] - glyph.width / 2)
    y = int(center[1] - glyph.height / 2)
    base.alpha_composite(glyph, (x, y))


def build_icon(size: int = 1024) -> Image.Image:
    bg = background(size).convert("RGBA")
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    g = ImageDraw.Draw(glow)
    g.ellipse([size * 0.22, size * 0.18, size * 0.78, size * 0.78], fill=(246, 231, 212, 46))
    bg = Image.alpha_composite(bg, glow.filter(ImageFilter.GaussianBlur(radius=size * 0.04)))
    cream = arrow_sprite((246, 231, 212))
    gold = arrow_sprite((228, 184, 122))
    mint = arrow_sprite((168, 214, 200))
    paste_center(bg, cream, (size * 0.50, size * 0.38), 0.46, 0)
    paste_center(bg, gold, (size * 0.34, size * 0.64), 0.38, -208)
    paste_center(bg, mint, (size * 0.66, size * 0.64), 0.38, -152)
    return bg.convert("RGB")


def build_mark(size: int = 512) -> Image.Image:
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cream = arrow_sprite((246, 231, 212))
    gold = arrow_sprite((228, 184, 122))
    mint = arrow_sprite((168, 214, 200))
    paste_center(im, cream, (size * 0.50, size * 0.36), 0.52, 0)
    paste_center(im, gold, (size * 0.32, size * 0.66), 0.42, -208)
    paste_center(im, mint, (size * 0.68, size * 0.66), 0.42, -152)
    return im


def tone(path: Path, frames: list[tuple[float, float, float]]) -> None:
    """frames: (frequency, seconds, volume)."""
    rate = 44100
    samples: list[int] = []
    for freq, seconds, volume in frames:
        count = int(rate * seconds)
        for i in range(count):
            t = i / rate
            attack = min(1.0, i / (rate * 0.012))
            decay = math.exp(-3.2 * t / max(seconds, 0.001))
            value = volume * attack * decay * math.sin(2 * math.pi * freq * t)
            samples.append(int(max(-1, min(1, value)) * 32767))
        samples.extend([0] * int(rate * 0.02))
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(rate)
        handle.writeframes(b"".join(struct.pack("<h", sample) for sample in samples))


def sweep(path: Path) -> None:
    rate = 44100
    seconds = 0.18
    count = int(rate * seconds)
    samples = []
    for i in range(count):
        t = i / rate
        freq = 420 + (980 - 420) * (t / seconds)
        attack = min(1.0, i / (rate * 0.01))
        decay = math.exp(-2.4 * t / seconds)
        value = 0.22 * attack * decay * math.sin(2 * math.pi * freq * t)
        samples.append(int(value * 32767))
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(rate)
        handle.writeframes(b"".join(struct.pack("<h", sample) for sample in samples))


def main() -> None:
    icon = build_icon(1024)
    brand = ROOT / "assets" / "brand"
    brand.mkdir(parents=True, exist_ok=True)
    icon.save(brand / "icon.png", optimize=True)

    appicon = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    sizes = {
        "Icon-App-1024x1024@1x.png": 1024,
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
    }
    for name, side in sizes.items():
        icon.resize((side, side), Image.Resampling.LANCZOS).save(appicon / name, optimize=True)

    mipmap = {
        "mdpi": 48,
        "hdpi": 72,
        "xhdpi": 96,
        "xxhdpi": 144,
        "xxxhdpi": 192,
    }
    for density, side in mipmap.items():
        dest = ROOT / "android" / "app" / "src" / "main" / "res" / f"mipmap-{density}" / "ic_launcher.png"
        icon.resize((side, side), Image.Resampling.LANCZOS).save(dest, optimize=True)

    mark = build_mark(512)
    launch = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
    mark.resize((180, 180), Image.Resampling.LANCZOS).save(launch / "LaunchImage.png")
    mark.resize((360, 360), Image.Resampling.LANCZOS).save(launch / "LaunchImage@2x.png")
    mark.resize((540, 540), Image.Resampling.LANCZOS).save(launch / "LaunchImage@3x.png")

    sfx = ROOT / "assets" / "sfx"
    tone(sfx / "tap.wav", [(740, 0.07, 0.18)])
    tone(sfx / "block.wav", [(150, 0.12, 0.28), (90, 0.08, 0.16)])
    tone(sfx / "win.wav", [(523, 0.12, 0.18), (659, 0.12, 0.18), (784, 0.20, 0.2)])
    sweep(sfx / "slide.wav")
    print("wrote icon, launch mark, and sfx")


if __name__ == "__main__":
    main()
