"""Shared LED dot panel: runs a scene shader, turns light into dots, and encodes a seamless loop."""
import argparse
from pathlib import Path

import moderngl
import numpy as np
from PIL import Image, ImageDraw

W, H = 1680, 440
LEVELS = 14
COOL = [(0, (24, 38, 47)), (.12, (28, 66, 88)), (.4, (42, 124, 163)), (.72, (96, 205, 240)), (1, (236, 251, 255))]
WARM = [(0, (44, 36, 30)), (.12, (92, 58, 32)), (.4, (190, 112, 44)), (.72, (255, 184, 92)), (1, (255, 244, 218))]


def ramp(stops, t):
    return np.array([np.interp(t, [a for a, _ in stops], [c[i] for _, c in stops]) for i in range(3)])


class Panel:
    """Subclasses set PALE, TINTS and SS, and define light(u) and tone(light)."""

    def __init__(self, pitch, source):
        self.p, self.cols, self.rows = pitch, (W - 32) // pitch, (H - 24) // pitch
        self.x0, self.y0 = (W - self.cols * pitch) / 2, (H - self.rows * pitch) / 2
        ctx = moderngl.create_standalone_context()
        self.prog = ctx.program(
            vertex_shader="#version 330\nin vec2 v;void main(){gl_Position=vec4(v,0.,1.);}",
            fragment_shader=source.split("\n", 1)[1])  # GLSL needs #version first, so drop the title line
        self.size = (self.cols * self.SS, self.rows * self.SS)
        self.fbo = ctx.framebuffer([ctx.texture(self.size, 4, dtype="f4")])
        self.vao = ctx.vertex_array(self.prog, ctx.buffer(np.array([-1, -1, 3, -1, -1, 3], "f4")), "v")
        self.prog["res"] = self.size
        self.sprites = self.make_sprites()
        self.background = self.make_background()

    def cells(self, u):
        """Shader output at loop position u, grouped as rows, samples, columns, samples, channels."""
        self.prog["u"] = u % 1
        self.fbo.use(); self.vao.render()
        raw = np.frombuffer(self.fbo.read(components=4, dtype="f4"), "f4").reshape(self.size[1], self.size[0], 4)[::-1]
        return raw.reshape(self.rows, self.SS, self.cols, self.SS, 4)

    def tint_colours(self, t):
        """Dot colours at brightness t, one per tint: cool through pale to warm."""
        out = []
        for w in range(self.TINTS):
            m = 2 * w / (self.TINTS - 1)
            out.append(ramp(COOL, t) * max(1 - m, 0) + ramp(self.PALE, t) * (1 - abs(1 - m)) + ramp(WARM, t) * max(m - 1, 0))
        return out

    def make_sprites(self):
        p, k = self.p, 8
        g = (np.arange(p * k) + .5) / k - p / 2
        dist, bg, rows = np.hypot(*np.meshgrid(g, g)), np.array([10, 15, 20.]), []
        for level in range(LEVELS):
            t = level / (LEVELS - 1)
            radius = p * (.115 + .36 * min(1, t * 1.25) ** .6)
            cover = (dist < radius).reshape(p, k, p, k).mean((1, 3))[..., None]
            rows.append([np.round(bg * (1 - cover) + c * cover) for c in self.tint_colours(t)])
        return np.array(rows).astype("u1")

    def make_background(self):
        k = 4
        im = Image.new("RGBA", (W * k, H * k), (0, 0, 0, 0))
        ImageDraw.Draw(im).rounded_rectangle((0, 0, W * k - 1, H * k - 1), 22 * k, (10, 15, 20, 255), (27, 39, 48, 255), 2 * k)
        return np.array(im.resize((W, H), Image.LANCZOS))

    def image(self, level, tint):
        level = np.clip(level, 0, LEVELS - 1).astype(int)
        tint = np.clip(tint, 0, self.sprites.shape[1] - 1).astype(int)
        a, x, y, p = self.background.copy(), int(self.x0), int(self.y0), self.p
        px = self.sprites[level, tint].transpose(0, 2, 1, 3, 4).reshape(self.rows * p, self.cols * p, 3)
        a[y:y + px.shape[0], x:x + px.shape[1], :3] = px
        return Image.fromarray(a, "RGBA")

    def retint(self, new, old):
        return np.abs(new - old) > .7

    def loop(self, frames):
        """Quantise with a dead band against flicker; a second lap makes the seam match its neighbours."""
        tones = [self.tone(self.light(i / frames)) for i in range(frames)]
        level, tint = (np.round(x) for x in tones[0])
        out = [None] * frames
        for i in range(2 * frames):
            a, b = tones[i % frames]
            level = np.where(np.abs(a - level) > .62, np.round(a), level)
            tint = np.where(self.retint(b, tint), np.round(b), tint)
            out[i % frames] = level, tint
        return [self.image(*q) for q in out]


def run(make_panel, name, frames, fps=25, quality=40, method=3):
    """Command line shared by the scenes: write the loop and its still, or a sheet of loop positions."""
    ap = argparse.ArgumentParser(description=f"Render assets/{name}.webp and its still.")
    ap.add_argument("--out", type=Path, default=Path("."))
    ap.add_argument("--stills", type=float, nargs="+", help="write a sheet of loop positions (0 to 1) instead")
    a = ap.parse_args()
    panel = make_panel()
    if a.stills:
        sheet = Image.new("RGB", (W, (H + 10) * len(a.stills)), "white")
        for i, u in enumerate(a.stills):
            im = panel.image(*(np.round(x) for x in panel.tone(panel.light(u))))
            sheet.paste(im, (0, i * (H + 10)), im)
        return sheet.save(a.out / f"{name}-sheet.png")
    ims = panel.loop(frames)
    ims[0].quantize(256, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE).save(a.out / f"{name}-still.png", optimize=True)
    ims[0].save(a.out / f"{name}.webp", save_all=True, append_images=ims[1:], duration=1000 // fps,
                loop=0, lossless=True, quality=quality, method=method)
