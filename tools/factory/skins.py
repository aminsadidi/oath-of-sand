"""Small skin textures for the arena bodies. python skins.py <sources> <out dir>"""
import sys, os
from PIL import Image
S, O = sys.argv[1:3]
SKINS = {"man_fair": "young_caucasian_male", "man_dark": "young_african_male", "woman_fair": "young_caucasian_female", "woman_dark": "young_african_female"}
for k, n in SKINS.items():
    d = f"{S}/makehuman/skins/{n}"; tex = [l.split(None, 1)[1].strip() for l in open(f"{d}/{n}.mhmat", errors="ignore") if l.startswith("diffuseTexture")][0]
    Image.open(f"{d}/{tex}").convert("RGB").resize((1024, 1024), 1).save(f"{O}/skin_{k}.webp", quality=80); print(k, tex)
