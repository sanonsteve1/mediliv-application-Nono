from PIL import Image
im = Image.open(r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\landing-flag.png')
im.crop((140, 85, 540, 125)).resize((1600, 160)).save(r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\flag-crop.png')
print('ok')
