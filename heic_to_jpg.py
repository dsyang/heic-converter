#!/usr/bin/env python3
# /// script
# requires-python = ">=3.8"
# dependencies = [
#     "pillow>=10.0.0",
#     "pillow-heif>=0.13.0",
# ]
# ///
"""
HEIC to JPG Converter
A simple, memory-efficient utility to convert HEIC images to JPG format.
"""

import sys
import os
from pathlib import Path
import argparse


def show_message(title, message, error=False):
    """Show a message box on Windows."""
    try:
        import ctypes
        # MB_OK = 0x0, MB_ICONERROR = 0x10, MB_ICONINFORMATION = 0x40
        icon = 0x10 if error else 0x40
        ctypes.windll.user32.MessageBoxW(0, message, title, icon)
    except Exception:
        # Fallback if not on Windows or ctypes fails
        print(f"{title}: {message}")


def convert_heic_to_jpg(heic_path, quality=90, delete_original=False):
    """
    Convert a HEIC file to JPG format.

    Args:
        heic_path: Path to the HEIC file
        quality: JPG quality (1-100), default 90
        delete_original: Whether to delete the original HEIC file after conversion

    Returns:
        Path to the converted JPG file
    """
    try:
        # Import here to provide better error messages
        try:
            from PIL import Image
            from pillow_heif import register_heif_opener
        except ImportError as e:
            show_message(
                "Missing Dependencies",
                f"Required libraries not installed.\n\nError: {e}\n\n"
                "Please run: pip install pillow pillow-heif",
                error=True
            )
            sys.exit(1)

        # Register HEIF opener with Pillow
        register_heif_opener()

        # Validate input file
        heic_file = Path(heic_path)
        if not heic_file.exists():
            show_message("File Not Found", f"Could not find file:\n{heic_path}", error=True)
            sys.exit(1)

        if not heic_file.is_file():
            show_message("Invalid File", f"Not a valid file:\n{heic_path}", error=True)
            sys.exit(1)

        # Create output path
        jpg_path = heic_file.with_suffix('.jpg')

        # Check if output already exists
        if jpg_path.exists():
            # Add counter to filename
            counter = 1
            while True:
                jpg_path = heic_file.with_name(f"{heic_file.stem}_{counter}.jpg")
                if not jpg_path.exists():
                    break
                counter += 1

        # Open and convert the image
        # pillow-heif handles the HEIC decoding efficiently
        with Image.open(heic_file) as img:
            # Convert to RGB if necessary (HEIC can have alpha channel)
            if img.mode not in ('RGB', 'L'):
                img = img.convert('RGB')

            # Save as JPG with specified quality
            # optimize=True enables better compression
            img.save(
                jpg_path,
                'JPEG',
                quality=quality,
                optimize=True,
                progressive=True  # Progressive JPG for better web compatibility
            )

        # Delete original if requested
        if delete_original:
            heic_file.unlink()
            message = f"Converted successfully!\n\n{heic_file.name}\n→\n{jpg_path.name}\n\nOriginal file deleted."
        else:
            message = f"Converted successfully!\n\n{heic_file.name}\n→\n{jpg_path.name}"

        show_message("Conversion Complete", message)
        return jpg_path

    except Exception as e:
        show_message(
            "Conversion Failed",
            f"Failed to convert {Path(heic_path).name}\n\nError: {str(e)}",
            error=True
        )
        sys.exit(1)


def main():
    """Main entry point for the converter."""
    parser = argparse.ArgumentParser(
        description='Convert HEIC images to JPG format',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog='''
Examples:
  heic_to_jpg.py photo.heic
  heic_to_jpg.py photo.heic --quality 95
  heic_to_jpg.py photo.heic --delete-original
        '''
    )

    parser.add_argument(
        'heic_file',
        help='Path to the HEIC file to convert'
    )

    parser.add_argument(
        '-q', '--quality',
        type=int,
        default=90,
        choices=range(1, 101),
        metavar='1-100',
        help='JPG quality (1-100, default: 90)'
    )

    parser.add_argument(
        '-d', '--delete-original',
        action='store_true',
        help='Delete the original HEIC file after conversion'
    )

    args = parser.parse_args()

    convert_heic_to_jpg(
        args.heic_file,
        quality=args.quality,
        delete_original=args.delete_original
    )


if __name__ == '__main__':
    main()
