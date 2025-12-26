#!/usr/bin/env python3
# /// script
# requires-python = ">=3.8"
# dependencies = [
#     "pillow>=10.0.0",
#     "pillow-heif>=0.13.0",
# ]
# ///
"""
Image metadata verification tool
Reads dimensions from HEIC and JPG files
"""

import sys
from pathlib import Path

try:
    from PIL import Image
    from pillow_heif import register_heif_opener
    register_heif_opener()
except ImportError as e:
    print(f"Error: Missing dependencies - {e}", file=sys.stderr)
    sys.exit(1)

if len(sys.argv) < 2:
    print(f"Usage: {sys.argv[0]} <image_file>", file=sys.stderr)
    sys.exit(1)

image_path = Path(sys.argv[1])

try:
    with Image.open(image_path) as img:
        width, height = img.size
        format_name = img.format or image_path.suffix[1:].upper()
        # Output in parseable format: width,height,format
        print(f"{width},{height},{format_name}")
except Exception as e:
    print(f"Error reading image: {e}", file=sys.stderr)
    sys.exit(1)
