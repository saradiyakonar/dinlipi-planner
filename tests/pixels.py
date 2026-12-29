"""Reads the app's pictures, to measure whether words stand out from what's behind them."""
import os, struct, subprocess, tempfile
def picture(a):
    """The window now, as rows of pixels: width, height, how many pixels to a point, and a way to read one row."""
    f = tempfile.mktemp(suffix='.png'); a('shot', path=f); b = f[:-3] + 'bmp'; subprocess.run(['/usr/bin/sips', '-s', 'format', 'bmp', f, '--out', b], capture_output=True); d = open(b, 'rb').read(); os.remove(f); os.remove(b)
    at, = struct.unpack_from('<I', d, 10); w, h = struct.unpack_from('<ii', d, 18); n = struct.unpack_from('<H', d, 28)[0] // 8; row = (w * n + 3) // 4 * 4; up = h > 0; h = abs(h)
    def crop(x, y, cw, ch, k, step=1):
        """The pixels of one part of the window, given in points, as (red, green, blue)."""
        x0, x1, y0, y1 = max(0, int(x * k)), min(w, int((x + cw) * k)), max(0, int(y * k)), min(h, int((y + ch) * k)); out = []
        for j in range(y0, y1, step):
            r = at + (h - 1 - j if up else j) * row; s = d[r + x0 * n:r + x1 * n]; out.append(list(zip(s[2::n * step], s[1::n * step], s[0::n * step])))
        return out
    return w, h, crop
F = [(v / 255 / 12.92 if v / 255 <= .03928 else ((v / 255 + .055) / 1.055) ** 2.4) for v in range(256)]
def light(p): return .2126 * F[p[0]] + .7152 * F[p[1]] + .0722 * F[p[2]]
def contrast(a, b): a, b = max(a, b), min(a, b); return (a + .05) / (b + .05)
