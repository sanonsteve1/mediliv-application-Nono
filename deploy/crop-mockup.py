from PIL import Image
import os

im = Image.open(r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\image-2b717947-7731-4401-a0e6-2191c08c1caa.jpg')
w, h = im.size
out = r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\mockup-crops'
os.makedirs(out, exist_ok=True)
slices = {
    'top': (0, 0, w, int(h * 0.28)),
    'mid1': (0, int(h * 0.22), w, int(h * 0.48)),
    'mid2': (0, int(h * 0.45), w, int(h * 0.72)),
    'bottom': (0, int(h * 0.68), w, h),
    'hero-right': (int(w * 0.48), int(h * 0.05), w, int(h * 0.28)),
}
for name, box in slices.items():
    im.crop(box).save(os.path.join(out, f'{name}.jpg'), quality=92)
print('ok', w, h)
