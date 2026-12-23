"""Small repeating patterns for clothes, leather, metal, hair and wood (made here, no source needed). cloth.py <out dir>"""
import sys
import numpy as np
from PIL import Image
OUT = sys.argv[1]; N = 256; R = np.random.default_rng(7)
Y, X = np.mgrid[0:N, 0:N] / N

def noise(fx, fy, power=1.):
    """Smooth repeating noise with about fx by fy bumps."""
    f = np.fft.fft2(R.normal(size=(N, N))); kx = np.fft.fftfreq(N) * N; KX, KY = np.meshgrid(kx, kx)
    f *= np.exp(-((KX / fx) ** 2 + (KY / fy) ** 2) * power); a = np.fft.ifft2(f).real
    return (a - a.mean()) / a.std()

def norm(a, lo=.0, hi=1.): p, q = np.percentile(a, [1, 99]); return np.clip((a - p) / (q - p), 0, 1) * (hi - lo) + lo

def save(name, tint, height, depth):
    """Brightness in one picture, bumps in the other."""
    Image.fromarray((np.clip(tint, 0, 1) * 255).astype('uint8')).convert('RGB').save(f'{OUT}/{name}.webp', quality=82)
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * depth; dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * depth
    n = np.dstack([-dx, dy, np.ones_like(dx)]); n /= np.linalg.norm(n, axis=2)[..., None]
    Image.fromarray(((n * .5 + .5) * 255).astype('uint8')).save(f'{OUT}/{name}_n.webp', quality=88)

folds = norm(noise(9, 1.6)); weave = .5 + .25 * (np.sin(X * 2 * np.pi * 64) + np.sin(Y * 2 * np.pi * 64)); dirt = norm(noise(5, 5))
save('cloth', .52 + .34 * folds + .08 * weave + .12 * dirt, folds + .05 * weave, 7)
g = norm(-np.abs(noise(26, 26))); wear = norm(noise(6, 6))
save('leather', .56 + .12 * g + .30 * wear, .5 * g + .5 * wear, 4)
dents = norm(noise(11, 11)); scr = norm(np.maximum(noise(3, 90), noise(90, 3)))
save('metal', .62 + .16 * dents + .22 * (1 - scr) , dents, 5)
st = norm(noise(60, 2.2)); lock = norm(noise(14, 1.6))
save('strand', .30 + .40 * st + .34 * lock, .55 * lock + .45 * st, 9)
