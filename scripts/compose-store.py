"""Compose store screenshots, the small promo tile and the marquee from real popup captures."""
import json
import sys
from PIL import Image, ImageDraw, ImageFont

FONT = "/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf"
BOLD = "/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf"


def font(path, size):
    return ImageFont.truetype(path, size)


def wrap(draw, text, fnt, max_w):
    lines = []
    for para in str(text).split("\n"):
        cur = ""
        for word in para.split(" "):
            trial = word if not cur else f"{cur} {word}"
            if draw.textlength(trial, font=fnt) > max_w and cur:
                lines.append(cur)
                cur = word
            else:
                cur = trial
        if cur:
            lines.append(cur)
    return lines


def gradient(width, height, c0, c1):
    img = Image.new("RGB", (width, height))
    px = img.load()
    for y in range(height):
        for x in range(width):
            t = (x / max(width - 1, 1) * 0.55) + (y / max(height - 1, 1) * 0.45)
            px[x, y] = tuple(int(c0[i] + (c1[i] - c0[i]) * t) for i in range(3))
    return img


def paste_popup(base, path, max_h, right, top=None):
    im = Image.open(path).convert("RGBA")
    scale = max_h / im.height
    im = im.resize((round(im.width * scale), round(im.height * scale)), Image.Resampling.LANCZOS)
    x = base.width - im.width - right
    y = top if top is not None else (base.height - im.height) // 2
    base.paste(im, (x, y), im)


def draw_lines(draw, lines, xy, fnt, fill, gap):
    x, y = xy
    for line in lines:
        draw.text((x, y), line, font=fnt, fill=fill)
        y += gap
    return y


def shot(job):
    w, h = 1280, 800
    img = gradient(w, h, (7, 8, 20), (22, 12, 40))
    draw = ImageDraw.Draw(img)
    draw.rectangle((0, 0, 8, h), fill=(0, 229, 255))
    draw.text((72, 210), "ISI DNS", font=font(BOLD, 18), fill=(0, 229, 255))
    title_font = font(BOLD, 48)
    y = draw_lines(draw, wrap(draw, job["title"], title_font, 640), (72, 250), title_font, (244, 247, 251), 58)
    sub_font = font(FONT, 22)
    draw_lines(draw, wrap(draw, job["sub"], sub_font, 600), (72, y + 18), sub_font, (147, 164, 184), 32)
    paste_popup(img, job["popup"], 740, 48)
    img.save(job["out"], "PNG")


def promo(job):
    w, h = 440, 280
    img = gradient(w, h, (7, 16, 24), (26, 15, 51))
    draw = ImageDraw.Draw(img)
    draw.text((20, 28), job["kicker"], font=font(BOLD, 14), fill=(0, 229, 255))
    title_font = font(BOLD, 26)
    draw_lines(draw, wrap(draw, job["title"], title_font, 230), (20, 58), title_font, (244, 247, 251), 32)
    paste_popup(img, job["popup"], 220, 16, top=30)
    img.save(job["out"], "PNG")


def marquee(job):
    w, h = 1400, 560
    img = gradient(w, h, (5, 6, 15), (27, 16, 48))
    draw = ImageDraw.Draw(img)
    draw.text((72, 120), job["kicker"], font=font(BOLD, 20), fill=(0, 229, 255))
    title_font = font(BOLD, 58)
    y = draw_lines(draw, wrap(draw, job["title"], title_font, 760), (72, 170), title_font, (244, 247, 251), 68)
    sub_font = font(FONT, 24)
    draw_lines(draw, wrap(draw, job["sub"], sub_font, 720), (72, y + 16), sub_font, (147, 164, 184), 34)
    paste_popup(img, job["popup"], 520, 40)
    img.save(job["out"], "PNG")


def main():
    jobs = json.load(open(sys.argv[1]))
    for job in jobs:
        {"shot": shot, "promo": promo, "marquee": marquee}[job["kind"]](job)
        print("wrote", job["out"])


if __name__ == "__main__":
    main()
