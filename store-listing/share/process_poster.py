from PIL import Image
import os
import shutil

src_path = '/home/dev/.gemini/antigravity-cli/brain/858130b5-666a-45c1-b3ed-0ced5dfaa908/launch_poster_1790996177726.jpg'
dest_path = '/home/dev/workspace/sodikin/game/store-listing/share/launch-poster.jpg'

if os.path.exists(src_path):
    with Image.open(src_path) as img:
        img = img.convert('RGB')
        # resize exactly to 1080x1080
        img = img.resize((1080, 1080), Image.Resampling.LANCZOS)
        img.save(dest_path, quality=95)
    
    size = os.path.getsize(dest_path)
    print(f"Saved {dest_path} (Size: {size / 1024 / 1024:.2f} MB)")
else:
    print("Source image not found.")
