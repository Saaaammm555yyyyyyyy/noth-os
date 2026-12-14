# Génère le fond d’écran à points de Noth OS (3840x2160, 1920x1080 et aperçu).
# Usage : python3 tools/gen_wallpaper.py   (nécessite numpy et pillow)
import numpy as np
from PIL import Image

def render(W, H, path, pitch_ratio=1.0):
    s = W / 1440.0                      # scale vs the mockup (1440 px wide)
    pitch = 18 * s * pitch_ratio
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    bg = np.empty((H, W, 3), np.float32); bg[:] = (12, 12, 12)
    # red glow bottom-right (72%,78%), white glow top-left (18%,20%) — like the mockup
    def glow(cx, cy, rad, col, a):
        d = np.sqrt((xx - cx * W) ** 2 + (yy - cy * H) ** 2) / (rad * np.hypot(W, H) / np.sqrt(2))
        t = np.clip(1 - d, 0, 1) ** 1.6 * a
        return t[..., None] * (np.array(col, np.float32) - bg)
    bg += glow(0.72, 0.78, 0.40, (227, 36, 43), 0.24)
    bg += glow(0.18, 0.20, 0.35, (255, 255, 255), 0.06)
    # anti-aliased dot grid
    r = 1.4 * s
    fx = (xx % pitch) - pitch / 2; fy = (yy % pitch) - pitch / 2
    a = np.clip(r + 0.5 - np.sqrt(fx * fx + fy * fy), 0, 1)[..., None]
    out = bg * (1 - a) + np.array((58, 58, 58), np.float32) * a
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(path)

import os
base = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "theme", "wallpaper", "NothOS", "contents") + "/"
render(3840, 2160, base + "images/3840x2160.png")
render(1920, 1080, base + "images/1920x1080.png")
render(400, 225, base + "screenshot.png")
