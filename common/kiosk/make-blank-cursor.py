#!/usr/bin/env python3
"""make-blank-cursor.py DIR : writes an Xcursor theme "crg-blank" to DIR,
in which every cursor is a transparent 1x1 image. The kiosk uses it to hide
the mouse pointer (XCURSOR_THEME=crg-blank in crg-kiosk.service)."""
import os
import struct
import sys

NAMES = """default left_ptr top_left_arrow arrow pointer hand1 hand2 text xterm ibeam
crosshair cross wait watch progress left_ptr_watch grab grabbing openhand closedhand
move fleur all-scroll not-allowed no-drop help question_arrow context-menu cell
vertical-text alias copy zoom-in zoom-out col-resize row-resize ew-resize ns-resize
nesw-resize nwse-resize n-resize s-resize e-resize w-resize ne-resize nw-resize
se-resize sw-resize sb_h_double_arrow sb_v_double_arrow""".split()

def xcursor():
    size = 24
    image = struct.pack("<9I", 36, 0xFFFD0002, size, 1, 1, 1, 0, 0, 0) + struct.pack("<I", 0)
    header = struct.pack("<4sIII", b"Xcur", 16, 0x10000, 1)
    toc = struct.pack("<III", 0xFFFD0002, size, 16 + 12)
    return header + toc + image

theme = os.path.join(sys.argv[1], "crg-blank")
cursors = os.path.join(theme, "cursors")
os.makedirs(cursors, exist_ok=True)
with open(os.path.join(theme, "index.theme"), "w") as f:
    f.write("[Icon Theme]\nName=crg-blank\nComment=Invisible mouse pointer for the CRG kiosk\n")
with open(os.path.join(cursors, "default"), "wb") as f:
    f.write(xcursor())
for name in NAMES[1:]:
    link = os.path.join(cursors, name)
    if not os.path.lexists(link):
        os.symlink("default", link)
