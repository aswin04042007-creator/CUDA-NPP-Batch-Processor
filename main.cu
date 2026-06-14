#include <iostream>
#include <fstream>
#include <vector>
#include <string>
#include <cuda_runtime.h>
#include <nppi.h>

// Helper function to skip comments in the PPM header
void skipComments(std::ifstream& infile) {
    char c;
    infile >> c;
    while (c == '#') {
        infile.ignore(256, '\n'); // Skip the rest of this line
        infile >> c; // Read the first character of the next line
    }
    infile.putback(c); // Put the valid character back so the next read catches it
}

// Function to process a single image using NPP
bool processImageNPP(const std::string& input_path, const std::string& output_path) {
    std::ifstream infile(input_path, std::ios::binary);
    if (!infile) {
        std::cerr << "Error: Cannot open " << input_path << std::endl;
        return false;
    }

    // 1. Read Magic Number
    std::string magic_number;
    infile >> magic_number;
    if (magic_number != "P6") {
        std::cerr << "Error: " << input_path << " is not a valid color P6 PPM file." << std::endl;
        return false;
    }

    // 2. Skip any comments added by image editors
    skipComments(infile);

    // 3. Read Dimensions
    int width, height, max_val;
    infile >> width >> height >> max_val;
    infile.ignore(256, '\n');

    if (width <= 0 || height <= 0) {
        std::cerr << "Error: Corrupted dimensions in " << input_path << std::endl;
        return false;
    }

    int image_size = width * height * 3;
    std::vector<unsigned char> h_input_data(image_size);
    infile.read(reinterpret_cast<char*>(h_input_data.data()), image_size);
    infile.close();

    // 4. Allocate GPU Memory
    unsigned char *d_input_data, *d_output_data;
    cudaMalloc((void**)&d_input_data, image_size);
    cudaMalloc((void**)&d_output_data, width * height); // Grayscale is 1 channel

    // 5. Copy data from Host to Device
    cudaMemcpy(d_input_data, h_input_data.data(), image_size, cudaMemcpyHostToDevice);

    // 6. Execute NPP Grayscale function
    NppiSize image_size_npp = {width, height};
    int step_rgb = width * 3;
    int step_gray = width;
    
    nppiRGBToGray_8u_C3C1R(d_input_data, step_rgb, d_output_data, step_gray, image_size_npp);

    // 7. Copy data back to Host
    std::vector<unsigned char> h_output_data(width * height);
    cudaMemcpy(h_output_data.data(), d_output_data, width * height, cudaMemcpyDeviceToHost);

    // 8. Free GPU Memory
    cudaFree(d_input_data);
    cudaFree(d_output_data);

    // 9. Write the new Grayscale image
    std::ofstream outfile(output_path, std::ios::binary);
    outfile << "P5\n" << width << " " << height << "\n255\n"; // P5 is grayscale
    outfile.write(reinterpret_cast<char*>(h_output_data.data()), width * height);
    outfile.close();

    std::cout << "Successfully processed: " << output_path << std::endl;
    return true;
}

// Main execution block taking Command Line Arguments
int main(int argc, char* argv[]) {
    if (argc != 3) {
        std::cerr << "Usage: ./npp_processor <input_image.ppm> <output_image.ppm>" << std::endl;
        return 1;
    }

    std::string input_file = argv[1];
    std::string output_file = argv[2];

    processImageNPP(input_file, output_file);

    return 0;
}