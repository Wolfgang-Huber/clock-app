#!/usr/bin/env python3
"""Render Meridian dial previews and app icons.

This is a drawing port of Shared/Dial/MeridianDial.swift. Keep the two in
sync when the geometry changes. The app itself has no Python dependency.
"""

from __future__ import annotations

import math
import os
from dataclasses import dataclass
from datetime import datetime

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PREVIEW_DIR = os.path.join(ROOT, "docs", "previews")
ICON_DIR = os.path.join(ROOT, "ClockApp", "Assets.xcassets")

FONT_REG = "/usr/share/fonts/truetype/macos/Inter-Regular.ttf"
FONT_MED = "/usr/share/fonts/truetype/macos/Inter-Medium.ttf"
FONT_SEMIBOLD = "/usr/share/fonts/truetype/macos/Inter-SemiBold.ttf"


@dataclass(frozen=True)
class RGB:
    r: int
    g: int
    b: int

    def tuple(self, a: int = 255) -> tuple[int, int, int, int]:
        return (self.r, self.g, self.b, a)

    def mix(self, other: "RGB", t: float) -> "RGB":
        return RGB(
            int(round(self.r + (other.r - self.r) * t)),
            int(round(self.g + (other.g - self.g) * t)),
            int(round(self.b + (other.b - self.b) * t)),
        )

    @property
    def luminance(self) -> float:
        def f(c: int) -> float:
            x = c / 255.0
            return x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4

        return 0.2126 * f(self.r) + 0.7152 * f(self.g) + 0.0722 * f(self.b)


def contrast(a: RGB, b: RGB) -> float:
    l1, l2 = a.luminance, b.luminance
    hi, lo = max(l1, l2), min(l1, l2)
    return (hi + 0.05) / (lo + 0.05)


@dataclass(frozen=True)
class Palette:
    id: str
    name: str
    dial: RGB
    edge: RGB
    case: RGB
    marker: RGB
    hand: RGB
    second: RGB
    text: RGB
    accent: RGB


@dataclass(frozen=True)
class Lume:
    id: str
    name: str
    core: RGB
    glow: RGB


def hx(value: str) -> RGB:
    value = value.lstrip("#")
    return RGB(int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16))


PALETTES: list[Palette] = [
    Palette("porcelain", "Porcelain", hx("F4EFE6"), hx("E3D8C6"), hx("D5C6B0"), hx("2C2824"), hx("1E3348"), hx("A33B32"), hx("3A342C"), hx("A07D45")),
    Palette("ivory", "Ivory", hx("F7F5EE"), hx("E6E1D4"), hx("D9D3C4"), hx("1C1C1C"), hx("222222"), hx("8E2F2F"), hx("2A2A2A"), hx("8E8A82")),
    Palette("arctic", "Arctic", hx("F3F6F8"), hx("D5E0E6"), hx("C3D0D8"), hx("1A2830"), hx("1A2830"), hx("C2453A"), hx("24343C"), hx("6E8C9A")),
    Palette("glacier", "Glacier", hx("D7E6F0"), hx("B9D0E0"), hx("9BB6C8"), hx("143044"), hx("102838"), hx("B23A32"), hx("143044"), hx("F4FAFD")),
    Palette("sage", "Sage", hx("CDD6C6"), hx("B3C0AC"), hx("96A690"), hx("1E2A20"), hx("1A241C"), hx("8C3A2F"), hx("1E2A20"), hx("EEF3EA")),
    Palette("pistachio", "Pistachio", hx("E3EDD6"), hx("C9D8B6"), hx("AFC498"), hx("243024"), hx("2C3828"), hx("A14A38"), hx("243024"), hx("6E7F62")),
    Palette("sand", "Sand", hx("E8D5B6"), hx("D4BC96"), hx("C2A67C"), hx("3A2A1C"), hx("3A2A1C"), hx("8E342C"), hx("3A2A1C"), hx("F6E8D0")),
    Palette("amber", "Amber", hx("E8C27A"), hx("D4A85A"), hx("C49240"), hx("2E1E10"), hx("2A1810"), hx("6E221C"), hx("2E1E10"), hx("F8E7C2")),
    Palette("blush", "Blush", hx("F1DCD6"), hx("E4C4BC"), hx("D4AAA2"), hx("4A2428"), hx("5A3034"), hx("8E2430"), hx("4A2428"), hx("F8ECE8")),
    Palette("lavender", "Lavender", hx("DAD6EA"), hx("C6C0DA"), hx("B0A8C6"), hx("2A2440"), hx("2A2440"), hx("9E2E4A"), hx("2A2440"), hx("F2EEF8")),
    Palette("graphite", "Graphite", hx("4A5158"), hx("3A4046"), hx("2A3034"), hx("E8EAEC"), hx("F4F6F7"), hx("FFB4A8"), hx("E4E6E8"), hx("C8CED4")),
    Palette("slate", "Slate", hx("3C4A58"), hx("31404C"), hx("24323C"), hx("E6EEF4"), hx("F7FBFD"), hx("F3C4B8"), hx("E0E8EE"), hx("9BB0C0")),
    Palette("ink", "Ink", hx("14161A"), hx("0C0E12"), hx("07080A"), hx("E8E6E1"), hx("F4F1EA"), hx("D06050"), hx("D8D4CC"), hx("A89060")),
    Palette("navy", "Navy", hx("1B2A44"), hx("121E33"), hx("0C1626"), hx("F0E6D2"), hx("F7F1E4"), hx("E0A15A"), hx("F0E6D2"), hx("C6A15A")),
    Palette("midnight", "Midnight", hx("14182B"), hx("0E1220"), hx("080A14"), hx("D6E4F6"), hx("EEF4FC"), hx("8FD0FF"), hx("D6E4F6"), hx("7E93B0")),
    Palette("espresso", "Espresso", hx("3A2A22"), hx("2C1F19"), hx("1E1511"), hx("F3E6D4"), hx("F8F0E4"), hx("E08558"), hx("F3E6D4"), hx("C4A072")),
    Palette("crimson", "Crimson", hx("6E2430"), hx("561C26"), hx("3C121A"), hx("F8E8DC"), hx("FBF4EC"), hx("F0C27A"), hx("F8E8DC"), hx("E7C27A")),
    Palette("olive", "Olive", hx("4A5332"), hx("3A4226"), hx("2A311C"), hx("F0EAD6"), hx("F7F3E6"), hx("F6C7A4"), hx("F0EAD6"), hx("C6B48A")),
]

LUMES: list[Lume] = [
    Lume("c3", "C3 Green", hx("E9FFD8"), hx("6DFF4A")),
    Lume("bgw9", "BGW9", hx("E4FFF6"), hx("5CFFD0")),
    Lume("ice", "Ice", hx("F5FBFF"), hx("C5E6FF")),
    Lume("vintage", "Vintage", hx("F4E6C2"), hx("E0C888")),
    Lume("amber", "Amber", hx("FFE8C0"), hx("FFC15A")),
    Lume("pumpkin", "Pumpkin", hx("FFE0CC"), hx("FF8A3C")),
    Lume("cyan", "Cyan", hx("E4FAFF"), hx("5CE4FF")),
    Lume("azure", "Azure", hx("E6EEFF"), hx("7AA6FF")),
    Lume("violet", "Violet", hx("F2E8FF"), hx("C9A6FF")),
    Lume("magenta", "Magenta", hx("FFE4F4"), hx("FF7AD4")),
    Lume("candle", "Candle", hx("FFF6D2"), hx("FFE56A")),
    Lume("teal", "Teal", hx("E2FFF8"), hx("3EE6C8")),
    Lume("ruby", "Ruby", hx("FFE4E6"), hx("FF5C6C")),
    Lume("champagne", "Champagne", hx("FBF4E4"), hx("F0D9A8")),
]


def night_face(palette: Palette) -> tuple[RGB, RGB, RGB]:
    """Darken the enamel so a day palette still tints the night dial."""
    amount = 0.90 if palette.dial.luminance > 0.45 else (0.72 if palette.dial.luminance > 0.12 else 0.42)
    black = hx("050505")
    case_amount = min(0.96, amount + 0.06)
    return (
        palette.dial.mix(black, amount),
        palette.edge.mix(black, min(0.96, amount + 0.03)),
        palette.case.mix(black, case_amount),
    )


def font(path: str, size: int) -> ImageFont.FreeTypeFont:
    size = max(8, int(round(size)))
    return ImageFont.truetype(path, size)


def track_text(draw: ImageDraw.ImageDraw, text: str, xy, face, fill, tracking: float, anchor="mm"):
    # Draw glyph by glyph so letter-spacing matches the Swift Canvas tracking.
    widths = []
    for ch in text:
        box = draw.textbbox((0, 0), ch, font=face)
        widths.append(box[2] - box[0])
    total = sum(widths) + tracking * (len(text) - 1)
    x = xy[0] - total / 2
    y = xy[1]
    for ch, w in zip(text, widths):
        draw.text((x + w / 2, y), ch, font=face, fill=fill, anchor="mm")
        x += w + tracking


def leaf_points(length: float, width: float, tail: float) -> list[tuple[float, float]]:
    """Sword-leaf hand. +y is toward the tip (up, before rotation). Screen flip happens later."""

    def q(p0, p1, p2, n=18):
        pts = []
        for i in range(n + 1):
            t = i / n
            u = 1 - t
            pts.append(
                (
                    u * u * p0[0] + 2 * u * t * p1[0] + t * t * p2[0],
                    u * u * p0[1] + 2 * u * t * p1[1] + t * t * p2[1],
                )
            )
        return pts

    right: list[tuple[float, float]] = []
    right += q((0, length), (width * 0.18, length * 0.86), (width, length * 0.48))
    right += q((width, length * 0.48), (width * 0.92, length * 0.12), (width * 0.40, 0))[1:]
    right += q((width * 0.40, 0), (width * 0.18, -tail * 0.55), (0, -tail))[1:]
    left = [(-x, y) for x, y in reversed(right[:-1])]
    return right + left


def rotate_points(points, angle_deg, cx, cy, scale):
    rad = math.radians(angle_deg - 90)  # 0 deg = 12 o'clock, clockwise; math 0 is +x
    # Our leaf is built with +y = tip. Screen +y is down, and 12 o'clock is -y.
    # angle 0 should point up. Built +y tip, so rotate by (angle - 90) if +y is up
    # in a y-up system. We'll convert: local +y (tip) maps to screen -y at angle 0.
    out = []
    a = math.radians(angle_deg)
    for x, y in points:
        # local: +y toward tip. Rotate clockwise by `angle` and map tip to -screen y.
        lx, ly = x, y
        rx = lx * math.cos(a) + ly * math.sin(a)
        ry = -lx * math.sin(a) + ly * math.cos(a)
        out.append((cx + rx * scale, cy - ry * scale))
    return out


def draw_dial(
    palette: Palette,
    *,
    lume: Lume | None = None,
    night: bool = False,
    hour: int = 10,
    minute: int = 9,
    second: float = 36,
    size: int = 900,
    detail: str = "full",
    case_bleed: bool = True,
    supersample: int = 2,
) -> Image.Image:
    s = size * supersample
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    if night:
        dial_c, edge_c, case_c = night_face(palette)
        marker = lume.core if lume else palette.marker
        hand = lume.core if lume else palette.hand
        second_c = lume.core if lume else palette.second
        text_c = lume.core if lume else palette.text
        glow = lume.glow if lume else marker
        tick = lume.glow.mix(lume.core, 0.35) if lume else palette.marker
        accent = (lume.glow if lume else palette.accent).mix(hx("000000"), 0.35)
    else:
        dial_c, edge_c, case_c = palette.dial, palette.edge, palette.case
        marker, hand, second_c, text_c = palette.marker, palette.hand, palette.second, palette.text
        glow = None
        tick = palette.marker
        accent = palette.accent

    if case_bleed:
        ImageDraw.Draw(img).rectangle((0, 0, s, s), fill=case_c.tuple())

    cx = cy = s / 2
    r = s * (0.46 if case_bleed else 0.49)

    face = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    fd = ImageDraw.Draw(face)
    # Enamel: radial gradient approximated by concentric circles, light from above.
    steps = 48
    for i in range(steps, 0, -1):
        t = i / steps
        col = dial_c.mix(edge_c, t ** 1.15)
        rad = r * t
        # Shift the light center upward.
        oy = -r * 0.10 * (1 - t)
        fd.ellipse((cx - rad, cy + oy - rad, cx + rad, cy + oy + rad), fill=col.tuple())
    # Clip to the true circle by masking.
    mask = Image.new("L", (s, s), 0)
    ImageDraw.Draw(mask).ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
    face.putalpha(mask)
    img = Image.alpha_composite(img, face)
    draw = ImageDraw.Draw(img)

    # Bezel: dark outer lip and a thin accent ring. Night keeps the ring dim so lume stays on the hands.
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), outline=(0, 0, 0, 110), width=max(2, int(r * 0.014)))
    inset = r * 0.02
    if night and glow is not None:
        ring_col = glow.mix(hx("000000"), 0.72)
        ring_alpha = 150
    else:
        ring_col = accent
        ring_alpha = 170
    draw.ellipse(
        (cx - r + inset, cy - r + inset, cx + r - inset, cy + r - inset),
        outline=ring_col.tuple(ring_alpha),
        width=max(1, int(r * 0.006)),
    )

    def polar(frac: float, deg: float) -> tuple[float, float]:
        a = math.radians(deg)
        return (cx + r * frac * math.sin(a), cy - r * frac * math.cos(a))

    # Minute ticks.
    for i in range(60):
        major = i % 5 == 0
        if detail == "minimal" and not major:
            continue
        outer = 0.955
        inner = 0.885 if major else 0.915
        width = r * (0.012 if major else 0.0055)
        color = marker if major else tick
        alpha = 255 if major else (170 if not night else 150)
        p1 = polar(inner, i * 6)
        p2 = polar(outer, i * 6)
        draw.line((p1, p2), fill=color.tuple(alpha), width=max(1, int(round(width))))

    # Hour indices. Draw each baton at 12 o'clock, then rotate the layer
    # clockwise so the baton stays radial. Twelve is the long one.
    index_layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    for h in range(12):
        ang = h * 30
        length = r * (0.150 if h == 0 else (0.100 if detail != "minimal" else 0.088))
        width = r * (0.024 if h == 0 else 0.020)
        mid_r = 0.755 if h == 0 else 0.780
        mx, my = polar(mid_r, 0)
        rect = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        rd = ImageDraw.Draw(rect)
        rd.rounded_rectangle(
            (mx - width / 2, my - length / 2, mx + width / 2, my + length / 2),
            radius=width / 2,
            fill=marker.tuple(),
        )
        # PIL rotates counter-clockwise for a positive angle, so -ang is clockwise.
        rect = rect.rotate(-ang, center=(cx, cy), resample=Image.Resampling.BICUBIC)
        index_layer = Image.alpha_composite(index_layer, rect)
    if night and glow is not None:
        halo = index_layer.filter(ImageFilter.GaussianBlur(radius=max(1, r * 0.02)))
        img = Image.alpha_composite(img, halo)
    img = Image.alpha_composite(img, index_layer)
    draw = ImageDraw.Draw(img)

    if detail == "full":
        # Inscription and date, upright.
        word_size = r * 0.058
        face_font = font(FONT_MED, word_size)
        track_text(
            draw,
            "MERIDIAN",
            (cx, cy + r * 0.20),
            face_font,
            text_c.tuple(210),
            tracking=word_size * 0.34,
        )
        day_font = font(FONT_SEMIBOLD, r * 0.105)
        draw.text((cx, cy + r * 0.36), f"{29}", font=day_font, fill=text_c.tuple(230), anchor="mm")

    # Hands.
    # Angles: hour includes minutes and seconds.
    sec = second
    mins = minute + sec / 60.0
    hours = (hour % 12) + mins / 60.0
    hour_angle = hours / 12 * 360
    minute_angle = mins / 60 * 360
    second_angle = sec / 60 * 360

    def paint_hand(points, angle, color: RGB, glow_color: RGB | None):
        poly = rotate_points(points, angle, cx, cy, r)
        if glow_color is not None:
            halo = Image.new("RGBA", (s, s), (0, 0, 0, 0))
            ImageDraw.Draw(halo).polygon(poly, fill=glow_color.tuple(150))
            halo = halo.filter(ImageFilter.GaussianBlur(radius=r * 0.035))
            # second pass, tighter
            core_halo = Image.new("RGBA", (s, s), (0, 0, 0, 0))
            ImageDraw.Draw(core_halo).polygon(poly, fill=glow_color.tuple(190))
            core_halo = core_halo.filter(ImageFilter.GaussianBlur(radius=r * 0.012))
            nonlocal_img[0] = Image.alpha_composite(nonlocal_img[0], halo)
            nonlocal_img[0] = Image.alpha_composite(nonlocal_img[0], core_halo)
        layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        ImageDraw.Draw(layer).polygon(poly, fill=color.tuple())
        nonlocal_img[0] = Image.alpha_composite(nonlocal_img[0], layer)

    nonlocal_img = [img]
    hour_pts = leaf_points(0.50, 0.040, 0.12)
    minute_pts = leaf_points(0.73, 0.024, 0.13)
    paint_hand(hour_pts, hour_angle, hand, glow if night else None)
    paint_hand(minute_pts, minute_angle, hand, glow if night else None)

    # Second hand: needle + open counterweight.
    sec_layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sec_layer)
    tail_r = 0.28
    tip_r = 0.84
    p_tail = rotate_points([(0, -tail_r)], second_angle, cx, cy, r)[0]
    p_tip = rotate_points([(0, tip_r)], second_angle, cx, cy, r)[0]
    sw = max(1, int(round(r * 0.007)))
    cr = r * 0.034
    cc = rotate_points([(0, -0.20)], second_angle, cx, cy, r)[0]
    if night and glow is not None:
        glow_layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        gd = ImageDraw.Draw(glow_layer)
        gd.line((p_tail, p_tip), fill=glow.tuple(170), width=sw * 4)
        gd.ellipse((cc[0] - cr, cc[1] - cr, cc[0] + cr, cc[1] + cr), outline=glow.tuple(180), width=max(2, sw * 2))
        glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(radius=r * 0.02))
        sec_layer = Image.alpha_composite(glow_layer, sec_layer)
        sd = ImageDraw.Draw(sec_layer)
    sd.line((p_tail, p_tip), fill=second_c.tuple(), width=sw)
    sd.ellipse((cc[0] - cr, cc[1] - cr, cc[0] + cr, cc[1] + cr), outline=second_c.tuple(), width=max(2, int(r * 0.007)))
    nonlocal_img[0] = Image.alpha_composite(nonlocal_img[0], sec_layer)

    # Pivot cap.
    cap = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cap)
    cap_r = r * 0.032
    if night and glow is not None:
        halo = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        ImageDraw.Draw(halo).ellipse(
            (cx - cap_r * 1.6, cy - cap_r * 1.6, cx + cap_r * 1.6, cy + cap_r * 1.6),
            fill=glow.tuple(120),
        )
        halo = halo.filter(ImageFilter.GaussianBlur(radius=r * 0.02))
        cap = Image.alpha_composite(halo, cap)
        cd = ImageDraw.Draw(cap)
    cd.ellipse((cx - cap_r, cy - cap_r, cx + cap_r, cy + cap_r), fill=hand.tuple())
    inner = cap_r * 0.42
    pin = dial_c if not night else hx("101010")
    cd.ellipse((cx - inner, cy - inner, cx + inner, cy + inner), fill=pin.tuple())
    img = Image.alpha_composite(nonlocal_img[0], cap)

    # Clip glow that spilled outside the bezel so the dial stays a circle on the case.
    if case_bleed:
        clipped = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        ImageDraw.Draw(clipped).rectangle((0, 0, s, s), fill=case_c.tuple())
        dial_only = img.copy()
        # Keep only the dial circle from the composited image (it includes glow).
        round_mask = Image.new("L", (s, s), 0)
        ImageDraw.Draw(round_mask).ellipse((cx - r - r * 0.01, cy - r - r * 0.01, cx + r + r * 0.01, cy + r + r * 0.01), fill=255)
        # Rebuild: case, then dial pixels inside an expanded circle.
        out = Image.new("RGBA", (s, s), case_c.tuple())
        out.paste(img, (0, 0), round_mask)
        img = out
    else:
        round_mask = Image.new("L", (s, s), 0)
        ImageDraw.Draw(round_mask).ellipse(
            (cx - r - r * 0.01, cy - r - r * 0.01, cx + r + r * 0.01, cy + r + r * 0.01),
            fill=255,
        )
        cleared = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        cleared.paste(img, (0, 0), round_mask)
        img = cleared

    if supersample > 1:
        img = img.resize((size, size), Image.Resampling.LANCZOS)
    return img


def check_contrast() -> None:
    print("Day contrast (marker on dial, hand on dial):")
    for p in PALETTES:
        c1 = contrast(p.marker, p.dial)
        c2 = contrast(p.hand, p.dial)
        c3 = contrast(p.second, p.dial)
        flag = "" if min(c1, c2) >= 4.5 and c3 >= 2.5 else "  LOW"
        print(f"  {p.name:12} marker {c1:5.2f}  hand {c2:5.2f}  second {c3:5.2f}{flag}")


def write_icons() -> None:
    """1024px App Store icons. iOS masks the square; the dial sits inside the safe area."""
    by_id = {p.id: p for p in PALETTES}
    lume_by = {l.id: l for l in LUMES}
    specs = [
        ("AppIcon", "porcelain", False, None),
        ("AppIconInk", "ink", False, None),
        ("AppIconNavy", "navy", False, None),
        ("AppIconGlacier", "glacier", False, None),
        ("AppIconSage", "sage", False, None),
        ("AppIconCrimson", "crimson", False, None),
        ("AppIconLume", "ink", True, "c3"),
    ]
    sheet_thumbs = []
    for set_name, pid, night, lid in specs:
        palette = by_id[pid]
        lume = lume_by[lid] if lid else None
        case_color = night_face(palette)[2] if night else palette.case
        size = 1024
        canvas = Image.new("RGB", (size, size), (case_color.r, case_color.g, case_color.b))
        dial_size = int(size * 0.74)
        dial = draw_dial(
            palette,
            lume=lume,
            night=night,
            hour=10,
            minute=10,
            second=30,
            size=dial_size,
            detail="compact",
            case_bleed=False,
            supersample=2,
        )
        flat = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        origin = (size - dial_size) // 2
        flat.paste(dial, (origin, origin), dial)
        canvas.paste(flat, mask=flat.getchannel("A"))
        folder = os.path.join(ICON_DIR, f"{set_name}.appiconset")
        os.makedirs(folder, exist_ok=True)
        canvas.save(os.path.join(folder, "icon-1024.png"), "PNG")
        contents = {
            "images": [
                {
                    "filename": "icon-1024.png",
                    "idiom": "universal",
                    "platform": "ios",
                    "size": "1024x1024",
                }
            ],
            "info": {"author": "xcode", "version": 1},
        }
        with open(os.path.join(folder, "Contents.json"), "w", encoding="utf-8") as handle:
            import json
            json.dump(contents, handle, indent=2)
            handle.write("\n")
        sheet_thumbs.append(canvas.resize((180, 180), Image.Resampling.LANCZOS))
        print("icon", set_name)
    sheet = Image.new("RGB", (180 * len(sheet_thumbs), 180), (24, 24, 24))
    for i, thumb in enumerate(sheet_thumbs):
        sheet.paste(thumb, (i * 180, 0))
    sheet.save(os.path.join(PREVIEW_DIR, "app-icons.png"))


def main() -> None:
    os.makedirs(PREVIEW_DIR, exist_ok=True)
    check_contrast()
    specs = [
        ("porcelain", False, None),
        ("ink", False, None),
        ("navy", False, None),
        ("glacier", False, None),
        ("crimson", False, None),
        ("sage", False, None),
        ("blush", False, None),
        ("amber", False, None),
        ("slate", False, None),
        ("porcelain", True, "c3"),
        ("ink", True, "bgw9"),
        ("navy", True, "amber"),
        ("arctic", True, "violet"),
        ("espresso", True, "pumpkin"),
        ("midnight", True, "ice"),
        ("olive", True, "candle"),
    ]
    by_id = {p.id: p for p in PALETTES}
    lume_by = {l.id: l for l in LUMES}
    for pid, night, lid in specs:
        name = f"{pid}-{'night-' + lid if night else 'day'}.png"
        img = draw_dial(
            by_id[pid],
            lume=lume_by[lid] if lid else None,
            night=night,
            size=900,
        )
        path = os.path.join(PREVIEW_DIR, name)
        img.convert("RGB").save(path, "PNG")
        print("wrote", path)

    # Contact sheets.
    thumb = 220
    cols = 6
    rows = math.ceil(len(PALETTES) / cols)
    sheet = Image.new("RGB", (cols * thumb, rows * thumb), (20, 20, 20))
    for i, p in enumerate(PALETTES):
        im = draw_dial(p, night=False, size=thumb, supersample=2, detail="full").convert("RGB")
        sheet.paste(im, ((i % cols) * thumb, (i // cols) * thumb))
    sheet.save(os.path.join(PREVIEW_DIR, "day-palettes.png"))

    rows = math.ceil(len(LUMES) / cols)
    sheet = Image.new("RGB", (cols * thumb, rows * thumb), (8, 8, 8))
    base = by_id["ink"]
    for i, lume in enumerate(LUMES):
        im = draw_dial(base, lume=lume, night=True, size=thumb, supersample=2).convert("RGB")
        sheet.paste(im, ((i % cols) * thumb, (i // cols) * thumb))
    sheet.save(os.path.join(PREVIEW_DIR, "night-lumes.png"))
    print("sheets written")
    write_icons()


if __name__ == "__main__":
    main()
