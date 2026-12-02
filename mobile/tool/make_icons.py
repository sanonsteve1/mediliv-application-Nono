from pathlib import Path
from PIL import Image

src = Image.open(r"h:\Mediliv\frontend\src\assets\images\logo.png").convert("RGBA")
cropped = src.crop(src.getbbox())
side = max(cropped.size)
master = Image.new("RGBA", (side, side), (247, 249, 248, 255))
master.paste(
    cropped,
    ((side - cropped.size[0]) // 2, (side - cropped.size[1]) // 2),
    cropped,
)

def save_png(path: Path, size: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    master.resize((size, size), Image.Resampling.LANCZOS).save(path, "PNG")

android = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
res = Path(r"h:\Mediliv\mobile\android\app\src\main\res")
for folder, size in android.items():
    save_png(res / folder / "ic_launcher.png", size)

ios = Path(r"h:\Mediliv\mobile\ios\Runner\Assets.xcassets\AppIcon.appiconset")
for icon in ios.glob("Icon-App-*.png"):
    name = icon.stem.replace("Icon-App-", "")
    base, scale = name.split("@")
    width = float(base.split("x")[0])
    factor = int(scale.replace("x", ""))
    save_png(icon, round(width * factor))

ico_sizes = [16, 24, 32, 48, 64, 128, 256]
icons = [master.resize((s, s), Image.Resampling.LANCZOS) for s in ico_sizes]
ico_path = Path(r"h:\Mediliv\mobile\windows\runner\resources\app_icon.ico")
icons[0].save(ico_path, format="ICO", sizes=[(s, s) for s in ico_sizes], append_images=icons[1:])
print("icons ok", master.size)
