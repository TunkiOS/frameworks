// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

vDSP_DFT_Setup _Nullable vDSP_DCT_CreateSetup(vDSP_DFT_Setup _Nullable __Previous, vDSP_Length __Length, vDSP_DCT_Type __Type) { Stop(__func__); }
void vDSP_DCT_Execute(const struct vDSP_DFT_SetupStruct * _Nonnull __Setup, const float * _Nonnull __Input, float * _Nonnull __Output) { Stop(__func__); }
vDSP_DFT_Setup _Nullable vDSP_DFT_CreateSetup(vDSP_DFT_Setup _Nullable __Previous, vDSP_Length __Length) { Stop(__func__); }
void vDSP_DFT_DestroySetup(vDSP_DFT_Setup _Nullable __Setup) { Stop(__func__); }
void vDSP_DFT_DestroySetupD(vDSP_DFT_SetupD _Nullable __Setup) { Stop(__func__); }
void vDSP_DFT_Execute(const struct vDSP_DFT_SetupStruct * _Nonnull __Setup, const float * _Nonnull __Ir, const float * _Nonnull __Ii, float * _Nonnull __Or, float * _Nonnull __Oi) { Stop(__func__); }
void vDSP_DFT_ExecuteD(const struct vDSP_DFT_SetupStructD * _Nonnull __Setup, const double * _Nonnull __Ir, const double * _Nonnull __Ii, double * _Nonnull __Or, double * _Nonnull __Oi) { Stop(__func__); }
vDSP_DFT_Interleaved_Setup _Nullable vDSP_DFT_Interleaved_CreateSetup(vDSP_DFT_Interleaved_Setup _Nullable Previous, vDSP_Length Length, vDSP_DFT_Direction Direction, vDSP_DFT_RealtoComplex RealtoComplex) { Stop(__func__); }
vDSP_DFT_Interleaved_SetupD _Nullable vDSP_DFT_Interleaved_CreateSetupD(vDSP_DFT_Interleaved_SetupD _Nullable Previous, vDSP_Length Length, vDSP_DFT_Direction Direction, vDSP_DFT_RealtoComplex RealtoComplex) { Stop(__func__); }
void vDSP_DFT_Interleaved_DestroySetup(vDSP_DFT_Interleaved_Setup _Nullable Setup) { Stop(__func__); }
void vDSP_DFT_Interleaved_DestroySetupD(vDSP_DFT_Interleaved_SetupD _Nullable Setup) { Stop(__func__); }
void vDSP_DFT_Interleaved_Execute(const vDSP_DFT_Interleaved_Setup _Nonnull Setup, const DSPComplex * _Nonnull Iri, DSPComplex * _Nonnull Ori) { Stop(__func__); }
void vDSP_DFT_Interleaved_ExecuteD(const vDSP_DFT_Interleaved_SetupD _Nonnull Setup, const DSPDoubleComplex * _Nonnull Iri, DSPDoubleComplex * _Nonnull Ori) { Stop(__func__); }
void vDSP_DFT_zop(const struct vDSP_DFT_SetupStruct * _Nonnull __Setup, const float * _Nonnull __Ir, const float * _Nonnull __Ii, vDSP_Stride __Is, float * _Nonnull __Or, float * _Nonnull __Oi, vDSP_Stride __Os, vDSP_DFT_Direction __Direction) { Stop(__func__); }
vDSP_DFT_Setup _Nullable vDSP_DFT_zop_CreateSetup(vDSP_DFT_Setup _Nullable __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction) { Stop(__func__); }
vDSP_DFT_SetupD _Nullable vDSP_DFT_zop_CreateSetupD(vDSP_DFT_SetupD _Nullable __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction) { Stop(__func__); }
vDSP_DFT_Setup _Nullable vDSP_DFT_zrop_CreateSetup(vDSP_DFT_Setup _Nullable __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction) { Stop(__func__); }
vDSP_DFT_SetupD _Nullable vDSP_DFT_zrop_CreateSetupD(vDSP_DFT_SetupD _Nullable __Previous, vDSP_Length __Length, vDSP_DFT_Direction __Direction) { Stop(__func__); }
void vDSP_FFT16_copv(float * _Nonnull __Output, const float * _Nonnull __Input, FFTDirection __Direction) { Stop(__func__); }
void vDSP_FFT16_zopv(float * _Nonnull __Or, float * _Nonnull __Oi, const float * _Nonnull __Ir, const float * _Nonnull __Ii, FFTDirection __Direction) { Stop(__func__); }
void vDSP_FFT32_copv(float * _Nonnull __Output, const float * _Nonnull __Input, FFTDirection __Direction) { Stop(__func__); }
void vDSP_FFT32_zopv(float * _Nonnull __Or, float * _Nonnull __Oi, const float * _Nonnull __Ir, const float * _Nonnull __Ii, FFTDirection __Direction) { Stop(__func__); }
void vDSP_biquad(const struct vDSP_biquad_SetupStruct * _Nonnull __Setup, float * _Nonnull __Delay, const float * _Nonnull __X, vDSP_Stride __IX, float * _Nonnull __Y, vDSP_Stride __IY, vDSP_Length __N) { Stop(__func__); }
void vDSP_biquadD(const struct vDSP_biquad_SetupStructD * _Nonnull __Setup, double * _Nonnull __Delay, const double * _Nonnull __X, vDSP_Stride __IX, double * _Nonnull __Y, vDSP_Stride __IY, vDSP_Length __N) { Stop(__func__); }
vDSP_biquad_Setup _Nullable vDSP_biquad_CreateSetup(const double * _Nonnull __Coefficients, vDSP_Length __M) { Stop(__func__); }
vDSP_biquad_SetupD _Nullable vDSP_biquad_CreateSetupD(const double * _Nonnull __Coefficients, vDSP_Length __M) { Stop(__func__); }
void vDSP_biquad_DestroySetup(vDSP_biquad_Setup _Nullable __setup) { Stop(__func__); }
void vDSP_biquad_DestroySetupD(vDSP_biquad_SetupD _Nullable __setup) { Stop(__func__); }
void vDSP_biquad_SetCoefficientsDouble(vDSP_biquad_Setup _Nonnull __setup, const double * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __nsec) { Stop(__func__); }
void vDSP_biquad_SetCoefficientsSingle(vDSP_biquad_Setup _Nonnull __setup, const float * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __nsec) { Stop(__func__); }
void vDSP_biquadm(vDSP_biquadm_Setup _Nonnull __Setup, const float * _Nonnull * _Nonnull __X, vDSP_Stride __IX, float * _Nonnull * _Nonnull __Y, vDSP_Stride __IY, vDSP_Length __N) { Stop(__func__); }
void vDSP_biquadmD(vDSP_biquadm_SetupD _Nonnull __Setup, const double * _Nonnull * _Nonnull __X, vDSP_Stride __IX, double * _Nonnull * _Nonnull __Y, vDSP_Stride __IY, vDSP_Length __N) { Stop(__func__); }
void vDSP_biquadm_CopyState(vDSP_biquadm_Setup _Nonnull __dest, const struct vDSP_biquadm_SetupStruct * _Nonnull __src) { Stop(__func__); }
void vDSP_biquadm_CopyStateD(vDSP_biquadm_SetupD _Nonnull __dest, const struct vDSP_biquadm_SetupStructD * _Nonnull __src) { Stop(__func__); }
vDSP_biquadm_Setup _Nullable vDSP_biquadm_CreateSetup(const double * _Nonnull __coeffs, vDSP_Length __M, vDSP_Length __N) { Stop(__func__); }
vDSP_biquadm_SetupD _Nullable vDSP_biquadm_CreateSetupD(const double * _Nonnull __coeffs, vDSP_Length __M, vDSP_Length __N) { Stop(__func__); }
void vDSP_biquadm_DestroySetup(vDSP_biquadm_Setup _Nonnull __setup) { Stop(__func__); }
void vDSP_biquadm_DestroySetupD(vDSP_biquadm_SetupD _Nonnull __setup) { Stop(__func__); }
void vDSP_biquadm_ResetState(vDSP_biquadm_Setup _Nonnull __setup) { Stop(__func__); }
void vDSP_biquadm_ResetStateD(vDSP_biquadm_SetupD _Nonnull __setup) { Stop(__func__); }
void vDSP_biquadm_SetActiveFilters(vDSP_biquadm_Setup _Nonnull __setup, const bool * _Nonnull __filter_states) { Stop(__func__); }
void vDSP_biquadm_SetActiveFiltersD(vDSP_biquadm_SetupD _Nonnull __setup, const bool * _Nonnull __filter_states) { Stop(__func__); }
void vDSP_biquadm_SetCoefficientsDouble(vDSP_biquadm_Setup _Nonnull __setup, const double * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) { Stop(__func__); }
void vDSP_biquadm_SetCoefficientsDoubleD(vDSP_biquadm_SetupD _Nonnull __setup, const double * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) { Stop(__func__); }
void vDSP_biquadm_SetCoefficientsSingle(vDSP_biquadm_Setup _Nonnull __setup, const float * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) { Stop(__func__); }
void vDSP_biquadm_SetCoefficientsSingleD(vDSP_biquadm_SetupD _Nonnull __setup, const float * _Nonnull __coeffs, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) { Stop(__func__); }
void vDSP_biquadm_SetTargetsDouble(vDSP_biquadm_Setup _Nonnull __setup, const double * _Nonnull __targets, float __interp_rate, float __interp_threshold, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) { Stop(__func__); }
void vDSP_biquadm_SetTargetsDoubleD(vDSP_biquadm_SetupD _Nonnull __setup, const double * _Nonnull __targets, double __interp_rate, double __interp_threshold, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) { Stop(__func__); }
void vDSP_biquadm_SetTargetsSingle(vDSP_biquadm_Setup _Nonnull __setup, const float * _Nonnull __targets, float __interp_rate, float __interp_threshold, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) { Stop(__func__); }
void vDSP_biquadm_SetTargetsSingleD(vDSP_biquadm_SetupD _Nonnull __setup, const float * _Nonnull __targets, double __interp_rate, double __interp_threshold, vDSP_Length __start_sec, vDSP_Length __start_chn, vDSP_Length __nsec, vDSP_Length __nchn) { Stop(__func__); }
void vDSP_blkman_window(float * _Nonnull __C, vDSP_Length __N, int __Flag) { Stop(__func__); }
void vDSP_blkman_windowD(double * _Nonnull __C, vDSP_Length __N, int __Flag) { Stop(__func__); }
void vDSP_conv(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __F, vDSP_Stride __IF, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_convD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __F, vDSP_Stride __IF, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
FFTSetup _Nullable vDSP_create_fftsetup(vDSP_Length __Log2n, FFTRadix __Radix) { Stop(__func__); }
FFTSetupD _Nullable vDSP_create_fftsetupD(vDSP_Length __Log2n, FFTRadix __Radix) { Stop(__func__); }
void vDSP_ctoz(const DSPComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Z, vDSP_Stride __IZ, vDSP_Length __N) { Stop(__func__); }
void vDSP_ctozD(const DSPDoubleComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Z, vDSP_Stride __IZ, vDSP_Length __N) { Stop(__func__); }
void vDSP_deq22(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_deq22D(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_desamp(const float * _Nonnull __A, vDSP_Stride __DF, const float * _Nonnull __F, float * _Nonnull __C, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_desampD(const double * _Nonnull __A, vDSP_Stride __DF, const double * _Nonnull __F, double * _Nonnull __C, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_destroy_fftsetup(FFTSetup _Nullable __setup) { Stop(__func__); }
void vDSP_destroy_fftsetupD(FFTSetupD _Nullable __setup) { Stop(__func__); }
void vDSP_distancesq(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_distancesqD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_dotpr(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_dotpr2(const float * _Nonnull __A0, vDSP_Stride __IA0, const float * _Nonnull __A1, vDSP_Stride __IA1, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C0, float * _Nonnull __C1, vDSP_Length __N) { Stop(__func__); }
void vDSP_dotpr2D(const double * _Nonnull __A0, vDSP_Stride __IA0, const double * _Nonnull __A1, vDSP_Stride __IA1, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C0, double * _Nonnull __C1, vDSP_Length __N) { Stop(__func__); }
void vDSP_dotpr2_s1_15(const short * _Nonnull __A0, vDSP_Stride __IA0, const short * _Nonnull __A1, vDSP_Stride __IA1, const short * _Nonnull __B, vDSP_Stride __IB, short * _Nonnull __C0, short * _Nonnull __C1, vDSP_Length __N) { Stop(__func__); }
void vDSP_dotpr2_s8_24(const int * _Nonnull __A0, vDSP_Stride __IA0, const int * _Nonnull __A1, vDSP_Stride __IA1, const int * _Nonnull __B, vDSP_Stride __IB, int * _Nonnull __C0, int * _Nonnull __C1, vDSP_Length __N) { Stop(__func__); }
void vDSP_dotprD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_dotpr_s1_15(const short * _Nonnull __A, vDSP_Stride __IA, const short * _Nonnull __B, vDSP_Stride __IB, short * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_dotpr_s8_24(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, vDSP_Stride __IB, int * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_f3x3(const float * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const float * _Nonnull __F, float * _Nonnull __C) { Stop(__func__); }
void vDSP_f3x3D(const double * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const double * _Nonnull __F, double * _Nonnull __C) { Stop(__func__); }
void vDSP_f5x5(const float * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const float * _Nonnull __F, float * _Nonnull __C) { Stop(__func__); }
void vDSP_f5x5D(const double * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const double * _Nonnull __F, double * _Nonnull __C) { Stop(__func__); }
void vDSP_fft2d_zip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zipD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zipt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC1, vDSP_Stride __IC0, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_ziptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zopt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zoptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zrip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zripD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag) { Stop(__func__); }
void vDSP_fft2d_zript(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zriptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __flag) { Stop(__func__); }
void vDSP_fft2d_zrop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zropD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zropt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft2d_zroptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA0, vDSP_Stride __IA1, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC0, vDSP_Stride __IC1, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N0, vDSP_Length __Log2N1, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft3_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft3_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft5_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft5_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zipD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zipt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_ziptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zopt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zoptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zrip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zripD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zript(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zriptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zrop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zropD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zropt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fft_zroptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zipD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zipt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_ziptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zopD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zopt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zoptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zrip(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zripD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zript(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zriptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IM, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zrop(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zropD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zropt(FFTSetup _Nonnull __Setup, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_fftm_zroptD(FFTSetupD _Nonnull __Setup, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, vDSP_Stride __IMA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Stride __IMC, const DSPDoubleSplitComplex * _Nonnull __Buffer, vDSP_Length __Log2N, vDSP_Length __M, FFTDirection __Direction) { Stop(__func__); }
void vDSP_hamm_window(float * _Nonnull __C, vDSP_Length __N, int __Flag) { Stop(__func__); }
void vDSP_hamm_windowD(double * _Nonnull __C, vDSP_Length __N, int __Flag) { Stop(__func__); }
void vDSP_hann_window(float * _Nonnull __C, vDSP_Length __N, int __Flag) { Stop(__func__); }
void vDSP_hann_windowD(double * _Nonnull __C, vDSP_Length __N, int __Flag) { Stop(__func__); }
void vDSP_imgfir(const float * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const float * _Nonnull __F, float * _Nonnull __C, vDSP_Length __P, vDSP_Length __Q) { Stop(__func__); }
void vDSP_imgfirD(const double * _Nonnull __A, vDSP_Length __NR, vDSP_Length __NC, const double * _Nonnull __F, double * _Nonnull __C, vDSP_Length __P, vDSP_Length __Q) { Stop(__func__); }
void vDSP_maxmgv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_maxmgvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_maxmgvi(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) { Stop(__func__); }
void vDSP_maxmgviD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) { Stop(__func__); }
void vDSP_maxv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_maxvD(const double * _Nonnull __A, vDSP_Stride __I, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_maxvi(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) { Stop(__func__); }
void vDSP_maxviD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) { Stop(__func__); }
void vDSP_meamgv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_meamgvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_meanv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_meanvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_measqv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_measqvD(const double * _Nonnull __A, vDSP_Stride __I, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_minmgv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_minmgvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_minmgvi(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) { Stop(__func__); }
void vDSP_minmgviD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) { Stop(__func__); }
void vDSP_minv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_minvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_minvi(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) { Stop(__func__); }
void vDSP_minviD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length __N) { Stop(__func__); }
void vDSP_mmov(const float * _Nonnull __A, float * _Nonnull __C, vDSP_Length __M, vDSP_Length __N, vDSP_Length __TA, vDSP_Length __TC) { Stop(__func__); }
void vDSP_mmovD(const double * _Nonnull __A, double * _Nonnull __C, vDSP_Length __M, vDSP_Length __N, vDSP_Length __TA, vDSP_Length __TC) { Stop(__func__); }
void vDSP_mmul(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_mmulD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_mtrans(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N) { Stop(__func__); }
void vDSP_mtransD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N) { Stop(__func__); }
void vDSP_mvessq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_mvessqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_normalize(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nullable __C, vDSP_Stride __IC, float * _Nonnull __Mean, float * _Nonnull __StandardDeviation, vDSP_Length __N) { Stop(__func__); }
void vDSP_normalizeD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nullable __C, vDSP_Stride __IC, double * _Nonnull __Mean, double * _Nonnull __StandardDeviation, vDSP_Length __N) { Stop(__func__); }
void vDSP_nzcros(const float * _Nonnull __A, vDSP_Stride __IA, vDSP_Length __B, vDSP_Length * _Nonnull __C, vDSP_Length * _Nonnull __D, vDSP_Length __N) { Stop(__func__); }
void vDSP_nzcrosD(const double * _Nonnull __A, vDSP_Stride __IA, vDSP_Length __B, vDSP_Length * _Nonnull __C, vDSP_Length * _Nonnull __D, vDSP_Length __N) { Stop(__func__); }
void vDSP_polar(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_polarD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_rect(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_rectD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_rmsqv(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_rmsqvD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_svdiv(const float * _Nonnull __A, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_svdivD(const double * _Nonnull __A, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_sve(const float * _Nonnull __A, vDSP_Stride __I, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_sveD(const double * _Nonnull __A, vDSP_Stride __I, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_sve_svesq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __Sum, float * _Nonnull __SumOfSquares, vDSP_Length __N) { Stop(__func__); }
void vDSP_sve_svesqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __Sum, double * _Nonnull __SumOfSquares, vDSP_Length __N) { Stop(__func__); }
void vDSP_svemg(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_svemgD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_svesq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_svesqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_svs(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_svsD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_vaam(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vaamD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vabs(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vabsD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vabsi(const int * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vadd(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vaddD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vaddi(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, vDSP_Stride __IB, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vaddsub(const float * _Nonnull __I0, vDSP_Stride __I0S, const float * _Nonnull __I1, vDSP_Stride __I1S, float * _Nonnull __O0, vDSP_Stride __O0S, float * _Nonnull __O1, vDSP_Stride __O1S, vDSP_Length __N) { Stop(__func__); }
void vDSP_vaddsubD(const double * _Nonnull __I0, vDSP_Stride __I0S, const double * _Nonnull __I1, vDSP_Stride __I1S, double * _Nonnull __O0, vDSP_Stride __O0S, double * _Nonnull __O1, vDSP_Stride __O1S, vDSP_Length __N) { Stop(__func__); }
void vDSP_vam(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vamD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __IDD, vDSP_Length __N) { Stop(__func__); }
void vDSP_vasbm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vasbmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vasm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vasmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vavlin(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vavlinD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vclip(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vclipD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vclipc(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N, vDSP_Length * _Nonnull __NLow, vDSP_Length * _Nonnull __NHigh) { Stop(__func__); }
void vDSP_vclipcD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N, vDSP_Length * _Nonnull __NLow, vDSP_Length * _Nonnull __NHigh) { Stop(__func__); }
void vDSP_vclr(float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vclrD(double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vcmprs(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vcmprsD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vdbcon(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, unsigned int __F) { Stop(__func__); }
void vDSP_vdbconD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, unsigned int __F) { Stop(__func__); }
void vDSP_vdist(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vdistD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vdiv(const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vdivD(const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vdivi(const int * _Nonnull __B, vDSP_Stride __IB, const int * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vdpsp(const double * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_venvlp(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_venvlpD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_veqvi(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, vDSP_Stride __IB, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfill(const float * _Nonnull __A, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfillD(const double * _Nonnull __A, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfilli(const int * _Nonnull __A, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfix16(const float * _Nonnull __A, vDSP_Stride __IA, short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfix16D(const double * _Nonnull __A, vDSP_Stride __IA, short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfix32(const float * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfix32D(const double * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfix8(const float * _Nonnull __A, vDSP_Stride __IA, char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfix8D(const double * _Nonnull __A, vDSP_Stride __IA, char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixr16(const float * _Nonnull __A, vDSP_Stride __IA, short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixr16D(const double * _Nonnull __A, vDSP_Stride __IA, short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixr32(const float * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixr32D(const double * _Nonnull __A, vDSP_Stride __IA, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixr8(const float * _Nonnull __A, vDSP_Stride __IA, char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixr8D(const double * _Nonnull __A, vDSP_Stride __IA, char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixru16(const float * _Nonnull __A, vDSP_Stride __IA, unsigned short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixru16D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixru32(const float * _Nonnull __A, vDSP_Stride __IA, unsigned int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixru32D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixru8(const float * _Nonnull __A, vDSP_Stride __IA, unsigned char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixru8D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixu16(const float * _Nonnull __A, vDSP_Stride __IA, unsigned short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixu16D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned short * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixu32(const float * _Nonnull __A, vDSP_Stride __IA, unsigned int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixu32D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixu8(const float * _Nonnull __A, vDSP_Stride __IA, unsigned char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfixu8D(const double * _Nonnull __A, vDSP_Stride __IA, unsigned char * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vflt16(const short * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vflt16D(const short * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vflt24(const vDSP_int24 * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vflt32(const int * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vflt32D(const int * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vflt8(const char * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vflt8D(const char * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfltsm24(const vDSP_int24 * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfltsmu24(const vDSP_uint24 * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfltu16(const unsigned short * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfltu16D(const unsigned short * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfltu24(const vDSP_uint24 * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfltu32(const unsigned int * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfltu32D(const unsigned int * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfltu8(const unsigned char * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfltu8D(const unsigned char * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfrac(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vfracD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vgathr(const float * _Nonnull __A, const vDSP_Length * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vgathrD(const double * _Nonnull __A, const vDSP_Length * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vgathra(const float *const _Nonnull * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vgathraD(const double *const _Nonnull * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vgen(const float * _Nonnull __A, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vgenD(const double * _Nonnull __A, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vgenp(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) { Stop(__func__); }
void vDSP_vgenpD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) { Stop(__func__); }
void vDSP_viclip(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_viclipD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vindex(const float * _Nonnull __A, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vindexD(const double * _Nonnull __A, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vintb(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vintbD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vlim(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vlimD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vlint(const float * _Nonnull __A, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) { Stop(__func__); }
void vDSP_vlintD(const double * _Nonnull __A, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) { Stop(__func__); }
void vDSP_vma(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmax(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmaxD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmaxmg(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmaxmgD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmin(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vminD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vminmg(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vminmgD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmma(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmmaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmmsb(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmmsbD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmsa(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmsaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmsb(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmsbD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmul(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vmulD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vnabs(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vnabsD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vneg(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vnegD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vpoly(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_vpolyD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_vpythg(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vpythgD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vqint(const float * _Nonnull __A, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) { Stop(__func__); }
void vDSP_vqintD(const double * _Nonnull __A, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __M) { Stop(__func__); }
void vDSP_vramp(const float * _Nonnull __A, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampD(const double * _Nonnull __A, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmul(const float * _Nonnull __I, vDSP_Stride __IS, float * _Nonnull __Start, const float * _Nonnull __Step, float * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmul2(const float * _Nonnull __I0, const float * _Nonnull __I1, vDSP_Stride __IS, float * _Nonnull __Start, const float * _Nonnull __Step, float * _Nonnull __O0, float * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmul2D(const double * _Nonnull __I0, const double * _Nonnull __I1, vDSP_Stride __IS, double * _Nonnull __Start, const double * _Nonnull __Step, double * _Nonnull __O0, double * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmul2_s1_15(const short * _Nonnull __I0, const short * _Nonnull __I1, vDSP_Stride __IS, short * _Nonnull __Start, const short * _Nonnull __Step, short * _Nonnull __O0, short * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmul2_s8_24(const int * _Nonnull __I0, const int * _Nonnull __I1, vDSP_Stride __IS, int * _Nonnull __Start, const int * _Nonnull __Step, int * _Nonnull __O0, int * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmulD(const double * _Nonnull __I, vDSP_Stride __IS, double * _Nonnull __Start, const double * _Nonnull __Step, double * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmul_s1_15(const short * _Nonnull __I, vDSP_Stride __IS, short * _Nonnull __Start, const short * _Nonnull __Step, short * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmul_s8_24(const int * _Nonnull __I, vDSP_Stride __IS, int * _Nonnull __Start, const int * _Nonnull __Step, int * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmuladd(const float * _Nonnull __I, vDSP_Stride __IS, float * _Nonnull __Start, const float * _Nonnull __Step, float * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmuladd2(const float * _Nonnull __I0, const float * _Nonnull __I1, vDSP_Stride __IS, float * _Nonnull __Start, const float * _Nonnull __Step, float * _Nonnull __O0, float * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmuladd2D(const double * _Nonnull __I0, const double * _Nonnull __I1, vDSP_Stride __IS, double * _Nonnull __Start, const double * _Nonnull __Step, double * _Nonnull __O0, double * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmuladd2_s1_15(const short * _Nonnull __I0, const short * _Nonnull __I1, vDSP_Stride __IS, short * _Nonnull __Start, const short * _Nonnull __Step, short * _Nonnull __O0, short * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmuladd2_s8_24(const int * _Nonnull __I0, const int * _Nonnull __I1, vDSP_Stride __IS, int * _Nonnull __Start, const int * _Nonnull __Step, int * _Nonnull __O0, int * _Nonnull __O1, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmuladdD(const double * _Nonnull __I, vDSP_Stride __IS, double * _Nonnull __Start, const double * _Nonnull __Step, double * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmuladd_s1_15(const short * _Nonnull __I, vDSP_Stride __IS, short * _Nonnull __Start, const short * _Nonnull __Step, short * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrampmuladd_s8_24(const int * _Nonnull __I, vDSP_Stride __IS, int * _Nonnull __Start, const int * _Nonnull __Step, int * _Nonnull __O, vDSP_Stride __OS, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrsum(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __S, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrsumD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __S, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrvrs(float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vrvrsD(double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsadd(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsaddD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsaddi(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsbm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsbmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsbsbm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, vDSP_Stride __ID, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsbsbmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, vDSP_Stride __ID, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsbsm(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsbsmD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsdiv(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsdivD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsdivi(const int * _Nonnull __A, vDSP_Stride __IA, const int * _Nonnull __B, int * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsimps(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsimpsD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsma(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmfix24(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_int24 * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmfixu24(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_uint24 * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmsa(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmsaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmsb(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, vDSP_Stride __IC, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmsbD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, vDSP_Stride __IC, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmsma(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, vDSP_Stride __IC, const float * _Nonnull __D, float * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmsmaD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, vDSP_Stride __IC, const double * _Nonnull __D, double * _Nonnull __E, vDSP_Stride __IE, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmul(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsmulD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsort(float * _Nonnull __C, vDSP_Length __N, int __Order) { Stop(__func__); }
void vDSP_vsortD(double * _Nonnull __C, vDSP_Length __N, int __Order) { Stop(__func__); }
void vDSP_vsorti(const float * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length * _Nullable __Temporary, vDSP_Length __N, int __Order) { Stop(__func__); }
void vDSP_vsortiD(const double * _Nonnull __C, vDSP_Length * _Nonnull __I, vDSP_Length * _Nullable __Temporary, vDSP_Length __N, int __Order) { Stop(__func__); }
void vDSP_vspdp(const float * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vssq(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vssqD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsub(const float * _Nonnull __B, vDSP_Stride __IB, const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vsubD(const double * _Nonnull __B, vDSP_Stride __IB, const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vswap(float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __B, vDSP_Stride __IB, vDSP_Length __N) { Stop(__func__); }
void vDSP_vswapD(double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __B, vDSP_Stride __IB, vDSP_Length __N) { Stop(__func__); }
void vDSP_vswmax(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __WindowLength) { Stop(__func__); }
void vDSP_vswmaxD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __WindowLength) { Stop(__func__); }
void vDSP_vswsum(const float * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_vswsumD(const double * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_vtabi(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __S1, const float * _Nonnull __S2, const float * _Nonnull __C, vDSP_Length __M, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vtabiD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __S1, const double * _Nonnull __S2, const double * _Nonnull __C, vDSP_Length __M, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vthr(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vthrD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vthres(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vthresD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vthrsc(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, const float * _Nonnull __C, float * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vthrscD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, const double * _Nonnull __C, double * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_vtmerg(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vtmergD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vtrapz(const float * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_vtrapzD(const double * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_wiener(vDSP_Length __L, const float * _Nonnull __A, const float * _Nonnull __C, float * _Nonnull __F, float * _Nonnull __P, int __Flag, int * _Nonnull __Error) { Stop(__func__); }
void vDSP_wienerD(vDSP_Length __L, const double * _Nonnull __A, const double * _Nonnull __C, double * _Nonnull __F, double * _Nonnull __P, int __Flag, int * _Nonnull __Error) { Stop(__func__); }
void vDSP_zaspec(const DSPSplitComplex * _Nonnull __A, float * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zaspecD(const DSPDoubleSplitComplex * _Nonnull __A, double * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zcoher(const float * _Nonnull __A, const float * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, float * _Nonnull __D, vDSP_Length __N) { Stop(__func__); }
void vDSP_zcoherD(const double * _Nonnull __A, const double * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, double * _Nonnull __D, vDSP_Length __N) { Stop(__func__); }
void vDSP_zconv(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __F, vDSP_Stride __IF, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zconvD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __F, vDSP_Stride __IF, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zcspec(const DSPSplitComplex * _Nonnull __A, const DSPSplitComplex * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zcspecD(const DSPDoubleSplitComplex * _Nonnull __A, const DSPDoubleSplitComplex * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zdotpr(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zdotprD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zidotpr(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zidotprD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zmma(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zmmaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zmms(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zmmsD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zmmul(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zmmulD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zmsm(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zmsmD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __M, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zrdesamp(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __DF, const float * _Nonnull __F, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zrdesampD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __DF, const double * _Nonnull __F, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N, vDSP_Length __P) { Stop(__func__); }
void vDSP_zrdotpr(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zrdotprD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zrvadd(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zrvaddD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zrvdiv(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zrvdivD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zrvmul(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zrvmulD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zrvsub(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zrvsubD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_ztoc(const DSPSplitComplex * _Nonnull __Z, vDSP_Stride __IZ, DSPComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_ztocD(const DSPDoubleSplitComplex * _Nonnull __Z, vDSP_Stride __IZ, DSPDoubleComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_ztrans(const float * _Nonnull __A, const DSPSplitComplex * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_ztransD(const double * _Nonnull __A, const DSPDoubleSplitComplex * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvabs(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvabsD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvadd(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvaddD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvcma(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvcmaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvcmul(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvcmulD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __iC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvconj(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvconjD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvdiv(const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvdivD(const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvfill(const DSPSplitComplex * _Nonnull __A, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvfillD(const DSPDoubleSplitComplex * _Nonnull __A, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvma(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmags(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmagsD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmgsa(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const float * _Nonnull __B, vDSP_Stride __IB, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmgsaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const double * _Nonnull __B, vDSP_Stride __IB, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmmaa(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, const DSPSplitComplex * _Nonnull __E, vDSP_Stride __IE, const DSPSplitComplex * _Nonnull __F, vDSP_Stride __IF, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmmaaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, const DSPDoubleSplitComplex * _Nonnull __E, vDSP_Stride __IE, const DSPDoubleSplitComplex * _Nonnull __F, vDSP_Stride __IF, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmov(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmovD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvmul(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate) { Stop(__func__); }
void vDSP_zvmulD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N, int __Conjugate) { Stop(__func__); }
void vDSP_zvneg(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvnegD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvphas(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, float * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvphasD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, double * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvsma(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvsmaD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, const DSPDoubleSplitComplex * _Nonnull __D, vDSP_Stride __ID, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvsub(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvsubD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, vDSP_Stride __IB, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvzsml(const DSPSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPSplitComplex * _Nonnull __B, const DSPSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
void vDSP_zvzsmlD(const DSPDoubleSplitComplex * _Nonnull __A, vDSP_Stride __IA, const DSPDoubleSplitComplex * _Nonnull __B, const DSPDoubleSplitComplex * _Nonnull __C, vDSP_Stride __IC, vDSP_Length __N) { Stop(__func__); }
