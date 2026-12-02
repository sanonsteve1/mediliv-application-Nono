from PIL import Image
import os

src = r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\image-2b717947-7731-4401-a0e6-2191c08c1caa.jpg'
im = Image.open(src)
w, h = im.size
# Approximate hero photo region on the right of the first viewport
box = (int(w * 0.48), int(h * 0.045), int(w * 0.98), int(h * 0.265))
crop = im.crop(box)
out = r'h:\Mediliv\frontend\public\images\landing\hero-from-mockup.jpg'
crop.save(out, quality=95)
print('saved', out, crop.size)
