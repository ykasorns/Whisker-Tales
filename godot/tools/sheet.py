import glob, sys
from PIL import Image
fs = sorted(glob.glob(sys.argv[1] + "/*.jpg")); cols, w = int(sys.argv[3]), int(sys.argv[4])
im = None
for i, f in enumerate(fs):
    a = Image.open(f); h = round(a.height * w / a.width); a = a.resize((w, h))
    if im is None: im = Image.new("RGB", (cols * (w + 4), -(-len(fs) // cols) * (h + 4)))
    im.paste(a, (i % cols * (w + 4), i // cols * (h + 4)))
im.save(sys.argv[2])
