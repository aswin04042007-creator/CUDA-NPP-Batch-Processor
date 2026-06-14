# CUDA NPP Batch Image Processor

This project uses the NVIDIA 2D Image And Signal Processing Performance Primitives (NPP) library to perform rapid batch preprocessing of images on the GPU. It specifically converts RGB images to Grayscale using `nppiRGBToGray_8u_C3C1R`.

This project fulfills the requirements for the "CUDA at Scale Independent Project."

## Prerequisites
* Linux environment (e.g., Jetson, WSL, or native Linux)
* CUDA Toolkit installed
* `nvcc` compiler available in the system path

## Project Structure
* `main.cu`: The core C++ CUDA application. Uses CLI arguments to process single images.
* `Makefile`: Compiles the source code and links the required NPP and CUDA runtime libraries.
* `run.sh`: A shell script that builds the application and automates batch processing over a directory of images.

## How to Build and Run
1. Place your raw `.ppm` (Portable Pixmap) images inside a folder named `input_images`.
2. Ensure the shell script has execution permissions:
   ```bash
   chmod +x run.sh