#pragma once

#include <cstdint>
#include <cstddef>
#include <climits>
#include <fstream>

#pragma pack(push, 1)
typedef struct {
    uint16_t bfType;
    uint32_t bfSize;
    uint32_t bfReserved;
    uint32_t bfOffBits;
} BITMAPFILEHEADER;
#pragma pack(pop)

typedef struct {
    uint32_t biSize;
    int32_t  biWidth;
    int32_t  biHeight;
    uint16_t biPlanes;
    uint16_t biBitCount;
    uint32_t biCompression;
    uint32_t biSizeImage;
    int32_t  biXPelsPerMeter;
    int32_t  biYPelsPerMeter;
    uint32_t biClrUsed;
    uint32_t biClrImportant;
} BITMAPINFOHEADER;

typedef struct tagRGBTRIPLE {
    uint8_t rgbtBlue;
    uint8_t rgbtGreen;
    uint8_t rgbtRed;
} RGBTRIPLE;

inline RGBTRIPLE** AllocImage(int W, int H) {
    RGBTRIPLE** m = new RGBTRIPLE*[H];
    m[0] = new RGBTRIPLE[(size_t)W * H];
    for (int y = 1; y < H; y++)
        m[y] = m[0] + (size_t)y * W;
    return m;
}

inline void FreeImage(RGBTRIPLE** m) {
    if (!m) return;
    delete[] m[0];
    delete[] m;
}

inline unsigned char get_row_data_padding(unsigned int width) {
    return (width % 4 == 0) ? 0 : (4 - (width * sizeof(RGBTRIPLE)) % 4);
}

inline unsigned int bmp24b_file_size_calc(unsigned int width, unsigned int height) {
    return (unsigned int)(sizeof(BITMAPFILEHEADER) + sizeof(BITMAPINFOHEADER) +
        (size_t)height * ((size_t)width * sizeof(RGBTRIPLE) + get_row_data_padding(width)));
}

inline void BMPRead(RGBTRIPLE**& rgb, BITMAPFILEHEADER& header, BITMAPINFOHEADER& bmiHeader, const char* fin) {
    rgb = nullptr;
    header = {};
    bmiHeader = {};
    std::ifstream InFile(fin, std::ios::binary);
    if (!InFile.is_open()) return;

    InFile.seekg(0, std::ios::end);
    const std::streamoff fileSize = InFile.tellg();
    if (fileSize < (std::streamoff)(sizeof(BITMAPFILEHEADER) + sizeof(BITMAPINFOHEADER))) {
        InFile.close();
        return;
    }
    InFile.seekg(0, std::ios::beg);

    InFile.read((char*)(&header), sizeof(BITMAPFILEHEADER));
    InFile.read((char*)(&bmiHeader), sizeof(BITMAPINFOHEADER));
    if (!InFile || header.bfType != (('M' << 8) + 'B') ||
        bmiHeader.biSize < sizeof(BITMAPINFOHEADER) ||
        header.bfOffBits < sizeof(BITMAPFILEHEADER) + sizeof(BITMAPINFOHEADER) ||
        bmiHeader.biWidth <= 0 || bmiHeader.biHeight == 0 || bmiHeader.biHeight == INT32_MIN ||
        bmiHeader.biPlanes != 1 || bmiHeader.biBitCount != 24 || bmiHeader.biCompression != 0) {
        InFile.close();
        return;
    }

    const bool topDown = (bmiHeader.biHeight < 0);
    const int W = bmiHeader.biWidth;
    const int H = topDown ? -bmiHeader.biHeight : bmiHeader.biHeight;
    const uint64_t pixels = (uint64_t)W * (uint64_t)H;
    const int padding = get_row_data_padding((unsigned int)W);
    const uint64_t rowStride = (uint64_t)W * sizeof(RGBTRIPLE) + (uint64_t)padding;
    const uint64_t dataBytes = (uint64_t)H * rowStride;
    if (pixels == 0 || pixels > (uint64_t)INT32_MAX ||
        (uint64_t)header.bfOffBits > (uint64_t)fileSize ||
        dataBytes > (uint64_t)fileSize - (uint64_t)header.bfOffBits) {
        InFile.close();
        return;
    }

    bmiHeader.biHeight = H;
    rgb = AllocImage(W, H);
    InFile.seekg((std::streamoff)header.bfOffBits, std::ios::beg);
    char tmp[3] = { 0, 0, 0 };
    for (int i = 0; i < H; i++) {
        int rowIdx = topDown ? i : (H - 1 - i);
        InFile.read((char*)(&rgb[rowIdx][0]), (std::streamsize)W * (std::streamsize)sizeof(RGBTRIPLE));
        if (padding > 0)
            InFile.read(tmp, padding);
        if (!InFile) {
            FreeImage(rgb);
            rgb = nullptr;
            InFile.close();
            return;
        }
    }
    InFile.close();
}

inline bool BMPWrite(RGBTRIPLE**& rgb, int imWidth, int imHeight, const char* fout) {
    if (!rgb || imWidth <= 0 || imHeight <= 0) return false;
    std::ofstream OutFile(fout, std::ios::binary);
    if (!OutFile.is_open()) return false;
    BITMAPFILEHEADER header = {};
    header.bfType = ('M' << 8) + 'B';
    header.bfSize = bmp24b_file_size_calc(imWidth, imHeight);
    header.bfOffBits = 54;

    BITMAPINFOHEADER bmiHeader = {};
    bmiHeader.biSize = 40;
    bmiHeader.biWidth = imWidth;
    bmiHeader.biHeight = imHeight;
    bmiHeader.biPlanes = 1;
    bmiHeader.biBitCount = 24;
    bmiHeader.biSizeImage = header.bfSize - sizeof(BITMAPINFOHEADER) - sizeof(BITMAPFILEHEADER);

    OutFile.write((char*)(&header), sizeof(BITMAPFILEHEADER));
    OutFile.write((char*)(&bmiHeader), sizeof(BITMAPINFOHEADER));

    int padding = get_row_data_padding(bmiHeader.biWidth);
    char tmp[3] = { 0, 0, 0 };
    for (int i = 0; i < bmiHeader.biHeight; i++) {
        OutFile.write((char*)(&rgb[bmiHeader.biHeight - i - 1][0]), (std::streamsize)bmiHeader.biWidth * sizeof(RGBTRIPLE));
        if (padding > 0)
            OutFile.write(tmp, padding);
    }
    bool ok = OutFile.good();
    OutFile.close();
    return ok;
}
