"""Render the README desk setup: a 3D scene with a fixed camera, shown on the LED dot panel.

Run: uv run --with numpy,pillow,moderngl tools/desk-setup/render.py --out assets
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parents[1]))
from led_panel import COOL, LEVELS, Panel, ramp, run

GREEN = [(0, (24, 40, 40)), (.12, (24, 78, 70)), (.4, (36, 156, 118)), (.72, (104, 232, 170)), (1, (236, 255, 244))]
VIOLET = [(0, (34, 32, 50)), (.12, (62, 50, 108)), (.4, (116, 86, 206)), (.72, (178, 148, 255)), (1, (245, 238, 255))]
OPENING = .62  # loop position of the first frame, which is also the still


class Desk(Panel):
    PALE = [(0, (32, 35, 44)), (.12, (66, 67, 86)), (.4, (144, 145, 162)), (.72, (220, 220, 222)), (1, (252, 252, 250))]
    TINTS, SS = 9, 5

    def __init__(self):
        super().__init__(5, Path(__file__).with_name("scene.glsl").read_text())  # scene details are drawn for a 5 px pitch
        self.prog["ro_"], self.prog["pitch"], self.prog["fov"] = (.05, .375, -2.42), -.030, .612

    def light(self, u):
        return np.minimum(self.cells(u + OPENING), 1.5).mean((1, 3))

    def tint_colours(self, t):
        """Tints 0 to 8 run cool to warm; 9 to 11 are green and 12 to 14 violet, each pale to full."""
        return super().tint_colours(t) + [(1 - m) * ramp(COOL, t) + m * ramp(hue, t) for hue in (GREEN, VIOLET) for m in (.35, .7, 1.)]

    def tone(self, c):
        """Continuous brightness level, and tint chosen by the strongest light channel."""
        total = c.sum(-1)
        b = np.clip(1 - np.exp(-2.6 * np.maximum(total - .010, 0)), 0, 1) ** .72
        w, g, v = np.moveaxis(c / np.maximum(total, 1e-4)[..., None], -1, 0)[1:]
        tint = np.minimum(w * 8, 8)
        tint = np.where((g > .22) & (g > w), 9 + np.minimum((g - .22) * 3.2, 2), tint)
        tint = np.where((v > .18) & (v > w) & (v > g), 12 + np.minimum((v - .18) * 3.2, 2), tint)
        return b * (LEVELS - 1) * 1.04, tint

    def retint(self, new, old):
        family = lambda x: (x > 8.5) * 1 + (x > 11.5)
        return super().retint(new, old) | (family(new) != family(old))

    def image(self, level, tint):
        return super().image(level, np.where(level <= 1, 0, tint))  # hue is invisible in unlit dots but costs bytes


if __name__ == "__main__":
    run(Desk, "desk-setup", frames=300, quality=80, method=4)
