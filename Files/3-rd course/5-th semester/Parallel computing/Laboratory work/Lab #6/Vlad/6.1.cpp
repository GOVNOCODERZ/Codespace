// Использование: 6.1 [runs] [rang] [kf]
// runs - число запусков на серию (по умолчанию 10, по методичке >= 10)
// rang - радиус окрестности отсечения особых точек в шаге 4.3 (по умолчанию 20, >= 20)
// kf   - коэффициент порога threshold в шаге 4.1 (по умолчанию 0.70, диапазон [0.6, 0.8])
// Загружает input_1.bmp .. input_3.bmp (НД 1..3), выполняет замеры по функциональным
// блокам (Шаги 1, 2, 3, 4.1, 4.2, 4.3, 5) для последовательной реализации, OpenMP и Intel oneTBB,
// выбирает лучший вариант (OpenMP / Intel oneTBB) на каждом шаге для Таблицы 6.2,
// сохраняет выходные изображения output_X_var.bmp, а также results_6_1.csv (Таблица 6.1)
// и results_6_2.csv (Таблица 6.2).

#include <iostream>
#include <fstream>
#include <vector>
#include <string>
#include <functional>
#include <algorithm>
#include <utility>
#include <iomanip>
#include <limits>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <cmath>
#include <omp.h>
#include <tbb/tbb.h>
#include "bmp.h"

using namespace std;

static constexpr double PI_VAL = 3.14159265358979323846;
static constexpr float HARRIS_K = 0.04f;
static constexpr int GAUSS_RAD = 2; // Ksize = 5, sigma = 1.0
static constexpr int VIS_RANG = 1; // окрестность 3x3 для визуализации (Шаг 5)

// Матрицы коэффициентов для градиентов по горизонтали и вертикали
static constexpr float MATR_COEF_X[3][3] = {
    { 1.0f, 0.0f, -1.0f },
    { 1.0f, 0.0f, -1.0f },
    { 1.0f, 0.0f, -1.0f }
};

static constexpr float MATR_COEF_Y[3][3] = {
    {  1.0f,  1.0f,  1.0f },
    {  0.0f,  0.0f,  0.0f },
    { -1.0f, -1.0f, -1.0f }
};

// MARK: Вспомогательные структуры и функции
struct HarrisPoint {
    float r;
    int y;
    int x;
};

struct HarrisPointDesc {
    bool operator()(const HarrisPoint& a, const HarrisPoint& b) const {
        if (a.r != b.r) return a.r > b.r;
        if (a.y != b.y) return a.y < b.y;
        return a.x < b.x;
    }
};

struct MinMaxPair {
    float mn;
    float mx;
};

static inline int ClampCoord(int v, int hi) {
    return (v < 0) ? 0 : (v > hi ? hi : v);
}

static vector<float> BuildGaussKernel1D(int R, double sigma) {
    int K = 2 * R + 1;
    vector<float> kern(K);
    double denom = 2.0 * sigma * sigma;
    double normC = 1.0 / (sqrt(2.0 * PI_VAL) * sigma);
    double sum = 0.0;
    for (int dx = -R; dx <= R; dx++) {
        double cf = normC * exp(-(double)(dx * dx) / denom);
        kern[dx + R] = (float)cf;
        sum += cf;
    }
    double invSum = 1.0 / sum;
    for (float& v : kern) v = (float)(v * invSum);
    return kern;
}

template <typename Container>
static bool CheckPointsEqual(const Container& a, const vector<HarrisPoint>& refSorted) {
    if (a.size() != refSorted.size()) return false;
    vector<HarrisPoint> tmp(a.begin(), a.end());
    sort(tmp.begin(), tmp.end(), HarrisPointDesc());
    for (size_t i = 0; i < tmp.size(); i++) {
        if (tmp[i].y != refSorted[i].y || tmp[i].x != refSorted[i].x) return false;
    }
    return true;
}

template <typename Container>
static bool CheckPointsSortedEqual(const Container& a, const vector<HarrisPoint>& refSorted) {
    if (a.size() != refSorted.size()) return false;
    for (size_t i = 0; i < refSorted.size(); i++) {
        if (a[i].y != refSorted[i].y || a[i].x != refSorted[i].x || a[i].r != refSorted[i].r)
            return false;
    }
    return true;
}

static bool CheckFloatVecEqual(const vector<float>& a, const vector<float>& ref, float absTol = 1e-3f, float relTol = 1e-5f) {
    if (a.size() != ref.size()) return false;
    for (size_t i = 0; i < a.size(); i++) {
        if (!isfinite(a[i]) || !isfinite(ref[i])) return false;
        float limit = absTol + relTol * max(fabsf(a[i]), fabsf(ref[i]));
        if (!(fabsf(a[i] - ref[i]) <= limit)) return false;
    }
    return true;
}

static int MaxAbsDiffImage(RGBTRIPLE** img, const vector<RGBTRIPLE>& ref, size_t pixels) {
    const RGBTRIPLE* a = img[0];
    int md = 0;
    for (size_t i = 0; i < pixels; i++) {
        int dr = abs((int)a[i].rgbtRed   - (int)ref[i].rgbtRed);
        int dg = abs((int)a[i].rgbtGreen - (int)ref[i].rgbtGreen);
        int db = abs((int)a[i].rgbtBlue  - (int)ref[i].rgbtBlue);
        if (dr > md) md = dr;
        if (dg > md) md = dg;
        if (db > md) md = db;
    }
    return md;
}

// MARK: Шаг 1. Формирование массива яркости и сглаживание (2x1D Гаусс)
static void Step1GrayRow(RGBTRIPLE** in, float* rawI, int W, int y) {
    const RGBTRIPLE* src = in[y];
    float* dst = rawI + (size_t)y * W;
    for (int x = 0; x < W; x++) {
        dst[x] = src[x].rgbtRed * 0.299f + src[x].rgbtGreen * 0.587f + src[x].rgbtBlue * 0.114f;
    }
}

static void Step1GaussPass1Row(const float* rawI, float* tmpT, int W, int H, int R, int y, const float* kern1D) {
    const int K = 2 * R + 1;
    const float* srcRow = rawI + (size_t)y * W;
    for (int x = 0; x < W; x++) {
        float acc = 0.0f;
        if (x >= R && x < W - R) {
            const float* s = srcRow + (x - R);
            for (int k = 0; k < K; k++) acc += s[k] * kern1D[k];
        } else {
            for (int dx = -R; dx <= R; dx++)
                acc += srcRow[ClampCoord(x + dx, W - 1)] * kern1D[dx + R];
        }
        tmpT[(size_t)x * H + y] = acc;
    }
}

static void Step1GaussPass2Col(const float* tmpT, float* smoothI, int W, int H, int R, int x, const float* kern1D) {
    const int K = 2 * R + 1;
    const float* colRow = tmpT + (size_t)x * H;
    for (int y = 0; y < H; y++) {
        float acc = 0.0f;
        if (y >= R && y < H - R) {
            const float* s = colRow + (y - R);
            for (int k = 0; k < K; k++) acc += s[k] * kern1D[k];
        } else {
            for (int dy = -R; dy <= R; dy++)
                acc += colRow[ClampCoord(y + dy, H - 1)] * kern1D[dy + R];
        }
        smoothI[(size_t)y * W + x] = acc;
    }
}

static void Step1Seq(RGBTRIPLE** in, int W, int H, const vector<float>& gKer, vector<float>& rawI, vector<float>& tmpT, vector<float>& smoothI) {
    const int R = (int)gKer.size() / 2;
    for (int y = 0; y < H; y++) Step1GrayRow(in, rawI.data(), W, y);
    for (int y = 0; y < H; y++) Step1GaussPass1Row(rawI.data(), tmpT.data(), W, H, R, y, gKer.data());
    for (int x = 0; x < W; x++) Step1GaussPass2Col(tmpT.data(), smoothI.data(), W, H, R, x, gKer.data());
}

static void Step1Omp(RGBTRIPLE** in, int W, int H, const vector<float>& gKer, vector<float>& rawI, vector<float>& tmpT, vector<float>& smoothI) {
    const int R = (int)gKer.size() / 2;
#pragma omp parallel
    {
#pragma omp for schedule(static)
        for (int y = 0; y < H; y++) Step1GrayRow(in, rawI.data(), W, y);
#pragma omp for schedule(static)
        for (int y = 0; y < H; y++) Step1GaussPass1Row(rawI.data(), tmpT.data(), W, H, R, y, gKer.data());
#pragma omp for schedule(static)
        for (int x = 0; x < W; x++) Step1GaussPass2Col(tmpT.data(), smoothI.data(), W, H, R, x, gKer.data());
    }
}

static void Step1Tbb(RGBTRIPLE** in, int W, int H, const vector<float>& gKer, vector<float>& rawI, vector<float>& tmpT, vector<float>& smoothI) {
    const int R = (int)gKer.size() / 2;
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++) Step1GrayRow(in, rawI.data(), W, y);
    });
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++) Step1GaussPass1Row(rawI.data(), tmpT.data(), W, H, R, y, gKer.data());
    });
    tbb::parallel_for(tbb::blocked_range<int>(0, W), [&](const tbb::blocked_range<int>& r) {
        for (int x = r.begin(); x < r.end(); x++) Step1GaussPass2Col(tmpT.data(), smoothI.data(), W, H, R, x, gKer.data());
    });
}

// MARK: Шаг 2. Вычисление первого и второго градиента яркости (DiffX, DiffY, DiffXY)
static void Step2Pass1Row(int y, int W, int H, const float* I, float* tmpX, float* tmpY) {
    const size_t outRow = (size_t)y * W;
    const bool innerY = (y >= 1 && y < H - 1);
    for (int x = 0; x < W; x++) {
        float linX = 0.0f, linY = 0.0f;
        if (innerY && x >= 1 && x < W - 1) {
            for (int dy = -1; dy <= 1; dy++) {
                const float* row = I + (size_t)(y + dy) * W + (x - 1);
                for (int kx = 0; kx < 3; kx++) {
                    float v = row[kx];
                    linX += v * MATR_COEF_X[dy + 1][kx];
                    linY += v * MATR_COEF_Y[dy + 1][kx];
                }
            }
        } else {
            for (int dy = -1; dy <= 1; dy++) {
                const float* row = I + (size_t)ClampCoord(y + dy, H - 1) * W;
                for (int dx = -1; dx <= 1; dx++) {
                    float v = row[ClampCoord(x + dx, W - 1)];
                    linX += v * MATR_COEF_X[dy + 1][dx + 1];
                    linY += v * MATR_COEF_Y[dy + 1][dx + 1];
                }
            }
        }
        tmpX[outRow + x] = linX;
        tmpY[outRow + x] = linY;
    }
}

static void Step2Pass2Row(int y, int W, int H, const float* tmpX, const float* tmpY, float* diffX, float* diffY, float* diffXY) {
    const size_t outRow = (size_t)y * W;
    const bool innerY = (y >= 1 && y < H - 1);
    for (int x = 0; x < W; x++) {
        float linXX = 0.0f, linYY = 0.0f, linXY = 0.0f;
        if (innerY && x >= 1 && x < W - 1) {
            for (int dy = -1; dy <= 1; dy++) {
                const size_t base = (size_t)(y + dy) * W + (x - 1);
                const float* rX = tmpX + base;
                const float* rY = tmpY + base;
                for (int kx = 0; kx < 3; kx++) {
                    float vx = rX[kx], vy = rY[kx];
                    linXX += vx * MATR_COEF_X[dy + 1][kx];
                    linXY += vx * MATR_COEF_Y[dy + 1][kx];
                    linYY += vy * MATR_COEF_Y[dy + 1][kx];
                }
            }
        } else {
            for (int dy = -1; dy <= 1; dy++) {
                const size_t base = (size_t)ClampCoord(y + dy, H - 1) * W;
                const float* rX = tmpX + base;
                const float* rY = tmpY + base;
                for (int dx = -1; dx <= 1; dx++) {
                    int kx = ClampCoord(x + dx, W - 1);
                    float vx = rX[kx], vy = rY[kx];
                    linXX += vx * MATR_COEF_X[dy + 1][dx + 1];
                    linXY += vx * MATR_COEF_Y[dy + 1][dx + 1];
                    linYY += vy * MATR_COEF_Y[dy + 1][dx + 1];
                }
            }
        }
        diffX[outRow + x]  = linXX;
        diffY[outRow + x]  = linYY;
        diffXY[outRow + x] = linXY;
    }
}

static void Step2Seq(int W, int H, const vector<float>& I, vector<float>& tmpX, vector<float>& tmpY, vector<float>& diffX, vector<float>& diffY, vector<float>& diffXY) {
    for (int y = 0; y < H; y++) Step2Pass1Row(y, W, H, I.data(), tmpX.data(), tmpY.data());
    for (int y = 0; y < H; y++) Step2Pass2Row(y, W, H, tmpX.data(), tmpY.data(), diffX.data(), diffY.data(), diffXY.data());
}

static void Step2Omp(int W, int H, const vector<float>& I, vector<float>& tmpX, vector<float>& tmpY, vector<float>& diffX, vector<float>& diffY, vector<float>& diffXY) {
#pragma omp parallel
    {
#pragma omp for schedule(static)
        for (int y = 0; y < H; y++) Step2Pass1Row(y, W, H, I.data(), tmpX.data(), tmpY.data());
#pragma omp for schedule(static)
        for (int y = 0; y < H; y++) Step2Pass2Row(y, W, H, tmpX.data(), tmpY.data(), diffX.data(), diffY.data(), diffXY.data());
    }
}

static void Step2Tbb(int W, int H, const vector<float>& I, vector<float>& tmpX, vector<float>& tmpY, vector<float>& diffX, vector<float>& diffY, vector<float>& diffXY) {
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++) Step2Pass1Row(y, W, H, I.data(), tmpX.data(), tmpY.data());
    });
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++) Step2Pass2Row(y, W, H, tmpX.data(), tmpY.data(), diffX.data(), diffY.data(), diffXY.data());
    });
}

// MARK: Шаг 3. Вычисление значения функции отклика угла R (массив H)
static void Step3Seq(int W, int H, const vector<float>& diffX, const vector<float>& diffY, const vector<float>& diffXY, vector<float>& Hmap) {
    const size_t total = (size_t)W * H;
    for (size_t i = 0; i < total; i++) {
        float A = diffX[i], B = diffY[i], C = diffXY[i];
        float tr = A + B;
        Hmap[i] = (A * B - C * C) - (HARRIS_K * (tr * tr));
    }
}

static void Step3Omp(int W, int H, const vector<float>& diffX, const vector<float>& diffY, const vector<float>& diffXY, vector<float>& Hmap) {
    const int total = W * H;
#pragma omp parallel for schedule(static)
    for (int i = 0; i < total; i++) {
        float A = diffX[i], B = diffY[i], C = diffXY[i];
        float tr = A + B;
        Hmap[i] = (A * B - C * C) - (HARRIS_K * (tr * tr));
    }
}

static void Step3Tbb(int W, int H, const vector<float>& diffX, const vector<float>& diffY, const vector<float>& diffXY, vector<float>& Hmap) {
    const int total = W * H;
    tbb::parallel_for(tbb::blocked_range<int>(0, total), [&](const tbb::blocked_range<int>& r) {
        for (int i = r.begin(); i < r.end(); i++) {
            float A = diffX[i], B = diffY[i], C = diffXY[i];
            float tr = A + B;
            Hmap[i] = (A * B - C * C) - (HARRIS_K * (tr * tr));
        }
    });
}

// MARK: Шаг 4.1. Поиск min/max в едином цикле, порог threshold и сбор HarrisPoints
static void Step4_1SeqStl(int W, int H, const vector<float>& Hmap, float kf, vector<HarrisPoint>& outPts) {
    const size_t total = (size_t)W * H;
    float hMin = numeric_limits<float>::max();
    float hMax = numeric_limits<float>::lowest();
    for (size_t i = 0; i < total; i++) {
        if (Hmap[i] < hMin) hMin = Hmap[i];
        if (Hmap[i] > hMax) hMax = Hmap[i];
    }
    const float thr = (hMax - hMin) * kf + hMin;
    outPts.clear();
    if (hMax - hMin <= 1e-6f) return;
    for (int y = 0; y < H; y++) {
        const size_t row = (size_t)y * W;
        for (int x = 0; x < W; x++) {
            float v = Hmap[row + x];
            if (v > thr) outPts.push_back({ v, y, x });
        }
    }
}

static void Step4_1OmpStl(int W, int H, const vector<float>& Hmap, float kf, vector<HarrisPoint>& outPts) {
    const int total = W * H;
    float hMin = numeric_limits<float>::max();
    float hMax = numeric_limits<float>::lowest();
#pragma omp parallel for reduction(min:hMin) reduction(max:hMax) schedule(static)
    for (int i = 0; i < total; i++) {
        if (Hmap[i] < hMin) hMin = Hmap[i];
        if (Hmap[i] > hMax) hMax = Hmap[i];
    }
    const float thr = (hMax - hMin) * kf + hMin;
    if (hMax - hMin <= 1e-6f) { outPts.clear(); return; }

    int maxTh = omp_get_max_threads();
    vector<vector<HarrisPoint>> localVecs(maxTh);
#pragma omp parallel
    {
        auto& loc = localVecs[omp_get_thread_num()];
#pragma omp for schedule(static)
        for (int y = 0; y < H; y++) {
            const size_t row = (size_t)y * W;
            for (int x = 0; x < W; x++) {
                float v = Hmap[row + x];
                if (v > thr) loc.push_back({ v, y, x });
            }
        }
    }
    size_t sumSz = 0;
    for (const auto& lv : localVecs) sumSz += lv.size();
    outPts.clear();
    outPts.reserve(sumSz);
    for (const auto& lv : localVecs) outPts.insert(outPts.end(), lv.begin(), lv.end());
}

static void Step4_1OmpTbbVec(int W, int H, const vector<float>& Hmap, float kf, tbb::concurrent_vector<HarrisPoint>& outPts) {
    const int total = W * H;
    float hMin = numeric_limits<float>::max();
    float hMax = numeric_limits<float>::lowest();
#pragma omp parallel for reduction(min:hMin) reduction(max:hMax) schedule(static)
    for (int i = 0; i < total; i++) {
        if (Hmap[i] < hMin) hMin = Hmap[i];
        if (Hmap[i] > hMax) hMax = Hmap[i];
    }
    const float thr = (hMax - hMin) * kf + hMin;

    outPts.clear();
    if (hMax - hMin <= 1e-6f) return;
#pragma omp parallel for schedule(static)
    for (int y = 0; y < H; y++) {
        const size_t row = (size_t)y * W;
        for (int x = 0; x < W; x++) {
            float v = Hmap[row + x];
            if (v > thr) outPts.push_back({ v, y, x });
        }
    }
}

static MinMaxPair FindMinMaxTbb(const vector<float>& Hmap, int total) {
    MinMaxPair init{ numeric_limits<float>::max(), numeric_limits<float>::lowest() };
    return tbb::parallel_reduce(
        tbb::blocked_range<int>(0, total), init,
        [&](const tbb::blocked_range<int>& r, MinMaxPair cur) {
            for (int i = r.begin(); i < r.end(); i++) {
                if (Hmap[i] < cur.mn) cur.mn = Hmap[i];
                if (Hmap[i] > cur.mx) cur.mx = Hmap[i];
            }
            return cur;
        },
        [](MinMaxPair a, MinMaxPair b) {
            return MinMaxPair{ min(a.mn, b.mn), max(a.mx, b.mx) };
        }
    );
}

static void Step4_1TbbStl(int W, int H, const vector<float>& Hmap, float kf, vector<HarrisPoint>& outPts) {
    MinMaxPair mm = FindMinMaxTbb(Hmap, W * H);
    const float thr = (mm.mx - mm.mn) * kf + mm.mn;
    if (mm.mx - mm.mn <= 1e-6f) { outPts.clear(); return; }

    tbb::enumerable_thread_specific<vector<HarrisPoint>> ets;
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        auto& loc = ets.local();
        for (int y = r.begin(); y < r.end(); y++) {
            const size_t row = (size_t)y * W;
            for (int x = 0; x < W; x++) {
                float v = Hmap[row + x];
                if (v > thr) loc.push_back({ v, y, x });
            }
        }
    });
    size_t sumSz = 0;
    for (const auto& lv : ets) sumSz += lv.size();
    outPts.clear();
    outPts.reserve(sumSz);
    for (const auto& lv : ets) outPts.insert(outPts.end(), lv.begin(), lv.end());
}

static void Step4_1TbbTbbVec(int W, int H, const vector<float>& Hmap, float kf, tbb::concurrent_vector<HarrisPoint>& outPts) {
    MinMaxPair mm = FindMinMaxTbb(Hmap, W * H);
    const float thr = (mm.mx - mm.mn) * kf + mm.mn;

    outPts.clear();
    if (mm.mx - mm.mn <= 1e-6f) return;
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++) {
            const size_t row = (size_t)y * W;
            for (int x = 0; x < W; x++) {
                float v = Hmap[row + x];
                if (v > thr) outPts.push_back({ v, y, x });
            }
        }
    });
}

// MARK: Шаг 4.2. Сортировка HarrisPoints по убыванию R
template <typename Container>
static void Step4_2Seq(Container& pts) {
    sort(pts.begin(), pts.end(), HarrisPointDesc());
}

template <typename Container>
static void Step4_2Omp(Container& pts) {
    const size_t n = pts.size();
    if (n <= 1) return;

    int numTh = 1;
    vector<size_t> bounds;
#pragma omp parallel
    {
#pragma omp single
        {
            numTh = omp_get_num_threads();
            if ((size_t)numTh > n) numTh = (int)n;
            bounds.resize((size_t)numTh + 1);
            for (int t = 0; t <= numTh; t++)
                bounds[t] = (n * (size_t)t) / (size_t)numTh;
        }

        int tid = omp_get_thread_num();
        if (tid < numTh) {
            sort(pts.begin() + bounds[tid], pts.begin() + bounds[tid + 1], HarrisPointDesc());
        }
#pragma omp barrier

        for (int step = 1; step < numTh; step *= 2) {
            if (tid % (2 * step) == 0 && tid + step < numTh) {
                int rightIdx = min(tid + 2 * step, numTh);
                inplace_merge(pts.begin() + bounds[tid],
                              pts.begin() + bounds[tid + step],
                              pts.begin() + bounds[rightIdx],
                              HarrisPointDesc());
            }
#pragma omp barrier
        }
    }
}

template <typename Container>
static void Step4_2Tbb(Container& pts) {
    if (pts.size() <= 1) return;
    tbb::parallel_sort(pts.begin(), pts.end(), HarrisPointDesc());
}

// MARK: Шаг 4.3. Отсечение точек с меньшим R в заданном радиусе rang
template <typename Container>
static inline bool IsSuppressed(const Container& pts, size_t i, int64_t rangSq) {
    const int64_t yi = pts[i].y;
    const int64_t xi = pts[i].x;
    for (size_t j = 0; j < i; j++) {
        int64_t dy = yi - pts[j].y;
        int64_t dx = xi - pts[j].x;
        if (dx * dx + dy * dy < rangSq) return true;
    }
    return false;
}

static void Step4_3SeqStl(const vector<HarrisPoint>& pts, int rang, vector<HarrisPoint>& outVs) {
    const int64_t rangSq = (int64_t)rang * (int64_t)rang;
    outVs.clear();
    for (size_t i = 0; i < pts.size(); i++) {
        if (!IsSuppressed(pts, i, rangSq)) outVs.push_back(pts[i]);
    }
}

static void Step4_3OmpStl(const vector<HarrisPoint>& pts, int rang, vector<HarrisPoint>& outVs) {
    const int64_t rangSq = (int64_t)rang * (int64_t)rang;
    const int n = (int)pts.size();
    int maxTh = omp_get_max_threads();
    vector<vector<HarrisPoint>> localVecs(maxTh);
#pragma omp parallel
    {
        auto& loc = localVecs[omp_get_thread_num()];
#pragma omp for schedule(dynamic, 32)
        for (int i = 0; i < n; i++) {
            if (!IsSuppressed(pts, (size_t)i, rangSq)) loc.push_back(pts[i]);
        }
    }
    outVs.clear();
    for (const auto& lv : localVecs) outVs.insert(outVs.end(), lv.begin(), lv.end());
}

static void Step4_3OmpTbbVec(const tbb::concurrent_vector<HarrisPoint>& pts, int rang, tbb::concurrent_vector<HarrisPoint>& outVs) {
    const int64_t rangSq = (int64_t)rang * (int64_t)rang;
    const int n = (int)pts.size();
    outVs.clear();
#pragma omp parallel for schedule(dynamic, 32)
    for (int i = 0; i < n; i++) {
        if (!IsSuppressed(pts, (size_t)i, rangSq)) outVs.push_back(pts[i]);
    }
}

static void Step4_3TbbStl(const vector<HarrisPoint>& pts, int rang, vector<HarrisPoint>& outVs) {
    const int64_t rangSq = (int64_t)rang * (int64_t)rang;
    const size_t n = pts.size();
    tbb::enumerable_thread_specific<vector<HarrisPoint>> ets;
    tbb::parallel_for(tbb::blocked_range<size_t>(0, n, 32), [&](const tbb::blocked_range<size_t>& r) {
        auto& loc = ets.local();
        for (size_t i = r.begin(); i < r.end(); i++) {
            if (!IsSuppressed(pts, i, rangSq)) loc.push_back(pts[i]);
        }
    });
    outVs.clear();
    for (const auto& lv : ets) outVs.insert(outVs.end(), lv.begin(), lv.end());
}

static void Step4_3TbbTbbVec(const tbb::concurrent_vector<HarrisPoint>& pts, int rang, tbb::concurrent_vector<HarrisPoint>& outVs) {
    const int64_t rangSq = (int64_t)rang * (int64_t)rang;
    const size_t n = pts.size();
    outVs.clear();
    tbb::parallel_for(tbb::blocked_range<size_t>(0, n, 32), [&](const tbb::blocked_range<size_t>& r) {
        for (size_t i = r.begin(); i < r.end(); i++) {
            if (!IsSuppressed(pts, i, rangSq)) outVs.push_back(pts[i]);
        }
    });
}

// MARK: Шаг 5. Визуализация особых точек (красный маркер rang=1)
static inline void DrawMarker(RGBTRIPLE** out, int W, int H, int cx, int cy, int visRang) {
    for (int dy = -visRang; dy <= visRang; dy++) {
        int py = cy + dy;
        if (py < 0 || py >= H) continue;
        RGBTRIPLE* row = out[py];
        for (int dx = -visRang; dx <= visRang; dx++) {
            int px = cx + dx;
            if (px < 0 || px >= W) continue;
            row[px].rgbtRed   = 255;
            row[px].rgbtGreen = 0;
            row[px].rgbtBlue  = 0;
        }
    }
}

template <typename Container>
static void Step5Seq(RGBTRIPLE** in, RGBTRIPLE** out, int W, int H, const Container& pts, int visRang) {
    memcpy(out[0], in[0], (size_t)W * H * sizeof(RGBTRIPLE));
    for (size_t i = 0; i < pts.size(); i++)
        DrawMarker(out, W, H, pts[i].x, pts[i].y, visRang);
}

template <typename Container>
static void Step5Omp(RGBTRIPLE** in, RGBTRIPLE** out, int W, int H, const Container& pts, int visRang) {
    const int numPts = (int)pts.size();
    const size_t rowBytes = (size_t)W * sizeof(RGBTRIPLE);
#pragma omp parallel
    {
#pragma omp for schedule(static)
        for (int y = 0; y < H; y++)
            memcpy(out[y], in[y], rowBytes);
#pragma omp for schedule(static)
        for (int i = 0; i < numPts; i++)
            DrawMarker(out, W, H, pts[i].x, pts[i].y, visRang);
    }
}

template <typename Container>
static void Step5Tbb(RGBTRIPLE** in, RGBTRIPLE** out, int W, int H, const Container& pts, int visRang) {
    const size_t rowBytes = (size_t)W * sizeof(RGBTRIPLE);
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++)
            memcpy(out[y], in[y], rowBytes);
    });
    tbb::parallel_for(tbb::blocked_range<size_t>(0, pts.size()), [&](const tbb::blocked_range<size_t>& r) {
        for (size_t i = r.begin(); i < r.end(); i++)
            DrawMarker(out, W, H, pts[i].x, pts[i].y, visRang);
    });
}

// MARK: Статистика замеров (доверительный интервал med +/- SD)
static double AvgTrustedIntervalMED(vector<double> t) {
    if (t.size() < 2) return t.empty() ? 0.0 : t[0];
    sort(t.begin(), t.end());
    int cnt = (int)t.size();
    double avg = 0.0;
    for (double v : t) avg += v;
    avg /= cnt;
    double med = t[cnt / 2], sd = 0.0, res = 0.0;
    for (double v : t) sd += (v - avg) * (v - avg);
    sd = sqrt(sd / (cnt - 1.0));
    int n = 0;
    for (double v : t)
        if (fabs(v - med) <= sd) { res += v; n++; }
    return n ? res / n : avg;
}

enum class Backend { Seq, Omp, Tbb };

static double Measure(Backend bk, int th, int runs, const function<void()>& fn, const function<void()>& setup = nullptr) {
    vector<double> times;
    times.reserve(runs);
    if (bk == Backend::Seq) {
        if (setup) setup();
        fn(); // прогрев
        for (int r = 0; r < runs; r++) {
            if (setup) setup();
            double t0 = omp_get_wtime();
            fn();
            times.push_back((omp_get_wtime() - t0) * 1000.0);
            cout << "+" << flush;
        }
    } else if (bk == Backend::Omp) {
        omp_set_num_threads(th);
#pragma omp parallel
        {}
        if (setup) setup();
        fn(); // прогрев
        for (int r = 0; r < runs; r++) {
            if (setup) setup();
            double t0 = omp_get_wtime();
            fn();
            times.push_back((omp_get_wtime() - t0) * 1000.0);
            cout << "+" << flush;
        }
    } else {
        tbb::global_control gc(tbb::global_control::max_allowed_parallelism, th);
        tbb::task_arena arena(th);
        arena.execute([&] {
            tbb::parallel_for(0, th * 4, [](int) {});
            if (setup) setup();
            fn(); // прогрев
            for (int r = 0; r < runs; r++) {
                if (setup) setup();
                double t0 = omp_get_wtime();
                fn();
                times.push_back((omp_get_wtime() - t0) * 1000.0);
                cout << "+" << flush;
            }
        });
    }
    cout << endl;
    return AvgTrustedIntervalMED(times);
}

// MARK: Прогон одного набора данных (НД)
struct StepTimes {
    double seq = 0.0;
    double omp[5] = {};
    double tbb[5] = {};
};

struct BestPlan {
    Backend step[7] = {}; // 0:S1, 1:S2, 2:S3, 3:S4.1, 4:S4.2, 5:S4.3, 6:S5
    double totalMs = 0.0;
    string desc;
};

static BestPlan MakeUniformPlan(Backend bk, const string& label) {
    BestPlan plan;
    for (int i = 0; i < 7; i++) plan.step[i] = bk;
    plan.desc = label;
    return plan;
}

static BestPlan BuildBestPlan(
    const StepTimes& s1, const StepTimes& s2, const StepTimes& s3,
    const StepTimes& s41, const StepTimes& s42, const StepTimes& s43,
    const StepTimes& s5, int th)
{
    const StepTimes* steps[7] = { &s1, &s2, &s3, &s41, &s42, &s43, &s5 };
    const char* names[7] = { "S1", "S2", "S3", "S4.1", "S4.2", "S4.3", "S5" };
    BestPlan plan;
    for (int i = 0; i < 7; i++) {
        if (steps[i]->omp[th] <= steps[i]->tbb[th]) {
            plan.step[i] = Backend::Omp;
            plan.totalMs += steps[i]->omp[th];
        } else {
            plan.step[i] = Backend::Tbb;
            plan.totalMs += steps[i]->tbb[th];
        }
        if (i > 0) plan.desc += ';';
        plan.desc += names[i];
        plan.desc += ':';
        plan.desc += (plan.step[i] == Backend::Omp ? "OMP" : "TBB");
    }
    return plan;
}

static void RunStepWithBackend(Backend bk, int th, const function<void()>& ompFn, const function<void()>& tbbFn) {
    if (bk == Backend::Omp) {
        omp_set_num_threads(th);
        ompFn();
    } else if (bk == Backend::Tbb) {
        tbb::global_control gc(tbb::global_control::max_allowed_parallelism, th);
        tbb::task_arena arena(th);
        arena.execute([&] { tbbFn(); });
    }
}

static void RunPipelineStl(
    const BestPlan& plan, int th, RGBTRIPLE** in, RGBTRIPLE** out, int W, int H,
    int rang, float kf, const vector<float>& gKer,
    vector<float>& rawI, vector<float>& tmpT, vector<float>& smoothI,
    vector<float>& tmpX, vector<float>& tmpY, vector<float>& diffX, vector<float>& diffY, vector<float>& diffXY,
    vector<float>& Hmap, vector<HarrisPoint>& ptsStl, vector<HarrisPoint>& ptsFinalStl)
{
    RunStepWithBackend(plan.step[0], th,
        [&] { Step1Omp(in, W, H, gKer, rawI, tmpT, smoothI); },
        [&] { Step1Tbb(in, W, H, gKer, rawI, tmpT, smoothI); });
    RunStepWithBackend(plan.step[1], th,
        [&] { Step2Omp(W, H, smoothI, tmpX, tmpY, diffX, diffY, diffXY); },
        [&] { Step2Tbb(W, H, smoothI, tmpX, tmpY, diffX, diffY, diffXY); });
    RunStepWithBackend(plan.step[2], th,
        [&] { Step3Omp(W, H, diffX, diffY, diffXY, Hmap); },
        [&] { Step3Tbb(W, H, diffX, diffY, diffXY, Hmap); });
    RunStepWithBackend(plan.step[3], th,
        [&] { Step4_1OmpStl(W, H, Hmap, kf, ptsStl); },
        [&] { Step4_1TbbStl(W, H, Hmap, kf, ptsStl); });
    RunStepWithBackend(plan.step[4], th,
        [&] { Step4_2Omp(ptsStl); },
        [&] { Step4_2Tbb(ptsStl); });
    RunStepWithBackend(plan.step[5], th,
        [&] { Step4_3OmpStl(ptsStl, rang, ptsFinalStl); },
        [&] { Step4_3TbbStl(ptsStl, rang, ptsFinalStl); });
    RunStepWithBackend(plan.step[6], th,
        [&] { Step5Omp(in, out, W, H, ptsFinalStl, VIS_RANG); },
        [&] { Step5Tbb(in, out, W, H, ptsFinalStl, VIS_RANG); });
}

static void RunPipelineTbbVec(
    const BestPlan& plan, int th, RGBTRIPLE** in, RGBTRIPLE** out, int W, int H,
    int rang, float kf, const vector<float>& gKer,
    vector<float>& rawI, vector<float>& tmpT, vector<float>& smoothI,
    vector<float>& tmpX, vector<float>& tmpY, vector<float>& diffX, vector<float>& diffY, vector<float>& diffXY,
    vector<float>& Hmap, tbb::concurrent_vector<HarrisPoint>& ptsTbb, tbb::concurrent_vector<HarrisPoint>& ptsFinalTbb)
{
    RunStepWithBackend(plan.step[0], th,
        [&] { Step1Omp(in, W, H, gKer, rawI, tmpT, smoothI); },
        [&] { Step1Tbb(in, W, H, gKer, rawI, tmpT, smoothI); });
    RunStepWithBackend(plan.step[1], th,
        [&] { Step2Omp(W, H, smoothI, tmpX, tmpY, diffX, diffY, diffXY); },
        [&] { Step2Tbb(W, H, smoothI, tmpX, tmpY, diffX, diffY, diffXY); });
    RunStepWithBackend(plan.step[2], th,
        [&] { Step3Omp(W, H, diffX, diffY, diffXY, Hmap); },
        [&] { Step3Tbb(W, H, diffX, diffY, diffXY, Hmap); });
    RunStepWithBackend(plan.step[3], th,
        [&] { Step4_1OmpTbbVec(W, H, Hmap, kf, ptsTbb); },
        [&] { Step4_1TbbTbbVec(W, H, Hmap, kf, ptsTbb); });
    RunStepWithBackend(plan.step[4], th,
        [&] { Step4_2Omp(ptsTbb); },
        [&] { Step4_2Tbb(ptsTbb); });
    RunStepWithBackend(plan.step[5], th,
        [&] { Step4_3OmpTbbVec(ptsTbb, rang, ptsFinalTbb); },
        [&] { Step4_3TbbTbbVec(ptsTbb, rang, ptsFinalTbb); });
    RunStepWithBackend(plan.step[6], th,
        [&] { Step5Omp(in, out, W, H, ptsFinalTbb, VIS_RANG); },
        [&] { Step5Tbb(in, out, W, H, ptsFinalTbb, VIS_RANG); });
}

static void RunDataset(int ds, const string& inPath, int runs, int rang, float kf, const vector<float>& gKer, ofstream& csv61, ofstream& csv62) {
    if (!ifstream(inPath, ios::binary)) {
        cout << "\n[SKIP] Dataset " << ds << ": " << inPath << " not found" << endl;
        return;
    }

    RGBTRIPLE** in = nullptr;
    BITMAPFILEHEADER fh;
    BITMAPINFOHEADER ih;
    BMPRead(in, fh, ih, inPath.c_str());
    const int W = ih.biWidth, H = ih.biHeight;
    if (!in || W <= 0 || H <= 0 || ih.biBitCount != 24 || ih.biCompression != 0) {
        cerr << "Invalid or unsupported image: " << inPath
             << " (need valid uncompressed 24-bit RGB BMP, got " << W << "x" << H
             << ", " << ih.biBitCount << "-bit, compression=" << ih.biCompression << ")" << endl;
        FreeImage(in);
        return;
    }

    const size_t N = (size_t)W * H;
    const string resStr = to_string(W) + "x" + to_string(H);
    cout << "\n========================================================================" << endl;
    cout << "Dataset " << ds << ": " << inPath << " (" << resStr << ", " << N << " px)" << endl;
    cout << "==========================================================================" << endl;

    RGBTRIPLE** out = AllocImage(W, H);
    vector<float> rawI(N), tmpT(N), smoothI(N);
    vector<float> tmpX(N), tmpY(N), diffX(N), diffY(N), diffXY(N);
    vector<float> Hmap(N);

    vector<HarrisPoint> ptsThrStl, ptsSortedStl, ptsFinalStl;
    tbb::concurrent_vector<HarrisPoint> ptsThrTbb, ptsSortedTbb, ptsFinalTbb;

    StepTimes tS1, tS2, tS3, tS41_stl, tS41_tbb, tS42_stl, tS42_tbb, tS43_stl, tS43_tbb, tS5;

    auto logStep = [&](const string& stepId, const string& stepName, const string& bkName, const string& cont, int th, double avgMs, double baseSeqMs, bool ok) {
        double sp = (avgMs > 0.0) ? (baseSeqMs / avgMs) : 0.0;
        double ep = sp / th;
        cout << "  avg: " << fixed << setprecision(4) << avgMs
             << " ms, Sp: " << setprecision(3) << sp
             << ", Ep: " << ep
             << (ok ? "" : "  <-- MISMATCH") << endl;

        csv61 << ds << ',' << '"' << inPath << '"' << ',' << '"' << resStr << '"' << ','
              << stepId << ',' << '"' << stepName << '"' << ','
              << bkName << ',' << cont << ',' << th << ','
              << fixed << setprecision(4) << avgMs << ',' << sp << ',' << ep << ','
              << (ok ? "OK" : "FAIL") << '\n';
        csv61.flush();
    };

    // Шаг 1: Яркость + сглаживание Гаусса
    cout << "\n--- Step 1: Grayscale + Gaussian 2x1D ---" << endl;
    {
        cout << "Step1 Seq\t\t" << flush;
        tS1.seq = Measure(Backend::Seq, 1, runs, [&] { Step1Seq(in, W, H, gKer, rawI, tmpT, smoothI); });
        vector<float> refSmooth = smoothI;
        logStep("Step1", "Grayscale + Gaussian", "Seq", "None", 1, tS1.seq, tS1.seq, true);

        for (int th = 2; th <= 4; th++) {
            cout << "Step1 OpenMP [" << th << " th]\t" << flush;
            tS1.omp[th] = Measure(Backend::Omp, th, runs, [&] { Step1Omp(in, W, H, gKer, rawI, tmpT, smoothI); });
            logStep("Step1", "Grayscale + Gaussian", "OpenMP", "None", th, tS1.omp[th], tS1.seq,
                    CheckFloatVecEqual(smoothI, refSmooth));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step1 oneTBB [" << th << " th]\t" << flush;
            tS1.tbb[th] = Measure(Backend::Tbb, th, runs, [&] { Step1Tbb(in, W, H, gKer, rawI, tmpT, smoothI); });
            logStep("Step1", "Grayscale + Gaussian", "oneTBB", "None", th, tS1.tbb[th], tS1.seq,
                    CheckFloatVecEqual(smoothI, refSmooth));
        }
        smoothI = std::move(refSmooth);
    }

    // Шаг 2: Градиенты 1-го и 2-го порядка
    cout << "\n--- Step 2: Gradients (DiffX, DiffY, DiffXY) ---" << endl;
    {
        cout << "Step2 Seq\t\t" << flush;
        tS2.seq = Measure(Backend::Seq, 1, runs, [&] { Step2Seq(W, H, smoothI, tmpX, tmpY, diffX, diffY, diffXY); });
        vector<float> refDX = diffX, refDY = diffY, refDXY = diffXY;
        logStep("Step2", "Gradients", "Seq", "None", 1, tS2.seq, tS2.seq, true);

        for (int th = 2; th <= 4; th++) {
            cout << "Step2 OpenMP [" << th << " th]\t" << flush;
            tS2.omp[th] = Measure(Backend::Omp, th, runs, [&] { Step2Omp(W, H, smoothI, tmpX, tmpY, diffX, diffY, diffXY); });
            bool ok = CheckFloatVecEqual(diffX, refDX) && CheckFloatVecEqual(diffY, refDY) && CheckFloatVecEqual(diffXY, refDXY);
            logStep("Step2", "Gradients", "OpenMP", "None", th, tS2.omp[th], tS2.seq, ok);
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step2 oneTBB [" << th << " th]\t" << flush;
            tS2.tbb[th] = Measure(Backend::Tbb, th, runs, [&] { Step2Tbb(W, H, smoothI, tmpX, tmpY, diffX, diffY, diffXY); });
            bool ok = CheckFloatVecEqual(diffX, refDX) && CheckFloatVecEqual(diffY, refDY) && CheckFloatVecEqual(diffXY, refDXY);
            logStep("Step2", "Gradients", "oneTBB", "None", th, tS2.tbb[th], tS2.seq, ok);
        }
        diffX = std::move(refDX);
        diffY = std::move(refDY);
        diffXY = std::move(refDXY);
    }

    // Шаг 3: Функция отклика угла R
    cout << "\n--- Step 3: Harris Response R ---" << endl;
    {
        cout << "Step3 Seq\t\t" << flush;
        tS3.seq = Measure(Backend::Seq, 1, runs, [&] { Step3Seq(W, H, diffX, diffY, diffXY, Hmap); });
        vector<float> refH = Hmap;
        logStep("Step3", "Harris Response R", "Seq", "None", 1, tS3.seq, tS3.seq, true);

        for (int th = 2; th <= 4; th++) {
            cout << "Step3 OpenMP [" << th << " th]\t" << flush;
            tS3.omp[th] = Measure(Backend::Omp, th, runs, [&] { Step3Omp(W, H, diffX, diffY, diffXY, Hmap); });
            logStep("Step3", "Harris Response R", "OpenMP", "None", th, tS3.omp[th], tS3.seq,
                    CheckFloatVecEqual(Hmap, refH));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step3 oneTBB [" << th << " th]\t" << flush;
            tS3.tbb[th] = Measure(Backend::Tbb, th, runs, [&] { Step3Tbb(W, H, diffX, diffY, diffXY, Hmap); });
            logStep("Step3", "Harris Response R", "oneTBB", "None", th, tS3.tbb[th], tS3.seq,
                    CheckFloatVecEqual(Hmap, refH));
        }
        Hmap = std::move(refH);
    }

    // Шаг 4.1: Порог threshold и сбор HarrisPoints
    cout << "\n--- Step 4.1: Threshold & Collect HarrisPoints ---" << endl;
    vector<HarrisPoint> refThrSorted;
    {
        cout << "Step4.1 Seq (STL)\t\t" << flush;
        tS41_stl.seq = Measure(Backend::Seq, 1, runs, [&] { Step4_1SeqStl(W, H, Hmap, kf, ptsThrStl); });
        tS41_tbb.seq = tS41_stl.seq;
        refThrSorted = ptsThrStl;
        sort(refThrSorted.begin(), refThrSorted.end(), HarrisPointDesc());
        logStep("Step4_1", "Threshold & Collect", "Seq", "STL", 1, tS41_stl.seq, tS41_stl.seq, true);

        for (int th = 2; th <= 4; th++) {
            cout << "Step4.1 OpenMP STL [" << th << " th]\t" << flush;
            tS41_stl.omp[th] = Measure(Backend::Omp, th, runs, [&] { Step4_1OmpStl(W, H, Hmap, kf, ptsThrStl); });
            logStep("Step4_1", "Threshold & Collect", "OpenMP", "STL", th, tS41_stl.omp[th], tS41_stl.seq,
                    CheckPointsEqual(ptsThrStl, refThrSorted));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step4.1 oneTBB STL [" << th << " th]\t" << flush;
            tS41_stl.tbb[th] = Measure(Backend::Tbb, th, runs, [&] { Step4_1TbbStl(W, H, Hmap, kf, ptsThrStl); });
            logStep("Step4_1", "Threshold & Collect", "oneTBB", "STL", th, tS41_stl.tbb[th], tS41_stl.seq,
                    CheckPointsEqual(ptsThrStl, refThrSorted));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step4.1 OpenMP TBBVec [" << th << " th]\t" << flush;
            tS41_tbb.omp[th] = Measure(Backend::Omp, th, runs, [&] { Step4_1OmpTbbVec(W, H, Hmap, kf, ptsThrTbb); });
            logStep("Step4_1", "Threshold & Collect", "OpenMP", "TBBVec", th, tS41_tbb.omp[th], tS41_stl.seq,
                    CheckPointsEqual(ptsThrTbb, refThrSorted));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step4.1 oneTBB TBBVec [" << th << " th]\t" << flush;
            tS41_tbb.tbb[th] = Measure(Backend::Tbb, th, runs, [&] { Step4_1TbbTbbVec(W, H, Hmap, kf, ptsThrTbb); });
            logStep("Step4_1", "Threshold & Collect", "oneTBB", "TBBVec", th, tS41_tbb.tbb[th], tS41_stl.seq,
                    CheckPointsEqual(ptsThrTbb, refThrSorted));
        }

        Step4_1SeqStl(W, H, Hmap, kf, ptsThrStl);
        ptsThrTbb.assign(ptsThrStl.begin(), ptsThrStl.end());
        cout << "  points above threshold: " << ptsThrStl.size() << endl;
    }

    // Шаг 4.2: Сортировка HarrisPoints по убыванию R
    cout << "\n--- Step 4.2: Sort HarrisPoints ---" << endl;
    {
        cout << "Step4.2 Seq (STL)\t\t" << flush;
        tS42_stl.seq = Measure(Backend::Seq, 1, runs,
            [&] { Step4_2Seq(ptsSortedStl); },
            [&] { ptsSortedStl = ptsThrStl; });
        tS42_tbb.seq = tS42_stl.seq;
        logStep("Step4_2", "Sort HarrisPoints", "Seq", "STL", 1, tS42_stl.seq, tS42_stl.seq, true);

        for (int th = 2; th <= 4; th++) {
            cout << "Step4.2 OpenMP STL [" << th << " th]\t" << flush;
            tS42_stl.omp[th] = Measure(Backend::Omp, th, runs,
                [&] { Step4_2Omp(ptsSortedStl); },
                [&] { ptsSortedStl = ptsThrStl; });
            logStep("Step4_2", "Sort HarrisPoints", "OpenMP", "STL", th, tS42_stl.omp[th], tS42_stl.seq,
                    CheckPointsSortedEqual(ptsSortedStl, refThrSorted));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step4.2 oneTBB STL [" << th << " th]\t" << flush;
            tS42_stl.tbb[th] = Measure(Backend::Tbb, th, runs,
                [&] { Step4_2Tbb(ptsSortedStl); },
                [&] { ptsSortedStl = ptsThrStl; });
            logStep("Step4_2", "Sort HarrisPoints", "oneTBB", "STL", th, tS42_stl.tbb[th], tS42_stl.seq,
                    CheckPointsSortedEqual(ptsSortedStl, refThrSorted));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step4.2 OpenMP TBBVec [" << th << " th]\t" << flush;
            tS42_tbb.omp[th] = Measure(Backend::Omp, th, runs,
                [&] { Step4_2Omp(ptsSortedTbb); },
                [&] { ptsSortedTbb = ptsThrTbb; });
            logStep("Step4_2", "Sort HarrisPoints", "OpenMP", "TBBVec", th, tS42_tbb.omp[th], tS42_stl.seq,
                    CheckPointsSortedEqual(ptsSortedTbb, refThrSorted));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step4.2 oneTBB TBBVec [" << th << " th]\t" << flush;
            tS42_tbb.tbb[th] = Measure(Backend::Tbb, th, runs,
                [&] { Step4_2Tbb(ptsSortedTbb); },
                [&] { ptsSortedTbb = ptsThrTbb; });
            logStep("Step4_2", "Sort HarrisPoints", "oneTBB", "TBBVec", th, tS42_tbb.tbb[th], tS42_stl.seq,
                    CheckPointsSortedEqual(ptsSortedTbb, refThrSorted));
        }

        ptsSortedStl = ptsThrStl;
        Step4_2Seq(ptsSortedStl);
        ptsSortedTbb.assign(ptsSortedStl.begin(), ptsSortedStl.end());
    }

    // Шаг 4.3: Отсечение точек в радиусе rang
    cout << "\n--- Step 4.3: NMS Suppression (rang=" << rang << ") ---" << endl;
    vector<HarrisPoint> refFinalSorted;
    {
        cout << "Step4.3 Seq (STL)\t\t" << flush;
        tS43_stl.seq = Measure(Backend::Seq, 1, runs, [&] { Step4_3SeqStl(ptsSortedStl, rang, ptsFinalStl); });
        tS43_tbb.seq = tS43_stl.seq;
        refFinalSorted = ptsFinalStl;
        sort(refFinalSorted.begin(), refFinalSorted.end(), HarrisPointDesc());
        logStep("Step4_3", "NMS Suppression", "Seq", "STL", 1, tS43_stl.seq, tS43_stl.seq, true);

        for (int th = 2; th <= 4; th++) {
            cout << "Step4.3 OpenMP STL [" << th << " th]\t" << flush;
            tS43_stl.omp[th] = Measure(Backend::Omp, th, runs, [&] { Step4_3OmpStl(ptsSortedStl, rang, ptsFinalStl); });
            logStep("Step4_3", "NMS Suppression", "OpenMP", "STL", th, tS43_stl.omp[th], tS43_stl.seq,
                    CheckPointsEqual(ptsFinalStl, refFinalSorted));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step4.3 oneTBB STL [" << th << " th]\t" << flush;
            tS43_stl.tbb[th] = Measure(Backend::Tbb, th, runs, [&] { Step4_3TbbStl(ptsSortedStl, rang, ptsFinalStl); });
            logStep("Step4_3", "NMS Suppression", "oneTBB", "STL", th, tS43_stl.tbb[th], tS43_stl.seq,
                    CheckPointsEqual(ptsFinalStl, refFinalSorted));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step4.3 OpenMP TBBVec [" << th << " th]\t" << flush;
            tS43_tbb.omp[th] = Measure(Backend::Omp, th, runs, [&] { Step4_3OmpTbbVec(ptsSortedTbb, rang, ptsFinalTbb); });
            logStep("Step4_3", "NMS Suppression", "OpenMP", "TBBVec", th, tS43_tbb.omp[th], tS43_stl.seq,
                    CheckPointsEqual(ptsFinalTbb, refFinalSorted));
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step4.3 oneTBB TBBVec [" << th << " th]\t" << flush;
            tS43_tbb.tbb[th] = Measure(Backend::Tbb, th, runs, [&] { Step4_3TbbTbbVec(ptsSortedTbb, rang, ptsFinalTbb); });
            logStep("Step4_3", "NMS Suppression", "oneTBB", "TBBVec", th, tS43_tbb.tbb[th], tS43_stl.seq,
                    CheckPointsEqual(ptsFinalTbb, refFinalSorted));
        }

        Step4_3SeqStl(ptsSortedStl, rang, ptsFinalStl);
        ptsFinalTbb.assign(ptsFinalStl.begin(), ptsFinalStl.end());
        cout << "  final keypoints after NMS: " << ptsFinalStl.size() << endl;
    }

    // Шаг 5: Визуализация особых точек
    cout << "\n--- Step 5: Visualization (rang=" << VIS_RANG << ") ---" << endl;
    vector<RGBTRIPLE> refVis;
    {
        cout << "Step5 Seq\t\t" << flush;
        tS5.seq = Measure(Backend::Seq, 1, runs, [&] { Step5Seq(in, out, W, H, ptsFinalStl, VIS_RANG); });
        refVis.assign(out[0], out[0] + N);
        logStep("Step5", "Visualization", "Seq", "None", 1, tS5.seq, tS5.seq, true);

        for (int th = 2; th <= 4; th++) {
            cout << "Step5 OpenMP [" << th << " th]\t" << flush;
            tS5.omp[th] = Measure(Backend::Omp, th, runs, [&] { Step5Omp(in, out, W, H, ptsFinalStl, VIS_RANG); });
            logStep("Step5", "Visualization", "OpenMP", "None", th, tS5.omp[th], tS5.seq,
                    MaxAbsDiffImage(out, refVis, N) == 0);
        }
        for (int th = 2; th <= 4; th++) {
            cout << "Step5 oneTBB [" << th << " th]\t" << flush;
            tS5.tbb[th] = Measure(Backend::Tbb, th, runs, [&] { Step5Tbb(in, out, W, H, ptsFinalStl, VIS_RANG); });
            logStep("Step5", "Visualization", "oneTBB", "None", th, tS5.tbb[th], tS5.seq,
                    MaxAbsDiffImage(out, refVis, N) == 0);
        }
    }

    const size_t ptsAfterThrCount = refThrSorted.size();
    const size_t ptsFinalCount = refFinalSorted.size();

    // Выбор лучшей реализации (OpenMP / Intel oneTBB) на каждом функциональном блоке для Таблицы 6.2
    BestPlan bestStl[5], bestTbbVec[5];
    for (int th = 2; th <= 4; th++) {
        bestStl[th] = BuildBestPlan(tS1, tS2, tS3, tS41_stl, tS42_stl, tS43_stl, tS5, th);
        bestTbbVec[th] = BuildBestPlan(tS1, tS2, tS3, tS41_tbb, tS42_tbb, tS43_tbb, tS5, th);
    }

    // Сохранение и сквозная проверка выходных BMP (output_X_var.bmp) по Заданию 6.1
    auto saveOut = [&](const string& var, bool checkRef, const string& note = "") {
        string path = "output_" + to_string(ds) + "_" + var + ".bmp";
        bool written = BMPWrite(out, W, H, path.c_str());
        bool ok = !checkRef || (MaxAbsDiffImage(out, refVis, N) == 0);
        cout << "  saved: " << path;
        if (!written) cout << " [WRITE ERROR]";
        else if (checkRef) cout << (ok ? " [OK]" : " [MISMATCH]");
        if (!note.empty()) cout << " (" << note << ")";
        cout << endl;
    };

    cout << "\n--- Saving & verifying output images (Dataset " << ds << ") ---" << endl;
    Step5Seq(in, out, W, H, refFinalSorted, VIS_RANG);
    saveOut("seq", false, "ref, " + to_string(ptsFinalCount) + " pts");

    const BestPlan allOmpPlan = MakeUniformPlan(Backend::Omp, "All:OMP");
    const BestPlan allTbbPlan = MakeUniformPlan(Backend::Tbb, "All:TBB");

    RunPipelineStl(allOmpPlan, 4, in, out, W, H, rang, kf, gKer, rawI, tmpT, smoothI, tmpX, tmpY, diffX, diffY, diffXY, Hmap, ptsThrStl, ptsFinalStl);
    saveOut("omp_stl", true);

    RunPipelineTbbVec(allOmpPlan, 4, in, out, W, H, rang, kf, gKer, rawI, tmpT, smoothI, tmpX, tmpY, diffX, diffY, diffXY, Hmap, ptsThrTbb, ptsFinalTbb);
    saveOut("omp_tbbvec", true);

    RunPipelineStl(allTbbPlan, 4, in, out, W, H, rang, kf, gKer, rawI, tmpT, smoothI, tmpX, tmpY, diffX, diffY, diffXY, Hmap, ptsThrStl, ptsFinalStl);
    saveOut("tbb_stl", true);

    RunPipelineTbbVec(allTbbPlan, 4, in, out, W, H, rang, kf, gKer, rawI, tmpT, smoothI, tmpX, tmpY, diffX, diffY, diffXY, Hmap, ptsThrTbb, ptsFinalTbb);
    saveOut("tbb_tbbvec", true);

    RunPipelineStl(bestStl[4], 4, in, out, W, H, rang, kf, gKer, rawI, tmpT, smoothI, tmpX, tmpY, diffX, diffY, diffXY, Hmap, ptsThrStl, ptsFinalStl);
    saveOut("best_stl", true, bestStl[4].desc);

    RunPipelineTbbVec(bestTbbVec[4], 4, in, out, W, H, rang, kf, gKer, rawI, tmpT, smoothI, tmpX, tmpY, diffX, diffY, diffXY, Hmap, ptsThrTbb, ptsFinalTbb);
    saveOut("best_tbbvec", true, bestTbbVec[4].desc);

    // Таблица 6.2: Суммарное время формирования карты особых точек
    cout << "\n--- Table 6.2 Summary (Dataset " << ds << ", " << resStr << ") ---" << endl;
    const double seqTotal = tS1.seq + tS2.seq + tS3.seq + tS41_stl.seq + tS42_stl.seq + tS43_stl.seq + tS5.seq;

    auto logTotal = [&](const string& implId, const string& implName, int th, double totMs, const string& stepBackends, bool showPlan = false) {
        double sp = (totMs > 0.0) ? (seqTotal / totMs) : 0.0;
        double ep = sp / th;
        cout << "  " << left << setw(46) << implName << right
             << " [" << th << " th]: "
             << fixed << setprecision(4) << setw(10) << totMs << " ms, Sp="
             << setprecision(3) << setw(6) << sp << ", Ep=" << setw(5) << ep;
        if (showPlan) cout << "  [" << stepBackends << "]";
        cout << endl;

        csv62 << ds << ',' << '"' << inPath << '"' << ',' << '"' << resStr << '"' << ','
              << implId << ',' << '"' << implName << '"' << ',' << th << ','
              << fixed << setprecision(4) << totMs << ',' << sp << ',' << ep << ','
              << ptsAfterThrCount << ',' << ptsFinalCount << ','
              << '"' << stepBackends << '"' << '\n';
        csv62.flush();
    };

    logTotal("Seq", "Sequential", 1, seqTotal, "All:Seq");

    for (int th = 2; th <= 4; th++) {
        double tot = tS1.omp[th] + tS2.omp[th] + tS3.omp[th] + tS41_stl.omp[th] + tS42_stl.omp[th] + tS43_stl.omp[th] + tS5.omp[th];
        logTotal("OpenMP_STL", "OpenMP (Step 4: STL vector)", th, tot, "All:OMP");
    }
    for (int th = 2; th <= 4; th++) {
        double tot = tS1.omp[th] + tS2.omp[th] + tS3.omp[th] + tS41_tbb.omp[th] + tS42_tbb.omp[th] + tS43_tbb.omp[th] + tS5.omp[th];
        logTotal("OpenMP_TBBVec", "OpenMP (Step 4: oneTBB conc_vec)", th, tot, "All:OMP");
    }
    for (int th = 2; th <= 4; th++) {
        double tot = tS1.tbb[th] + tS2.tbb[th] + tS3.tbb[th] + tS41_stl.tbb[th] + tS42_stl.tbb[th] + tS43_stl.tbb[th] + tS5.tbb[th];
        logTotal("oneTBB_STL", "Intel oneTBB (Step 4: STL vector)", th, tot, "All:TBB");
    }
    for (int th = 2; th <= 4; th++) {
        double tot = tS1.tbb[th] + tS2.tbb[th] + tS3.tbb[th] + tS41_tbb.tbb[th] + tS42_tbb.tbb[th] + tS43_tbb.tbb[th] + tS5.tbb[th];
        logTotal("oneTBB_TBBVec", "Intel oneTBB (Step 4: oneTBB conc_vec)", th, tot, "All:TBB");
    }
    // Лучшее из Intel oneTBB и OpenMP (по каждому функциональному блоку из Таблицы 6.1)
    for (int th = 2; th <= 4; th++) {
        logTotal("Best_STL", "Best of OpenMP/oneTBB (Step 4: STL vector)", th, bestStl[th].totalMs, bestStl[th].desc, true);
    }
    for (int th = 2; th <= 4; th++) {
        logTotal("Best_TBBVec", "Best of OpenMP/oneTBB (Step 4: oneTBB conc_vec)", th, bestTbbVec[th].totalMs, bestTbbVec[th].desc, true);
    }

    FreeImage(out);
    FreeImage(in);
}

int main(int argc, char** argv) {
    int   runs = (argc > 1) ? atoi(argv[1]) : 10;
    int   rang = (argc > 2) ? atoi(argv[2]) : 20;
    float kf   = (argc > 3) ? (float)atof(argv[3]) : 0.70f;
    if (runs < 1) runs = 1;
    if (rang < 2 * VIS_RANG + 1) {
        cerr << "Warning: rang=" << rang << " is too small for non-overlapping "
             << (2 * VIS_RANG + 1) << "x" << (2 * VIS_RANG + 1)
             << " markers (manual requires rang >= 20); using default rang=20" << endl;
        rang = 20;
    }
    if (kf <= 0.0f || kf >= 1.0f) kf = 0.70f;

    cout << "Lab 6: Harris Corner Detector (OpenMP + Intel oneTBB)" << endl;
    cout << "Runs: " << runs << ", rang: " << rang << ", kf: " << fixed << setprecision(2) << kf << ", k: " << HARRIS_K << ", Gauss Ksize: " << (2 * GAUSS_RAD + 1) << endl;
    cout << "OpenMP max threads: " << omp_get_max_threads() << ", oneTBB default threads: " << tbb::info::default_concurrency() << endl;

    ofstream csv61("results_6_1.csv");
    ofstream csv62("results_6_2.csv");
    if (!csv61.is_open() || !csv62.is_open()) {
        cerr << "Cannot open output CSV files" << endl;
        return 1;
    }

    csv61 << "Dataset,Image,Resolution,StepId,StepName,Backend,Container,Threads,Time_ms,Speedup,Efficiency,Check\n";
    csv62 << "Dataset,Image,Resolution,ImplId,Implementation,Threads,Total_ms,Speedup,Efficiency,PtsAfterThr,PtsFinal,StepBackends\n";

    vector<float> gKer = BuildGaussKernel1D(GAUSS_RAD, GAUSS_RAD * 0.5);

    for (int ds = 1; ds <= 3; ds++) {
        RunDataset(ds, "input_" + to_string(ds) + ".bmp", runs, rang, kf, gKer, csv61, csv62);
    }

    csv61.close();
    csv62.close();
    cout << "\nResults written to results_6_1.csv and results_6_2.csv" << endl;
    return 0;
}
