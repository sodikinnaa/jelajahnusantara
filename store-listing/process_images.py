from PIL import Image
import shutil
import os

# Create feature graphic
img_path = '/home/dev/.gemini/antigravity-cli/brain/858130b5-666a-45c1-b3ed-0ced5dfaa908/feature_graphic_1790994751368.jpg'
if os.path.exists(img_path):
    img = Image.open(img_path)
    
    # Target size
    target_width = 1024
    target_height = 500
    
    # Calculate aspect ratios
    img_ratio = img.width / img.height
    target_ratio = target_width / target_height
    
    # Resize and crop (fill)
    if img_ratio > target_ratio:
        new_height = target_height
        new_width = int(new_height * img_ratio)
    else:
        new_width = target_width
        new_height = int(new_width / img_ratio)
        
    img = img.resize((new_width, new_height), Image.Resampling.LANCZOS)
    
    # Crop to center
    left = (img.width - target_width) / 2
    top = (img.height - target_height) / 2
    right = (img.width + target_width) / 2
    bottom = (img.height + target_height) / 2
    
    img = img.crop((left, top, right, bottom))
    img.save('/home/dev/workspace/sodikin/game/store-listing/feature_graphic.jpg', quality=95)
    print("Processed feature_graphic.jpg")
else:
    print("Feature graphic source not found")

# Copy icon
icon_src = '/home/dev/workspace/sodikin/game/assets/brands/history/app_identity/android/play_store_512.png'
icon_dest = '/home/dev/workspace/sodikin/game/store-listing/icon_512.png'
if os.path.exists(icon_src):
    shutil.copy2(icon_src, icon_dest)
    print("Copied icon_512.png")
else:
    print("Icon source not found")

