#!/usr/bin/env python3
"""Optimize only the deployed copies of the real screenshots."""
import json
import sys
from pathlib import Path
from PIL import Image, ImageOps

directory = Path(sys.argv[1]) / "img"
sizes = {}
for name in ("gallery", "connect", "preview"):
    with Image.open(directory / f"{name}.jpg") as source:
        image = ImageOps.exif_transpose(source).convert("RGB")
        image.thumbnail((720, 1400), Image.Resampling.LANCZOS)
        image.save(directory / f"{name}.webp", "WEBP", quality=86, method=6)
        sizes[name] = image.size
(directory / "website-image-sizes.json").write_text(json.dumps(sizes), encoding="utf-8")
