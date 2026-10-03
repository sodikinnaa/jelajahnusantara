#!/usr/bin/env python3
"""Reproducible app-identity export for the `history` brand (Jelajah Nusantara).

Source: mockup/icon/image.png (user-supplied design presentation sheet,
licence UNKNOWN). The original is only read, never modified.

Pure standard library (zlib/struct/hashlib/json): Pillow is not installed on
this machine and was not installed globally. No shell, no network.

Panels are located from image content: a flood fill of non-white pixels
from a seed point inside each panel gives its exact bounding box. Rounded
panels get a supersampled rounded-rectangle alpha mask (radius measured on the
panel diagonal, inset INSET px to drop the white anti-aliased fringe).
Resizing is downscale-only area averaging (premultiplied alpha). The single
exception, master_1024_UPSCALED.png, is labelled as an upscale.

Usage (from the project root):
  python3 scripts/generate_app_identity.py analyze
  python3 scripts/generate_app_identity.py generate [--install]
"""

import hashlib
import json
import math
import os
import struct
import sys
import zlib
from collections import deque

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "mockup", "icon", "image.png")
OUT = os.path.join(ROOT, "assets", "brands", "history", "app_identity")

WHITE_TOL = 24  # pixel counts as background when min(r,g,b) >= 255-WHITE_TOL
INSET = 2  # px trimmed inside rounded panels (white fringe)
BRAND_BG = (0x4E, 0xC4, 0xF4)  # design-kit token "sky"; adaptive/maskable bg
BRAND_BG_HEX = "#4EC4F4"

# Seed points (x, y) inside each panel of the 1774x887 sheet.
SEEDS = {
    "main_icon": (400, 450),
    "favicon_panel": (1340, 480),
    "logo_wordmark": (1250, 720),
    "icon_mark": (1585, 705),
}


# --------------------------------------------------------------------------
# PNG I/O
# --------------------------------------------------------------------------
def read_png(path):
    with open(path, "rb") as f:
        data = f.read()
    assert data[:8] == b"\x89PNG\r\n\x1a\n", "not a PNG"
    pos, idat = 8, b""
    while pos < len(data):
        (length,) = struct.unpack(">I", data[pos : pos + 4])
        ctype = data[pos + 4 : pos + 8]
        body = data[pos + 8 : pos + 8 + length]
        if ctype == b"IHDR":
            w, h, depth, color, _, _, interlace = struct.unpack(">IIBBBBB", body)
        elif ctype == b"IDAT":
            idat += body
        pos += 12 + length
    assert depth == 8 and interlace == 0 and color in (2, 6), (depth, color)
    ch = 3 if color == 2 else 4
    raw = zlib.decompress(idat)
    stride = w * ch
    out = bytearray(h * stride)
    prev = bytearray(stride)
    i = 0
    for y in range(h):
        ft = raw[i]
        i += 1
        line = bytearray(raw[i : i + stride])
        i += stride
        if ft == 1:
            for x in range(ch, stride):
                line[x] = (line[x] + line[x - ch]) & 255
        elif ft == 2:
            for x in range(stride):
                line[x] = (line[x] + prev[x]) & 255
        elif ft == 3:
            for x in range(stride):
                a = line[x - ch] if x >= ch else 0
                line[x] = (line[x] + ((a + prev[x]) >> 1)) & 255
        elif ft == 4:
            for x in range(stride):
                a = line[x - ch] if x >= ch else 0
                b = prev[x]
                c = prev[x - ch] if x >= ch else 0
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                line[x] = (line[x] + pr) & 255
        out[y * stride : (y + 1) * stride] = line
        prev = line
    img = Image(w, h, 4)
    if ch == 4:
        img.px = out
    else:
        px = img.px
        for j in range(w * h):
            px[j * 4 : j * 4 + 3] = out[j * 3 : j * 3 + 3]
            px[j * 4 + 3] = 255
    return img, ch


def write_png(path, img, rgb_only=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    ch = 3 if rgb_only else 4
    rows = bytearray()
    for y in range(img.h):
        rows.append(0)
        row = img.px[y * img.w * 4 : (y + 1) * img.w * 4]
        if rgb_only:
            rows += bytes(b for k, b in enumerate(row) if k % 4 != 3)
        else:
            rows += row
    color = 2 if rgb_only else 6

    def chunk(t, b):
        return struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b) & 0xFFFFFFFF)

    data = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", img.w, img.h, 8, color, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(bytes(rows), 9))
        + chunk(b"IEND", b"")
    )
    with open(path, "wb") as f:
        f.write(data)
    return data


def write_ico(path, pngs):
    """ICO container with embedded PNG images (supported by modern browsers)."""
    header = struct.pack("<HHH", 0, 1, len(pngs))
    entries, blobs, offset = b"", b"", 6 + 16 * len(pngs)
    for size, data in pngs:
        s = 0 if size >= 256 else size
        entries += struct.pack("<BBBBHHII", s, s, 0, 0, 1, 32, len(data), offset)
        blobs += data
        offset += len(data)
    with open(path, "wb") as f:
        f.write(header + entries + blobs)


class Image:
    def __init__(self, w, h, ch=4, fill=(0, 0, 0, 0)):
        self.w, self.h = w, h
        self.px = bytearray(bytes(fill) * (w * h))

    def get(self, x, y):
        i = (y * self.w + x) * 4
        return self.px[i : i + 4]

    def crop(self, x0, y0, x1, y1):
        out = Image(x1 - x0, y1 - y0)
        for y in range(y0, y1):
            s = (y * self.w + x0) * 4
            d = (y - y0) * out.w * 4
            out.px[d : d + out.w * 4] = self.px[s : s + out.w * 4]
        return out


# --------------------------------------------------------------------------
# Analysis
# --------------------------------------------------------------------------
def is_bg(img, x, y):
    i = (y * img.w + x) * 4
    p = img.px
    return min(p[i], p[i + 1], p[i + 2]) >= 255 - WHITE_TOL


def flood_bbox(img, seed):
    """Bounding box (x0,y0,x1,y1 exclusive) of the non-white region at seed."""
    w, h = img.w, img.h
    seen = bytearray(w * h)
    sx, sy = seed
    if is_bg(img, sx, sy):  # e.g. seed on white lettering: nearest non-white
        best = None
        for r in range(1, 40):
            for dx in range(-r, r + 1):
                for dy in (-r, r):
                    for x, y in ((sx + dx, sy + dy), (sx + dy, sy + dx)):
                        if 0 <= x < w and 0 <= y < h and not is_bg(img, x, y):
                            best = best or (x, y)
            if best:
                break
        assert best, f"no artwork near seed {seed}"
        sx, sy = best
    q = deque([(sx, sy)])
    seen[sy * w + sx] = 1
    x0 = x1 = sx
    y0 = y1 = sy
    count = 0
    while q:
        x, y = q.popleft()
        count += 1
        x0, x1, y0, y1 = min(x0, x), max(x1, x), min(y0, y), max(y1, y)
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                seen[ny * w + nx] = 1
                if not is_bg(img, nx, ny):
                    q.append((nx, ny))
    return (x0, y0, x1 + 1, y1 + 1), count


def corner_radius(img, box):
    """Radius from the first non-white pixel along the top-left diagonal:
    inset d = r * (1 - 1/sqrt(2))."""
    x0, y0, x1, y1 = box
    radii = []
    for cx, cy, dx, dy in (
        (x0, y0, 1, 1),
        (x1 - 1, y0, -1, 1),
        (x0, y1 - 1, 1, -1),
        (x1 - 1, y1 - 1, -1, -1),
    ):
        d = 0
        while is_bg(img, cx + dx * d, cy + dy * d) and d < min(x1 - x0, y1 - y0) // 2:
            d += 1
        radii.append(d / (1 - 1 / math.sqrt(2)))
    return radii


# --------------------------------------------------------------------------
# Raster ops
# --------------------------------------------------------------------------
def rounded_mask(img, radius, inset=INSET, ss=4):
    """Return RGBA copy with alpha = coverage of a rounded rect inset by
    `inset` px (4x4 supersampling). RGB untouched."""
    w, h = img.w, img.h
    out = Image(w, h)
    out.px[:] = img.px
    l, t, r, b = inset, inset, w - inset, h - inset
    rad = max(0.0, radius - inset)
    for y in range(h):
        for x in range(w):
            # fast path: fully inside the straight-edged interior
            if l + rad <= x and x + 1 <= r - rad and t <= y and y + 1 <= b:
                cov = 1.0
            elif l <= x and x + 1 <= r and t + rad <= y and y + 1 <= b - rad:
                cov = 1.0
            else:
                hit = 0
                for sy in range(ss):
                    py = y + (sy + 0.5) / ss
                    for sx in range(ss):
                        px = x + (sx + 0.5) / ss
                        if px < l or px > r or py < t or py > b:
                            continue
                        cx = min(max(px, l + rad), r - rad)
                        cy = min(max(py, t + rad), b - rad)
                        if (px - cx) ** 2 + (py - cy) ** 2 <= rad * rad:
                            hit += 1
                cov = hit / (ss * ss)
            i = (y * w + x) * 4 + 3
            out.px[i] = int(round(img.px[i] * cov))
    return out


def _weights(src, dst):
    """Area-average weights for a downscale src->dst (one axis)."""
    scale = src / dst
    res = []
    for o in range(dst):
        a, b = o * scale, (o + 1) * scale
        ws = []
        for s in range(int(math.floor(a)), int(math.ceil(b))):
            ov = min(b, s + 1) - max(a, s)
            if ov > 0:
                ws.append((s, ov / scale))
        res.append(ws)
    return res


def resize_down(img, nw, nh):
    assert nw <= img.w and nh <= img.h, "downscale only"
    w, h = img.w, img.h
    p = img.px
    # premultiplied float planes
    pre = [0.0] * (w * h * 4)
    for j in range(w * h):
        a = p[j * 4 + 3] / 255.0
        pre[j * 4] = p[j * 4] * a
        pre[j * 4 + 1] = p[j * 4 + 1] * a
        pre[j * 4 + 2] = p[j * 4 + 2] * a
        pre[j * 4 + 3] = p[j * 4 + 3]
    wx, wy = _weights(w, nw), _weights(h, nh)
    tmp = [0.0] * (nw * h * 4)
    for y in range(h):
        row = y * w * 4
        for ox, ws in enumerate(wx):
            r = g = bl = al = 0.0
            for s, wt in ws:
                k = row + s * 4
                r += pre[k] * wt
                g += pre[k + 1] * wt
                bl += pre[k + 2] * wt
                al += pre[k + 3] * wt
            d = (y * nw + ox) * 4
            tmp[d], tmp[d + 1], tmp[d + 2], tmp[d + 3] = r, g, bl, al
    out = Image(nw, nh)
    for oy, ws in enumerate(wy):
        for x in range(nw):
            r = g = bl = al = 0.0
            for s, wt in ws:
                k = (s * nw + x) * 4
                r += tmp[k] * wt
                g += tmp[k + 1] * wt
                bl += tmp[k + 2] * wt
                al += tmp[k + 3] * wt
            d = (oy * nw + x) * 4
            if al > 0.5:
                inv = 255.0 / al
                out.px[d] = min(255, int(round(r * inv)))
                out.px[d + 1] = min(255, int(round(g * inv)))
                out.px[d + 2] = min(255, int(round(bl * inv)))
            out.px[d + 3] = min(255, int(round(al)))
    return out


def resize_up_bilinear(img, nw, nh):
    out = Image(nw, nh)
    sx, sy = img.w / nw, img.h / nh
    for y in range(nh):
        fy = min(max((y + 0.5) * sy - 0.5, 0), img.h - 1)
        y0 = int(fy)
        y1 = min(y0 + 1, img.h - 1)
        ty = fy - y0
        for x in range(nw):
            fx = min(max((x + 0.5) * sx - 0.5, 0), img.w - 1)
            x0 = int(fx)
            x1 = min(x0 + 1, img.w - 1)
            tx = fx - x0
            d = (y * nw + x) * 4
            for c in range(4):
                v = (
                    img.px[(y0 * img.w + x0) * 4 + c] * (1 - tx) * (1 - ty)
                    + img.px[(y0 * img.w + x1) * 4 + c] * tx * (1 - ty)
                    + img.px[(y1 * img.w + x0) * 4 + c] * (1 - tx) * ty
                    + img.px[(y1 * img.w + x1) * 4 + c] * tx * ty
                )
                out.px[d + c] = int(round(v))
    return out


def fit_square(img, size):
    """Scale (down) preserving aspect into size x size, centred, transparent."""
    s = min(size / img.w, size / img.h)
    nw, nh = max(1, round(img.w * s)), max(1, round(img.h * s))
    scaled = resize_down(img, nw, nh)
    return paste(Image(size, size), scaled, (size - nw) // 2, (size - nh) // 2)


def paste(base, top, ox, oy):
    """Alpha-composite `top` onto `base` (source-over) at (ox, oy)."""
    out = Image(base.w, base.h)
    out.px[:] = base.px
    for y in range(top.h):
        for x in range(top.w):
            bx, by = x + ox, y + oy
            if not (0 <= bx < base.w and 0 <= by < base.h):
                continue
            s = (y * top.w + x) * 4
            d = (by * base.w + bx) * 4
            sa = top.px[s + 3] / 255.0
            if sa == 0:
                continue
            da = out.px[d + 3] / 255.0
            oa = sa + da * (1 - sa)
            for c in range(3):
                v = (top.px[s + c] * sa + out.px[d + c] * da * (1 - sa)) / oa
                out.px[d + c] = int(round(v))
            out.px[d + 3] = int(round(oa * 255))
    return out


def solid(size, rgb):
    return Image(size, size, 4, (*rgb, 255))


def side_inside_circle(diameter, k):
    """Largest rounded-square side s (corner radius k*s) fully inside a
    circle of `diameter`: (s/2 - k s) * sqrt2 + k s <= diameter/2."""
    return (diameter / 2) / ((0.5 - k) * math.sqrt(2) + k)


def alpha_outside_circle(img, diameter):
    """Count of pixels with alpha > 0 outside the centred circle."""
    cx, cy, r = img.w / 2, img.h / 2, diameter / 2
    n = 0
    for y in range(img.h):
        for x in range(img.w):
            if img.px[(y * img.w + x) * 4 + 3] and (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 > r * r:
                n += 1
    return n


def apply_circle(img, diameter):
    out = Image(img.w, img.h)
    out.px[:] = img.px
    cx, cy, r = img.w / 2, img.h / 2, diameter / 2
    for y in range(img.h):
        for x in range(img.w):
            if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 > r * r:
                out.px[(y * img.w + x) * 4 + 3] = 0
    return out


def checker(w, h, cell=8):
    img = Image(w, h)
    for y in range(h):
        for x in range(w):
            v = 235 if ((x // cell) + (y // cell)) % 2 else 200
            i = (y * w + x) * 4
            img.px[i : i + 4] = bytes((v, v, v, 255))
    return img


# --------------------------------------------------------------------------
# Generation
# --------------------------------------------------------------------------
def sha256(path):
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def analyze(src):
    for name, seed in SEEDS.items():
        box, n = flood_bbox(src, seed)
        print(name, "box", box, "size", (box[2] - box[0], box[3] - box[1]), "pixels", n)
        if name in ("main_icon", "favicon_panel"):
            print("   corner radii (tl,tr,bl,br):", [round(r, 1) for r in corner_radius(src, box)])


def generate(src, install):
    files = {}

    def save(rel, img, rgb_only=False, note=""):
        path = os.path.join(OUT, rel)
        data = write_png(path, img, rgb_only)
        files[rel] = {
            "px": f"{img.w}x{img.h}",
            "alpha": "none (opaque RGB)" if rgb_only else "RGBA",
            "sha256": hashlib.sha256(data).hexdigest(),
            "note": note,
        }
        return data

    panels = {}
    for name, seed in SEEDS.items():
        box, _ = flood_bbox(src, seed)
        panels[name] = {"box_x0y0x1y1": list(box), "size": [box[2] - box[0], box[3] - box[1]]}

    # --- main icon -----------------------------------------------------------
    mb = panels["main_icon"]["box_x0y0x1y1"]
    radii = corner_radius(src, mb)
    m_rad = sorted(radii)[1]  # robust: ignore a corner hit by art
    panels["main_icon"]["corner_radius_px"] = round(m_rad, 1)
    main_rgb = src.crop(*mb)
    # square it on the long side? keep exact; make square canvas by centring
    side = max(main_rgb.w, main_rgb.h)
    main_masked = rounded_mask(main_rgb, m_rad)
    main_sq = paste(Image(side, side), main_masked, (side - main_rgb.w) // 2, (side - main_rgb.h) // 2)
    k = (m_rad - INSET) / side
    save("crops/main_icon_native.png", main_rgb, True, "exact crop, sheet white outside the rounded corners")
    save("crops/main_icon_masked_native.png", main_sq, note="rounded-rect alpha mask (geometric), transparent corners")
    save(f"master/master_native_{side}.png", main_sq, note="highest-fidelity master (native resolution)")
    save(
        "master/master_1024_UPSCALED.png",
        resize_up_bilinear(main_sq, 1024, 1024),
        note=f"UPSCALED bilinear from {side}px: no new detail, convenience only",
    )
    opaque_main = paste(solid(side, BRAND_BG), main_sq, 0, 0)

    # --- favicon panel (character head; designed for small sizes) -----------
    fb = panels["favicon_panel"]["box_x0y0x1y1"]
    f_rad = sorted(corner_radius(src, fb))[1]
    panels["favicon_panel"]["corner_radius_px"] = round(f_rad, 1)
    fav_rgb = src.crop(*fb)
    fside = max(fav_rgb.w, fav_rgb.h)
    fav_masked = paste(Image(fside, fside), rounded_mask(fav_rgb, f_rad), (fside - fav_rgb.w) // 2, (fside - fav_rgb.h) // 2)
    save("crops/favicon_panel_native.png", fav_rgb, True, "exact crop")
    save("crops/favicon_panel_masked_native.png", fav_masked, note="rounded-rect alpha mask")

    # --- logo wordmark & icon mark (opaque: white sheet bg, no alpha in source)
    lb = panels["logo_wordmark"]["box_x0y0x1y1"]
    logo = src.crop(*lb)
    save("crops/logo_wordmark_native.png", logo, True, "opaque; white text means no safe auto-transparency")
    lw = 256
    save(
        f"crops/logo_wordmark_{lw}w.png",
        resize_down(logo, lw, round(logo.h * lw / logo.w)),
        True,
        "downscaled, aspect preserved",
    )
    ib = panels["icon_mark"]["box_x0y0x1y1"]
    mark = src.crop(*ib)
    save("crops/icon_mark_native.png", mark, True, "opaque white background (no alpha in source)")
    save("crops/icon_mark_128.png", resize_down(mark, round(mark.w * 128 / max(mark.w, mark.h)), round(mark.h * 128 / max(mark.w, mark.h))), True, "downscaled")

    # --- web -------------------------------------------------------------------
    web = {}
    for s in (16, 32, 48):
        web[s] = save(f"web/favicon-{s}.png", fit_square(fav_masked, s), note="from favicon panel")
    save("web/favicon.png", fit_square(fav_masked, 32), note="default favicon (32)")
    write_ico(os.path.join(OUT, "web", "favicon.ico"), [(s, web[s]) for s in (16, 32, 48)])
    files["web/favicon.ico"] = {"px": "16,32,48 (PNG-in-ICO)", "sha256": sha256(os.path.join(OUT, "web", "favicon.ico"))}
    for s in (192, 512):
        save(f"web/Icon-{s}.png", fit_square(main_sq, s), note="purpose any; transparent corners")
        inner = math.floor(side_inside_circle(0.8 * s, k)) - 1  # AA margin
        mk = paste(solid(s, BRAND_BG), fit_square(main_sq, inner), (s - inner) // 2, (s - inner) // 2)
        save(f"web/Icon-maskable-{s}.png", mk, note=f"icon {inner}px inside 80% safe circle on {BRAND_BG_HEX}")
        files[f"web/Icon-maskable-{s}.png"]["alpha_outside_80pct_circle_before_bg"] = alpha_outside_circle(
            paste(Image(s, s), fit_square(main_sq, inner), (s - inner) // 2, (s - inner) // 2), 0.8 * s
        )
    save("web/apple-touch-icon.png", resize_down(opaque_main, 180, 180), True, f"opaque; corners filled {BRAND_BG_HEX}")

    # --- android ---------------------------------------------------------------
    legacy = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    fg = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
    for d, s in legacy.items():
        save(f"android/mipmap-{d}/ic_launcher.png", fit_square(main_sq, s), note="legacy (<API26), transparent corners")
    fg_checks = {}
    for d, s in fg.items():
        # 66dp safe circle of 108dp canvas, scaled to this density
        inner = math.floor(side_inside_circle(66 * s / 108, k)) - 1  # AA margin
        canvas = paste(Image(s, s), fit_square(main_sq, inner), (s - inner) // 2, (s - inner) // 2)
        save(f"android/mipmap-{d}/ic_launcher_foreground.png", canvas, note=f"adaptive fg, icon {inner}px within 66/108 safe circle")
        fg_checks[d] = {
            "canvas": s,
            "icon_px": inner,
            "opaque_px_outside_66dp_circle": alpha_outside_circle(canvas, 66 * s / 108),
            "opaque_px_outside_72dp_viewport_circle": alpha_outside_circle(canvas, 72 * s / 108),
        }
    save("android/play_store_512.png", resize_down(opaque_main, 512, 512), True, f"opaque full square; corners filled {BRAND_BG_HEX}")

    # --- previews (made only from the generated files) --------------------------
    fg432 = paste(solid(432, BRAND_BG), fit_square(main_sq, fg_checks["xxxhdpi"]["icon_px"]), (432 - fg_checks["xxxhdpi"]["icon_px"]) // 2, (432 - fg_checks["xxxhdpi"]["icon_px"]) // 2)
    view = fg432.crop(72, 72, 360, 360)  # 72dp visible viewport of 108dp
    sheet = checker(1100, 520)
    sheet = paste(sheet, apply_circle(view, 288), 20, 20)  # circle launcher mask
    sheet = paste(sheet, rounded_mask(view, 60, inset=0), 330, 20)  # squircle-ish
    sheet = paste(sheet, view, 640, 20)  # square mask
    x = 20
    for s in (192, 144, 96, 72, 48):
        sheet = paste(sheet, fit_square(main_sq, s), x, 330)
        x += s + 12
    for s in (48, 32, 16):
        sheet = paste(sheet, fit_square(fav_masked, s), x, 330)
        x += s + 12
    save("preview/contact_sheet.png", sheet, note="review only: adaptive icon under circle/rounded/square masks + legacy & favicon sizes")
    mk512 = os.path.join(OUT, "web", "Icon-maskable-512.png")

    manifest = {
        "_status": "Derived from a user-supplied design presentation sheet. Licence/origin UNKNOWN — confirm before store release.",
        "source": {
            "path": "mockup/icon/image.png",
            "sha256": sha256(SOURCE),
            "px": f"{src.w}x{src.h}",
            "alpha": "none (RGB) — transparency in outputs comes only from geometric rounded/circle masks, never from erasing artwork",
        },
        "method": {
            "panel_detection": f"flood fill of non-white pixels (min channel < {255 - WHITE_TOL}) from seed points",
            "seeds": SEEDS,
            "mask_inset_px": INSET,
            "resize": "area-average downscale with premultiplied alpha; only master_1024_UPSCALED is upscaled (bilinear)",
            "brand_background": BRAND_BG_HEX,
            "adaptive_rule": "icon rounded-square sized to fit entirely inside the 66dp-of-108dp safe circle",
            "maskable_rule": "icon rounded-square sized to fit entirely inside the centred 80% circle",
        },
        "panels": panels,
        "adaptive_foreground_checks": fg_checks,
        "files": files,
    }
    with open(os.path.join(OUT, "manifest.json"), "w") as f:
        json.dump(manifest, f, indent=2)

    if install:
        install_outputs()
    print(json.dumps({"panels": panels, "adaptive": fg_checks}, indent=1))
    return mk512


def _copy(src_rel, dst_abs):
    os.makedirs(os.path.dirname(dst_abs), exist_ok=True)
    with open(os.path.join(OUT, src_rel), "rb") as f:
        data = f.read()
    with open(dst_abs, "wb") as f:
        f.write(data)


def install_outputs():
    web = os.path.join(ROOT, "web")
    for rel, dst in (
        ("web/favicon.png", "favicon.png"),
        ("web/favicon.ico", "favicon.ico"),
        ("web/favicon-16.png", "icons/favicon-16.png"),
        ("web/favicon-32.png", "icons/favicon-32.png"),
        ("web/favicon-48.png", "icons/favicon-48.png"),
        ("web/Icon-192.png", "icons/Icon-192.png"),
        ("web/Icon-512.png", "icons/Icon-512.png"),
        ("web/Icon-maskable-192.png", "icons/Icon-maskable-192.png"),
        ("web/Icon-maskable-512.png", "icons/Icon-maskable-512.png"),
        ("web/apple-touch-icon.png", "icons/apple-touch-icon.png"),
    ):
        _copy(rel, os.path.join(web, dst))
    res = os.path.join(ROOT, "android", "app", "src", "history", "res")
    for d in ("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"):
        _copy(f"android/mipmap-{d}/ic_launcher.png", os.path.join(res, f"mipmap-{d}", "ic_launcher.png"))
        _copy(
            f"android/mipmap-{d}/ic_launcher_foreground.png",
            os.path.join(res, f"mipmap-{d}", "ic_launcher_foreground.png"),
        )
    os.makedirs(os.path.join(res, "mipmap-anydpi-v26"), exist_ok=True)
    with open(os.path.join(res, "mipmap-anydpi-v26", "ic_launcher.xml"), "w") as f:
        f.write(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            "<!-- Generated by scripts/generate_app_identity.py (history flavor). -->\n"
            '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <background android:drawable="@color/ic_launcher_background"/>\n'
            '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
            "</adaptive-icon>\n"
        )
    os.makedirs(os.path.join(res, "values"), exist_ok=True)
    with open(os.path.join(res, "values", "ic_launcher_background.xml"), "w") as f:
        f.write(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            "<!-- Generated by scripts/generate_app_identity.py (history flavor). -->\n"
            "<resources>\n"
            f'    <color name="ic_launcher_background">{BRAND_BG_HEX}</color>\n'
            "</resources>\n"
        )


if __name__ == "__main__":
    src_img, _ = read_png(SOURCE)
    cmd = sys.argv[1] if len(sys.argv) > 1 else "analyze"
    if cmd == "analyze":
        analyze(src_img)
    elif cmd == "generate":
        generate(src_img, "--install" in sys.argv)
    else:
        sys.exit(__doc__)
