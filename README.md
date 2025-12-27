# HEIC to JPG Converter

A lightweight, memory-efficient Windows utility to convert HEIC photos to JPG format with a single right-click in File Explorer.

## Features

- **One-click conversion**: Right-click any .heic file in Windows Explorer and select "Convert to JPG"
- **Memory efficient**: Uses streaming conversion to handle large images
- **Sensible defaults**: 90% quality JPG with progressive encoding
- **No overwriting**: Automatically names files if output already exists
- **User-friendly**: Shows success/error messages in popup dialogs
- **No dependencies after install**: Works offline once installed

## Requirements

- Windows 10 or later
- Python 3.8 or later (automatically managed by uv)
- Administrator privileges (for installation only)

## Installation

1. **Download this project**:
   - Clone or download the repository
   - Extract to a permanent location (don't delete after installation)

2. **Run the installer**:
   - Right-click `install.bat`
   - Select "Run as administrator"
   - Follow the prompts

The installer will:
- Automatically install [uv](https://docs.astral.sh/uv/) (a fast Python package manager) if not present
- Add "Convert to JPG" to the Windows Explorer context menu for .heic files

> **Note**: This project uses uv with inline dependencies. Dependencies are automatically installed when you first run the script - no manual installation needed!

## Usage

### Quick Conversion (Recommended)

1. Right-click any `.heic` file in Windows Explorer
2. Select "Convert to JPG"
3. A popup will confirm when conversion is complete

The JPG file will be created in the same directory as the original HEIC file.

### Command Line Usage

You can also run the converter from the command line for more control:

```bash
# Basic conversion
uv run python heic_to_jpg.py photo.heic

# Custom quality (1-100, default is 90)
uv run python heic_to_jpg.py photo.heic --quality 95

# Delete original after conversion
uv run python heic_to_jpg.py photo.heic --delete-original

# Combine options
uv run python heic_to_jpg.py photo.heic --quality 85 --delete-original
```

## Configuration

### Default Settings

The converter uses these sensible defaults:
- **Quality**: 90% (excellent quality, reasonable file size)
- **Optimization**: Enabled (better compression)
- **Progressive**: Enabled (better web compatibility)
- **Color mode**: RGB (standard JPG format)

### Changing Defaults

To change default quality, edit `heic_to_jpg.py` and modify:
```python
parser.add_argument(
    '-q', '--quality',
    type=int,
    default=90,  # Change this value (1-100)
    ...
)
```

## Memory Efficiency

This converter is designed to be memory-efficient:

- **Streaming decoding**: pillow-heif decodes HEIC efficiently
- **Minimal memory overhead**: Only one image in memory at a time
- **Optimized compression**: Uses Pillow's optimize flag for better compression
- **No temporary files**: Direct conversion in memory

Typical memory usage: 50-200 MB depending on image size (significantly better than loading the full uncompressed image).

## Troubleshooting

### "uv is not installed" or installation fails
- The installer will attempt to install uv automatically
- If automatic installation fails, manually install uv from [https://docs.astral.sh/uv/](https://docs.astral.sh/uv/)
- Or run: `powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"`

### "Missing Dependencies" error
- Dependencies are automatically installed by uv when you run the script
- Try running the script again - uv will download dependencies on first run

### Context menu not appearing
- Make sure you ran `install.bat` as administrator
- Try logging out and back in to Windows
- Check that the file extension is `.heic` (not `.HEIC` or with extra spaces)

### Conversion fails
- Ensure the HEIC file is not corrupted
- Try opening it in Windows Photos first
- Check that you have write permissions to the directory

### "Access Denied" during installation
- Make sure to right-click `install.bat` and select "Run as administrator"
- Disable antivirus temporarily if it's blocking registry changes

## Development

### Setting Up Development Environment

1. **Install uv** (if not already installed):
   ```powershell
   powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
   ```

2. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd heic-converter
   ```

3. **Add test images**:
   - Place sample `.heic` files in the `test_images/` directory
   - At least one test image is recommended for development

### Project Structure

```
heic-converter/
├── heic_to_jpg.py          # Main conversion script with inline dependencies
├── install.bat             # Windows installer (adds context menu)
├── uninstall.bat           # Windows uninstaller
├── test_images/            # Directory for test HEIC files
└── test_tools/
    ├── test.sh             # Bash test suite (for WSL/Git Bash)
    └── verify_image.py     # Image metadata verification utility
```

### Running the Converter During Development

```bash
# Basic conversion
uv run heic_to_jpg.py test_images/sample.heic

# With custom quality
uv run heic_to_jpg.py test_images/sample.heic --quality 95

# With delete-original flag
uv run heic_to_jpg.py test_images/sample.heic --delete-original
```

### Testing

The project includes a comprehensive test suite that:
- Tests all HEIC files in the `test_images/` directory
- Verifies conversion succeeds for each file
- Compares dimensions between source HEIC and output JPG
- Reports detailed pass/fail results

#### Running Tests

**Using Bash** (recommended for WSL/Git Bash):
```bash
# Run tests (cleans up JPG outputs)
bash test_tools/test.sh

# Run tests and keep the JPG outputs
bash test_tools/test.sh --keep
```

**Using Windows Batch** (deprecated but still works):
```batch
test.bat
test.bat --keep
```

The test suite uses a Python script (`test_tools/verify_image.py`) with inline dependencies to read image metadata from both HEIC and JPG files, verifying dimensions match after conversion.

**Requirements for testing:**
- uv (automatically installed by `install.bat`)
- HEIC test images in `test_images/` directory

#### Adding More Test Images

Simply drop additional `.heic` files into the `test_images/` directory - the test suite will automatically process all of them.

### Making Changes

1. **Modify the conversion script** (`heic_to_jpg.py`):
   - Dependencies are declared inline using `uv` script syntax
   - Test changes with `uv run heic_to_jpg.py`

2. **Test your changes**:
   ```bash
   bash test_tools/test.sh
   ```

3. **Update the registry** (if testing context menu integration):
   - Run `install.bat` as administrator to update the context menu
   - No need to uninstall first - installer will overwrite existing entries

## Uninstallation

1. Right-click `uninstall.bat`
2. Select "Run as administrator"
3. Follow the prompts

This will remove the context menu entry. Dependencies are managed by uv's cache and will be automatically reused across runs.

## Technical Details

### Why uv?

This project uses [uv](https://docs.astral.sh/uv/), a fast Python package manager and resolver written in Rust by Astral. Benefits include:

- **Fast**: 10-100x faster than pip for package installation
- **Reliable**: Reproducible installs with automatic dependency resolution
- **Isolated**: Creates project-specific virtual environments automatically
- **Zero-config**: Automatically manages Python versions and dependencies
- **Drop-in replacement**: Compatible with existing Python projects

### Why HEIC?

HEIC (High Efficiency Image Container) is the default photo format for iOS devices since iOS 11. It offers better compression than JPG while maintaining quality, but has limited support on Windows.

### Conversion Quality

The default 90% quality setting provides an excellent balance:
- Visually indistinguishable from the original for most photos
- Typically 30-50% smaller file size than 100% quality
- Suitable for sharing, printing, and archiving

### Registry Keys

The installer adds these registry keys:

```
HKEY_CLASSES_ROOT\.heic\shell\ConvertToJPG
HKEY_CLASSES_ROOT\.heic\shell\ConvertToJPG\command
```

## License

This project is provided as-is for personal and commercial use.

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## Acknowledgments

- Built with [Pillow](https://python-pillow.org/) for image processing
- Uses [pillow-heif](https://github.com/bigcat88/pillow_heif) for HEIC support
