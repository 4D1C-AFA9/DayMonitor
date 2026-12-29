#!/usr/bin/env python3
"""生成 1024x1024 App 图标：深色渐变 + 白色仪表盘 + 蓝色指针。"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 1024
TOP = (15, 23, 42)
BOTTOM = (37, 64, 130)

WHITE = (255, 255, 255)
NEEDLE = (125, 211, 252)


def vertical_gradient(size, top, bottom):
    img = Image.new("RGB", (size, size))
    pixels = img.load()
    for y in range(size):
        t = y / (size - 1)
        color = tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(size):
            pixels[x, y] = color
    return img


def draw_gauge(draw):
    cx, cy, radius = 512, 512, 292

    # 主弧线，开口朝下
    draw.arc(
        (cx - radius, cy - radius, cx + radius, cy + radius),
        start=150,
        end=390,
        fill=WHITE,
        width=44,
    )

    # 刻度线
    for angle in (150, 190, 230, 270, 310, 350, 390):
        radians = math.radians(angle)
        inner = radius - 44
        outer = radius - 96
        x1 = cx + inner * math.cos(radians)
        y1 = cy + inner * math.sin(radians)
        x2 = cx + outer * math.cos(radians)
        y2 = cy + outer * math.sin(radians)
        draw.line([(x1, y1), (x2, y2)], fill=WHITE, width=10)

    # 指针（指向右上方）
    radians = math.radians(300)
    tip_x = cx + 196 * math.cos(radians)
    tip_y = cy + 196 * math.sin(radians)
    draw.line([(cx, cy), (tip_x, tip_y)], fill=NEEDLE, width=30)
    draw.ellipse((cx - 34, cy - 34, cx + 34, cy + 34), fill=WHITE)


def main():
    root = Path(__file__).resolve().parent.parent
    out = root / "DayMonitor" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon.png"
    img = vertical_gradient(SIZE, TOP, BOTTOM)
    draw = ImageDraw.Draw(img)
    draw_gauge(draw)
    img.save(out, "PNG")
    print(f"wrote {out} ({out.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
