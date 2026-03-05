"""
Create a default icon.ico for the app. Run once, then replace icon.ico with your own if you want.
Your own .ico: 256x256 or multi-size (16, 32, 48, 256) recommended. Place as icon.ico in project root.
"""
import os

try:
    from PIL import Image
except ImportError:
    print("Install Pillow: pip install Pillow")
    exit(1)

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(SCRIPT_DIR, "icon.ico")

# Simple two-tile look (PC1 | PC2)
size = 256
img = Image.new("RGB", (size, size), color=(248, 249, 250))
pix = img.load()
# Left half: blue-gray
for x in range(size // 2):
    for y in range(size):
        pix[x, y] = (70, 130, 180)
# Right half: darker gray
for x in range(size // 2, size):
    for y in range(size):
        pix[x, y] = (108, 117, 125)
# Thin center line
for x in range(size // 2 - 2, size // 2 + 2):
    for y in range(size):
        pix[x, y] = (248, 249, 250)

img.save(OUT, format="ICO", sizes=[(256, 256), (48, 48), (32, 32), (16, 16)])
print("Created:", OUT)
print("Replace with your own .ico (256x256 or multi-size) if you want a custom icon.")
