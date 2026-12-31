import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
MASTER = ROOT / "assets" / "branding" / "app_icon_1024.png"

ANDROID_LEGACY_SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}

ANDROID_DENSITIES = {
    "mdpi": 1.0,
    "hdpi": 1.5,
    "xhdpi": 2.0,
    "xxhdpi": 3.0,
    "xxxhdpi": 4.0,
}

WINDOWS_ICO_SIZES = [(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]


def resized(image: Image.Image, size: int) -> Image.Image:
    return image.resize((size, size), Image.Resampling.LANCZOS)


def main() -> None:
    master = Image.open(MASTER).convert("RGB")

    android_res = ROOT / "android" / "app" / "src" / "main" / "res"
    for density, size in ANDROID_LEGACY_SIZES.items():
        target = android_res / f"mipmap-{density}" / "ic_launcher.png"
        resized(master, size).save(target, format="PNG", optimize=True)

    # 自适应图标沿用统一暖陶橙底色，前景图形收进 66dp 安全区，避免圆形/圆角裁切切到屋檐和金币。
    for density, scale in ANDROID_DENSITIES.items():
        layer_size = round(108 * scale)
        content_size = round(66 * scale)
        foreground = Image.new("RGBA", (layer_size, layer_size), (0, 0, 0, 0))
        artwork = resized(master, content_size).convert("RGBA")
        offset = (layer_size - content_size) // 2
        foreground.paste(artwork, (offset, offset))
        target = android_res / f"mipmap-{density}" / "ic_launcher_foreground.png"
        foreground.save(target, format="PNG", optimize=True)

    app_icon_dir = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    contents = json.loads((app_icon_dir / "Contents.json").read_text(encoding="utf-8"))
    for entry in contents["images"]:
        base_size = float(entry["size"].split("x")[0])
        scale = int(entry["scale"].rstrip("x"))
        pixel_size = round(base_size * scale)
        target = app_icon_dir / entry["filename"]
        resized(master, pixel_size).save(target, format="PNG", optimize=True)

    ico_path = ROOT / "windows" / "runner" / "resources" / "app_icon.ico"
    resized(master, 256).save(ico_path, format="ICO", sizes=WINDOWS_ICO_SIZES)


if __name__ == "__main__":
    main()
