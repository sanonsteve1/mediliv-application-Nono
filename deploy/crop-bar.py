from PIL import Image
im = Image.open(r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\landing-icons.png')
im.crop((140, 515, 1300, 610)).resize((1740, 142)).save(r'C:\Users\steve\.cursor\projects\h-Mediliv\assets\bar-crop.png')
print('ok')
