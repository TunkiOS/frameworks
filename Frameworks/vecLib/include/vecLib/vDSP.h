#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <stdint.h>
#include <stdbool.h>
#include <TargetConditionals.h>
#include <CoreFoundation/CFAvailability.h>

#define vDSP_Version0 1155
#define vDSP_Version1 61

typedef unsigned long vDSP_Length;
typedef long vDSP_Stride;

#ifdef __cplusplus
extern "C" {
#endif

struct DSPComplex {
    float real;
    float imag;
};
typedef struct DSPComplex DSPComplex;

struct DSPDoubleComplex {
    double real;
    double imag;
};
typedef struct DSPDoubleComplex DSPDoubleComplex;

struct DSPSplitComplex {
    float * _Nonnull realp;
    float * _Nonnull imagp;
};
typedef struct DSPSplitComplex DSPSplitComplex;

struct DSPDoubleSplitComplex {
    double * _Nonnull realp;
    double * _Nonnull imagp;
};
typedef struct DSPDoubleSplitComplex DSPDoubleSplitComplex;
typedef int FFTDirection;
typedef int FFTRadix;

enum {
    kFFTDirection_Forward = +1,
    kFFTDirection_Inverse = -1
};

enum {
    kFFTRadix2 = 0,
    kFFTRadix3 = 1,
    kFFTRadix5 = 2
};

enum {
    vDSP_HALF_WINDOW = 1,
    vDSP_HANN_DENORM = 0,
    vDSP_HANN_NORM = 2
};

typedef struct {
    uint8_t bytes[3];
} vDSP_uint24;

typedef struct {
    uint8_t bytes[3];
} vDSP_int24;
struct OpaqueFFTSetup;
typedef struct OpaqueFFTSetup *FFTSetup;
struct OpaqueFFTSetupD;
typedef struct OpaqueFFTSetupD *FFTSetupD;
struct vDSP_biquad_SetupStruct;
typedef struct vDSP_biquad_SetupStruct *vDSP_biquad_Setup;
struct vDSP_biquad_SetupStructD;
typedef struct vDSP_biquad_SetupStructD *vDSP_biquad_SetupD;
struct vDSP_biquadm_SetupStruct;
typedef struct vDSP_biquadm_SetupStruct *vDSP_biquadm_Setup;
struct vDSP_biquadm_SetupStructD;
typedef struct vDSP_biquadm_SetupStructD *vDSP_biquadm_SetupD;
extern FFTSetup _Nullable vDSP_create_fftsetup(vDSP_Length __Log2n, FFTRadix __Radix) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_destroy_fftsetup(FFTSetup _Nullable __setup) API_AVAILABLE(macos(10.0), ios(4.0));
extern FFTSetupD _Nullable vDSP_create_fftsetupD(vDSP_Length __Log2n, FFTRadix __Radix) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_destroy_fftsetupD(FFTSetupD _Nullable __setup) API_AVAILABLE(macos(10.2), ios(4.0));
extern vDSP_biquad_Setup _Nullable vDSP_biquad_CreateSetup(const double * _Nonnull __Coefficients, vDSP_Length __M) API_AVAILABLE(macos(10.9), ios(6.0));
extern vDSP_biquad_SetupD _Nullable vDSP_biquad_CreateSetupD(const double * _Nonnull __Coefficients, vDSP_Length __M) API_AVAILABLE(macos(10.9), ios(6.0));
extern void vDSP_biquad_SetCoefficientsDouble(vDSP_biquad_Setup _Nonnull __setup, const double * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __nsec) API_AVAILABLE(macos(12.0), ios(15.0));
extern void vDSP_biquad_SetCoefficientsSingle(vDSP_biquad_Setup _Nonnull __setup, const float * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __nsec) API_AVAILABLE(macos(12.0), ios(15.0));
extern void vDSP_biquad_DestroySetup(vDSP_biquad_Setup _Nullable __setup) API_AVAILABLE(macos(10.9), ios(6.0));
extern void vDSP_biquad_DestroySetupD(vDSP_biquad_SetupD _Nullable __setup) API_AVAILABLE(macos(10.9), ios(6.0));
extern vDSP_biquadm_Setup _Nullable vDSP_biquadm_CreateSetup(const double * _Nonnull __coeffs, vDSP_Length __M, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern vDSP_biquadm_SetupD _Nullable vDSP_biquadm_CreateSetupD(const double * _Nonnull __coeffs, vDSP_Length __M, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_biquadm_DestroySetup(vDSP_biquadm_Setup _Nonnull __setup) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_biquadm_DestroySetupD(vDSP_biquadm_SetupD _Nonnull __setup) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_biquadm_CopyState(vDSP_biquadm_Setup _Nonnull __dest, const struct vDSP_biquadm_SetupStruct * _Nonnull __src) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_biquadm_CopyStateD(vDSP_biquadm_SetupD _Nonnull __dest, const struct vDSP_biquadm_SetupStructD * _Nonnull __src) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_biquadm_ResetState(vDSP_biquadm_Setup _Nonnull __setup) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_biquadm_ResetStateD(vDSP_biquadm_SetupD _Nonnull __setup) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_biquadm_SetCoefficientsDouble(vDSP_biquadm_Setup _Nonnull __setup, const double * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) API_AVAILABLE(macos(10.11), ios(9.0));
extern void vDSP_biquadm_SetCoefficientsDoubleD(vDSP_biquadm_SetupD _Nonnull __setup, const double * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) API_AVAILABLE(macos(13.0), ios(16.0));
extern void vDSP_biquadm_SetTargetsDouble(vDSP_biquadm_Setup _Nonnull __setup, const double * _Nonnull __targets, float __interp_rate, float __interp_threshold, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) API_AVAILABLE(macos(10.11), ios(9.0));
extern void vDSP_biquadm_SetTargetsDoubleD(vDSP_biquadm_SetupD _Nonnull __setup, const double * _Nonnull __targets, double __interp_rate, double __interp_threshold, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) API_AVAILABLE(macos(13.0), ios(16.0));
extern void vDSP_biquadm_SetCoefficientsSingle(vDSP_biquadm_Setup _Nonnull __setup, const float * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) API_AVAILABLE(macos(10.11), ios(9.0));
extern void vDSP_biquadm_SetCoefficientsSingleD(vDSP_biquadm_SetupD _Nonnull __setup, const float * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) API_AVAILABLE(macos(13.0), ios(16.0));
extern void vDSP_biquadm_SetTargetsSingle(vDSP_biquadm_Setup _Nonnull __setup, const float * _Nonnull __targets, float __interp_rate, float __interp_threshold, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) API_AVAILABLE(macos(10.11), ios(9.0));
extern void vDSP_biquadm_SetTargetsSingleD(vDSP_biquadm_SetupD _Nonnull __setup, const float * _Nonnull __targets, double __interp_rate, double __interp_threshold, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) API_AVAILABLE(macos(13.0), ios(16.0));
extern void vDSP_biquadm_SetActiveFilters(vDSP_biquadm_Setup _Nonnull __setup, const bool * _Nonnull __filter_states) API_AVAILABLE(macos(10.11), ios(9.0));
extern void vDSP_biquadm_SetActiveFiltersD(vDSP_biquadm_SetupD _Nonnull __setup, const bool * _Nonnull __filter_states) API_AVAILABLE(macos(13.0), ios(16.0));
extern void vDSP_ctoz(const DSPComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Z, vDSP_Stride __IZ, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_ctozD(const DSPDoubleComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Z, vDSP_Stride __IZ, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_ztoc(const DSPSplitComplex * _Nonnull __Z, vDSP_Stride __IZ, DSPComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_ztocD(const DSPDoubleSplitComplex * _Nonnull __Z, vDSP_Stride __IZ, DSPDoubleComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft_zip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft_zipD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft_zipt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft_ziptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft_zopt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft_zoptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft_zrip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft_zripD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft_zript(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft_zriptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft_zrop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft_zropD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft_zropt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft_zroptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft2d_zip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft2d_zipD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft2d_zipt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC1, vDSP_Stride __IC0, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft2d_ziptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft2d_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft2d_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft2d_zopt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft2d_zoptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft2d_zrip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft2d_zripD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft2d_zript(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft2d_zriptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft2d_zrop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft2d_zropt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_fft2d_zropD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft2d_zroptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zipD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zipt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_ziptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zopt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zoptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zrip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zripD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zript(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zriptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zrop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zropt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zropD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fftm_zroptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_fft3_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_DEPRECATED("No longer supported.", macos(10.2, 10.11), ios(4.0, 9.0));
extern void vDSP_fft3_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_DEPRECATED("No longer supported.", macos(10.2, 10.11), ios(4.0, 9.0));
extern void vDSP_fft5_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_DEPRECATED("No longer supported.", macos(10.2, 10.11), ios(4.0, 9.0));
extern void vDSP_fft5_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) API_DEPRECATED("No longer supported.", macos(10.2, 10.11), ios(4.0, 9.0));
extern void vDSP_biquad(const struct vDSP_biquad_SetupStruct * _Nonnull __Setup, float * _Nonnull __Delay, const float * _Nonnull __X, vDSP_Stride __IX, float * _Nonnull __Y, vDSP_Stride __IY, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(6.0));
extern void vDSP_biquadD(const struct vDSP_biquad_SetupStructD * _Nonnull __Setup, double * _Nonnull __Delay, const double * _Nonnull __X, vDSP_Stride __IX, double * _Nonnull __Y, vDSP_Stride __IY, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(6.0));
extern void vDSP_biquadm(vDSP_biquadm_Setup _Nonnull __Setup, const float * _Nonnull * _Nonnull __X, vDSP_Stride __IX, float * _Nonnull * _Nonnull __Y, vDSP_Stride __IY, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_biquadmD(vDSP_biquadm_SetupD _Nonnull __Setup, const double * _Nonnull * _Nonnull __X, vDSP_Stride __IX, double * _Nonnull * _Nonnull __Y, vDSP_Stride __IY, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_conv(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __F, vDSP_Stride __IF, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_convD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __F, vDSP_Stride __IF, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zconv(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __F, vDSP_Stride __IF, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zconvD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __F, vDSP_Stride __IF, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_f3x3(const float * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const float * _Nonnull __F, float * _Nonnull __C) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_f3x3D(const double * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const double * _Nonnull __F, double * _Nonnull __C) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_f5x5(const float * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const float * _Nonnull __F, float * _Nonnull __C) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_f5x5D(const double * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const double * _Nonnull __F, double * _Nonnull __C) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_imgfir(const float * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const float * _Nonnull __F, float * _Nonnull __C, vDSP_Length __P, vDSP_Length __Q) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_imgfirD(const double * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const double * _Nonnull __F, double * _Nonnull __C, vDSP_Length __P, vDSP_Length __Q) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_mtrans(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_mtransD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_mmul(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_mmulD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zmma(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zmmaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zmms(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zmmsD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zvmmaa(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, const DSPSplitComplex * _Nonnull __E, vDSP_Stride __IE, const DSPSplitComplex * _Nonnull __F, vDSP_Stride __IF, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_zvmmaaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, const DSPDoubleSplitComplex * _Nonnull __E, vDSP_Stride __IE, const DSPDoubleSplitComplex * _Nonnull __F, vDSP_Stride __IF, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_zmsm(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zmsmD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zmmul(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zmmulD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vadd(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_vaddD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vaddi(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, vDSP_Stride __IB, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_zvadd(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zvaddD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zrvadd(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zrvaddD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vsub(const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_vsubD(const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zvsub(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zvsubD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vmul(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_vmulD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zrvmul(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zrvmulD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vdiv(const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vdivD(const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vdivi(const int * _Nonnull __B, vDSP_Stride __IB, const int * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvdiv(const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvdivD(const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zrvdiv(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zrvdivD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsmul(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_vsmulD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vsq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_vsqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vssq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_vssqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_distancesq(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.8), ios(5.0));
extern void vDSP_distancesqD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_dotpr(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_dotprD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zdotpr(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zdotprD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zrdotpr(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zrdotprD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vam(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_vamD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __IDD, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vma(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvma(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_zvmaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_zvmul(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zvmulD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zidotpr(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zidotprD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zvcma(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zvcmaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_zrvsub(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.0), ios(4.0));
extern void vDSP_zrvsubD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.2), ios(4.0));
extern void vDSP_vdpsp(const double * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vspdp(const float * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vabs(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vabsD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vabsi(const int * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvabs(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvabsD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_veqvi(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, vDSP_Stride __IB, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfill(const float * _Nonnull __A, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfillD(const double * _Nonnull __A, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfilli(const int * _Nonnull __A, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvfill(const DSPSplitComplex * _Nonnull __A, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvfillD(const DSPDoubleSplitComplex * _Nonnull __A, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsadd(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsaddD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsaddi(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsdiv(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsdivD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsdivi(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zaspec(const DSPSplitComplex * _Nonnull __A, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zaspecD(const DSPDoubleSplitComplex * _Nonnull __A, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_blkman_window(float * _Nonnull __C, vDSP_Length __N, int __Flag) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_blkman_windowD(double * _Nonnull __C, vDSP_Length __N, int __Flag) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zcoher(const float * _Nonnull __A, const float * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, float * _Nonnull __D, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zcoherD(const double * _Nonnull __A, const double * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, double * _Nonnull __D, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_desamp(const float * _Nonnull __A, vDSP_Stride __DF, const float * _Nonnull __F, float * _Nonnull __C, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_desampD(const double * _Nonnull __A, vDSP_Stride __DF, const double * _Nonnull __F, double * _Nonnull __C, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zrdesamp(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __DF, const float * _Nonnull __F, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zrdesampD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __DF, const double * _Nonnull __F, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_ztrans(const float * _Nonnull __A, const DSPSplitComplex * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_ztransD(const double * _Nonnull __A, const DSPDoubleSplitComplex * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zcspec(const DSPSplitComplex * _Nonnull __A, const DSPSplitComplex * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zcspecD(const DSPDoubleSplitComplex * _Nonnull __A, const DSPDoubleSplitComplex * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvcmul(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvcmulD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __iC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvconj(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvconjD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvzsml(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvzsmlD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvmags(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvmagsD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvmgsa(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvmgsaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvmov(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvmovD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvneg(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvnegD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvphas(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvphasD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvsma(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_zvsmaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_deq22(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_deq22D(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_hamm_window(float * _Nonnull __C, vDSP_Length __N, int __Flag) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_hamm_windowD(double * _Nonnull __C, vDSP_Length __N, int __Flag) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_hann_window(float * _Nonnull __C, vDSP_Length __N, int __Flag) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_hann_windowD(double * _Nonnull __C, vDSP_Length __N, int __Flag) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_maxmgv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_maxmgvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_maxmgvi(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_maxmgviD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_maxv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_maxvD(const double * _Nonnull __A, vDSP_Stride __I, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_maxvi(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_maxviD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_meamgv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_meamgvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_meanv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_meanvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_measqv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_measqvD(const double * _Nonnull __A, vDSP_Stride __I, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_minmgv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_minmgvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_minmgvi(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_minmgviD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_minv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_minvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_minvi(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_minviD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_mmov(const float * _Nonnull __A, float * _Nonnull __C, vDSP_Length __M, vDSP_Length __N, vDSP_Length __TA, vDSP_Length __TC) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_mmovD(const double * _Nonnull __A, double * _Nonnull __C, vDSP_Length __M, vDSP_Length __N, vDSP_Length __TA, vDSP_Length __TC) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_mvessq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_mvessqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_nzcros(const float * _Nonnull __A, vDSP_Stride __IA, vDSP_Length __B, vDSP_Length * _Nonnull __C, vDSP_Length * _Nonnull __D, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_nzcrosD(const double * _Nonnull __A, vDSP_Stride __IA, vDSP_Length __B, vDSP_Length * _Nonnull __C, vDSP_Length * _Nonnull __D, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_polar(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_polarD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_rect(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_rectD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_rmsqv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_rmsqvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_svdiv(const float * _Nonnull __A, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_svdivD(const double * _Nonnull __A, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_sve(const float * _Nonnull __A, vDSP_Stride __I, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_sveD(const double * _Nonnull __A, vDSP_Stride __I, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_svemg(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_svemgD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_svesq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_svesqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_sve_svesq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __Sum, float * _Nonnull __SumOfSquares, vDSP_Length __N) API_AVAILABLE(macos(10.8), ios(6.0));
extern void vDSP_sve_svesqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __Sum, double * _Nonnull __SumOfSquares, vDSP_Length __N) API_AVAILABLE(macos(10.8), ios(6.0));
extern void vDSP_normalize(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nullable __C, vDSP_Stride __IC, float * _Nonnull __Mean, float * _Nonnull __StandardDeviation, vDSP_Length __N) API_AVAILABLE(macos(10.8), ios(6.0));
extern void vDSP_normalizeD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nullable __C, vDSP_Stride __IC, double * _Nonnull __Mean, double * _Nonnull __StandardDeviation, vDSP_Length __N) API_AVAILABLE(macos(10.8), ios(6.0));
extern void vDSP_svs(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_svsD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vaam(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vaamD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vasbm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vasbmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vasm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vasmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vavlin(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vavlinD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vclip(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vclipD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vclipc(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N, vDSP_Length * _Nonnull __NLow, vDSP_Length * _Nonnull __NHigh) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vclipcD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N, vDSP_Length * _Nonnull __NLow, vDSP_Length * _Nonnull __NHigh) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vclr(float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vclrD(double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vcmprs(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vcmprsD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vdbcon(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, unsigned int __F) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vdbconD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, unsigned int __F) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vdist(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vdistD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_venvlp(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_venvlpD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfix8(const float * _Nonnull __A, vDSP_Stride __IA, char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfix8D(const double * _Nonnull __A, vDSP_Stride __IA, char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfix16(const float * _Nonnull __A, vDSP_Stride __IA, short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfix16D(const double * _Nonnull __A, vDSP_Stride __IA, short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfix32(const float * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfix32D(const double * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixu8(const float * _Nonnull __A, vDSP_Stride __IA, unsigned char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixu8D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixu16(const float * _Nonnull __A, vDSP_Stride __IA, unsigned short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixu16D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixu32(const float * _Nonnull __A, vDSP_Stride __IA, unsigned int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixu32D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsmfixu24(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_uint24 * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_vsmfix24(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_int24 * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_vfltu24(const vDSP_uint24 * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_vflt24(const vDSP_int24 * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_vfltsmu24(const vDSP_uint24 * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_vfltsm24(const vDSP_int24 * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(7.0));
extern void vDSP_vfixr8(const float * _Nonnull __A, vDSP_Stride __IA, char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixr8D(const double * _Nonnull __A, vDSP_Stride __IA, char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixr16(const float * _Nonnull __A, vDSP_Stride __IA, short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixr16D(const double * _Nonnull __A, vDSP_Stride __IA, short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixr32(const float * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixr32D(const double * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixru8(const float * _Nonnull __A, vDSP_Stride __IA, unsigned char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixru8D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixru16(const float * _Nonnull __A, vDSP_Stride __IA, unsigned short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixru16D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixru32(const float * _Nonnull __A, vDSP_Stride __IA, unsigned int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfixru32D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vflt8(const char * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vflt8D(const char * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vflt16(const short * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vflt16D(const short * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vflt32(const int * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vflt32D(const int * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfltu8(const unsigned char * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfltu8D(const unsigned char * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfltu16(const unsigned short * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfltu16D(const unsigned short * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfltu32(const unsigned int * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfltu32D(const unsigned int * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfrac(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vfracD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vgathr(const float * _Nonnull __A, const vDSP_Length * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vgathrD(const double * _Nonnull __A, const vDSP_Length * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vgathra(const float *const _Nonnull * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vgathraD(const double *const _Nonnull * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vgen(const float * _Nonnull __A, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vgenD(const double * _Nonnull __A, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vgenp(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vgenpD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_viclip(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_viclipD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vindex(const float * _Nonnull __A, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vindexD(const double * _Nonnull __A, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vintb(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vintbD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vlim(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vlimD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vlint(const float * _Nonnull __A, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vlintD(const double * _Nonnull __A, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmax(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmaxD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmaxmg(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmaxmgD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vswmax(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __WindowLength) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_vswmaxD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __WindowLength) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_vmin(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vminD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vminmg(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vminmgD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmma(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmmaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmmsb(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmmsbD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmsa(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmsaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmsb(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vmsbD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vnabs(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vnabsD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vneg(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vnegD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vpoly(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vpolyD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vpythg(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vpythgD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vqint(const float * _Nonnull __A, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vqintD(const double * _Nonnull __A, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vramp(const float * _Nonnull __A, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vrampD(const double * _Nonnull __A, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vrsum(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __S, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vrsumD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __S, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vrvrs(float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vrvrsD(double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsbm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsbmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsbsbm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsbsbmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsbsm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsbsmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsimps(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsimpsD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsma(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsmaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsmsa(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsmsaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsmsb(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsmsbD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsmsma(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.9), ios(6.0));
extern void vDSP_vsmsmaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
extern void vDSP_vsort(float * _Nonnull __C, vDSP_Length __N, int __Order) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsortD(double * _Nonnull __C, vDSP_Length __N, int __Order) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsorti(const float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length * _Nullable __Temporary, vDSP_Length __N, int __Order) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vsortiD(const double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length * _Nullable __Temporary, vDSP_Length __N, int __Order) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vswap(float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __B, vDSP_Stride __IB, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vswapD(double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __B, vDSP_Stride __IB, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vswsum(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vswsumD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vtabi(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __S1, const float * _Nonnull __S2, const float * _Nonnull __C, vDSP_Length __M, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vtabiD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __S1, const double * _Nonnull __S2, const double * _Nonnull __C, vDSP_Length __M, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vthr(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vthrD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vthres(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vthresD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vthrsc(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vthrscD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vtmerg(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vtmergD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vtrapz(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_vtrapzD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_wiener(vDSP_Length __L, const float * _Nonnull __A, const float * _Nonnull __C, float * _Nonnull __F, float * _Nonnull __P, int __Flag, int * _Nonnull __Error) API_AVAILABLE(macos(10.4), ios(4.0));
extern void vDSP_wienerD(vDSP_Length __L, const double * _Nonnull __A, const double * _Nonnull __C, double * _Nonnull __F, double * _Nonnull __P, int __Flag, int * _Nonnull __Error) API_AVAILABLE(macos(10.4), ios(4.0));
void vDSP_FFT16_copv(float * _Nonnull __Output, const float * _Nonnull __Input, FFTDirection __Direction) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_FFT32_copv(float * _Nonnull __Output, const float * _Nonnull __Input, FFTDirection __Direction) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_FFT16_zopv(float * _Nonnull __Or, float * _Nonnull __Oi, const float * _Nonnull __Ir, const float * _Nonnull __Ii, FFTDirection __Direction) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_FFT32_zopv(float * _Nonnull __Or, float * _Nonnull __Oi, const float * _Nonnull __Ir, const float * _Nonnull __Ii, FFTDirection __Direction) API_AVAILABLE(macos(10.6), ios(4.0));
struct vDSP_DFT_SetupStruct;
typedef struct vDSP_DFT_SetupStruct *vDSP_DFT_Setup;
struct vDSP_DFT_SetupStructD;
typedef struct vDSP_DFT_SetupStructD *vDSP_DFT_SetupD;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) vDSP_DFT_Direction : int;
typedef enum vDSP_DFT_Direction vDSP_DFT_Direction;

enum vDSP_DFT_Direction : int {
    vDSP_DFT_FORWARD = +1,
    vDSP_DFT_INVERSE = -1
};
#else
typedef int vDSP_DFT_Direction;

enum {
    vDSP_DFT_FORWARD = +1,
    vDSP_DFT_INVERSE = -1
};
#endif
struct vDSP_DFT_Interleaved_SetupStruct;
typedef struct vDSP_DFT_Interleaved_SetupStruct *vDSP_DFT_Interleaved_Setup;
struct vDSP_DFT_Interleaved_SetupStructD;
typedef struct vDSP_DFT_Interleaved_SetupStructD *vDSP_DFT_Interleaved_SetupD;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) vDSP_DFT_RealtoComplex : bool;
typedef enum vDSP_DFT_RealtoComplex vDSP_DFT_RealtoComplex;

enum vDSP_DFT_RealtoComplex : bool {
    vDSP_DFT_Interleaved_ComplextoComplex = 0,
    vDSP_DFT_Interleaved_RealtoComplex = 1
};
#else
typedef bool vDSP_DFT_RealtoComplex;

enum {
    vDSP_DFT_Interleaved_ComplextoComplex = 0,
    vDSP_DFT_Interleaved_RealtoComplex = 1
};
#endif
vDSP_DFT_Setup _Nullable vDSP_DFT_CreateSetup(vDSP_DFT_Setup _Nullable __Previous, vDSP_Length __Length) API_AVAILABLE(macos(10.6), ios(4.0));
vDSP_DFT_Setup _Nullable vDSP_DFT_zop_CreateSetup(vDSP_DFT_Setup _Nullable __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction) API_AVAILABLE(macos(10.7), ios(4.0));
vDSP_DFT_SetupD _Nullable vDSP_DFT_zop_CreateSetupD(vDSP_DFT_SetupD _Nullable __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction) API_AVAILABLE(macos(10.9), ios(7.0));
vDSP_DFT_Setup _Nullable vDSP_DFT_zrop_CreateSetup(vDSP_DFT_Setup _Nullable __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction) API_AVAILABLE(macos(10.7), ios(4.0));
vDSP_DFT_SetupD _Nullable vDSP_DFT_zrop_CreateSetupD(vDSP_DFT_SetupD _Nullable __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction) API_AVAILABLE(macos(10.9), ios(7.0));
void vDSP_DFT_DestroySetup(vDSP_DFT_Setup _Nullable __Setup) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_DFT_DestroySetupD(vDSP_DFT_SetupD _Nullable __Setup) API_AVAILABLE(macos(10.9), ios(7.0));
void vDSP_DFT_zop(const struct vDSP_DFT_SetupStruct * _Nonnull __Setup, const float * _Nonnull __Ir, const float * _Nonnull __Ii, vDSP_Stride __Is, float * _Nonnull __Or, float * _Nonnull __Oi, vDSP_Stride __Os, vDSP_DFT_Direction __Direction) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_DFT_Execute(const struct vDSP_DFT_SetupStruct * _Nonnull __Setup, const float * _Nonnull __Ir, const float * _Nonnull __Ii, float * _Nonnull __Or, float * _Nonnull __Oi) API_AVAILABLE(macos(10.7), ios(4.0));
void vDSP_DFT_ExecuteD(const struct vDSP_DFT_SetupStructD * _Nonnull __Setup, const double * _Nonnull __Ir, const double * _Nonnull __Ii, double * _Nonnull __Or, double * _Nonnull __Oi) API_AVAILABLE(macos(10.9), ios(7.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) vDSP_DCT_Type : int;
typedef enum vDSP_DCT_Type vDSP_DCT_Type;

enum vDSP_DCT_Type : int {
    vDSP_DCT_II = 2,
    vDSP_DCT_III = 3,
    vDSP_DCT_IV = 4
};
#else
typedef int vDSP_DCT_Type;

enum {
    vDSP_DCT_II = 2,
    vDSP_DCT_III = 3,
    vDSP_DCT_IV = 4
};
#endif
vDSP_DFT_Setup _Nullable vDSP_DCT_CreateSetup(vDSP_DFT_Setup _Nullable __Previous, vDSP_Length __Length, vDSP_DCT_Type __Type) API_AVAILABLE(macos(10.9), ios(6.0));
void vDSP_DCT_Execute(const struct vDSP_DFT_SetupStruct * _Nonnull __Setup, const float * _Nonnull __Input, float * _Nonnull __Output) API_AVAILABLE(macos(10.9), ios(6.0));
vDSP_DFT_Interleaved_Setup _Nullable vDSP_DFT_Interleaved_CreateSetup(vDSP_DFT_Interleaved_Setup _Nullable Previous, vDSP_Length Length, vDSP_DFT_Direction Direction, vDSP_DFT_RealtoComplex RealtoComplex) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
vDSP_DFT_Interleaved_SetupD _Nullable vDSP_DFT_Interleaved_CreateSetupD(vDSP_DFT_Interleaved_SetupD _Nullable Previous, vDSP_Length Length, vDSP_DFT_Direction Direction, vDSP_DFT_RealtoComplex RealtoComplex) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
void vDSP_DFT_Interleaved_Execute(const vDSP_DFT_Interleaved_Setup _Nonnull Setup, const DSPComplex * _Nonnull Iri, DSPComplex * _Nonnull Ori) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
void vDSP_DFT_Interleaved_ExecuteD(const vDSP_DFT_Interleaved_SetupD _Nonnull Setup, const DSPDoubleComplex * _Nonnull Iri, DSPDoubleComplex * _Nonnull Ori) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
void vDSP_DFT_Interleaved_DestroySetup(vDSP_DFT_Interleaved_Setup _Nullable Setup) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
void vDSP_DFT_Interleaved_DestroySetupD(vDSP_DFT_Interleaved_SetupD _Nullable Setup) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
void vDSP_dotpr2(const float * _Nonnull __A0, vDSP_Stride __IA0, const float * _Nonnull __A1, vDSP_Stride __IA1, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C0, float * _Nonnull __C1, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_dotpr2D(const double * _Nonnull __A0, vDSP_Stride __IA0, const double * _Nonnull __A1, vDSP_Stride __IA1, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C0, double * _Nonnull __C1, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
void vDSP_dotpr_s1_15(const short * _Nonnull __A, vDSP_Stride __IA, const short * _Nonnull __B, vDSP_Stride __IB, short * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_dotpr2_s1_15(const short * _Nonnull __A0, vDSP_Stride __IA0, const short * _Nonnull __A1, vDSP_Stride __IA1, const short * _Nonnull __B, vDSP_Stride __IB, short * _Nonnull __C0, short * _Nonnull __C1, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_dotpr_s8_24(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, vDSP_Stride __IB, int * _Nonnull __C, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_dotpr2_s8_24(const int * _Nonnull __A0, vDSP_Stride __IA0, const int * _Nonnull __A1, vDSP_Stride __IA1, const int * _Nonnull __B, vDSP_Stride __IB, int * _Nonnull __C0, int * _Nonnull __C1, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vaddsub(const float * _Nonnull __I0, vDSP_Stride __I0S, const float * _Nonnull __I1, vDSP_Stride __I1S, float * _Nonnull __O0, vDSP_Stride __O0S, float * _Nonnull __O1, vDSP_Stride __O1S, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
void vDSP_vaddsubD(const double * _Nonnull __I0, vDSP_Stride __I0S, const double * _Nonnull __I1, vDSP_Stride __I1S, double * _Nonnull __O0, vDSP_Stride __O0S, double * _Nonnull __O1, vDSP_Stride __O1S, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
void vDSP_vrampmul(const float * _Nonnull __I, vDSP_Stride __IS, float * _Nonnull __Start, const float * _Nonnull __Step, float * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmulD(const double * _Nonnull __I, vDSP_Stride __IS, double * _Nonnull __Start, const double * _Nonnull __Step, double * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
void vDSP_vrampmuladd(const float * _Nonnull __I, vDSP_Stride __IS, float * _Nonnull __Start, const float * _Nonnull __Step, float * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmuladdD(const double * _Nonnull __I, vDSP_Stride __IS, double * _Nonnull __Start, const double * _Nonnull __Step, double * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
void vDSP_vrampmul2(const float * _Nonnull __I0, const float * _Nonnull __I1, vDSP_Stride __IS, float * _Nonnull __Start, const float * _Nonnull __Step, float * _Nonnull __O0, float * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmul2D(const double * _Nonnull __I0, const double * _Nonnull __I1, vDSP_Stride __IS, double * _Nonnull __Start, const double * _Nonnull __Step, double * _Nonnull __O0, double * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
void vDSP_vrampmuladd2(const float * _Nonnull __I0, const float * _Nonnull __I1, vDSP_Stride __IS, float * _Nonnull __Start, const float * _Nonnull __Step, float * _Nonnull __O0, float * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmuladd2D(const double * _Nonnull __I0, const double * _Nonnull __I1, vDSP_Stride __IS, double * _Nonnull __Start, const double * _Nonnull __Step, double * _Nonnull __O0, double * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.10), ios(8.0));
void vDSP_vrampmul_s1_15(const short * _Nonnull __I, vDSP_Stride __IS, short * _Nonnull __Start, const short * _Nonnull __Step, short * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmuladd_s1_15(const short * _Nonnull __I, vDSP_Stride __IS, short * _Nonnull __Start, const short * _Nonnull __Step, short * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmul2_s1_15(const short * _Nonnull __I0, const short * _Nonnull __I1, vDSP_Stride __IS, short * _Nonnull __Start, const short * _Nonnull __Step, short * _Nonnull __O0, short * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmuladd2_s1_15(const short * _Nonnull __I0, const short * _Nonnull __I1, vDSP_Stride __IS, short * _Nonnull __Start, const short * _Nonnull __Step, short * _Nonnull __O0, short * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmul_s8_24(const int * _Nonnull __I, vDSP_Stride __IS, int * _Nonnull __Start, const int * _Nonnull __Step, int * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmuladd_s8_24(const int * _Nonnull __I, vDSP_Stride __IS, int * _Nonnull __Start, const int * _Nonnull __Step, int * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmul2_s8_24(const int * _Nonnull __I0, const int * _Nonnull __I1, vDSP_Stride __IS, int * _Nonnull __Start, const int * _Nonnull __Step, int * _Nonnull __O0, int * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));
void vDSP_vrampmuladd2_s8_24(const int * _Nonnull __I0, const int * _Nonnull __I1, vDSP_Stride __IS, int * _Nonnull __Start, const int * _Nonnull __Step, int * _Nonnull __O0, int * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) API_AVAILABLE(macos(10.6), ios(4.0));

#define USE_NON_APPLE_STANDARD_DATATYPES 1

enum {
    FFT_FORWARD = kFFTDirection_Forward,
    FFT_INVERSE = kFFTDirection_Inverse
};

enum {
    FFT_RADIX2 = kFFTRadix2,
    FFT_RADIX3 = kFFTRadix3,
    FFT_RADIX5 = kFFTRadix5
};
typedef DSPComplex COMPLEX;
typedef DSPSplitComplex COMPLEX_SPLIT;
typedef DSPDoubleComplex DOUBLE_COMPLEX;
typedef DSPDoubleSplitComplex DOUBLE_COMPLEX_SPLIT;

#ifdef __cplusplus
}
#endif
