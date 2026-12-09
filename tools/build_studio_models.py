"""Rebuild the five original Mola showroom models with Python, NumPy and Pillow."""

import io
import json
import math
import struct
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parents[1] / "assets" / "studio"
TAU = math.tau


def font(size):
    for name in ("DejaVuSans.ttf", "arial.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()


def screen_art(kind):
    w, h = (800, 512) if kind == "laptop" else (512, 780)
    y, x = np.mgrid[0:h, 0:w] / np.array([h, w])[:, None, None]
    palettes = {
        "phone": ((63, 24, 54), (255, 170, 185), (255, 223, 178)),
        "tablet": ((20, 18, 56), (119, 115, 239), (108, 224, 234)),
        "laptop": ((6, 24, 38), (77, 184, 211), (201, 238, 213)),
    }
    base, light, edge = map(np.array, palettes[kind])
    field = np.broadcast_to(base, (h, w, 3)).astype(float).copy()
    for cx, cy, radius, aspect in [
        (0.04, 0.12, 0.59, 0.79),
        (0.72, 0.48, 0.50, 0.57),
        (0.28, 1.07, 0.63, 0.63),
    ]:
        ring = np.hypot(x - cx, (y - cy) / aspect)
        fill = np.clip((radius - ring) * 90, 0, 1)[:, :, None]
        glow = np.exp(-np.maximum(0, radius - ring) * 7)[:, :, None]
        color = base * 0.7 + (light - base * 0.7) * glow + (edge - light) * glow**7
        field = field * (1 - fill) + color * fill
    return Image.fromarray(np.clip(field, 0, 255).astype("uint8"))


def keyboard():
    im = Image.new("RGB", (1000, 380), "#282b30")
    d = ImageDraw.Draw(im)
    rows = [
        "esc 1 2 3 4 5 6 7 8 9 0 - + del",
        "tab Q W E R T Y U I O P [ ]",
        "caps A S D F G H J K L : enter",
        "shift Z X C V B N M , . / shift",
        "fn ctrl opt cmd SPACE cmd opt ← ↑ →",
    ]
    for r, row in enumerate(rows):
        keys = row.split()
        weights = [5 if k == "SPACE" else 1.45 if len(k) > 2 else 1 for k in keys]
        xx = 10
        for key, weight in zip(keys, weights):
            ww = 980 * weight / sum(weights)
            yy = r * 74 + 8
            d.rounded_rectangle(
                (xx, yy, xx + ww - 5, yy + 65),
                9,
                fill="#131619",
                outline="#5a6062",
                width=2,
            )
            if key != "SPACE":
                d.text(
                    (xx + ww * 0.46, yy + 32),
                    key,
                    font=font(17),
                    fill="#d5d8dc",
                    anchor="mm",
                )
            xx += ww
    return im


def dial():
    im = Image.new("RGB", (420, 506), "#101617")
    d = ImageDraw.Draw(im)
    cx, cy = 210, 252
    for i in range(60):
        a = i * TAU / 60
        ix, iy = math.sin(a), -math.cos(a)
        major = i % 5 == 0
        d.line(
            (
                cx + 176 * ix,
                cy + 176 * iy,
                cx + (159 if major else 169) * ix,
                cy + (159 if major else 169) * iy,
            ),
            fill="#ef9f55" if major else "#92a8aa",
            width=6 if major else 3,
        )
    for h in (12, 3, 6, 9):
        a = h * TAU / 12
        d.text(
            (cx + 132 * math.sin(a), cy - 132 * math.cos(a)),
            str(h),
            font=font(34),
            anchor="mm",
            fill="#e0e8e4",
        )
    d.text((cx, 49), "10   •   08", font=font(20), anchor="mm", fill="#f7a15e")
    d.line(
        (cx - 77, cy - 43, cx, cy, cx + 100, cy - 72),
        fill="#f7eedd",
        width=13,
        joint="curve",
    )
    d.line((cx, cy, cx + 30, cy + 134), fill="#fc9044", width=4)
    d.ellipse((203, 245, 217, 259), fill="#faa65b")
    d.text((cx, 457), "ULTRA", font=font(21), anchor="mm", fill="#efa15e")
    return im


class Model:
    def __init__(self):
        self.data = bytearray()
        self.doc = {
            "asset": {"version": "2.0", "generator": "Mola product studio"},
            "scene": 0,
            "scenes": [{"nodes": [0]}],
            "nodes": [{"children": [], "scale": [0.001, 0.001, 0.001]}],
            "meshes": [],
            "materials": [],
            "bufferViews": [],
            "accessors": [],
        }
        self.cache = {}

    def view(self, data):
        self.data.extend(b"\0" * ((-len(self.data)) % 4))
        start = len(self.data)
        self.data.extend(data)
        views = self.doc["bufferViews"]
        views.append({"buffer": 0, "byteOffset": start, "byteLength": len(data)})
        return len(views) - 1

    def accessor(self, arr, kind):
        indexed = kind == "SCALAR"
        a = np.array(arr, dtype="<u2" if indexed else "<f4")
        item = {
            "bufferView": self.view(a.tobytes()),
            "componentType": 5123 if indexed else 5126,
            "count": len(a),
            "type": kind,
        }
        if kind == "VEC3":
            item.update(min=a.min(axis=0).tolist(), max=a.max(axis=0).tolist())
        dest = self.doc["accessors"]
        dest.append(item)
        return len(dest) - 1

    def material(self, name, color, metal=0, rough=0.36, texture=None):
        key = (name, color, metal, rough)
        if key in self.cache:
            return self.cache[key]
        rgb = [int(color[i : i + 2], 16) / 255 for i in (0, 2, 4)]
        pbr = {
            "baseColorFactor": [*(v**2.2 for v in rgb), 1],
            "metallicFactor": metal,
            "roughnessFactor": rough,
        }
        if texture is not None:
            image = io.BytesIO()
            texture.save(image, "JPEG", quality=91)
            images = self.doc.setdefault("images", [])
            images.append(
                {"bufferView": self.view(image.getvalue()), "mimeType": "image/jpeg"}
            )
            textures = self.doc.setdefault("textures", [])
            textures.append({"source": len(images) - 1})
            pbr["baseColorTexture"] = {"index": len(textures) - 1}
        mats = self.doc["materials"]
        mats.append({"name": name, "doubleSided": True, "pbrMetallicRoughness": pbr})
        self.cache[key] = len(mats) - 1
        return len(mats) - 1

    def mesh(self, name, p, n, uv, idx, mat, center, angles):
        ax, ay, az = np.radians(angles)
        c = np.cos
        s = np.sin
        rot = (
            np.array([[c(az), -s(az), 0], [s(az), c(az), 0], [0, 0, 1]])
            @ np.array([[c(ay), 0, s(ay)], [0, 1, 0], [-s(ay), 0, c(ay)]])
            @ np.array([[1, 0, 0], [0, c(ax), -s(ax)], [0, s(ax), c(ax)]])
        )
        pos = np.array(p) @ rot.T + np.array(center)
        norm = np.array(n) @ rot.T
        attrs = {
            "POSITION": self.accessor(pos, "VEC3"),
            "NORMAL": self.accessor(norm, "VEC3"),
            "TEXCOORD_0": self.accessor(uv, "VEC2"),
        }
        meshes = self.doc["meshes"]
        meshes.append(
            {
                "name": name,
                "primitives": [
                    {
                        "attributes": attrs,
                        "indices": self.accessor(idx, "SCALAR"),
                        "material": mat,
                    }
                ],
            }
        )
        nodes = self.doc["nodes"]
        nodes[0]["children"].append(len(nodes))
        nodes.append({"mesh": len(meshes) - 1, "name": name})

    def slab(self, name, center, dims, r, mat, angles=(0, 0, 0), bevel=None):
        w, h, t = dims
        r = min(r, w / 2 - 0.001, h / 2 - 0.001)
        b = min(t * 0.46, r * 0.7, 1.3) if bevel is None else bevel
        outline = []
        for corner, (sx, sy) in enumerate([(1, 1), (-1, 1), (-1, -1), (1, -1)]):
            for a in np.linspace(corner * math.pi / 2, (corner + 1) * math.pi / 2, 10):
                nx, ny = math.cos(a), math.sin(a)
                outline.append(
                    (sx * (w / 2 - r) + r * nx, sy * (h / 2 - r) + r * ny, nx, ny)
                )
        p = []
        n = []
        uv = []
        idx = []
        N = len(outline)
        for z, angle in [
            (-t / 2, -90),
            (-t / 2 + b * 0.30, -45),
            (-t / 2 + b, 0),
            (t / 2 - b, 0),
            (t / 2 - b * 0.30, 45),
            (t / 2, 90),
        ]:
            a = math.radians(angle)
            inset = b * (1 - math.cos(a))
            for x, y, nx, ny in outline:
                x -= inset * nx
                y -= inset * ny
                p.append((x, y, z))
                n.append((nx * math.cos(a), ny * math.cos(a), math.sin(a)))
                uv.append((x / w + 0.5, 0.5 - y / h))
        for row in range(5):
            for j in range(N):
                a = row * N + j
                bb = row * N + (j + 1) % N
                idx.extend((a, bb, a + N, bb, bb + N, a + N))
        for row, sgn in [(0, -1), (5, 1)]:
            k = len(p)
            p.append((0, 0, sgn * t / 2))
            n.append((0, 0, sgn))
            uv.append((0.5, 0.5))
            for j in range(N):
                a = row * N + j
                bb = row * N + (j + 1) % N
                idx.extend((k, a, bb) if sgn > 0 else (k, bb, a))
        self.mesh(name, p, n, uv, idx, mat, center, angles)

    def oval(self, name, center, radii, mat, angles=(0, 0, 0)):
        p = []
        n = []
        uv = []
        idx = []
        rings = 16
        steps = 28
        for i in range(rings + 1):
            a = i * math.pi / rings
            for j in range(steps + 1):
                b = TAU * j / steps
                unit = np.array(
                    [math.sin(a) * math.cos(b), math.cos(a), math.sin(a) * math.sin(b)]
                )
                normal = unit / radii
                p.append(unit * radii)
                n.append(normal / max(np.linalg.norm(normal), 1e-9))
                uv.append((j / steps, i / rings))
        for i in range(rings):
            for j in range(steps):
                a = i * (steps + 1) + j
                bb = a + steps + 1
                idx.extend((a, a + 1, bb, bb, a + 1, bb + 1))
        self.mesh(name, p, n, uv, idx, mat, center, angles)

    def save(self, name):
        self.data.extend(b"\0" * ((-len(self.data)) % 4))
        self.doc["buffers"] = [{"byteLength": len(self.data)}]
        js = json.dumps(self.doc, separators=(",", ":")).encode()
        js += b" " * ((-len(js)) % 4)
        data = (
            struct.pack("<4sII", b"glTF", 2, 28 + len(js) + len(self.data))
            + struct.pack("<I4s", len(js), b"JSON")
            + js
            + struct.pack("<I4s", len(self.data), b"BIN\0")
            + self.data
        )
        (OUT / (name + ".glb")).write_bytes(data)


def handheld(tablet=False, pro=False):
    m = Model()
    slab = m.slab
    oval = m.oval
    mat = m.material
    w, h, t = (114, 159, 4.5) if tablet else (71, 147, 7.9)
    body = mat(
        "Satin aluminium",
        "abb2d0" if tablet else ("a29d92" if pro else "f5b9c6"),
        0.64,
        0.30,
    )
    glass = mat(
        "Back glass",
        "b2b8ce" if tablet else ("9b988d" if pro else "f2c5ce"),
        0.22,
        0.31,
    )
    black = mat("Ceramic bezel", "101418", 0.27, 0.17)
    metal = mat("Machined rim", "98a2ac", 0.88, 0.21)
    lens = mat("Optical glass", "223957", 0.55, 0.12)
    pupil = mat("Lens aperture", "111824", 0.31, 0.10)
    accent = mat("Lens reflection", "6e8da1", 0.55, 0.18)
    ivory = mat("Flash diffuser", "e7d8b4", 0.12, 0.33)
    slab("Chassis", (0, 0, 0), (w, h, t), 10, body)
    slab("Rear panel", (0, 0, -t / 2), (w - 1.8, h - 1.8, 0.9), 9, glass)
    slab("Display bezel", (0, 0, t / 2), (w - 0.9, h - 0.9, 0.7), 9.3, black)
    inset = 7 if tablet else 2.6
    slab(
        "Display",
        (0, 0, t / 2 + 0.43),
        (w - inset * 2, h - inset * 2, 0.24),
        6.5,
        mat(
            "Screen artwork",
            "ffffff",
            0,
            0.33,
            screen_art("tablet" if tablet else "phone"),
        ),
    )
    if not tablet:
        slab("Sensor island", (0, h * 0.423, t / 2 + 0.64), (17, 4.9, 0.45), 2.4, black)
    else:
        oval("Front camera", (0, h / 2 - 3.5, t / 2 + 0.44), (1.1, 1.1, 0.3), lens)
    x = w / 2 - (8 if tablet else 17)
    y = h / 2 - (8 if tablet else 18)
    points = (
        [(x, y)]
        if tablet
        else (
            [(x + 5, y + 6), (x + 5, y - 7), (x - 6, y)]
            if pro
            else [(x + 5, y + 6), (x - 5, y - 6)]
        )
    )
    z = -t / 2 - 1.15
    if not tablet:
        slab("Camera housing", (x, y, z), (30, 33, 2.5), 7, glass)
    for i, (cx, cy) in enumerate(points):
        for name, r, d, material in [
            ("Lens rim", 6.2, 2.7, metal),
            ("Lens seal", 5.5, 1.35, black),
            ("Lens glass", 4.3, 0.82, lens),
            ("Aperture", 2.2, 0.45, pupil),
        ]:
            zoff = {
                "Lens rim": 1.3,
                "Lens seal": 2.78,
                "Lens glass": 3.54,
                "Aperture": 3.99,
            }[name]
            oval(name + str(i), (cx, cy, z - zoff), (r, r, d * 0.6), material)
        oval(
            "Softbox glint" + str(i),
            (cx - 1.2, cy + 1.2, z - 4.16),
            (0.75, 0.48, 0.13),
            accent,
        )
    if not tablet:
        oval("Flash", (x - 7, y + 9, z - 1.5), (2.1, 2.1, 0.6), ivory)
    for yoff, length in [(h * 0.24, 8), (h * 0.12, 8), (h * 0.34, 4)]:
        slab("Side control", (-w / 2 - 0.14, yoff, 0), (1.1, length, 2.7), 0.48, body)
    slab("Power button", (w / 2 + 0.13, h * 0.15, 0), (1.1, 12, 2.7), 0.48, body)
    slab("USB-C", (0, -h / 2 - 0.05, 0), (9, 2.6, 0.4), 1.2, black, angles=(90, 0, 0))
    for side in (-1, 1):
        for k in range(4):
            oval(
                "Speaker",
                (side * (9 + k * 2), -h / 2 - 0.04, 0),
                (0.51, 0.16, 0.51),
                pupil,
            )
    return m


def laptop():
    m = Model()
    s = m.slab
    mat = m.material
    alloy = mat("Midnight alloy", "647382", 0.75, 0.33)
    black = mat("Display surround", "101419", 0.2, 0.24)
    s("Palm rest", (0, -43, 0), (260, 171, 6.6), 8, alloy, (-90, 0, 0))
    s(
        "Keyboard",
        (0, -39.5, -23),
        (229, 80, 0.6),
        3,
        mat("Keys", "ffffff", 0.05, 0.52, keyboard()),
        (-90, 0, 0),
    )
    s("Trackpad seam", (0, -39.55, 45), (77, 42, 0.6), 4, black, (-90, 0, 0))
    s("Trackpad", (0, -39.14, 45), (75.8, 40.9, 0.4), 3.6, alloy, (-90, 0, 0))
    s("Hinge", (0, -39, -79), (214, 5, 6), 2.2, black)
    angle = -13
    rad = math.radians(angle)
    origin = np.array([0, 32, -96])

    def panel(name, z, dims, r, material):
        center = origin + np.array([0, -math.sin(rad) * z, math.cos(rad) * z])
        s(name, center, dims, r, material, (angle, 0, 0))

    panel("Lid", 0, (260, 161, 4.2), 6, alloy)
    panel("Bezel", 2.2, (257, 158, 0.7), 5, black)
    panel(
        "Retina display",
        2.65,
        (249, 149, 0.3),
        3,
        mat("Desktop", "ffffff", 0, 0.39, screen_art("laptop")),
    )
    for x in (-99, 99):
        for z in (-60, 60):
            m.oval("Foot", (x, -46.45, z), (8, 0.8, 6), black)
    return m


def watch():
    m = Model()
    s = m.slab
    mat = m.material
    titanium = mat("Brushed titanium", "c7c4b7", 0.84, 0.26)
    rubber = mat("Ocean band", "e66b26", 0.03, 0.54)
    black = mat("Sapphire bezel", "192123", 0.39, 0.21)
    dark = mat("Sensor glass", "34564e", 0.42, 0.16)
    p = []
    n = []
    uv = []
    idx = []
    steps = 124
    around = 24
    for i in range(steps + 1):
        a = TAU * i / steps
        for j in range(around + 1):
            b = TAU * j / around
            cb = math.cos(b)
            sb = math.sin(b)
            xx = 12 * math.copysign(abs(cb) ** 0.23, cb)
            thick = (
                1.55 * (1 + 0.36 * math.cos(28 * a)) * math.copysign(abs(sb) ** 0.6, sb)
            )
            p.append((xx, (38 + thick) * math.sin(a), -17 + (23 + thick) * math.cos(a)))
            normal = np.array([cb**7, math.sin(a) * sb, math.cos(a) * sb])
            n.append(normal / max(np.linalg.norm(normal), 0.001))
            uv.append((j / around, i / steps))
    for i in range(steps):
        for j in range(around):
            q = i * (around + 1) + j
            r = q + around + 1
            idx.extend((q, r, q + 1, r, r + 1, q + 1))
    m.mesh("Ribbed loop", p, n, uv, idx, rubber, (0, 0, 0), (0, 0, 0))
    s("Case", (0, 0, 8), (36, 45, 11), 8, titanium)
    s("Bezel", (0, 0, 14), (34.2, 43.4, 1.8), 7.5, black)
    s(
        "Dial",
        (0, 0, 15),
        (31.8, 40.7, 0.4),
        6.4,
        mat("Dial print", "ffffff", 0, 0.36, dial()),
    )
    m.oval("Sensor array", (0, 0, 2), (13, 14, 2.2), dark)
    m.oval("Digital crown", (19.8, 7, 9), (3.2, 4.4, 4.4), titanium)
    m.oval("Orange ring", (22.2, 7, 9), (0.8, 3.1, 3.1), rubber)
    s("Action key", (-18.2, 0, 8), (2.2, 12, 3), 1, rubber)
    return m


def airpods():
    m = Model()
    s = m.slab
    o = m.oval
    mat = m.material
    white = mat("Polished porcelain", "f4f2e9", 0.09, 0.24)
    silicone = mat("Silicone tips", "e0e2da", 0, 0.52)
    dark = mat("Acoustic mesh", "242a2c", 0.3, 0.42)
    silver = mat("Hinge", "afb4b3", 0.8, 0.28)
    s("Case body", (0, -14, 0), (61, 43, 22), 12, white, bevel=4.8)
    s("Lid seam", (0, -3, 0), (60.5, 0.65, 21.9), 0.3, dark)
    s("Hinge", (0, -4, -10.95), (29, 4.1, 1), 1.5, silver)
    o("LED", (0, -9, 11.05), (0.8, 0.8, 0.23), mat("Indicator", "a2c590", 0.1, 0.28))
    s("Charging port", (0, -35.6, 0), (8, 2, 0.5), 0.85, dark, (90, 0, 0))
    for sign in (-1, 1):
        x = sign * 17
        y = 26
        z = 1
        o("Earbud", (x, y, z), (9, 8, 7), white, (0, 0, sign * 20))
        o("Stem", (x + sign * 4, y - 10, z), (3.0, 11.5, 3.6), white, (0, 0, sign * 12))
        o(
            "Ear tip",
            (x - sign * 7.5, y + 1.2, z + 1),
            (5.3, 5.8, 5.6),
            silicone,
            (0, 0, -sign * 15),
        )
        o(
            "External vent",
            (x + sign * 3.4, y + 2.3, z + 6.0),
            (3.1, 1.6, 0.8),
            dark,
            (0, 0, -sign * 18),
        )
        o("Contact", (x + sign * 6.2, y - 20.7, z), (2.5, 1.2, 2.4), silver)
    return m


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for name, model in [
        ("phone-pink", handheld()),
        ("laptop", laptop()),
        ("tablet", handheld(True)),
        ("watch", watch()),
        ("buds", airpods()),
    ]:
        model.save(name)
