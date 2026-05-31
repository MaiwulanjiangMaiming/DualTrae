#!/usr/bin/env python3
"""
Icon generator for DualTrae CN.
Recolors the original Trae CN icon while preserving its structure.
Original: black rounded square + green border + green diamond
New: same structure, different colors
"""

import sys
import os
import tempfile
import shutil

from PIL import Image
import numpy as np

SCHEMES = {
    "aurora": {
        "name": "Aurora",
        "bg": (25, 25, 35),
        "primary": (0, 200, 255),
        "accent": (100, 150, 255),
    },
    "neon": {
        "name": "Neon",
        "bg": (30, 20, 30),
        "primary": (255, 50, 150),
        "accent": (255, 100, 200),
    },
    "lava": {
        "name": "Lava",
        "bg": (35, 25, 20),
        "primary": (255, 120, 0),
        "accent": (255, 200, 50),
    },
    "cyber": {
        "name": "Cyber",
        "bg": (30, 20, 35),
        "primary": (180, 50, 255),
        "accent": (220, 100, 255),
    },
    "ocean": {
        "name": "Ocean",
        "bg": (20, 30, 35),
        "primary": (0, 255, 200),
        "accent": (100, 255, 220),
    },
    "sunset": {
        "name": "Sunset",
        "bg": (35, 25, 25),
        "primary": (255, 80, 80),
        "accent": (255, 150, 100),
    },
    "forest": {
        "name": "Forest",
        "bg": (20, 35, 25),
        "primary": (100, 255, 100),
        "accent": (150, 255, 150),
    },
    "gold": {
        "name": "Gold",
        "bg": (35, 30, 20),
        "primary": (255, 200, 50),
        "accent": (255, 230, 100),
    },
}


def generate_icon(src_icns_path, dst_icns_path, scheme_key="aurora"):
    scheme = SCHEMES[scheme_key]
    tmp_dir = tempfile.mkdtemp(prefix="dualtrae_icon_")

    try:
        tmp_png = os.path.join(tmp_dir, "icon_1024.png")
        os.system(f'sips -s format png "{src_icns_path}" --out "{tmp_png}" --resampleWidth 1024 >/dev/null 2>&1')

        if not os.path.exists(tmp_png):
            print(f"Error: cannot convert icon: {src_icns_path}")
            return False

        src = Image.open(tmp_png).convert("RGBA")
        arr = np.array(src).astype(np.float32)

        r, g, b, a = arr[:,:,0], arr[:,:,1], arr[:,:,2], arr[:,:,3]
        gray = 0.299 * r + 0.587 * g + 0.114 * b

        bg_color = np.array(scheme["bg"], dtype=np.float32)
        primary_color = np.array(scheme["primary"], dtype=np.float32)
        accent_color = np.array(scheme["accent"], dtype=np.float32)

        out = np.zeros((arr.shape[0], arr.shape[1], 4), dtype=np.float32)

        bg_mask = gray < 80
        primary_mask = (gray >= 80) & (gray < 200) & (g > r + 20) & (g > b + 20)
        accent_mask = (gray >= 200) & (g > r + 20) & (g > b + 20)
        other_mask = ~(bg_mask | primary_mask | accent_mask)

        for c in range(3):
            out[:,:,c] = np.where(bg_mask, bg_color[c], out[:,:,c])
            out[:,:,c] = np.where(primary_mask, primary_color[c], out[:,:,c])
            out[:,:,c] = np.where(accent_mask, accent_color[c], out[:,:,c])
            out[:,:,c] = np.where(other_mask,
                arr[:,:,c] * 0.3 + bg_color[c] * 0.7,
                out[:,:,c])

        out[:,:,3] = a

        H, W = out.shape[:2]
        y_coords = np.arange(H).reshape(-1, 1).astype(np.float32) / H
        shimmer = np.sin(y_coords * np.pi * 2) * 8
        for c in range(3):
            out[:,:,c] += shimmer * (primary_color[c] / 255.0) * 0.1

        out_int = np.clip(out, 0, 255).astype(np.uint8)
        result = Image.fromarray(out_int, "RGBA")

        iconset_dir = os.path.join(tmp_dir, "AppIcon.iconset")
        os.makedirs(iconset_dir, exist_ok=True)

        sizes = [
            ("icon_16x16.png", 16),
            ("icon_16x16@2x.png", 32),
            ("icon_32x32.png", 32),
            ("icon_32x32@2x.png", 64),
            ("icon_128x128.png", 128),
            ("icon_128x128@2x.png", 256),
            ("icon_256x256.png", 256),
            ("icon_256x256@2x.png", 512),
            ("icon_512x512.png", 512),
            ("icon_512x512@2x.png", 1024),
        ]

        for name, size in sizes:
            resized = result.resize((size, size), Image.LANCZOS)
            resized.save(os.path.join(iconset_dir, name))

        tmp_icns = os.path.join(tmp_dir, "AppIcon.icns")
        os.system(f'iconutil -c icns "{iconset_dir}" -o "{tmp_icns}"')

        if os.path.exists(tmp_icns):
            shutil.copy2(tmp_icns, dst_icns_path)
            print(f"[{scheme['name']}] icon generated: {dst_icns_path}")
            return True
        else:
            print("Error: failed to generate icns file")
            return False

    finally:
        shutil.rmtree(tmp_dir, ignore_errors=True)


def main():
    src = "/Applications/Trae CN.app/Contents/Resources/Trae CN.icns"

    if not os.path.exists(src):
        print(f"Error: source icon not found: {src}")
        sys.exit(1)

    dst = "/Applications/DualTrae CN.app/Contents/Resources/AppIcon.icns"

    print("")
    print("  DualTrae Icon Generator")
    print("")
    print("  Choose a color scheme:")
    print("")
    print("    1) Aurora  — Aurora Blue")
    print("    2) Neon    — Neon Pink")
    print("    3) Lava    — Lava Orange")
    print("    4) Cyber   — Cyber Purple")
    print("    5) Ocean   — Ocean Cyan")
    print("    6) Sunset  — Sunset Red")
    print("    7) Forest  — Forest Green")
    print("    8) Gold    — Luxury Gold")
    print("")

    choice = input("  Enter number [1-8, default 1]: ").strip()

    scheme_map = {
        "1": "aurora",
        "2": "neon",
        "3": "lava",
        "4": "cyber",
        "5": "ocean",
        "6": "sunset",
        "7": "forest",
        "8": "gold",
    }

    scheme = scheme_map.get(choice, "aurora")

    print("")
    success = generate_icon(src, dst, scheme)

    if success:
        os.system("touch /Applications/DualTrae\\ CN.app")
        os.system("killall Dock 2>/dev/null")
        print("")
        print("  Icon applied! Check Launchpad for DualTrae CN")
    else:
        sys.exit(1)


if __name__ == "__main__":
    main()
