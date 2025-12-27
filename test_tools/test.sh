#!/bin/bash
# HEIC to JPG Converter - Test Script
# Tests the conversion with HEIC files and verifies dimensions

echo "========================================"
echo "HEIC to JPG Converter - Test Suite"
echo "========================================"
echo ""

# Check if test_images directory exists
if [ ! -d "test_images" ]; then
    echo "ERROR: test_images directory not found"
    echo "Please create test_images directory and add HEIC files"
    exit 1
fi

# Count test files
TEST_COUNT=0
PASS_COUNT=0
FAIL_COUNT=0

# Count HEIC files
shopt -s nullglob
heic_files=(test_images/*.heic)
TEST_COUNT=${#heic_files[@]}

if [ $TEST_COUNT -eq 0 ]; then
    echo "ERROR: No HEIC files found in test_images directory"
    exit 1
fi

echo "Found $TEST_COUNT HEIC file(s) to test"
echo ""

# Process each HEIC file
for heic_file in "${heic_files[@]}"; do
    filename=$(basename "$heic_file")
    name="${filename%.*}"

    echo "----------------------------------------"
    echo "Testing: $filename"
    echo "----------------------------------------"

    # Clean up any existing output
    if [ -f "test_images/$name.jpg" ]; then
        rm "test_images/$name.jpg"
    fi

    # Get original HEIC dimensions
    heic_info=$(uv run test_tools/verify_image.py "$heic_file" 2>&1)

    if [ $? -ne 0 ]; then
        echo "  [FAIL] Could not read HEIC metadata"
        ((FAIL_COUNT++))
        echo ""
        continue
    fi

    IFS=',' read -r HEIC_WIDTH HEIC_HEIGHT HEIC_FORMAT <<< "$heic_info"

    echo "  Original: ${HEIC_WIDTH}x${HEIC_HEIGHT} ${HEIC_FORMAT}"
    heic_size=$(stat -c%s "$heic_file" 2>/dev/null || stat -f%z "$heic_file" 2>/dev/null)
    echo "  Size: $heic_size bytes"

    # Run the conversion
    echo "  Converting..."
    uv run heic_to_jpg.py "$heic_file" > /dev/null 2>&1

    if [ $? -ne 0 ]; then
        echo "  [FAIL] Conversion failed"
        ((FAIL_COUNT++))
        echo ""
        continue
    fi

    # Check if output was created
    if [ ! -f "test_images/$name.jpg" ]; then
        echo "  [FAIL] Output file not created"
        ((FAIL_COUNT++))
        echo ""
        continue
    fi

    # Get JPG dimensions
    jpg_info=$(uv run test_tools/verify_image.py "test_images/$name.jpg" 2>&1)

    if [ $? -ne 0 ]; then
        echo "  [FAIL] Could not read JPG metadata"
        ((FAIL_COUNT++))
        echo ""
        continue
    fi

    IFS=',' read -r JPG_WIDTH JPG_HEIGHT JPG_FORMAT <<< "$jpg_info"

    echo "  Output: ${JPG_WIDTH}x${JPG_HEIGHT} ${JPG_FORMAT}"
    jpg_size=$(stat -c%s "test_images/$name.jpg" 2>/dev/null || stat -f%z "test_images/$name.jpg" 2>/dev/null)
    echo "  Size: $jpg_size bytes"

    # Compare dimensions
    if [ "$HEIC_WIDTH" = "$JPG_WIDTH" ] && [ "$HEIC_HEIGHT" = "$JPG_HEIGHT" ]; then
        echo "  [PASS] Dimensions match"
        ((PASS_COUNT++))
    else
        echo "  [FAIL] Dimension mismatch: ${HEIC_WIDTH}x${HEIC_HEIGHT} to ${JPG_WIDTH}x${JPG_HEIGHT}"
        ((FAIL_COUNT++))
    fi

    # Clean up unless --keep flag is set
    if [ "$1" != "--keep" ]; then
        rm "test_images/$name.jpg"
    fi

    echo ""
done

echo "========================================"
echo "Test Results"
echo "========================================"
echo "Total: $TEST_COUNT"
echo "Passed: $PASS_COUNT"
echo "Failed: $FAIL_COUNT"
echo "========================================"

if [ $FAIL_COUNT -gt 0 ]; then
    echo ""
    echo "Some tests failed!"
    exit 1
fi

echo ""
echo "All tests passed!"
echo ""
echo "Run './test.sh --keep' to keep output files"
