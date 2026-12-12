// Использование: 5.1 [runs] [ksize_5_1]
// runs - число запусков на серию в задании 5.2 (по умолчанию 10, по методичке >= 7)
// ksize_5_1 - размер ядра для задания 5.1 по input.bmp (по умолчанию 9)
//
// Задание 5.1: если найден input.bmp, применяет все реализации (Gauss/Mean, Classic/Fast,
// seq/OpenMP/oneTBB) и сохраняет output_<alg>_<var>.bmp.
// Задание 5.2: прогоняет сетку Таблицы 5.1 по input_1.bmp .. input_4.bmp (Ksize = 5, 9, 13;
// потоки 2, 3, 4) для фильтра Гаусса и среднеарифметического фильтра, сохраняет примеры
// output_<ds>_<alg>.bmp, а также results_5_gauss.csv и results_5_mean.csv.

#include <iostream>
#include <fstream>
#include <vector>
#include <string>
#include <functional>
#include <algorithm>
#include <iomanip>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <cmath>
#include <omp.h>
#include <tbb/tbb.h>
#include "bmp.h"

using namespace std;

static constexpr double PI_VAL = 3.14159265358979323846;

// MARK: Вспомогательные структуры и функции
struct PixelD {
    double r, g, b;
};

template <typename T>
static T** Alloc2D(int W, int H) {
    T** m = new T*[H];
    m[0] = new T[(size_t)W * H];
    for (int y = 1; y < H; y++)
        m[y] = m[0] + (size_t)y * W;
    return m;
}

template <typename T>
static void Free2D(T** m) {
    if (!m) return;
    delete[] m[0];
    delete[] m;
}

static inline int ClampCoord(int v, int hi) {
    return (v < 0) ? 0 : (v > hi ? hi : v);
}

static inline uint8_t ClampU8(double v) {
    if (v <= 0.0) return 0;
    if (v >= 255.0) return 255;
    return (uint8_t)(v + 0.5);
}

static int MaxAbsDiff(RGBTRIPLE** img, const vector<RGBTRIPLE>& ref, size_t pixels) {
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

// MARK: Ядра фильтра Гаусса (2D и 1D)
static vector<double> BuildGaussKernel2D(int R, double sigma) {
    int K = 2 * R + 1;
    vector<double> kern((size_t)K * K);
    double denom = 2.0 * sigma * sigma;
    double normC = 1.0 / (2.0 * PI_VAL * sigma * sigma);
    double sum = 0.0;
    for (int dy = -R; dy <= R; dy++) {
        for (int dx = -R; dx <= R; dx++) {
            double cf = normC * exp(-(double)(dx * dx + dy * dy) / denom);
            kern[(size_t)(dy + R) * K + (dx + R)] = cf;
            sum += cf;
        }
    }
    double invSum = 1.0 / sum;
    for (double& v : kern) v *= invSum;
    return kern;
}

static vector<double> BuildGaussKernel1D(int R, double sigma) {
    int K = 2 * R + 1;
    vector<double> kern(K);
    double denom = 2.0 * sigma * sigma;
    double normC = 1.0 / (sqrt(2.0 * PI_VAL) * sigma);
    double sum = 0.0;
    for (int dx = -R; dx <= R; dx++) {
        double cf = normC * exp(-(double)(dx * dx) / denom);
        kern[dx + R] = cf;
        sum += cf;
    }
    double invSum = 1.0 / sum;
    for (double& v : kern) v *= invSum;
    return kern;
}

// MARK: 1. Фильтр Гаусса — классический (2D-свёртка)
static void GaussClassicRow(RGBTRIPLE** in, RGBTRIPLE** out, int W, int H, int R, int y, const double* kern) {
    const int K = 2 * R + 1;
    const bool innerY = (y >= R && y < H - R);
    RGBTRIPLE* dstRow = out[y];

    for (int x = 0; x < W; x++) {
        double sR = 0.0, sG = 0.0, sB = 0.0;
        if (innerY && x >= R && x < W - R) {
            for (int dy = -R; dy <= R; dy++) {
                const RGBTRIPLE* srcRow = in[y + dy] + (x - R);
                const double* kRow = kern + (size_t)(dy + R) * K;
                for (int kx = 0; kx < K; kx++) {
                    double w = kRow[kx];
                    sR += srcRow[kx].rgbtRed   * w;
                    sG += srcRow[kx].rgbtGreen * w;
                    sB += srcRow[kx].rgbtBlue  * w;
                }
            }
        } else {
            for (int dy = -R; dy <= R; dy++) {
                const RGBTRIPLE* srcRow = in[ClampCoord(y + dy, H - 1)];
                const double* kRow = kern + (size_t)(dy + R) * K;
                for (int dx = -R; dx <= R; dx++) {
                    const RGBTRIPLE& p = srcRow[ClampCoord(x + dx, W - 1)];
                    double w = kRow[dx + R];
                    sR += p.rgbtRed   * w;
                    sG += p.rgbtGreen * w;
                    sB += p.rgbtBlue  * w;
                }
            }
        }
        dstRow[x].rgbtRed   = ClampU8(sR);
        dstRow[x].rgbtGreen = ClampU8(sG);
        dstRow[x].rgbtBlue  = ClampU8(sB);
    }
}

/// Классический последовательный Гаусс
static void GaussClassicSeq(RGBTRIPLE** in, RGBTRIPLE** out, PixelD**, int W, int H, int R) {
    vector<double> kern = BuildGaussKernel2D(R, R * 0.5);
    for (int y = 0; y < H; y++)
        GaussClassicRow(in, out, W, H, R, y, kern.data());
}

/// Классический OMP Гаусс
static void GaussClassicOmp(RGBTRIPLE** in, RGBTRIPLE** out, PixelD**, int W, int H, int R) {
    vector<double> kern = BuildGaussKernel2D(R, R * 0.5);
#pragma omp parallel for schedule(static)
    for (int y = 0; y < H; y++)
        GaussClassicRow(in, out, W, H, R, y, kern.data());
}

/// Классический TBB Гаусс
static void GaussClassicTbb(RGBTRIPLE** in, RGBTRIPLE** out, PixelD**, int W, int H, int R) {
    vector<double> kern = BuildGaussKernel2D(R, R * 0.5);
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++)
            GaussClassicRow(in, out, W, H, R, y, kern.data());
    });
}

// MARK: 2. Фильтр Гаусса — быстрый (2x1D сепарабельный с транспонированием TMP[W][H])
static void GaussFastPass1Row(RGBTRIPLE** in, PixelD** tmp, int W, int R, int y, const double* kern1D) {
    const int K = 2 * R + 1;
    const RGBTRIPLE* srcRow = in[y];

    for (int x = 0; x < W; x++) {
        double sR = 0.0, sG = 0.0, sB = 0.0;
        if (x >= R && x < W - R) {
            const RGBTRIPLE* s = srcRow + (x - R);
            for (int k = 0; k < K; k++) {
                double w = kern1D[k];
                sR += s[k].rgbtRed   * w;
                sG += s[k].rgbtGreen * w;
                sB += s[k].rgbtBlue  * w;
            }
        } else {
            for (int dx = -R; dx <= R; dx++) {
                const RGBTRIPLE& p = srcRow[ClampCoord(x + dx, W - 1)];
                double w = kern1D[dx + R];
                sR += p.rgbtRed   * w;
                sG += p.rgbtGreen * w;
                sB += p.rgbtBlue  * w;
            }
        }
        tmp[x][y] = { sR, sG, sB };
    }
}

static void GaussFastPass2Row(PixelD** tmp, RGBTRIPLE** out, int H, int R, int x, const double* kern1D) {
    const int K = 2 * R + 1;
    const PixelD* tmpRow = tmp[x];

    for (int y = 0; y < H; y++) {
        double sR = 0.0, sG = 0.0, sB = 0.0;
        if (y >= R && y < H - R) {
            const PixelD* s = tmpRow + (y - R);
            for (int k = 0; k < K; k++) {
                double w = kern1D[k];
                sR += s[k].r * w;
                sG += s[k].g * w;
                sB += s[k].b * w;
            }
        } else {
            for (int dy = -R; dy <= R; dy++) {
                const PixelD& p = tmpRow[ClampCoord(y + dy, H - 1)];
                double w = kern1D[dy + R];
                sR += p.r * w;
                sG += p.g * w;
                sB += p.b * w;
            }
        }
        out[y][x].rgbtRed   = ClampU8(sR);
        out[y][x].rgbtGreen = ClampU8(sG);
        out[y][x].rgbtBlue  = ClampU8(sB);
    }
}

/// Быстрый последовательный Гаусс
static void GaussFastSeq(RGBTRIPLE** in, RGBTRIPLE** out, PixelD** tmp, int W, int H, int R) {
    vector<double> kern1D = BuildGaussKernel1D(R, R * 0.5);
    for (int y = 0; y < H; y++)
        GaussFastPass1Row(in, tmp, W, R, y, kern1D.data());
    for (int x = 0; x < W; x++)
        GaussFastPass2Row(tmp, out, H, R, x, kern1D.data());
}

/// Быстрый OMP Гаусс
static void GaussFastOmp(RGBTRIPLE** in, RGBTRIPLE** out, PixelD** tmp, int W, int H, int R) {
    vector<double> kern1D = BuildGaussKernel1D(R, R * 0.5);
#pragma omp parallel
    {
#pragma omp for schedule(static)
        for (int y = 0; y < H; y++)
            GaussFastPass1Row(in, tmp, W, R, y, kern1D.data());
#pragma omp for schedule(static)
        for (int x = 0; x < W; x++)
            GaussFastPass2Row(tmp, out, H, R, x, kern1D.data());
    }
}

/// Быстрый TBB Гаусс
static void GaussFastTbb(RGBTRIPLE** in, RGBTRIPLE** out, PixelD** tmp, int W, int H, int R) {
    vector<double> kern1D = BuildGaussKernel1D(R, R * 0.5);
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++)
            GaussFastPass1Row(in, tmp, W, R, y, kern1D.data());
    });
    tbb::parallel_for(tbb::blocked_range<int>(0, W), [&](const tbb::blocked_range<int>& r) {
        for (int x = r.begin(); x < r.end(); x++)
            GaussFastPass2Row(tmp, out, H, R, x, kern1D.data());
    });
}

// MARK: 3. Среднеарифметический фильтр — классический (2D-окно)
static void MeanClassicRow(RGBTRIPLE** in, RGBTRIPLE** out, int W, int H, int R, int y, double invArea) {
    const int K = 2 * R + 1;
    const bool innerY = (y >= R && y < H - R);
    RGBTRIPLE* dstRow = out[y];

    for (int x = 0; x < W; x++) {
        int sR = 0, sG = 0, sB = 0;
        if (innerY && x >= R && x < W - R) {
            for (int dy = -R; dy <= R; dy++) {
                const RGBTRIPLE* srcRow = in[y + dy] + (x - R);
                for (int kx = 0; kx < K; kx++) {
                    sR += srcRow[kx].rgbtRed;
                    sG += srcRow[kx].rgbtGreen;
                    sB += srcRow[kx].rgbtBlue;
                }
            }
        } else {
            for (int dy = -R; dy <= R; dy++) {
                const RGBTRIPLE* srcRow = in[ClampCoord(y + dy, H - 1)];
                for (int dx = -R; dx <= R; dx++) {
                    const RGBTRIPLE& p = srcRow[ClampCoord(x + dx, W - 1)];
                    sR += p.rgbtRed;
                    sG += p.rgbtGreen;
                    sB += p.rgbtBlue;
                }
            }
        }
        dstRow[x].rgbtRed   = ClampU8(sR * invArea);
        dstRow[x].rgbtGreen = ClampU8(sG * invArea);
        dstRow[x].rgbtBlue  = ClampU8(sB * invArea);
    }
}

/// Классический последовательный среднеарифметический
static void MeanClassicSeq(RGBTRIPLE** in, RGBTRIPLE** out, PixelD**, int W, int H, int R) {
    const int K = 2 * R + 1;
    const double invArea = 1.0 / (K * K);
    for (int y = 0; y < H; y++)
        MeanClassicRow(in, out, W, H, R, y, invArea);
}

/// Классический OMP среднеарифметический
static void MeanClassicOmp(RGBTRIPLE** in, RGBTRIPLE** out, PixelD**, int W, int H, int R) {
    const int K = 2 * R + 1;
    const double invArea = 1.0 / (K * K);
#pragma omp parallel for schedule(static)
    for (int y = 0; y < H; y++)
        MeanClassicRow(in, out, W, H, R, y, invArea);
}

/// Классический TBB среднеарифметический
static void MeanClassicTbb(RGBTRIPLE** in, RGBTRIPLE** out, PixelD**, int W, int H, int R) {
    const int K = 2 * R + 1;
    const double invArea = 1.0 / (K * K);
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++)
            MeanClassicRow(in, out, W, H, R, y, invArea);
    });
}

// MARK: 4. Среднеарифметический фильтр — быстрый (математическая рекурсия вдоль X)
static void MeanFastRow(RGBTRIPLE** in, RGBTRIPLE** out, int W, int H, int R, int y, double invArea) {
    const int K = 2 * R + 1;
    vector<const RGBTRIPLE*> rows(K);
    for (int dy = -R; dy <= R; dy++)
        rows[dy + R] = in[ClampCoord(y + dy, H - 1)];

    RGBTRIPLE* dstRow = out[y];

    // X = 0: расчёт суммы окна общим образом
    int sR = 0, sG = 0, sB = 0;
    for (int r = 0; r < K; r++) {
        const RGBTRIPLE* row = rows[r];
        for (int dx = -R; dx <= R; dx++) {
            const RGBTRIPLE& p = row[ClampCoord(dx, W - 1)];
            sR += p.rgbtRed;
            sG += p.rgbtGreen;
            sB += p.rgbtBlue;
        }
    }
    dstRow[0].rgbtRed   = ClampU8(sR * invArea);
    dstRow[0].rgbtGreen = ClampU8(sG * invArea);
    dstRow[0].rgbtBlue  = ClampU8(sB * invArea);

    // X > 0: вычитаем левый уходящий столбец KX1, прибавляем правый входящий столбец KX2
    for (int x = 1; x < W; x++) {
        int kx1 = x - R - 1;
        if (kx1 < 0) kx1 = 0;
        int kx2 = x + R;
        if (kx2 > W - 1) kx2 = W - 1;

        for (int r = 0; r < K; r++) {
            const RGBTRIPLE* row = rows[r];
            sR += (int)row[kx2].rgbtRed   - (int)row[kx1].rgbtRed;
            sG += (int)row[kx2].rgbtGreen - (int)row[kx1].rgbtGreen;
            sB += (int)row[kx2].rgbtBlue  - (int)row[kx1].rgbtBlue;
        }
        dstRow[x].rgbtRed   = ClampU8(sR * invArea);
        dstRow[x].rgbtGreen = ClampU8(sG * invArea);
        dstRow[x].rgbtBlue  = ClampU8(sB * invArea);
    }
}

/// Быстрый последовательный среднеарифметический
static void MeanFastSeq(RGBTRIPLE** in, RGBTRIPLE** out, PixelD**, int W, int H, int R) {
    const int K = 2 * R + 1;
    const double invArea = 1.0 / (K * K);
    for (int y = 0; y < H; y++)
        MeanFastRow(in, out, W, H, R, y, invArea);
}

/// Быстрый OMP среднеарифметический
static void MeanFastOmp(RGBTRIPLE** in, RGBTRIPLE** out, PixelD**, int W, int H, int R) {
    const int K = 2 * R + 1;
    const double invArea = 1.0 / (K * K);
#pragma omp parallel for schedule(static)
    for (int y = 0; y < H; y++)
        MeanFastRow(in, out, W, H, R, y, invArea);
}

/// Быстрый TBB среднеарифметический
static void MeanFastTbb(RGBTRIPLE** in, RGBTRIPLE** out, PixelD**, int W, int H, int R) {
    const int K = 2 * R + 1;
    const double invArea = 1.0 / (K * K);
    tbb::parallel_for(tbb::blocked_range<int>(0, H), [&](const tbb::blocked_range<int>& r) {
        for (int y = r.begin(); y < r.end(); y++)
            MeanFastRow(in, out, W, H, R, y, invArea);
    });
}

// MARK: Статистика замеров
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

static double Measure(Backend bk, int th, int runs, const function<void()>& fn) {
    vector<double> times;
    times.reserve(runs);
    if (bk == Backend::Seq) {
        for (int r = 0; r < runs; r++) {
            double t0 = omp_get_wtime();
            fn();
            times.push_back((omp_get_wtime() - t0) * 1000.0);
            cout << "+" << flush;
        }
    } else if (bk == Backend::Omp) {
        omp_set_num_threads(th);
#pragma omp parallel
        {}
        for (int r = 0; r < runs; r++) {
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
            for (int r = 0; r < runs; r++) {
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

// MARK: Описание реализаций и запуск тестов
using FilterFn = void (*)(RGBTRIPLE**, RGBTRIPLE**, PixelD**, int, int, int);

struct FilterImpl {
    string algCode; // gauss_classic / gauss_fast / mean_classic / mean_fast
    string varCode; // seq / omp / tbb
    string variant; // Classic / Fast
    string bkName; // Seq / OpenMP / oneTBB
    string label; // Читаемое имя для консоли и CSV
    Backend bk;
    bool isFast;
    FilterFn fn;
};

static const vector<FilterImpl> GAUSS_IMPLS = {
    { "gauss_classic", "seq", "Classic", "Seq",    "Gauss Classic (seq)",     Backend::Seq, false, GaussClassicSeq },
    { "gauss_classic", "omp", "Classic", "OpenMP", "Gauss Classic OpenMP",    Backend::Omp, false, GaussClassicOmp },
    { "gauss_classic", "tbb", "Classic", "oneTBB", "Gauss Classic oneTBB",    Backend::Tbb, false, GaussClassicTbb },
    { "gauss_fast",    "seq", "Fast",    "Seq",    "Gauss Fast 2x1D (seq)",   Backend::Seq, true,  GaussFastSeq    },
    { "gauss_fast",    "omp", "Fast",    "OpenMP", "Gauss Fast 2x1D OpenMP",  Backend::Omp, true,  GaussFastOmp    },
    { "gauss_fast",    "tbb", "Fast",    "oneTBB", "Gauss Fast 2x1D oneTBB",  Backend::Tbb, true,  GaussFastTbb    }
};

static const vector<FilterImpl> MEAN_IMPLS = {
    { "mean_classic", "seq", "Classic", "Seq",    "Mean Classic (seq)",       Backend::Seq, false, MeanClassicSeq },
    { "mean_classic", "omp", "Classic", "OpenMP", "Mean Classic OpenMP",      Backend::Omp, false, MeanClassicOmp },
    { "mean_classic", "tbb", "Classic", "oneTBB", "Mean Classic oneTBB",      Backend::Tbb, false, MeanClassicTbb },
    { "mean_fast",    "seq", "Fast",    "Seq",    "Mean Fast Rec (seq)",      Backend::Seq, true,  MeanFastSeq    },
    { "mean_fast",    "omp", "Fast",    "OpenMP", "Mean Fast Rec OpenMP",     Backend::Omp, true,  MeanFastOmp    },
    { "mean_fast",    "tbb", "Fast",    "oneTBB", "Mean Fast Rec oneTBB",     Backend::Tbb, true,  MeanFastTbb    }
};

// 5.1: input.bmp -> output_<alg>_<var>.bmp
static void RunTask51(const string& inPath, int ksize) {
    if (!ifstream(inPath, ios::binary)) {
        cout << "\n[SKIP] Task 5.1: " << inPath << " not found" << endl;
        return;
    }

    RGBTRIPLE** in = nullptr;
    BITMAPFILEHEADER fh;
    BITMAPINFOHEADER ih;
    BMPRead(in, fh, ih, inPath.c_str());
    const int W = ih.biWidth, H = ih.biHeight;
    if (W <= 0 || H <= 0 || ih.biBitCount != 24) {
        cerr << "Unsupported image: " << inPath << endl;
        FreeImage(in);
        return;
    }

    const int R = ksize / 2;
    RGBTRIPLE** out = AllocImage(W, H);
    PixelD** tmp = Alloc2D<PixelD>(H, W); // временное изображение TMP[W][H]: W строк длиной H

    cout << "\n=== Task 5.1: " << inPath << " (" << W << "x" << H << "), Ksize=" << ksize << " ===" << endl;

    auto runList = [&](const vector<FilterImpl>& list) {
        for (const auto& impl : list) {
            if (impl.bk == Backend::Seq) {
                impl.fn(in, out, tmp, W, H, R);
            } else if (impl.bk == Backend::Omp) {
                omp_set_num_threads(4);
                impl.fn(in, out, tmp, W, H, R);
            } else {
                tbb::global_control gc(tbb::global_control::max_allowed_parallelism, 4);
                tbb::task_arena arena(4);
                arena.execute([&] { impl.fn(in, out, tmp, W, H, R); });
            }
            string outPath = "output_" + impl.algCode + "_" + impl.varCode + ".bmp";
            BMPWrite(out, W, H, outPath.c_str());
            cout << "  saved: " << outPath << endl;
        }
    };

    runList(GAUSS_IMPLS);
    runList(MEAN_IMPLS);

    Free2D(tmp);
    FreeImage(out);
    FreeImage(in);
}

// Задание 5.2: прогон одного фильтра (Гаусс или Среднеарифметический) на одном НД
static void RunFilterOnDataset(int ds, const string& inPath, const string& resStr,
                               RGBTRIPLE** in, RGBTRIPLE** out, PixelD** tmp, int W, int H,
                               int runs, const string& title, const vector<FilterImpl>& impls,
                               int maxFastDiffAllowed, ofstream& csv) {
    cout << "\n--- Dataset " << ds << " (" << resStr << ") : " << title << " ---" << endl;

    const int radii[3] = { 2, 4, 6 }; // Ksize = 5, 9, 13
    const size_t pixels = (size_t)W * H;
    const size_t bytes  = pixels * sizeof(RGBTRIPLE);

    vector<RGBTRIPLE> refClassic[3], refFast[3];
    double tClassicSeq[3] = { 0.0, 0.0, 0.0 };
    double tFastSeq[3]    = { 0.0, 0.0, 0.0 };

    for (const auto& impl : impls) {
        int thMin = (impl.bk == Backend::Seq) ? 1 : 2;
        int thMax = (impl.bk == Backend::Seq) ? 1 : 4;
        for (int th = thMin; th <= thMax; th++) {
            for (int ri = 0; ri < 3; ri++) {
                int R = radii[ri], Ksize = 2 * R + 1;
                memset(out[0], 0, bytes);

                cout << impl.label;
                if (th > 1) cout << " [" << th << " threads]";
                cout << " Ksize=" << Ksize << "\t" << flush;

                double avg = Measure(impl.bk, th, runs, [&] { impl.fn(in, out, tmp, W, H, R); });

                bool ok = true;
                int diff = 0;
                if (!impl.isFast) {
                    if (impl.bk == Backend::Seq) {
                        tClassicSeq[ri] = avg;
                        refClassic[ri].assign(out[0], out[0] + pixels);
                    } else {
                        diff = MaxAbsDiff(out, refClassic[ri], pixels);
                        ok = (diff == 0);
                    }
                } else {
                    if (impl.bk == Backend::Seq) {
                        tFastSeq[ri] = avg;
                        refFast[ri].assign(out[0], out[0] + pixels);
                        diff = MaxAbsDiff(out, refClassic[ri], pixels);
                        ok = (diff <= maxFastDiffAllowed);
                    } else {
                        diff = MaxAbsDiff(out, refFast[ri], pixels);
                        ok = (diff == 0);
                    }
                }

                double baseOwn = impl.isFast ? tFastSeq[ri] : tClassicSeq[ri];
                double spOwn   = (avg > 0.0) ? (baseOwn / avg) : 0.0;
                double spVsCls = (avg > 0.0) ? (tClassicSeq[ri] / avg) : 0.0;

                // Сохраняем примеры обработанных изображений для Ksize = 9 (ri == 1)
                if (ri == 1 && impl.bk == Backend::Seq) {
                    string outPath = "output_" + to_string(ds) + "_" + impl.algCode + ".bmp";
                    BMPWrite(out, W, H, outPath.c_str());
                    cout << "  saved: " << outPath << endl;
                }

                cout << "  avg: " << fixed << setprecision(3) << avg << " ms, Sp: " << spOwn << ", Sp(vs Classic): " << spVsCls << (ok ? "" : ("  <-- MISMATCH (maxDiff=" + to_string(diff) + ")")) << endl;

                csv << ds << ',' << '"' << inPath << '"' << ',' << '"' << resStr << '"' << ','
                    << impl.variant << ',' << impl.bkName << ',' << '"' << impl.label << '"' << ','
                    << th << ',' << Ksize << ','
                    << fixed << setprecision(4) << avg << ',' << spOwn << ',' << spVsCls << ','
                    << (ok ? "OK" : "FAIL") << '\n';
                csv.flush();
            }
        }
    }
}

static void RunDataset(int ds, const string& inPath, int runs, ofstream& csvGauss, ofstream& csvMean) {
    if (!ifstream(inPath, ios::binary)) {
        cout << "\n[SKIP] Dataset " << ds << ": " << inPath << " not found" << endl;
        return;
    }

    RGBTRIPLE** in = nullptr;
    BITMAPFILEHEADER fh;
    BITMAPINFOHEADER ih;
    BMPRead(in, fh, ih, inPath.c_str());
    const int W = ih.biWidth, H = ih.biHeight;
    if (W <= 0 || H <= 0 || ih.biBitCount != 24) {
        cerr << "Unsupported image: " << inPath << endl;
        FreeImage(in);
        return;
    }

    const string resStr = to_string(W) + "x" + to_string(H);
    cout << "\n=== Dataset " << ds << ": " << inPath << " (" << resStr << ") ===" << endl;

    RGBTRIPLE** out = AllocImage(W, H);
    PixelD** tmp    = Alloc2D<PixelD>(H, W); // TMP[W][H]

    RunFilterOnDataset(ds, inPath, resStr, in, out, tmp, W, H, runs, "Gaussian Filter (Classic 2D & Fast 2x1D)", GAUSS_IMPLS, 1, csvGauss);
    RunFilterOnDataset(ds, inPath, resStr, in, out, tmp, W, H, runs, "Mean Filter (Classic 2D & Fast Recursive)", MEAN_IMPLS, 0, csvMean);

    Free2D(tmp);
    FreeImage(out);
    FreeImage(in);
}

int main(int argc, char** argv) {
    int runs    = (argc > 1) ? atoi(argv[1]) : 10;
    int ksize51 = (argc > 2) ? atoi(argv[2]) : 9;
    if (runs < 1) runs = 1;
    if (ksize51 < 3 || ksize51 % 2 == 0) ksize51 = 9;

    cout << "Runs: " << runs << ", Task 5.1 Ksize: " << ksize51 << ", OpenMP max threads: " << omp_get_max_threads() << ", oneTBB default threads: " << tbb::info::default_concurrency() << endl;

    // Задание 5.1 (если в папке есть input.bmp)
    RunTask51("input.bmp", ksize51);

    // Задание 5.2 (input_1.bmp .. input_4.bmp)
    ofstream csvGauss("results_5_gauss.csv");
    ofstream csvMean("results_5_mean.csv");
    if (!csvGauss.is_open() || !csvMean.is_open()) {
        cerr << "Cannot open output CSV files" << endl;
        return 1;
    }
    const char* header = "Dataset,Image,Resolution,Variant,Backend,Algorithm,Threads,Ksize,Time_ms,Speedup,Speedup_vs_Classic,Check\n";
    csvGauss << header;
    csvMean  << header;

    for (int ds = 1; ds <= 4; ds++)
        RunDataset(ds, "input_" + to_string(ds) + ".bmp", runs, csvGauss, csvMean);

    csvGauss.close();
    csvMean.close();
    cout << "\nResults written to results_5_gauss.csv and results_5_mean.csv" << endl;
    return 0;
}
