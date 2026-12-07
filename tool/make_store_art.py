"""Draws Harbor Lights' logo (assets/icon/), Play Store icon and feature graphic.
Run: python tool/make_store_art.py   (needs Pillow)"""
import math, os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), '..')
NIGHT = (14, 42, 51)
LAGOON = (20, 65, 77)
AMBER = (255, 154, 60)
WHITE_HOT = (255, 244, 224)
FOAM = (207, 233, 228)

def vgrad(w, h, top, bottom):
    img = Image.new('RGB', (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        d.line([(0, y), (w, y)], fill=tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return img

def glow(size, radius, color, strength=1.0):
    g = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    c = size / 2
    d.ellipse([c - radius, c - radius, c + radius, c + radius], fill=color + (int(200 * strength),))
    return g.filter(ImageFilter.GaussianBlur(radius * 0.6))

def lamp(size, transparent=False):
    """A harbour lantern: glowing core inside a dark cage, sea at the bottom."""
    S = size * 4  # supersample
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0)) if transparent else vgrad(S, S, NIGHT, LAGOON).convert('RGBA')
    cx, cy = S / 2, S * 0.47
    if transparent:
        # Soft radial glow that fades fully to 0 well inside the canvas, so
        # adaptive-icon masks never show a hard edge.
        halo = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        hd = ImageDraw.Draw(halo)
        r_end = S * 0.42
        steps = 60
        for k in range(steps, 0, -1):
            t = k / steps
            a = int(150 * (1 - t) ** 2)
            hd.ellipse([cx - r_end * t, cy - r_end * t, cx + r_end * t, cy + r_end * t], fill=AMBER + (a,))
        img.alpha_composite(halo.filter(ImageFilter.GaussianBlur(S * 0.02)))
    else:
        img.alpha_composite(glow(S, S * 0.30, AMBER, 0.9), (0, int(cy - S / 2)))
    d = ImageDraw.Draw(img)
    r = S * 0.15
    # Core
    for k in range(30, 0, -1):
        t = k / 30
        col = tuple(int(WHITE_HOT[i] * (1 - t) + AMBER[i] * t) for i in range(3))
        d.ellipse([cx - r * t, cy - r * t * 1.15, cx + r * t, cy + r * t * 1.15], fill=col + (255,))
    # Cage
    cage = (30, 35, 38, 255)
    w = S * 0.022
    d.rounded_rectangle([cx - S * 0.2, cy - S * 0.27, cx + S * 0.2, cy - S * 0.22], radius=S * 0.02, fill=cage)
    d.rounded_rectangle([cx - S * 0.2, cy + S * 0.21, cx + S * 0.2, cy + S * 0.26], radius=S * 0.02, fill=cage)
    for x in (-0.17, 0, 0.17):
        d.line([(cx + S * x, cy - S * 0.22), (cx + S * x, cy + S * 0.21)], fill=cage, width=int(w))
    d.polygon([(cx - S * 0.13, cy - S * 0.27), (cx + S * 0.13, cy - S * 0.27), (cx, cy - S * 0.36)], fill=cage)
    d.ellipse([cx - S * 0.03, cy - S * 0.41, cx + S * 0.03, cy - S * 0.35], outline=cage, width=int(w * 0.8))
    if not transparent:
        # Waves, drawn on an overlay so their transparency blends.
        ov = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        od = ImageDraw.Draw(ov)
        for k, y in enumerate((0.80, 0.88)):
            pts = [(x, S * y + math.sin(x / S * math.pi * 4 + k) * S * 0.015) for x in range(0, S + 1, 8)]
            od.line(pts, fill=FOAM + (90 - k * 35,), width=int(S * 0.012))
        img.alpha_composite(ov)
    return img.resize((size, size), Image.LANCZOS)

def rounded(img, radius_frac=0.22):
    m = Image.new('L', img.size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, img.size[0], img.size[1]], radius=int(img.size[0] * radius_frac), fill=255)
    out = Image.new('RGBA', img.size, (0, 0, 0, 0))
    out.paste(img, (0, 0), m)
    return out

# Source logo for flutter_launcher_icons (run `dart run flutter_launcher_icons`
# afterwards; it generates every Android mipmap + the adaptive icon).
icon_dir = os.path.join(ROOT, 'assets', 'icon')
os.makedirs(icon_dir, exist_ok=True)
lamp(1024).save(os.path.join(icon_dir, 'app_icon.png'))
# Adaptive foreground: transparent 1024 canvas, art inside the safe zone (~66%).
fg_full = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
art = lamp(1024, transparent=True)
fg_full.alpha_composite(art, (0, 0))
fg_full.save(os.path.join(icon_dir, 'app_icon_foreground.png'))

store = os.path.join(ROOT, 'store')
os.makedirs(store, exist_ok=True)
lamp(512).save(os.path.join(store, 'icon-512.png'))

# Feature graphic 1024x500: harbour at dusk, lantern, title.
W, H = 1024, 500
fg = vgrad(W, H, (10, 30, 42), (42, 85, 96)).convert('RGBA')
d = ImageDraw.Draw(fg)
import random
random.seed(4)
for _ in range(90):
    x, y = random.random() * W, random.random() * H * 0.55
    a = random.randint(40, 140)
    d.ellipse([x, y, x + 2, y + 2], fill=(243, 239, 230, a))
sea = int(H * 0.74)
d.rectangle([0, sea, W, H], fill=(14, 52, 62, 255))
# Skyline of the five districts with lit windows
random.seed(9)
x = 420
for wdt, hgt in [(70, 90), (60, 108), (80, 100), (50, 112), (90, 80), (60, 110)]:
    d.rectangle([x, sea - hgt, x + wdt, sea], fill=(28, 60, 70, 255))
    for wy in range(sea - hgt + 14, sea - 10, 22):
        for wx in range(x + 10, x + wdt - 10, 18):
            if random.random() < 0.7:
                fg.alpha_composite(glow(40, 8, AMBER, 0.7), (wx - 18, wy - 18))
                d.rectangle([wx - 3, wy - 4, wx + 3, wy + 4], fill=WHITE_HOT + (255,))
    x += wdt + 12
# Lighthouse
lx = 960
d.polygon([(lx - 22, sea), (lx + 22, sea), (lx + 13, sea - 230), (lx - 13, sea - 230)], fill=(217, 209, 194, 255))
for k in range(3):
    y = sea - 70 - k * 55
    d.rectangle([lx - 20 + k * 3, y, lx + 20 - k * 3, y + 12], fill=(156, 59, 51, 255))
fg.alpha_composite(glow(160, 40, WHITE_HOT, 0.9), (lx - 80, sea - 250 - 80))
ov = Image.new('RGBA', (W, H), (0, 0, 0, 0))
od = ImageDraw.Draw(ov)
od.polygon([(lx, sea - 250), (lx - 330, sea - 330), (lx - 330, sea - 270)], fill=(255, 244, 224, 28))
for k in range(4):
    y = sea + 20 + k * 28
    od.line([(xx, y + math.sin(xx / 40 + k) * 4) for xx in range(0, W, 6)], fill=FOAM + (45,), width=2)
fg.alpha_composite(ov)
# Big lantern on the left
big = lamp(300, transparent=True)
fg.alpha_composite(big, (40, 60))
font_path = os.path.join(ROOT, 'assets', 'fonts', 'Spectral-Bold.ttf')
title = ImageFont.truetype(font_path, 78)
sub = ImageFont.truetype(os.path.join(ROOT, 'assets', 'fonts', 'Spectral-Medium.ttf'), 30)
d.text((330, 120), 'Harbor Lights', font=title, fill=AMBER + (255,))
d.text((334, 215), 'A calm lamp puzzle by the sea', font=sub, fill=FOAM + (255,))
fg.convert('RGB').save(os.path.join(store, 'feature-graphic-1024x500.png'))
print('ok')
