#!/bin/bash

# Exit immediately if a command fails
set -e

echo "Building the CUDA NPP Batch Processor..."
make clean
make

echo "Setting up directories..."
mkdir -p input_images
mkdir -p output_images

echo "Checking for input images..."
count=$(ls -1 input_images/*.ppm 2>/dev/null | wc -l)

if [ "$count" -eq 0 ]; then
    echo "Error: No .ppm images found in the 'input_images' directory."
    echo "Please add some raw .ppm images and run again."
    exit 1
fi

echo "Found $count images. Starting batch processing..."

# Loop through all .ppm files in the input folder
for img in input_images/*.ppm; do
    if [ -f "$img" ]; then
        filename=$(basename "$img")
        echo "Processing: $filename"
        # Execute the compiled C++ program with CLI arguments
        ./npp_processor "$img" "output_images/$filename"
    fi
done

echo "Batch processing complete! Check the 'output_images' folder."