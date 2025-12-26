# Test Images

This directory contains HEIC test images used by `test.bat` to verify the converter works correctly.

## Adding Test Images

Place any `.heic` files in this directory and run `test.bat` - it will automatically:
1. Convert each HEIC file to JPG
2. Verify dimensions match between source and output
3. Report pass/fail for each image
4. Clean up JPG outputs (unless you use `--keep` flag)

## Current Test Images

- `IMG_8273.heic` - Sample iPhone photo

## Usage

```batch
# Run tests
test.bat

# Run tests and keep the JPG outputs
test.bat --keep
```
