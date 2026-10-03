import json
import os
from PIL import Image

def get_file_info(filename, provenance, model, is_image=False):
    path = os.path.join('/home/dev/workspace/sodikin/game/store-listing', filename)
    if not os.path.exists(path):
        return None
    
    size = os.path.getsize(path)
    info = {
        "file": filename,
        "provenance": provenance,
        "model": model,
        "size_bytes": size,
        "status": "ready"
    }
    
    if is_image:
        with Image.open(path) as img:
            info["dimensions"] = f"{img.width}x{img.height}"
            
    return info

manifest = []
manifest.append(get_file_info("metadata/listing-id.json", "Generated text based on specs", "Gemini 3.1 Pro"))
manifest.append(get_file_info("metadata/listing-id.txt", "Generated text based on specs", "Gemini 3.1 Pro"))
manifest.append(get_file_info("icon_512.png", "assets/brands/history/app_identity/android/play_store_512.png", "N/A", True))
manifest.append(get_file_info("feature_graphic.jpg", "Generated and cropped to 1024x500", "Imagen", True))

with open('/home/dev/workspace/sodikin/game/store-listing/metadata/manifest.json', 'w') as f:
    json.dump(manifest, f, indent=4)

print("Manifest created.")
