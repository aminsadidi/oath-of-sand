"""The signs of the abilities in one small sheet, 8 in a row, in the order of tools/factory/ready/gift/list.txt.
python3 tools/factory/gift_icons.py <dir with masks from crest_masks>   (white on clear, slightly raised)"""
import sys, os
from PIL import Image, ImageFilter, ImageChops
here = os.path.dirname(os.path.abspath(__file__)); N = 88
names = [l.split()[0] for l in open(here + '/ready/gift/list.txt') if l.strip()]
sheet = Image.new('RGBA', (8 * N, -(-len(names) // 8) * N))
for i, n in enumerate(names):
    a = Image.open(os.path.join(sys.argv[1], n + '.png')).getchannel('A').resize((N - 8, N - 8), Image.LANCZOS)
    m = Image.new('L', (N, N)); m.paste(a, (4, 4))
    soft = m.filter(ImageFilter.GaussianBlur(1.6))
    up = ImageChops.subtract(soft, ImageChops.offset(soft, 2, 2), 1, 128); g = up.point(lambda v: max(110, min(255, int(205 + (v - 128) * 1.1))))
    sheet.paste(Image.merge('RGBA', (g, g, g, m)), (i % 8 * N, i // 8 * N))
sheet.save(here + '/../../assets/ui/gifts.webp', quality=60, method=6)
print(len(names), sheet.size, os.path.getsize(here + '/../../assets/ui/gifts.webp'))
