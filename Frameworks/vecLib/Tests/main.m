// Tests of vDSP, vForce, Quadrature, the BLAS threading setting and the sparse solvers' defaults through vecLib's public
// interface. They hold for the system's library too: compiled with SYSTEM defined and linked to Accelerate, the program tests
// that. What was observed is of macOS 27.0.
#ifdef SYSTEM
#import <Accelerate/Accelerate.h>
#else
#import <vecLib/vecLib.h>
#endif
#import <Foundation/Foundation.h>
#import <complex.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)
#define NEAR(a, b, tolerance) \
    do { \
        double left = (a), right = (b); \
        checks++; \
        if (!(fabs(left - right) <= (tolerance) * fmax(1, fabs(right)))) \
            failures++, fprintf(stderr, "FAIL line %d: %s is %.17g, not %.17g\n", __LINE__, #a, left, right); \
    } while (0)
#define COUNT 12

static const float A[COUNT] = {1.5f, -2, 3.25f, 4, -5.5f, 6, 7, -8, 9, 10.75f, -11, 12};
static const float B[COUNT] = {2, 4, -0.5f, 8, 1, -3, 0.25f, 5, 7, -2, 6, 1.5f};
static const double AD[COUNT] = {1.5, -2, 3.25, 4, -5.5, 6, 7, -8, 9, 10.75, -11, 12};
static const double BD[COUNT] = {2, 4, -0.5, 8, 1, -3, 0.25, 5, 7, -2, 6, 1.5};

// MARK: - Element by element

static void TestElements(void) {
    float c[COUNT * 2], scalar = 2.5f, other = -1;
    double d[COUNT * 2], scalarD = 2.5, otherD = -1;

    vDSP_vadd(A, 1, B, 1, c, 1, COUNT); vDSP_vaddD(AD, 1, BD, 1, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { CHECK(c[n] == A[n] + B[n]); CHECK(d[n] == AD[n] + BD[n]); }
    // The first vector is what is taken away, and what divides.
    vDSP_vsub(B, 1, A, 1, c, 1, COUNT); vDSP_vsubD(BD, 1, AD, 1, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { CHECK(c[n] == A[n] - B[n]); CHECK(d[n] == AD[n] - BD[n]); }
    vDSP_vmul(A, 1, B, 1, c, 1, COUNT); vDSP_vmulD(AD, 1, BD, 1, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { CHECK(c[n] == A[n] * B[n]); CHECK(d[n] == AD[n] * BD[n]); }
    vDSP_vdiv(B, 1, A, 1, c, 1, COUNT); vDSP_vdivD(BD, 1, AD, 1, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { NEAR(c[n], A[n] / B[n], 1e-6); NEAR(d[n], AD[n] / BD[n], 1e-15); }

    vDSP_vsadd(A, 1, &scalar, c, 1, COUNT); vDSP_vsaddD(AD, 1, &scalarD, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { CHECK(c[n] == A[n] + scalar); CHECK(d[n] == AD[n] + scalarD); }
    vDSP_vsmul(A, 1, &scalar, c, 1, COUNT); vDSP_vsmulD(AD, 1, &scalarD, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { CHECK(c[n] == A[n] * scalar); CHECK(d[n] == AD[n] * scalarD); }
    vDSP_vsdiv(A, 1, &scalar, c, 1, COUNT); vDSP_vsdivD(AD, 1, &scalarD, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { NEAR(c[n], A[n] / scalar, 1e-6); NEAR(d[n], AD[n] / scalarD, 1e-15); }
    // The scalar comes first, and is what is divided.
    vDSP_svdiv(&scalar, A, 1, c, 1, COUNT); vDSP_svdivD(&scalarD, AD, 1, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { NEAR(c[n], scalar / A[n], 1e-6); NEAR(d[n], scalarD / AD[n], 1e-15); }

    vDSP_vneg(A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == -A[n]);
    vDSP_vabs(A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == fabsf(A[n]));
    vDSP_vnabs(A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == -fabsf(A[n]));
    vDSP_vsq(A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == A[n] * A[n]);
    vDSP_vssq(A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == A[n] * fabsf(A[n]));
    vDSP_vfrac(A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == A[n] - truncf(A[n]));
    vDSP_vdist(A, 1, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], hypot(A[n], B[n]), 1e-6);
    vDSP_vpythg(A, 1, B, 1, A + 1, 1, B + 1, 1, c, 1, COUNT - 1);
    for (int n = 0; n < COUNT - 1; n++) NEAR(c[n], hypot(A[n] - A[n + 1], B[n] - B[n + 1]), 1e-6);

    vDSP_vma(A, 1, B, 1, A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] * B[n] + A[n], 1e-6);
    vDSP_vmsb(A, 1, B, 1, A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] * B[n] - A[n], 1e-6);
    vDSP_vam(A, 1, B, 1, A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], (A[n] + B[n]) * A[n], 1e-6);
    vDSP_vsbm(A, 1, B, 1, A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], (A[n] - B[n]) * A[n], 1e-6);
    vDSP_vmsa(A, 1, B, 1, &scalar, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] * B[n] + scalar, 1e-6);
    vDSP_vsma(A, 1, &scalar, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] * scalar + B[n], 1e-6);
    vDSP_vsmsa(A, 1, &scalar, &other, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] * scalar + other, 1e-6);
    vDSP_vsmsb(A, 1, &scalar, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] * scalar - B[n], 1e-6);
    vDSP_vasm(A, 1, B, 1, &scalar, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], (A[n] + B[n]) * scalar, 1e-6);
    vDSP_vsbsm(A, 1, B, 1, &scalar, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], (A[n] - B[n]) * scalar, 1e-6);
    vDSP_vmma(A, 1, B, 1, B, 1, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] * B[n] + B[n] * B[n], 1e-6);
    vDSP_vmmsb(A, 1, B, 1, B, 1, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] * B[n] - B[n] * B[n], 1e-5);
    vDSP_vaam(A, 1, B, 1, A, 1, A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], (A[n] + B[n]) * (A[n] + A[n]), 1e-6);
    vDSP_vsbsbm(A, 1, B, 1, B, 1, A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], (A[n] - B[n]) * (B[n] - A[n]), 1e-6);
    vDSP_vasbm(A, 1, B, 1, B, 1, A, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], (A[n] + B[n]) * (B[n] - A[n]), 1e-6);
    vDSP_vaddsub(A, 1, B, 1, c, 1, c + COUNT, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { CHECK(c[n] == A[n] + B[n]); CHECK(c[COUNT + n] == B[n] - A[n]); }
    vDSP_vintb(A, 1, B, 1, &scalar, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] + scalar * (B[n] - A[n]), 1e-5);
    vDSP_vavlin(A, 1, &scalar, c, 1, COUNT); // c was the interpolation above
    for (int n = 0; n < COUNT; n++) NEAR(c[n], ((A[n] + scalar * (B[n] - A[n])) * scalar + A[n]) / (scalar + 1), 1e-5);

    // Strides: every other element in, every third out, and the rest left alone.
    for (int n = 0; n < COUNT * 2; n++) c[n] = 777;
    vDSP_vadd(A, 2, B, 2, c, 3, 6);
    for (int n = 0; n < 6; n++) { CHECK(c[n * 3] == A[n * 2] + B[n * 2]); CHECK(c[n * 3 + 1] == 777); }
    vDSP_vadd(A + COUNT - 1, -1, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == A[COUNT - 1 - n] + B[n]);
    c[0] = 777; vDSP_vadd(A, 1, B, 1, c, 1, 0); CHECK(c[0] == 777);

    vDSP_vfill(&scalar, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == scalar);
    vDSP_vclr(c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == 0);
    float x[4] = {1, 2, 3, 4}, y[4] = {5, 6, 7, 8};
    vDSP_vswap(x, 1, y, 1, 4); CHECK(x[0] == 5 && x[3] == 8 && y[0] == 1 && y[3] == 4);
    vDSP_vrvrs(x, 1, 4); CHECK(x[0] == 8 && x[1] == 7 && x[2] == 6 && x[3] == 5);
    vDSP_mmov(A, c, 3, 2, 4, 5); // 3 columns and 2 rows out of rows of 4, into rows of 5
    CHECK(c[0] == A[0] && c[2] == A[2] && c[5] == A[4] && c[7] == A[6]);
}

// MARK: - Limits and thresholds

static void TestLimits(void) {
    float c[COUNT], low = -2, high = 6;
    double d[COUNT], lowD = -2, highD = 6;
    vDSP_vclip(A, 1, &low, &high, c, 1, COUNT); vDSP_vclipD(AD, 1, &lowD, &highD, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { CHECK(c[n] == fminf(fmaxf(A[n], low), high)); CHECK(d[n] == fmin(fmax(AD[n], lowD), highD)); }
    vDSP_Length under = 99, over = 99;
    vDSP_vclipc(A, 1, &low, &high, c, 1, COUNT, &under, &over);
    CHECK(under == 3 && over == 4); CHECK(c[4] == low && c[6] == high && c[0] == A[0]);

    // Crossed bounds: the high one wins, except in double precision with both strides 1, where the low one does.
    vDSP_vclip(A, 1, &high, &low, c, 1, COUNT); vDSP_vclipD(AD, 1, &highD, &lowD, d, 1, COUNT);
    for (int n = 0; n < COUNT; n++) { CHECK(c[n] == low); CHECK(d[n] == highD); }
    vDSP_vclipD(AD, 2, &highD, &lowD, d, 1, COUNT / 2); for (int n = 0; n < COUNT / 2; n++) CHECK(d[n] == lowD);
    vDSP_vclip(A, 2, &high, &low, c, 1, COUNT / 2); for (int n = 0; n < COUNT / 2; n++) CHECK(c[n] == low);

    vDSP_viclip(A, 1, &low, &high, c, 1, COUNT); // what lies inside the bounds moves to the nearer one by sign
    for (int n = 0; n < COUNT; n++) CHECK(c[n] == (A[n] <= low || A[n] >= high ? A[n] : A[n] < 0 ? low : high));
    vDSP_vthr(A, 1, &high, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == fmaxf(A[n], high));
    vDSP_vthres(A, 1, &high, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == (A[n] >= high ? A[n] : 0));
    float level = 3;
    vDSP_vthrsc(A, 1, &high, &level, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == (A[n] >= high ? level : -level));
    vDSP_vlim(A, 1, &high, &level, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == (A[n] >= high ? level : -level));

    vDSP_vmax(A, 1, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == fmaxf(A[n], B[n]));
    vDSP_vmin(A, 1, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == fminf(A[n], B[n]));
    vDSP_vmaxmg(A, 1, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == fmaxf(fabsf(A[n]), fabsf(B[n])));
    vDSP_vminmg(A, 1, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == fminf(fabsf(A[n]), fabsf(B[n])));

    // Not a number: in single precision either one spoils the result; in double precision only the second does.
    for (int count = 1; count <= 9; count += 4) {
        float a[9], b[9]; double ad[9], bd[9];
        for (int n = 0; n < 9; n++) { ad[n] = a[n] = n % 3 == 0 ? NAN : n; bd[n] = b[n] = n % 3 == 1 ? NAN : 5; }
        vDSP_vmax(a, 1, b, 1, c, 1, count); vDSP_vmaxD(ad, 1, bd, 1, d, 1, count);
        for (int n = 0; n < count; n++) {
            CHECK(n % 3 == 2 ? c[n] == fmaxf(n, 5) : isnan(c[n]));
            CHECK(n % 3 == 1 ? isnan(d[n]) : d[n] == fmax(n % 3 ? n : 5, 5));
        }
    }
    float holes[5] = {1, NAN, 3, INFINITY, -INFINITY};
    vDSP_vclip(holes, 1, &low, &high, c, 1, 5); CHECK(c[0] == 1 && isnan(c[1]) && c[2] == 3 && c[3] == high && c[4] == low);
    float nothing = NAN;
    vDSP_vclip(A, 1, &nothing, &high, c, 1, 4); CHECK(isnan(c[0]) && isnan(c[3]));
    vDSP_vthr(holes, 1, &low, c, 1, 5); CHECK(c[0] == 1 && isnan(c[1]) && c[4] == low);
}

// MARK: - One value out of many

static void TestReductions(void) {
    float c = 0; double d = 0; vDSP_Length at = 99;
    double sum = 0, squares = 0, magnitudes = 0, signedSquares = 0;
    for (int n = 0; n < COUNT; n++) { sum += AD[n]; squares += AD[n] * AD[n]; magnitudes += fabs(AD[n]); signedSquares += AD[n] * fabs(AD[n]); }
    vDSP_sve(A, 1, &c, COUNT); NEAR(c, sum, 1e-6); vDSP_sveD(AD, 1, &d, COUNT); NEAR(d, sum, 1e-14);
    vDSP_svesq(A, 1, &c, COUNT); NEAR(c, squares, 1e-6); vDSP_svemg(A, 1, &c, COUNT); NEAR(c, magnitudes, 1e-6);
    vDSP_svs(A, 1, &c, COUNT); NEAR(c, signedSquares, 1e-6);
    float both[2]; vDSP_sve_svesq(A, 1, &both[0], &both[1], COUNT); NEAR(both[0], sum, 1e-6); NEAR(both[1], squares, 1e-6);
    vDSP_meanv(A, 1, &c, COUNT); NEAR(c, sum / COUNT, 1e-6); vDSP_meanvD(AD, 1, &d, COUNT); NEAR(d, sum / COUNT, 1e-14);
    vDSP_measqv(A, 1, &c, COUNT); NEAR(c, squares / COUNT, 1e-6); vDSP_meamgv(A, 1, &c, COUNT); NEAR(c, magnitudes / COUNT, 1e-6);
    vDSP_mvessq(A, 1, &c, COUNT); NEAR(c, signedSquares / COUNT, 1e-6);
    vDSP_rmsqv(A, 1, &c, COUNT); NEAR(c, sqrt(squares / COUNT), 1e-6); vDSP_rmsqvD(AD, 1, &d, COUNT); NEAR(d, sqrt(squares / COUNT), 1e-14);
    vDSP_sve(A, 2, &c, COUNT / 2); NEAR(c, 1.5 + 3.25 - 5.5 + 7 + 9 - 11, 1e-6);

    vDSP_maxv(A, 1, &c, COUNT); CHECK(c == 12); vDSP_minv(A, 1, &c, COUNT); CHECK(c == -11);
    vDSP_maxmgv(A, 1, &c, COUNT); CHECK(c == 12); vDSP_minmgv(A, 1, &c, COUNT); CHECK(c == 1.5f);
    vDSP_maxvi(A, 1, &c, &at, COUNT); CHECK(c == 12 && at == 11); vDSP_minvi(A, 1, &c, &at, COUNT); CHECK(c == -11 && at == 10);
    vDSP_maxmgvi(A, 1, &c, &at, COUNT); CHECK(c == 12 && at == 11); vDSP_minmgvi(A, 1, &c, &at, COUNT); CHECK(c == 1.5f && at == 0);
    // The index counts elements of the array, not steps of the stride.
    vDSP_maxvi(A, 2, &c, &at, COUNT / 2); CHECK(c == 9 && at == 8);
    vDSP_maxvD(AD, 1, &d, COUNT); CHECK(d == 12); vDSP_minvD(AD, 1, &d, COUNT); CHECK(d == -11);

    // Of nothing: sums are 0, means are not numbers, and the extremes are the infinities they started from.
    vDSP_sve(A, 1, &c, 0); CHECK(c == 0);
    vDSP_meanv(A, 1, &c, 0); CHECK(isnan(c)); vDSP_meanvD(AD, 1, &d, 0); CHECK(isnan(d));
    vDSP_measqv(A, 1, &c, 0); CHECK(isnan(c)); vDSP_meamgv(A, 1, &c, 0); CHECK(isnan(c)); vDSP_rmsqv(A, 1, &c, 0); CHECK(isnan(c));
    vDSP_maxv(A, 1, &c, 0); CHECK(c == -INFINITY); vDSP_minv(A, 1, &c, 0); CHECK(c == INFINITY); vDSP_maxmgv(A, 1, &c, 0); CHECK(c == 0);
    vDSP_maxvi(A, 1, &c, &at, 0); CHECK(c == -INFINITY && at == 0); vDSP_minvi(A, 1, &c, &at, 0); CHECK(c == INFINITY && at == 0);

    double dot = 0, apart = 0;
    for (int n = 0; n < COUNT; n++) { dot += AD[n] * BD[n]; apart += (AD[n] - BD[n]) * (AD[n] - BD[n]); }
    vDSP_dotpr(A, 1, B, 1, &c, COUNT); NEAR(c, dot, 1e-6); vDSP_dotprD(AD, 1, BD, 1, &d, COUNT); NEAR(d, dot, 1e-14);
    vDSP_distancesq(A, 1, B, 1, &c, COUNT); NEAR(c, apart, 1e-6);

    float normal[COUNT], mean = 0, deviation = 0;
    vDSP_normalize(A, 1, normal, 1, &mean, &deviation, COUNT);
    double spread = sqrt(squares / COUNT - (sum / COUNT) * (sum / COUNT));
    NEAR(mean, sum / COUNT, 1e-6); NEAR(deviation, spread, 1e-5);
    for (int n = 0; n < COUNT; n++) NEAR(normal[n], (AD[n] - sum / COUNT) / spread, 1e-5);
    vDSP_normalize(A, 1, NULL, 1, &mean, &deviation, COUNT); NEAR(deviation, spread, 1e-5);
    vDSP_normalize(A, 1, normal, 1, &mean, &deviation, 0); CHECK(isnan(mean) && deviation == 0);
    float same[3] = {4, 4, 4};
    vDSP_normalize(same, 1, normal, 1, &mean, &deviation, 3); CHECK(mean == 4 && deviation == 0 && isnan(normal[0]));
}

// MARK: - Conversions

static void TestConversions(void) {
    const float values[8] = {-7.6f, -7.5f, -6.5f, -0.5f, 0.5f, 1.5f, 2.5f, 100.7f};
    double valuesD[8]; for (int n = 0; n < 8; n++) valuesD[n] = values[n];
    const int cut[8] = {-7, -7, -6, 0, 0, 1, 2, 100}, rounded[8] = {-8, -8, -6, 0, 0, 2, 2, 101}; // halves go to the even neighbour
    char c8[8]; short c16[8]; int c32[8]; unsigned char u8[8]; unsigned short u16[8]; unsigned int u32[8];
    vDSP_vfix8(values, 1, c8, 1, 8); vDSP_vfix16(values, 1, c16, 1, 8); vDSP_vfix32(values, 1, c32, 1, 8);
    for (int n = 0; n < 8; n++) CHECK(c8[n] == cut[n] && c16[n] == cut[n] && c32[n] == cut[n]);
    vDSP_vfixr8(values, 1, c8, 1, 8); vDSP_vfixr16(values, 1, c16, 1, 8); vDSP_vfixr32(values, 1, c32, 1, 8);
    for (int n = 0; n < 8; n++) CHECK(c8[n] == rounded[n] && c16[n] == rounded[n] && c32[n] == rounded[n]);
    vDSP_vfix8D(valuesD, 1, c8, 1, 8); vDSP_vfix16D(valuesD, 1, c16, 1, 8); vDSP_vfix32D(valuesD, 1, c32, 1, 8);
    for (int n = 0; n < 8; n++) CHECK(c8[n] == cut[n] && c16[n] == cut[n] && c32[n] == cut[n]);
    vDSP_vfixr8D(valuesD, 1, c8, 1, 8); vDSP_vfixr16D(valuesD, 1, c16, 1, 8); vDSP_vfixr32D(valuesD, 1, c32, 1, 8);
    for (int n = 0; n < 8; n++) CHECK(c8[n] == rounded[n] && c16[n] == rounded[n] && c32[n] == rounded[n]);
    vDSP_vfixu8(values + 4, 1, u8, 1, 4); vDSP_vfixu16(values + 4, 1, u16, 1, 4); vDSP_vfixu32(values + 4, 1, u32, 1, 4);
    for (int n = 0; n < 4; n++) CHECK(u8[n] == cut[n + 4] && u16[n] == cut[n + 4] && u32[n] == (unsigned)cut[n + 4]);
    vDSP_vfixru8(values + 4, 1, u8, 1, 4); vDSP_vfixru16(values + 4, 1, u16, 1, 4); vDSP_vfixru32(values + 4, 1, u32, 1, 4);
    for (int n = 0; n < 4; n++) CHECK(u8[n] == rounded[n + 4] && u16[n] == rounded[n + 4] && u32[n] == (unsigned)rounded[n + 4]);
    vDSP_vfixu8D(valuesD + 4, 1, u8, 1, 4); vDSP_vfixru16D(valuesD + 4, 1, u16, 1, 4); vDSP_vfixru32D(valuesD + 4, 1, u32, 1, 4);
    for (int n = 0; n < 4; n++) CHECK(u8[n] == cut[n + 4] && u16[n] == rounded[n + 4] && u32[n] == (unsigned)rounded[n + 4]);

    const char s8[4] = {-128, -1, 0, 127}; const unsigned char b8[4] = {0, 1, 200, 255};
    const short s16[4] = {-32768, -1, 0, 32767}; const unsigned short b16[4] = {0, 1, 40000, 65535};
    const int s32[4] = {-70000, -1, 0, 70000}; const unsigned int b32[4] = {0, 1, 70000, 3000000000u};
    float f[4]; double g[4];
    vDSP_vflt8(s8, 1, f, 1, 4); for (int n = 0; n < 4; n++) CHECK(f[n] == s8[n]);
    vDSP_vfltu8(b8, 1, f, 1, 4); for (int n = 0; n < 4; n++) CHECK(f[n] == b8[n]);
    vDSP_vflt16(s16, 1, f, 1, 4); for (int n = 0; n < 4; n++) CHECK(f[n] == s16[n]);
    vDSP_vfltu16(b16, 1, f, 1, 4); for (int n = 0; n < 4; n++) CHECK(f[n] == b16[n]);
    vDSP_vflt32(s32, 1, f, 1, 4); for (int n = 0; n < 4; n++) CHECK(f[n] == s32[n]);
    vDSP_vfltu32(b32, 1, f, 1, 4); for (int n = 0; n < 4; n++) CHECK(f[n] == (float)b32[n]);
    vDSP_vflt8D(s8, 1, g, 1, 4); for (int n = 0; n < 4; n++) CHECK(g[n] == s8[n]);
    vDSP_vfltu32D(b32, 1, g, 1, 4); for (int n = 0; n < 4; n++) CHECK(g[n] == b32[n]);
    vDSP_vflt16D(s16, 1, g, 1, 4); for (int n = 0; n < 4; n++) CHECK(g[n] == s16[n]);
    vDSP_vspdp(values, 1, g, 1, 4); for (int n = 0; n < 4; n++) CHECK(g[n] == values[n]);
    vDSP_vdpsp(valuesD, 1, f, 1, 4); for (int n = 0; n < 4; n++) CHECK(f[n] == values[n]);

    float power[4] = {0.001f, 1, 2, 100}, reference = 1, decibels[4];
    vDSP_vdbcon(power, 1, &reference, decibels, 1, 4, 0); NEAR(decibels[0], -30, 1e-5); CHECK(decibels[1] == 0); NEAR(decibels[2], 10 * log10(2), 1e-5);
    vDSP_vdbcon(power, 1, &reference, decibels, 1, 4, 1); NEAR(decibels[0], -60, 1e-5); NEAR(decibels[3], 40, 1e-5);
    reference = 2; vDSP_vdbcon(power, 1, &reference, decibels, 1, 4, 1); NEAR(decibels[2], 0, 1e-6); NEAR(decibels[3], 20 * log10(50), 1e-5);
}

// MARK: - Made, moved and looked up

static void TestGenerators(void) {
    float c[COUNT * 2], start = 2, step = -0.5f, end = 13;
    vDSP_vramp(&start, &step, c, 1, COUNT); for (int n = 0; n < COUNT; n++) CHECK(c[n] == start + n * step);
    vDSP_vgen(&start, &end, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], start + n * (end - start) / (COUNT - 1), 1e-6);
    float running = start; // the start moves on to where the ramp stopped
    vDSP_vrampmul(A, 1, &running, &step, c, 1, COUNT);
    for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] * (start + n * step), 1e-6);
    NEAR(running, start + COUNT * step, 1e-6);
    running = start; for (int n = 0; n < COUNT; n++) c[n] = 1;
    vDSP_vrampmuladd(A, 1, &running, &step, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], 1 + A[n] * (start + n * step), 1e-6);

    vDSP_vrsum(A, 1, &step, c, 1, COUNT); // a running sum of what came before, scaled
    double before = 0; for (int n = 0; n < COUNT; n++) { if (n) before += A[n]; NEAR(c[n], before * step, 1e-5); }
    vDSP_vsimps(A, 1, &step, c, 1, COUNT);
    CHECK(c[0] == 0); NEAR(c[1], (A[0] + A[1]) * step / 2, 1e-6); NEAR(c[2], c[0] + (A[0] + 4 * A[1] + A[2]) * step / 3, 1e-5);
    vDSP_vtrapz(A, 1, &step, c, 1, COUNT); CHECK(c[0] == 0); NEAR(c[3], (A[0] + 2 * A[1] + 2 * A[2] + A[3]) * step / 2, 1e-5);
    vDSP_vswsum(A, 1, c, 1, COUNT - 2, 3); for (int n = 0; n < COUNT - 2; n++) NEAR(c[n], A[n] + A[n + 1] + A[n + 2], 1e-5);
    vDSP_vswmax(A, 1, c, 1, COUNT - 2, 3); for (int n = 0; n < COUNT - 2; n++) CHECK(c[n] == fmaxf(A[n], fmaxf(A[n + 1], A[n + 2])));

    float sorted[COUNT]; memcpy(sorted, A, sizeof sorted);
    vDSP_vsort(sorted, COUNT, 1); for (int n = 1; n < COUNT; n++) CHECK(sorted[n - 1] <= sorted[n]);
    CHECK(sorted[0] == -11 && sorted[COUNT - 1] == 12);
    vDSP_vsort(sorted, COUNT, -1); CHECK(sorted[0] == 12 && sorted[COUNT - 1] == -11);
    vDSP_Length order[COUNT]; for (int n = 0; n < COUNT; n++) order[n] = n;
    vDSP_vsorti(A, order, NULL, COUNT, 1); CHECK(order[0] == 10 && order[COUNT - 1] == 11);
    for (int n = 1; n < COUNT; n++) CHECK(A[order[n - 1]] <= A[order[n]]);

    const float picks[4] = {0, 11, 3.9f, 7}; // an index is cut to a whole number
    vDSP_vindex(A, picks, 1, c, 1, 4); CHECK(c[0] == A[0] && c[1] == A[11] && c[2] == A[3] && c[3] == A[7]);
    const float between[4] = {0, 0.5f, 3.25f, 10};
    vDSP_vlint(A, between, 1, c, 1, 4, COUNT);
    CHECK(c[0] == A[0]); NEAR(c[1], (A[0] + A[1]) / 2, 1e-6); NEAR(c[2], A[3] + 0.25 * (A[4] - A[3]), 1e-6); CHECK(c[3] == A[10]);
    const float table[5] = {10, 20, 40, 80, 160}, places[9] = {-1, 0, 0.5f, 1, 1.25f, 3, 3.5f, 4, 9};
    float scale = 1, offset = 0;
    vDSP_vtabi(places, 1, &scale, &offset, table, 5, c, 1, 9); // clamped to the table at both ends
    const float found[9] = {10, 10, 15, 20, 25, 80, 120, 160, 160}; for (int n = 0; n < 9; n++) CHECK(c[n] == found[n]);
    scale = 2; offset = 0.5f; vDSP_vtabi(places, 1, &scale, &offset, table, 5, c, 1, 9); CHECK(c[1] == 15 && c[2] == 30 && c[3] == 60 && c[4] == 80);

    vDSP_vtmerg(A, 1, B, 1, c, 1, COUNT); for (int n = 0; n < COUNT; n++) NEAR(c[n], A[n] + (B[n] - A[n]) * n / (COUNT - 1), 1e-5);
    vDSP_vtmerg(A, 1, B, 1, c, 1, 1); CHECK(isnan(c[0])); // 0 / 0
    const float coefficients[3] = {2, -3, 5}; // highest power first
    vDSP_vpoly(coefficients, 1, A, 1, c, 1, COUNT, 2); for (int n = 0; n < COUNT; n++) NEAR(c[n], 2 * A[n] * A[n] - 3 * A[n] + 5, 1e-6);
    vDSP_vcmprs(A, 1, B + 2, 1, c, 1, 4); // B + 2 is -0.5, 8, 1, -3: only nonzero gates pass, and all four are
    CHECK(c[0] == A[0] && c[3] == A[3]);
    const float gates[5] = {1, 0, 0, 2, 0}; for (int n = 0; n < 5; n++) c[n] = 777;
    vDSP_vcmprs(A, 1, gates, 1, c, 1, 5); CHECK(c[0] == A[0] && c[1] == A[3] && c[2] == 777);
    vDSP_vgathr(A, (const vDSP_Length[]){1, 12, 5}, 1, c, 1, 3); CHECK(c[0] == A[0] && c[1] == A[11] && c[2] == A[4]); // counted from 1

    vDSP_Length crossing = 99, crossings = 99;
    vDSP_nzcros(A, 1, 3, &crossing, &crossings, COUNT); CHECK(crossings == 3 && crossing == 4);
    vDSP_nzcros(A, 1, 100, &crossing, &crossings, COUNT); CHECK(crossings == 8 && crossing == 0);
}

// MARK: - Windows

static void TestWindows(void) {
    float w[16]; double wd[16];
    vDSP_hann_window(w, 16, 0); vDSP_hann_windowD(wd, 16, 0);
    for (int n = 0; n < 16; n++) { NEAR(w[n], 0.5 * (1 - cos(2 * M_PI * n / 16)), 1e-5); NEAR(wd[n], 0.5 * (1 - cos(2 * M_PI * n / 16)), 1e-14); }
    vDSP_hann_window(w, 16, vDSP_HANN_NORM); for (int n = 0; n < 16; n++) NEAR(w[n], 0.8165 * (1 - cos(2 * M_PI * n / 16)), 1e-4);
    for (int n = 0; n < 16; n++) w[n] = 777;
    vDSP_hann_window(w, 16, vDSP_HALF_WINDOW); NEAR(w[7], 0.5 * (1 - cos(2 * M_PI * 7 / 16)), 1e-5); CHECK(w[8] == 777);
    vDSP_hamm_window(w, 16, 0); for (int n = 0; n < 16; n++) NEAR(w[n], 0.54 - 0.46 * cos(2 * M_PI * n / 16), 1e-5);
    vDSP_blkman_window(w, 16, 0);
    for (int n = 1; n < 16; n++) NEAR(w[n], 0.42 - 0.5 * cos(2 * M_PI * n / 16) + 0.08 * cos(4 * M_PI * n / 16), 1e-5);
    CHECK(fabsf(w[0]) < 1e-6);
}

// MARK: - Complex vectors

static void TestComplex(void) {
    float ar[6], ai[6], br[6], bi[6], cr[6], ci[6], out[12];
    for (int n = 0; n < 6; n++) { ar[n] = A[n]; ai[n] = A[n + 6]; br[n] = B[n]; bi[n] = B[n + 6]; }
    DSPSplitComplex a = {ar, ai}, b = {br, bi}, c = {cr, ci};
    vDSP_ctoz((const DSPComplex *)A, 2, &c, 1, 6); for (int n = 0; n < 6; n++) CHECK(cr[n] == A[2 * n] && ci[n] == A[2 * n + 1]);
    vDSP_ztoc(&a, 1, (DSPComplex *)out, 2, 6); for (int n = 0; n < 6; n++) CHECK(out[2 * n] == ar[n] && out[2 * n + 1] == ai[n]);
    vDSP_zvadd(&a, 1, &b, 1, &c, 1, 6); for (int n = 0; n < 6; n++) CHECK(cr[n] == ar[n] + br[n] && ci[n] == ai[n] + bi[n]);
    vDSP_zvsub(&a, 1, &b, 1, &c, 1, 6); for (int n = 0; n < 6; n++) CHECK(cr[n] == ar[n] - br[n] && ci[n] == ai[n] - bi[n]);
    vDSP_zvmul(&a, 1, &b, 1, &c, 1, 6, 1);
    for (int n = 0; n < 6; n++) { NEAR(cr[n], ar[n] * br[n] - ai[n] * bi[n], 1e-5); NEAR(ci[n], ar[n] * bi[n] + ai[n] * br[n], 1e-5); }
    vDSP_zvmul(&a, 1, &b, 1, &c, 1, 6, -1); // the first one conjugated
    for (int n = 0; n < 6; n++) { NEAR(cr[n], ar[n] * br[n] + ai[n] * bi[n], 1e-5); NEAR(ci[n], ar[n] * bi[n] - ai[n] * br[n], 1e-5); }
    vDSP_zvcmul(&a, 1, &b, 1, &c, 1, 6);
    for (int n = 0; n < 6; n++) { NEAR(cr[n], ar[n] * br[n] + ai[n] * bi[n], 1e-5); NEAR(ci[n], ar[n] * bi[n] - ai[n] * br[n], 1e-5); }
    vDSP_zvdiv(&b, 1, &a, 1, &c, 1, 6); // the first divides the second
    for (int n = 0; n < 6; n++) { float complex q = (ar[n] + ai[n] * I) / (br[n] + bi[n] * I); NEAR(cr[n], crealf(q), 1e-5); NEAR(ci[n], cimagf(q), 1e-5); }
    vDSP_zvconj(&a, 1, &c, 1, 6); for (int n = 0; n < 6; n++) CHECK(cr[n] == ar[n] && ci[n] == -ai[n]);
    vDSP_zvneg(&a, 1, &c, 1, 6); for (int n = 0; n < 6; n++) CHECK(cr[n] == -ar[n] && ci[n] == -ai[n]);
    vDSP_zvmov(&a, 1, &c, 1, 6); for (int n = 0; n < 6; n++) CHECK(cr[n] == ar[n] && ci[n] == ai[n]);
    vDSP_zvabs(&a, 1, out, 1, 6); for (int n = 0; n < 6; n++) NEAR(out[n], hypot(ar[n], ai[n]), 1e-6);
    vDSP_zvmags(&a, 1, out, 1, 6); for (int n = 0; n < 6; n++) NEAR(out[n], ar[n] * ar[n] + ai[n] * ai[n], 1e-6);
    vDSP_zvphas(&a, 1, out, 1, 6); for (int n = 0; n < 6; n++) NEAR(out[n], atan2(ai[n], ar[n]), 1e-6);
    vDSP_zrvmul(&a, 1, B, 1, &c, 1, 6); for (int n = 0; n < 6; n++) CHECK(cr[n] == ar[n] * B[n] && ci[n] == ai[n] * B[n]);
    vDSP_zrvadd(&a, 1, B, 1, &c, 1, 6); for (int n = 0; n < 6; n++) CHECK(cr[n] == ar[n] + B[n] && ci[n] == ai[n]);
    DSPSplitComplex factor = {&br[1], &bi[1]};
    vDSP_zvzsml(&a, 1, &factor, &c, 1, 6);
    for (int n = 0; n < 6; n++) { NEAR(cr[n], ar[n] * br[1] - ai[n] * bi[1], 1e-5); NEAR(ci[n], ar[n] * bi[1] + ai[n] * br[1], 1e-5); }
    DSPSplitComplex dot = {&out[0], &out[1]};
    vDSP_zdotpr(&a, 1, &b, 1, &dot, 6);
    double re = 0, im = 0; for (int n = 0; n < 6; n++) { re += ar[n] * br[n] - ai[n] * bi[n]; im += ar[n] * bi[n] + ai[n] * br[n]; }
    NEAR(out[0], re, 1e-5); NEAR(out[1], im, 1e-5);
    vDSP_zidotpr(&a, 1, &b, 1, &dot, 6); // the first one conjugated
    re = im = 0; for (int n = 0; n < 6; n++) { re += ar[n] * br[n] + ai[n] * bi[n]; im += ar[n] * bi[n] - ai[n] * br[n]; }
    NEAR(out[0], re, 1e-5); NEAR(out[1], im, 1e-5);

    float pairs[6] = {3, 4, 0, -2, -1, 0}, turned[6], back[6];
    vDSP_polar(pairs, 2, turned, 2, 3); NEAR(turned[0], 5, 1e-6); NEAR(turned[1], atan2(4, 3), 1e-6); NEAR(turned[3], -M_PI / 2, 1e-6); NEAR(turned[5], M_PI, 1e-6);
    vDSP_rect(turned, 2, back, 2, 3); for (int n = 0; n < 6; n++) NEAR(back[n], pairs[n], 1e-5);
}

// MARK: - Matrices and filters

static void TestMatrices(void) {
    float product[6], turned[6];
    vDSP_mmul(A, 1, B, 1, product, 1, 2, 3, 2); // 2 rows of 2 times 2 rows of 3
    for (int r = 0; r < 2; r++) for (int col = 0; col < 3; col++) NEAR(product[r * 3 + col], A[r * 2] * B[col] + A[r * 2 + 1] * B[3 + col], 1e-5);
    vDSP_mtrans(A, 1, turned, 1, 3, 2); // into 3 rows of 2, from 2 rows of 3
    for (int r = 0; r < 3; r++) for (int col = 0; col < 2; col++) CHECK(turned[r * 2 + col] == A[col * 3 + r]);

    const float filter[3] = {1, -2, 0.5f}; float c[COUNT];
    vDSP_conv(A, 1, filter, 1, c, 1, COUNT - 2, 3); // correlation with a filter read forwards
    for (int n = 0; n < COUNT - 2; n++) NEAR(c[n], A[n] * filter[0] + A[n + 1] * filter[1] + A[n + 2] * filter[2], 1e-5);
    vDSP_conv(A, 1, filter + 2, -1, c, 1, COUNT - 2, 3); // convolution with it read backwards from its end
    for (int n = 0; n < COUNT - 2; n++) NEAR(c[n], A[n] * filter[2] + A[n + 1] * filter[1] + A[n + 2] * filter[0], 1e-5);
    vDSP_desamp(A, 2, filter, c, 5, 3); for (int n = 0; n < 5; n++) NEAR(c[n], A[2 * n] * filter[0] + A[2 * n + 1] * filter[1] + A[2 * n + 2] * filter[2], 1e-5);

    const float taps[5] = {0.5f, 0.25f, -0.125f, 0.3f, -0.2f}; float out[COUNT] = {0.75f, -0.25f};
    vDSP_deq22(A, 1, taps, out, 1, COUNT - 2); // the first two outputs are given
    float expected[COUNT] = {0.75f, -0.25f};
    for (int n = 2; n < COUNT; n++) expected[n] = A[n] * taps[0] + A[n - 1] * taps[1] + A[n - 2] * taps[2] - expected[n - 1] * taps[3] - expected[n - 2] * taps[4];
    for (int n = 0; n < COUNT; n++) NEAR(out[n], expected[n], 1e-4);

    // Two sections; the delays hold two inputs and then two outputs of each section.
    const double sections[10] = {0.5, 0.25, -0.125, 0.3, -0.2, 1, -0.5, 0.25, -0.1, 0.05};
    vDSP_biquad_Setup setup = vDSP_biquad_CreateSetup(sections, 2);
    CHECK(setup != NULL);
    float delay[6] = {0}, filtered[COUNT], state[2][4] = {{0}};
    vDSP_biquad(setup, delay, A, 1, filtered, 1, COUNT);
    for (int n = 0; n < COUNT; n++) {
        double x = A[n];
        for (int s = 0; s < 2; s++) {
            const double *k = sections + 5 * s;
            double y = k[0] * x + k[1] * state[s][0] + k[2] * state[s][1] - k[3] * state[s][2] - k[4] * state[s][3];
            state[s][1] = state[s][0]; state[s][0] = x; state[s][3] = state[s][2]; state[s][2] = y; x = y;
        }
        NEAR(filtered[n], x, 1e-4);
    }
    NEAR(delay[0], A[COUNT - 2], 1e-6); NEAR(delay[1], A[COUNT - 1], 1e-6); NEAR(delay[5], filtered[COUNT - 1], 1e-6); NEAR(delay[4], filtered[COUNT - 2], 1e-6);
    // Carried on from the delays, the second half is the same as in one go.
    float halves[COUNT], carried[6] = {0};
    vDSP_biquad(setup, carried, A, 1, halves, 1, 5); vDSP_biquad(setup, carried, A + 5, 1, halves + 5, 1, COUNT - 5);
    for (int n = 0; n < COUNT; n++) NEAR(halves[n], filtered[n], 1e-5);
    vDSP_biquad_DestroySetup(setup);
    vDSP_biquad_SetupD setupD = vDSP_biquad_CreateSetupD(sections, 1); double delayD[4] = {0}, filteredD[COUNT];
    vDSP_biquadD(setupD, delayD, AD, 1, filteredD, 1, COUNT);
    NEAR(filteredD[0], 0.5 * AD[0], 1e-14); NEAR(filteredD[1], 0.5 * AD[1] + 0.25 * AD[0] - 0.3 * filteredD[0], 1e-14);
    vDSP_biquad_DestroySetupD(setupD);

    vDSP_biquadm_Setup many = vDSP_biquadm_CreateSetup(sections, 1, 2); // one section for each of two channels
    CHECK(many != NULL);
    const float *inputs[2] = {A, B}; float first[COUNT], second[COUNT], *outputs[2] = {first, second};
    vDSP_biquadm(many, inputs, 1, outputs, 1, COUNT);
    NEAR(first[0], 0.5 * A[0], 1e-6); NEAR(second[0], 1 * B[0], 1e-6); NEAR(second[1], B[1] - 0.5 * B[0] + 0.1 * second[0], 1e-5);
    vDSP_biquadm_DestroySetup(many);
}

// MARK: - Fourier transforms

static void Slow(const double *xr, const double *xi, double *yr, double *yi, int count, int direction) {
    for (int k = 0; k < count; k++) {
        yr[k] = yi[k] = 0;
        for (int n = 0; n < count; n++) {
            double angle = -direction * 2 * M_PI * k * n / count;
            yr[k] += xr[n] * cos(angle) - xi[n] * sin(angle); yi[k] += xr[n] * sin(angle) + xi[n] * cos(angle);
        }
    }
}

static void TestTransforms(void) {
    enum { LOG = 4, SIZE = 16 };
    double xr[SIZE], xi[SIZE], yr[SIZE], yi[SIZE];
    for (int n = 0; n < SIZE; n++) { xr[n] = sin(0.7 * n) + 0.25 * n; xi[n] = cos(1.3 * n) - 0.5; }
    Slow(xr, xi, yr, yi, SIZE, 1);

    FFTSetup setup = vDSP_create_fftsetup(LOG, kFFTRadix2); CHECK(setup != NULL);
    float re[SIZE], im[SIZE], outRe[SIZE], outIm[SIZE];
    for (int n = 0; n < SIZE; n++) { re[n] = xr[n]; im[n] = xi[n]; }
    DSPSplitComplex signal = {re, im}, spectrum = {outRe, outIm};
    vDSP_fft_zop(setup, &signal, 1, &spectrum, 1, LOG, kFFTDirection_Forward);
    for (int n = 0; n < SIZE; n++) { NEAR(outRe[n], yr[n], 1e-4); NEAR(outIm[n], yi[n], 1e-4); }
    vDSP_fft_zip(setup, &spectrum, 1, LOG, kFFTDirection_Inverse); // nothing divides by the length on the way back
    for (int n = 0; n < SIZE; n++) { NEAR(outRe[n], SIZE * xr[n], 1e-4); NEAR(outIm[n], SIZE * xi[n], 1e-4); }

    // A real signal goes in as even and odd samples; what comes out is twice the transform, the last bin's real part
    // in the first imaginary place.
    double zero[SIZE] = {0}; Slow(xr, zero, yr, yi, SIZE, 1);
    float even[SIZE / 2], odd[SIZE / 2]; for (int n = 0; n < SIZE / 2; n++) { even[n] = xr[2 * n]; odd[n] = xr[2 * n + 1]; }
    DSPSplitComplex packed = {even, odd};
    vDSP_fft_zrip(setup, &packed, 1, LOG, kFFTDirection_Forward);
    NEAR(even[0], 2 * yr[0], 1e-4); NEAR(odd[0], 2 * yr[SIZE / 2], 1e-4);
    for (int n = 1; n < SIZE / 2; n++) { NEAR(even[n], 2 * yr[n], 1e-4); NEAR(odd[n], 2 * yi[n], 1e-4); }
    vDSP_fft_zrip(setup, &packed, 1, LOG, kFFTDirection_Inverse);
    for (int n = 0; n < SIZE / 2; n++) { NEAR(even[n], 2 * SIZE * xr[2 * n], 1e-4); NEAR(odd[n], 2 * SIZE * xr[2 * n + 1], 1e-4); }
    vDSP_destroy_fftsetup(setup);

    FFTSetupD setupD = vDSP_create_fftsetupD(LOG, kFFTRadix2); CHECK(setupD != NULL);
    double dr[SIZE], di[SIZE]; memcpy(dr, xr, sizeof dr); memcpy(di, xi, sizeof di);
    DSPDoubleSplitComplex signalD = {dr, di};
    Slow(xr, xi, yr, yi, SIZE, 1);
    vDSP_fft_zipD(setupD, &signalD, 1, LOG, kFFTDirection_Forward);
    for (int n = 0; n < SIZE; n++) { NEAR(dr[n], yr[n], 1e-12); NEAR(di[n], yi[n], 1e-12); }
    vDSP_destroy_fftsetupD(setupD);

    // The other interface takes lengths that are not powers of two, and remembers the direction.
    enum { LENGTH = 24 };
    double ar[LENGTH], ai[LENGTH], br[LENGTH], bi[LENGTH], er[LENGTH], ei[LENGTH];
    for (int n = 0; n < LENGTH; n++) { ar[n] = sin(0.4 * n) - 0.1 * n; ai[n] = cos(0.9 * n); }
    Slow(ar, ai, er, ei, LENGTH, 1);
    vDSP_DFT_SetupD forward = vDSP_DFT_zop_CreateSetupD(NULL, LENGTH, vDSP_DFT_FORWARD); CHECK(forward != NULL);
    vDSP_DFT_ExecuteD(forward, ar, ai, br, bi);
    for (int n = 0; n < LENGTH; n++) { NEAR(br[n], er[n], 1e-12); NEAR(bi[n], ei[n], 1e-12); }
    vDSP_DFT_SetupD inverse = vDSP_DFT_zop_CreateSetupD(forward, LENGTH, vDSP_DFT_INVERSE); CHECK(inverse != NULL);
    vDSP_DFT_ExecuteD(inverse, br, bi, er, ei);
    for (int n = 0; n < LENGTH; n++) { NEAR(er[n], LENGTH * ar[n], 1e-12); NEAR(ei[n], LENGTH * ai[n], 1e-12); }
    vDSP_DFT_DestroySetupD(forward); vDSP_DFT_DestroySetupD(inverse);

    // Which lengths a setup can be made for, as observed: a power of two times 1, 3, 5 or 15, with a floor that
    // depends on the precision and on whether the signal is real.
    static const int zop[] = {8, 16, 24, 32, 40, 48, 60, 64, 80, 90, 96, 120, 128, 160, 180, 192, 240, 256}, refused[] = {7, 9, 12, 20, 36, 100, 150, 200};
    for (size_t n = 0; n < sizeof zop / sizeof *zop; n++) {
        vDSP_DFT_Setup made = vDSP_DFT_zop_CreateSetup(NULL, zop[n], vDSP_DFT_FORWARD);
        CHECK(made != NULL); if (made) vDSP_DFT_DestroySetup(made);
    }
    for (size_t n = 0; n < sizeof refused / sizeof *refused; n++) CHECK(vDSP_DFT_zop_CreateSetup(NULL, refused[n], vDSP_DFT_FORWARD) == NULL);
    CHECK(vDSP_DFT_zop_CreateSetupD(NULL, 60, vDSP_DFT_FORWARD) == NULL); CHECK(vDSP_DFT_zop_CreateSetupD(NULL, 90, vDSP_DFT_FORWARD) == NULL);
    CHECK(vDSP_DFT_zrop_CreateSetup(NULL, 24, vDSP_DFT_FORWARD) == NULL); CHECK(vDSP_DFT_zrop_CreateSetup(NULL, 60, vDSP_DFT_FORWARD) == NULL);
    vDSP_DFT_Setup real = vDSP_DFT_zrop_CreateSetup(NULL, 48, vDSP_DFT_FORWARD); CHECK(real != NULL); if (real) vDSP_DFT_DestroySetup(real);
    CHECK(vDSP_DFT_zrop_CreateSetupD(NULL, 120, vDSP_DFT_FORWARD) == NULL);

    // The cosine transform of the second kind, not scaled.
    enum { COSINES = 16 };
    vDSP_DFT_Setup cosine = vDSP_DCT_CreateSetup(NULL, COSINES, vDSP_DCT_II); CHECK(cosine != NULL);
    float in[COSINES], out[COSINES]; for (int n = 0; n < COSINES; n++) in[n] = xr[n];
    vDSP_DCT_Execute(cosine, in, out);
    for (int k = 0; k < COSINES; k++) { double sum = 0; for (int n = 0; n < COSINES; n++) sum += in[n] * cos(M_PI * (n + 0.5) * k / COSINES); NEAR(out[k], sum, 1e-4); }
    vDSP_DFT_DestroySetup(cosine);
}

// MARK: - vForce

static void TestForce(void) {
    const int count = 6;
    const double x[6] = {0.25, 0.5, 1, 1.5, 2.75, 7}, y[6] = {2, -1, 0.5, 3, 1.5, -0.25}, unit[6] = {-0.9, -0.5, 0, 0.25, 0.5, 0.9};
    double z[6], w[6]; float xf[6], zf[6], yf[6];
    for (int n = 0; n < 6; n++) { xf[n] = x[n]; yf[n] = y[n]; }
#define SAME(function, name, input) function(z, input, &count); for (int n = 0; n < 6; n++) NEAR(z[n], name(input[n]), 1e-14)
    SAME(vvsqrt, sqrt, x); SAME(vvcbrt, cbrt, x); SAME(vvexp, exp, x); SAME(vvexp2, exp2, x); SAME(vvexpm1, expm1, x);
    SAME(vvlog, log, x); SAME(vvlog2, log2, x); SAME(vvlog10, log10, x); SAME(vvlog1p, log1p, x); SAME(vvlogb, logb, x);
    SAME(vvsin, sin, x); SAME(vvcos, cos, x); SAME(vvtan, tan, x); SAME(vvasin, asin, unit); SAME(vvacos, acos, unit); SAME(vvatan, atan, x);
    SAME(vvsinh, sinh, x); SAME(vvcosh, cosh, x); SAME(vvtanh, tanh, x); SAME(vvasinh, asinh, x); SAME(vvatanh, atanh, unit);
    SAME(vvfabs, fabs, y); SAME(vvceil, ceil, y); SAME(vvfloor, floor, y); SAME(vvint, trunc, y); SAME(vvnint, rint, y);
    vvacosh(z, x + 2, &(int){4}); for (int n = 0; n < 4; n++) NEAR(z[n], acosh(x[n + 2]), 1e-14);
    vvrec(z, x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], 1 / x[n], 1e-15);
    vvrsqrt(z, x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], 1 / sqrt(x[n]), 1e-14);
    vvsinpi(z, x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], sin(M_PI * x[n]), 1e-13);
    vvcospi(z, x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], cos(M_PI * x[n]), 1e-13);
    vvsqrtf(zf, xf, &count); for (int n = 0; n < 6; n++) NEAR(zf[n], sqrtf(xf[n]), 1e-6);
    vvexpf(zf, xf, &count); for (int n = 0; n < 6; n++) NEAR(zf[n], expf(xf[n]), 1e-6);
    vvsinf(zf, xf, &count); for (int n = 0; n < 6; n++) NEAR(zf[n], sinf(xf[n]), 1e-6);
    vvfloorf(zf, yf, &count); for (int n = 0; n < 6; n++) CHECK(zf[n] == floorf(yf[n]));

    // With two inputs the exponent, the divisor and the like come last; the power takes its exponent first.
    vvpow(z, y, x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], pow(x[n], y[n]), 1e-14);
    vvpowf(zf, yf, xf, &count); for (int n = 0; n < 6; n++) NEAR(zf[n], powf(xf[n], yf[n]), 1e-6);
    vvpows(z, &y[0], x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], pow(x[n], y[0]), 1e-14);
    vvdiv(z, y, x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], y[n] / x[n], 1e-15);
    vvatan2(z, y, x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], atan2(y[n], x[n]), 1e-14);
    vvfmod(z, y, x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], fmod(y[n], x[n]), 1e-14);
    vvremainder(z, y, x, &count); for (int n = 0; n < 6; n++) NEAR(z[n], remainder(y[n], x[n]), 1e-14);
    vvcopysign(z, x, y, &count); for (int n = 0; n < 6; n++) CHECK(z[n] == copysign(x[n], y[n]));
    vvnextafter(z, x, y, &count); for (int n = 0; n < 6; n++) CHECK(z[n] == nextafter(x[n], y[n]));
    vvsincos(z, w, x, &count); for (int n = 0; n < 6; n++) { NEAR(z[n], sin(x[n]), 1e-14); NEAR(w[n], cos(x[n]), 1e-14); }
    double complex turns[6];
    vvcosisin((__typeof__(double complex) *)turns, x, &count); for (int n = 0; n < 6; n++) { NEAR(creal(turns[n]), cos(x[n]), 1e-14); NEAR(cimag(turns[n]), sin(x[n]), 1e-14); }

    z[0] = 777; vvsqrt(z, x, &(int){0}); CHECK(z[0] == 777);
    const double edges[4] = {-1, 0, INFINITY, NAN};
    vvsqrt(z, edges, &(int){4}); CHECK(isnan(z[0]) && z[1] == 0 && z[2] == INFINITY && isnan(z[3]));
    vvlog(z, edges, &(int){4}); CHECK(isnan(z[0]) && z[1] == -INFINITY && z[2] == INFINITY && isnan(z[3]));
}

// MARK: - Integration

static int evaluations;
static void Square(void *context, size_t count, const double *x, double *y) { evaluations++; for (size_t n = 0; n < count; n++) y[n] = x[n] * x[n]; }
static void Bell(void *context, size_t count, const double *x, double *y) { evaluations++; for (size_t n = 0; n < count; n++) y[n] = exp(-x[n] * x[n]); }
static void Decay(void *context, size_t count, const double *x, double *y) { evaluations++; for (size_t n = 0; n < count; n++) y[n] = exp(-x[n]); }
static void Wave(void *context, size_t count, const double *x, double *y) { evaluations++; for (size_t n = 0; n < count; n++) y[n] = sin(200 * x[n]) + 1; }

static double Integrate(quadrature_function_array function, double a, double b, quadrature_integrator kind, size_t points, size_t intervals,
                        double absolute, double relative, quadrature_status *status, double *error) {
    quadrature_integrate_function f = {function, NULL};
    quadrature_integrate_options options = {kind, absolute, relative, points, intervals};
    evaluations = 0;
    return quadrature_integrate(&f, a, b, &options, status, error, 0, NULL);
}

static void TestIntegration(void) {
    quadrature_status status = 99; double error = -1, wave = 1 + (1 - cos(200)) / 200;
    for (quadrature_integrator kind = QUADRATURE_INTEGRATE_QNG; kind <= QUADRATURE_INTEGRATE_QAGS; kind++) {
        NEAR(Integrate(Square, 0, 3, kind, 21, 10, 1e-8, 1e-8, &status, &error), 9, 1e-12); CHECK(status == QUADRATURE_SUCCESS && error >= 0 && error < 1e-8);
        NEAR(Integrate(Square, 3, 0, kind, 21, 10, 1e-8, 1e-8, &status, &error), -9, 1e-12); CHECK(status == QUADRATURE_SUCCESS);
        CHECK(Integrate(Square, 2, 2, kind, 21, 10, 1e-8, 1e-8, &status, &error) == 0); CHECK(status == QUADRATURE_SUCCESS && error == 0 && evaluations == 1);
        NEAR(Integrate(Square, 0, 3, kind, 21, 10, 0, 1e-8, &status, &error), 9, 1e-12); CHECK(status == QUADRATURE_SUCCESS);
        NEAR(Integrate(Square, 0, 3, kind, 21, 10, -1, 1e-8, &status, &error), 9, 1e-12); CHECK(status == QUADRATURE_SUCCESS);
        NEAR(Integrate(Square, 0, 3, kind, 21, 10, 1e-8, 0, &status, &error), 9, 1e-12); CHECK(status == QUADRATURE_SUCCESS);
        // refusals
        error = -1; CHECK(Integrate(Square, 0, 3, kind, 21, 10, 0, 0, &status, &error) == 0); CHECK(status == QUADRATURE_INVALID_ARG_ERROR && error == 0 && evaluations == 0);
        CHECK(Integrate(Square, 0, 3, kind, 21, 10, 0, 1e-30, &status, &error) == 0); CHECK(status == QUADRATURE_INVALID_ARG_ERROR);
        // Not converged: the best estimate comes back beside the status.
        double rough = Integrate(Wave, 0, 1, kind, 21, 2, 1e-10, 1e-10, &status, &error);
        CHECK(status == QUADRATURE_INTEGRATE_MAX_EVAL_ERROR && error > 1e-10 && fabs(rough - wave) < 0.5);
        CHECK(isnan(Integrate(Square, NAN, 1, kind, 21, 10, 1e-8, 1e-8, &status, &error))); CHECK(status == QUADRATURE_INTEGRATE_MAX_EVAL_ERROR);
    }
    NEAR(Integrate(Wave, 0, 1, QUADRATURE_INTEGRATE_QAG, 21, 100, 1e-10, 1e-10, &status, &error), wave, 1e-10); CHECK(status == QUADRATURE_SUCCESS);
    NEAR(Integrate(Wave, 0, 1, QUADRATURE_INTEGRATE_QAGS, 0, 100, 1e-10, 1e-10, &status, &error), wave, 1e-10); CHECK(status == QUADRATURE_SUCCESS);

    // refusals, by integrator
    error = -1; CHECK(Integrate(Square, 0, 3, (quadrature_integrator)7, 21, 10, 1e-8, 1e-8, &status, &error) == 0); CHECK(status == QUADRATURE_ERROR && error == -1);
    CHECK(Integrate(Square, 0, 3, QUADRATURE_INTEGRATE_QAG, 21, 0, 1e-8, 1e-8, &status, &error) == 0); CHECK(status == QUADRATURE_INVALID_ARG_ERROR);
    CHECK(Integrate(Square, 0, 3, QUADRATURE_INTEGRATE_QAGS, 21, 0, 1e-8, 1e-8, &status, &error) == 0); CHECK(status == QUADRATURE_INVALID_ARG_ERROR);
    NEAR(Integrate(Square, 0, 3, QUADRATURE_INTEGRATE_QNG, 7, 0, 1e-8, 1e-8, &status, &error), 9, 1e-12); CHECK(status == QUADRATURE_SUCCESS);
    static const size_t allowed[] = {0, 15, 21, 31, 41, 51, 61}, others[] = {7, 20, 62};
    for (int n = 0; n < 7; n++) { NEAR(Integrate(Square, 0, 3, QUADRATURE_INTEGRATE_QAG, allowed[n], 10, 1e-8, 1e-8, &status, &error), 9, 1e-12); CHECK(status == QUADRATURE_SUCCESS); }
    for (int n = 0; n < 3; n++) {
        CHECK(Integrate(Square, 0, 3, QUADRATURE_INTEGRATE_QAG, others[n], 10, 1e-8, 1e-8, &status, &error) == 0); CHECK(status == QUADRATURE_INVALID_ARG_ERROR);
        NEAR(Integrate(Square, 0, 3, QUADRATURE_INTEGRATE_QAGS, others[n], 10, 1e-8, 1e-8, &status, &error), 9, 1e-12); CHECK(status == QUADRATURE_SUCCESS);
    }
    quadrature_integrate_function f = {Square, NULL}; quadrature_integrate_options options = {QUADRATURE_INTEGRATE_QAG, 1e-8, 1e-8, 21, 10};
    char room[QUADRATURE_INTEGRATE_QAG_WORKSPACE_PER_INTERVAL * 10];
    CHECK(quadrature_integrate(&f, 0, 3, &options, &status, &error, 16, room) == 0); CHECK(status == QUADRATURE_INVALID_ARG_ERROR);
    NEAR(quadrature_integrate(&f, 0, 3, &options, &status, &error, sizeof room, room), 9, 1e-12); CHECK(status == QUADRATURE_SUCCESS);
    NEAR(quadrature_integrate(&f, 0, 3, &options, NULL, NULL, 0, NULL), 9, 1e-12);

    // one interval
    NEAR(Integrate(Square, 0, 3, QUADRATURE_INTEGRATE_QAG, 21, 1, 1e-8, 1e-8, &status, &error), 9, 1e-12); CHECK(status == QUADRATURE_SUCCESS);
    NEAR(Integrate(Square, 0, 3, QUADRATURE_INTEGRATE_QAGS, 21, 1, 1e-8, 1e-8, &status, &error), 9, 1e-12); CHECK(status == QUADRATURE_INTEGRATE_MAX_EVAL_ERROR);

    // infinite bounds: only the last integrator has them
    NEAR(Integrate(Bell, -INFINITY, INFINITY, QUADRATURE_INTEGRATE_QAGS, 0, 50, 1e-9, 1e-9, &status, &error), sqrt(M_PI), 1e-9); CHECK(status == QUADRATURE_SUCCESS);
    NEAR(Integrate(Bell, INFINITY, -INFINITY, QUADRATURE_INTEGRATE_QAGS, 0, 50, 1e-9, 1e-9, &status, &error), -sqrt(M_PI), 1e-9);
    NEAR(Integrate(Decay, 0, INFINITY, QUADRATURE_INTEGRATE_QAGS, 0, 50, 1e-9, 1e-9, &status, &error), 1, 1e-9); CHECK(status == QUADRATURE_SUCCESS);
    NEAR(Integrate(Bell, -INFINITY, 0, QUADRATURE_INTEGRATE_QAGS, 0, 50, 1e-9, 1e-9, &status, &error), sqrt(M_PI) / 2, 1e-9); CHECK(status == QUADRATURE_SUCCESS);
    CHECK(Integrate(Bell, -INFINITY, INFINITY, QUADRATURE_INTEGRATE_QNG, 0, 50, 1e-9, 1e-9, &status, &error) == 0); CHECK(status == QUADRATURE_INVALID_ARG_ERROR && evaluations == 0);
    CHECK(isnan(Integrate(Bell, -INFINITY, INFINITY, QUADRATURE_INTEGRATE_QAG, 21, 20, 1e-9, 1e-9, &status, &error))); CHECK(status == QUADRATURE_INTEGRATE_MAX_EVAL_ERROR && isnan(error));
    CHECK(isnan(Integrate(Decay, 0, INFINITY, QUADRATURE_INTEGRATE_QAG, 21, 20, 1e-9, 1e-9, &status, &error))); CHECK(status == QUADRATURE_INTEGRATE_BAD_BEHAVIOUR_ERROR && isnan(error));
}

static void TestThreading(void) {
    CHECK(BLASGetThreading() == BLAS_THREADING_MULTI_THREADED);
    CHECK(BLASSetThreading(BLAS_THREADING_SINGLE_THREADED) == 0); CHECK(BLASGetThreading() == BLAS_THREADING_SINGLE_THREADED);
    CHECK(BLASSetThreading(BLAS_THREADING_MAX_OPTIONS) == -1); CHECK(BLASGetThreading() == BLAS_THREADING_SINGLE_THREADED);
    CHECK(BLASSetThreading(BLAS_THREADING_MULTI_THREADED) == 0); CHECK(BLASGetThreading() == BLAS_THREADING_MULTI_THREADED);
}

// MARK: - Sparse factorizations

// The options of a factorization that is given none, and the matrix that stands for none. Observed on macOS 27.0.
#define FACTOR_DEFAULTS(type, pivot, zero) \
    do { \
        SparseNumericFactorOptions options = _SparseDefaultNumericFactorOptions_##type; \
        CHECK(options.control == SparseDefaultControl); CHECK(options.scalingMethod == SparseScalingDefault); \
        CHECK(options.scaling == NULL); CHECK(options.pivotTolerance == (pivot)); CHECK(options.zeroTolerance == (zero)); \
        SparseMatrix_##type none = _SparseNullMatrix_##type; \
        CHECK(none.structure.rowCount == -1); CHECK(none.structure.columnCount == -1); CHECK(none.structure.blockSize == 0); \
        CHECK(none.structure.columnStarts == NULL); CHECK(none.structure.rowIndices == NULL); CHECK(none.data == NULL); \
        CHECK(!none.structure.attributes.transpose); CHECK(none.structure.attributes.kind == SparseOrdinary); \
        CHECK(none.structure.attributes.triangle == SparseUpperTriangle); CHECK(!none.structure.attributes._allocatedBySparse); \
    } while (0)

static void TestSparseDefaults(void) {
    FACTOR_DEFAULTS(Double, 0x1.47ae147ae147bp-7, 0x1.a36e2eb1c432dp-66);
    FACTOR_DEFAULTS(Complex_Double, 0x1.47ae147ae147bp-7, 0x1.a36e2eb1c432dp-66);
    FACTOR_DEFAULTS(Float, 0x1.999999999999ap-4, 0x1.a36e2eb1c432dp-37);
    FACTOR_DEFAULTS(Complex_Float, 0x1.999999999999ap-4, 0x1.a36e2eb1c432dp-37);

    SparseSymbolicFactorOptions options = _SparseDefaultSymbolicFactorOptions;
    CHECK(options.control == SparseDefaultControl); CHECK(options.orderMethod == SparseOrderDefault);
    CHECK(options.order == NULL); CHECK(options.ignoreRowsAndColumns == NULL); CHECK(options.reportError == NULL);
    CHECK(options.malloc == malloc); CHECK(options.free == free);
}

int main(void) {
    @autoreleasepool {
        TestElements(); TestLimits(); TestReductions(); TestConversions(); TestGenerators(); TestWindows(); TestComplex(); TestMatrices();
        TestTransforms(); TestForce(); TestIntegration(); TestThreading(); TestSparseDefaults();
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
