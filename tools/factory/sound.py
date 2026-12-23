"""Builds the music and the arena sounds from CC0 recordings (docs/THIRD_PARTY.md lists them).
python tools/factory/sound.py <folder with the unpacked downloads> assets/audio"""
import glob, os, subprocess, sys
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve, resample
SRC, OUT = sys.argv[1:3]; R = 44100; rng = np.random.default_rng(5)

def load(p, r=R):
    a = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', os.path.join(SRC, p), '-ac', '2', '-ar', str(r), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, np.float32)
    return a.reshape(-1, 2).copy()

def save(name, x, peak=.89, q=1, rms=None):
    if rms: x = np.tanh(x * rms / max(1e-6, np.sqrt((x ** 2).mean())) * 1.05)
    x = x / max(1e-6, np.abs(x).max()) * min(peak, np.abs(x).max() if rms else peak)
    p = os.path.join(OUT, name + '.ogg'); os.makedirs(os.path.dirname(p), exist_ok=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', str(x.shape[1]), '-i', '-', '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', str(q), p], input=x.astype(np.float32).tobytes(), check=True)
    print(name, '%.1fs' % (len(x) / R), os.path.getsize(p) // 1024, 'KB')

def loop(x, fade):                    # the tail is blended into the start, so the end meets the beginning
    n = int(fade * R); t = np.linspace(0, 1, n)[:, None]; y = x[:-n].copy(); y[:n] = y[:n] * np.sqrt(t) + x[-n:] * np.sqrt(1 - t); return y

def trim(x, gate=.02):
    m = np.abs(x).max(1); k = np.nonzero(m > gate * m.max())[0]; return x[max(0, k[0] - 60):k[-1] + 1]

def speed(x, k): return resample(x, int(len(x) / k))
def filt(x, kind, f): return sosfilt(butter(2, f, kind, fs=R, output='sos'), x, axis=0)
def env(x, a, d):
    n = len(x); e = np.minimum(1, np.arange(n) / (a * R)) * np.minimum(1, (n - np.arange(n)) / (d * R)); return x * e[:, None]
def hall(x, sec, wet):
    n = int(sec * R); ir = rng.normal(size=(n, 2)) * np.exp(-np.arange(n) / (n / 6))[:, None]; ir = filt(ir, 'low', 3800); ir /= np.sqrt((ir ** 2).sum(0))
    return np.vstack([x, np.zeros((n, 2))]) * (1 - wet) + np.stack([fftconvolve(np.append(x[:, c], np.zeros(n)), ir[:, c])[:len(x) + n] for c in (0, 1)], 1) * wet

want = sys.argv[3:]
def on(k): return not want or k in want
if on('music'):
    save('music/home', loop(load('Exploration_0.mp3')[:104 * R], 4), rms=.10, q=0)
    save('music/battle', loop(trim(load('battle_8.mp3'), .05)[:76 * R], 2.5), rms=.12, q=0)
    save('music/grand', load('determined_pursuit_loop.wav'), rms=.12, q=0)
    save('music/beasts', load('march_of_manganda.wav'), rms=.12, q=0)
if on('crowd'):
    base = load('crowd_shouting_0.ogg'); clap = load('applause-clapping-church-crowd-immersive.wav')
    def many(src, sec, n, lo, hi):    # a few voices become a full arena
        L = int(sec * R); y = np.zeros((L, 2))
        for i in range(n):
            v = speed(src, rng.uniform(lo, hi)); v = np.tile(v, (L // len(v) + 2, 1)); s = rng.integers(0, len(v) - L); pan = rng.uniform(.25, .75); g = rng.uniform(.4, 1)
            y += np.roll(v[s:s + L], rng.integers(0, L), 0) * np.array([1 - pan, pan]) * g
        return y / np.sqrt(n)
    a = many(base, 13, 16, .80, 1.15); a = hall(a, 1.4, .55)[:13 * R]; save('sfx/crowd', loop(filt(a, 'low', 2600), 1.5), rms=.09, q=0)
    c = many(base, 3.4, 22, .95, 1.35) + many(clap, 3.4, 5, .9, 1.2) * 1.2; n = len(c); t = np.arange(n) / n; c = c * (np.minimum(1, t / .12) * (1 - t) ** 1.3)[:, None]; save('sfx/cheer', hall(c, 1.2, .5), rms=.14, q=0)
    o = trim(load('oooooooooo.ogg')); b = np.zeros((int(2.6 * R), 2))
    for i in range(34):
        v = env(speed(o, rng.uniform(.46, .78)), .12, .3)[:len(b)]; s = rng.integers(0, max(1, len(b) - len(v))); pan = rng.uniform(.2, .8); b[s:s + len(v)] += v * np.array([1 - pan, pan]) * rng.uniform(.5, 1)
    save('sfx/boo', hall(env(b, .15, .8), 1.2, .5), rms=.12, q=0)
if on('hits'):
    d = lambda p: sorted(glob.glob(os.path.join(SRC, p)))
    rel = lambda p: os.path.relpath(p, SRC)
    cl = d('x_sword_clash*/*.ogg'); sw = [p for p in d('x_swishes/swishes/*.wav')]; im = d('x_impact*/*.ogg'); hi = d('x_independent*/hits/*.flac')
    mono = lambda x: x.mean(1, keepdims=True)
    def short(x, s): return env(trim(x)[:int(s * R)], .001, .08)
    for i, p in enumerate((cl[0], cl[3], cl[6], cl[8])): save('sfx/clash_%d' % (i + 1), mono(hall(short(load(rel(p)), .7), .5, .22)))
    for i, p in enumerate((sw[0], sw[4], sw[8])): save('sfx/swish_%d' % (i + 1), mono(short(load(rel(p)), .5)), .6)
    # body blows: the driest and lowest of the recorded punches, with a deep thump under them
    def score(p): x = mono(load(rel(p)))[:, 0]; f = np.abs(np.fft.rfft(x)); q = np.fft.rfftfreq(len(x), 1 / R); return (f * q).sum() / f.sum() + 900 * max(0, len(x) / R - .7)
    hs = sorted(hi, key=score)
    for i, p in enumerate(hs[2:6]):
        x = short(load(rel(p)), .45); n = max(len(x), int(.22 * R)); x = np.vstack([x, np.zeros((n - len(x), 2))]); t = np.arange(n) / R; th = np.sin(2 * np.pi * (52 * t + 2.2 * (1 - np.exp(-t * 28)))) * np.exp(-t * 20)
        save('sfx/hit_%d' % (i + 1), mono(x / np.abs(x).max() + th[:, None] * .8))
    for i, p in enumerate((im[0], im[4], im[7])):
        x = short(load(rel(p)), .4); t = np.arange(len(x)) / R; save('sfx/shield_%d' % (i + 1), mono(x / np.abs(x).max() + (np.sin(2 * np.pi * 190 * t) * np.exp(-t * 32) * .5)[:, None]))
    be = [load(rel(p)) for p in d('x_bear/flac/*.flac')]; save('sfx/bear', mono(env(speed(trim(be[0])[:int(2.6 * R)], .9), .02, .5)))
    x = trim(be[1])[:int(3 * R)]; lo = speed(x, .62)[:int(2.6 * R)]; lo2 = speed(x, .5)[:len(lo)]; lo[:len(lo2)] += lo2 * .8; lo = np.tanh(lo / np.abs(lo).max() * 2.4) ; save('sfx/lion', mono(hall(env(filt(lo, 'low', 2400), .12, .9), 1.0, .3)))
    save('sfx/wolf', mono(env(trim(load('x_dog_0/dog/dog-snarl.flac'))[:int(1.8 * R)], .02, .3)))
    h = load('theircoming3_0.ogg'); save('sfx/horn', mono(hall(env(trim(h)[:int(3.4 * R)], .02, 1.0), 1.2, .3)))
