#!/usr/bin/env python3
"""make-os-list.py IMAGE.img.xz URL VERSION > os-list.json

Writes a Raspberry Pi Imager repository file for one image, so Imager can
offer it with its settings (hostname, user, Wi-Fi, SSH) under "Use custom"
or via a custom repository URL.
"""
import datetime
import hashlib
import json
import lzma
import os
import sys

img, url, version = sys.argv[1:4]

download = hashlib.sha256()
with open(img, "rb") as f:
    for block in iter(lambda: f.read(1 << 20), b""):
        download.update(block)

extract = hashlib.sha256()
size = 0
with lzma.open(img, "rb") as f:
    for block in iter(lambda: f.read(1 << 20), b""):
        extract.update(block)
        size += len(block)

json.dump({"os_list": [{
    "name": "CRG Scoreboard " + version,
    "description": "Raspberry Pi OS Lite with the CRG roller derby scoreboard, shown full screen on the Pi's display",
    "url": url,
    "extract_size": size,
    "extract_sha256": extract.hexdigest(),
    "image_download_size": os.path.getsize(img),
    "image_download_sha256": download.hexdigest(),
    "release_date": datetime.date.today().isoformat(),
    "init_format": "cloudinit-rpi",
    "devices": ["pi5-64bit", "pi4-64bit", "pi3-64bit"],
}]}, sys.stdout, indent=2)
print()
