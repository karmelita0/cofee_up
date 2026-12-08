from pathlib import Path
from PIL import Image
import shutil
import io

root = Path(__file__).resolve().parent
backup = root.parent.parent / "nori_images_backup"

total_before = 0
total_after = 0
count = 0

for file in root.rglob("*"):
    if file.suffix.lower() not in (".jpg", ".jpeg"):
        continue

    before = file.stat().st_size
    total_before += before

    with Image.open(file) as img:
        img = img.convert("RGB")
        img.thumbnail((1200, 1200))

        buffer = io.BytesIO()
        img.save(buffer, format="JPEG",
                 quality=80, optimize=True)

    data = buffer.getvalue()

    if len(data) < before:
        target = backup / file.relative_to(root)
        target.parent.mkdir(parents=True, exist_ok=True)

        if not target.exists():
            shutil.copy2(file, target)

        file.write_bytes(data)
        count += 1

        print(f"{file.name}: {before / 1024:.2f} KB"
              f" -> {len(data) / 1024:.2f} KB")

    total_after += file.stat().st_size

print("\nRESULTS")
print(f"Optimized images: {count}")
print(f"Before: {total_before / 1024:.2f} KB")
print(f"After: {total_after / 1024:.2f} KB")
print(f"Saved: {(total_before - total_after) / 1024:.2f} KB")