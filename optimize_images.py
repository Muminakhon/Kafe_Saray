import os
import sys
import subprocess

def install_pillow():
    try:
        from PIL import Image
    except ImportError:
        print("Installing Pillow...")
        subprocess.check_call([sys.executable, "-m", "pip", "install", "Pillow"])
        from PIL import Image
    return Image

def optimize():
    Image = install_pillow()
    # Path to breakfast folder
    breakfast_dir = r"c:\Users\user\Desktop\KAFE\frontend\public\menu\Breakfast"
    
    if not os.path.exists(breakfast_dir):
        print(f"Directory not found: {breakfast_dir}")
        return

    files = [f for f in os.listdir(breakfast_dir) if f.lower().endswith('.png')]
    print(f"Found {len(files)} PNG images to optimize.")

    for filename in files:
        file_path = os.path.join(breakfast_dir, filename)
        new_filename = filename.rsplit('.', 1)[0] + '.webp'
        new_path = os.path.join(breakfast_dir, new_filename)
        
        try:
            with Image.open(file_path) as img:
                # Resize if way too big (e.g. > 2000px)
                if max(img.size) > 1600:
                    img.thumbnail((1600, 1600), Image.Resampling.LANCZOS)
                
                img.save(new_path, "webp", quality=80)
                print(f"Optimized: {filename} -> {new_filename} ({os.path.getsize(new_path)//1024} KB)")
        except Exception as e:
            print(f"Error optimizing {filename}: {e}")

if __name__ == "__main__":
    optimize()
