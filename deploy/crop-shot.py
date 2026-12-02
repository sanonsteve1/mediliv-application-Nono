from PIL import Image
import os
import sys

src = sys.argv[1] if len(sys.argv) > 1 else r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\landing-shot2.png'
out = r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\shot-crops'
os.makedirs(out, exist_ok=True)

im = Image.open(src)
w, h = im.size
print('size', w, h)

regions = {
    'hero': (0, 0, w, 800),
    'services': (0, 740, w, 1300),
    'how': (0, 1280, w, 1620),
    'app-trust': (0, 1580, w, 2120),
}
for name, box in regions.items():
    crop = im.crop(box)
    crop.save(os.path.join(out, f'{name}.png'))
    print(name, crop.size)
