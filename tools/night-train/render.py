"""Render the README night train: a 3D scene shown on the LED dot panel.

Run: uv run --with numpy,pillow,moderngl tools/night-train/render.py --out assets
"""
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parents[1]))
from led_panel import LEVELS, Panel, run

MOON = (-.47, .158, 1.)
VIEW = dict(YAW=.03, PITCH=.004, FOV=.75, HEAD0=-44.)
METRES_BETWEEN_TRAINS = 280.


class Train(Panel):
    PALE = [(0, (32, 38, 42)), (.12, (62, 72, 78)), (.4, (138, 150, 152)), (.72, (214, 222, 216)), (1, (252, 253, 248))]
    TINTS, SS = 5, 6

    def __init__(self):
        source = Path(__file__).with_name("scene.glsl").read_text()
        for k, v in VIEW.items():
            source = source.replace(k, f"({v:.5f})")
        super().__init__(6, source)
        self.prog["period"] = METRES_BETWEEN_TRAINS
        self.stars = np.random.default_rng(11).random((self.rows, self.cols, 3))

    def light(self, u):
        """Light per dot (cool, warm) with moon, stars and bloom added on the dot grid."""
        cells = self.cells(u)
        c = np.minimum(cells[..., :2], 1.6).mean((1, 3)).copy()
        clear = (cells[..., 3] < .5).mean((1, 3)) * (cells[..., 2].min((1, 3)) > .1)
        yy, xx = np.mgrid[:self.rows, :self.cols]
        mx, my = self.project(MOON)
        d = np.hypot(xx - mx, yy - my)
        s = self.stars
        lit = (s[..., 0] > .975) & (clear > .99) & (d > 34 / self.p + 6)
        twinkle = .65 + .35 * np.sin(2 * math.pi * (u * (1 + np.floor(s[..., 2] * 3)) + s[..., 1]))
        c[..., 0] += lit * (.06 + .5 * s[..., 1] ** 3) * twinkle
        rad = 30 / self.p
        c[..., 0] += clear * (d <= rad + .1) * 1.7
        c[..., 0] += clear * .06 * np.exp(-np.maximum(d - rad, 0) / (34 / self.p))
        bright = np.maximum(c - .55, 0)
        for dy, dx, w in ((0, 1, .10), (0, -1, .10), (1, 0, .10), (-1, 0, .10)):
            c += w * np.roll(bright, (dy, dx), (0, 1))
        return c

    def project(self, d):
        """Direction to the nearest dot centre, so the moon stays round."""
        yaw = VIEW["YAW"]
        f = d[0] * math.sin(yaw) + d[2] * math.cos(yaw)
        r = d[0] * math.cos(yaw) - d[2] * math.sin(yaw)
        ux, uy = r / f / VIEW["FOV"], (d[1] / f - VIEW["PITCH"]) / VIEW["FOV"]
        return round(self.cols * (.5 + ux / 2)) - .5, round(self.rows / 2 - uy * self.cols / 2) - .5

    def tone(self, c):
        """Continuous brightness level, and tint from cool to warm."""
        total = c.sum(-1)
        b = np.clip(1 - np.exp(-2.6 * np.maximum(total - .012, 0)), 0, 1) ** .72
        return b * (LEVELS - 1) * 1.04, c[..., 1] / np.maximum(total, 1e-4) * (self.TINTS - 1)


if __name__ == "__main__":
    run(Train, "night-train", frames=325)
