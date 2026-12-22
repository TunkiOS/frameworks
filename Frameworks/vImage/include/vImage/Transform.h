#pragma once
#include <os/availability.h>
#include <vImage/vImage_Types.h>
#include <TargetConditionals.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) vImage_Error vImageMatrixMultiply_Planar16S(const vImage_Buffer *srcs[], const vImage_Buffer *dests[], uint32_t src_planes, uint32_t dest_planes, const int16_t matrix[], int32_t divisor, const int16_t *pre_bias, const int32_t *post_bias, vImage_Flags flags) __attribute__((nonnull(1, 2, 5))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageMatrixMultiply_Planar8(const vImage_Buffer *srcs[], const vImage_Buffer *dests[], uint32_t src_planes, uint32_t dest_planes, const int16_t matrix[], int32_t divisor, const int16_t *pre_bias, const int32_t *post_bias, vImage_Flags flags) __attribute__((nonnull(1, 2, 5))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageMatrixMultiply_PlanarF(const vImage_Buffer *srcs[], const vImage_Buffer *dests[], uint32_t src_planes, uint32_t dest_planes, const float matrix[], const float *pre_bias, const float *post_bias, vImage_Flags flags) __attribute__((nonnull(1, 2, 5))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageMatrixMultiply_ARGB8888(const vImage_Buffer *src, const vImage_Buffer *dest, const int16_t matrix[16], int32_t divisor, const int16_t *pre_bias, const int32_t *post_bias, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageMatrixMultiply_ARGBFFFF(const vImage_Buffer *src, const vImage_Buffer *dest, const float matrix[16], const float *pre_bias, const float *post_bias, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageMatrixMultiply_ARGB8888ToPlanar8(const vImage_Buffer *src, const vImage_Buffer *dest, const int16_t matrix[4], int32_t divisor, const int16_t pre_bias[4], int32_t post_bias, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) vImage_Error vImageMatrixMultiply_ARGBFFFFToPlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const float matrix[4], const float pre_bias[4], float post_bias, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));

enum {
    kvImageGamma_UseGammaValue API_AVAILABLE(macos(10.4)) = 0,
    kvImageGamma_UseGammaValue_half_precision API_AVAILABLE(macos(10.4)) = 1,
    kvImageGamma_5_over_9_half_precision API_AVAILABLE(macos(10.4)) = 2,
    kvImageGamma_9_over_5_half_precision API_AVAILABLE(macos(10.4)) = 3,
    kvImageGamma_5_over_11_half_precision API_AVAILABLE(macos(10.4)) = 4,
    kvImageGamma_11_over_5_half_precision API_AVAILABLE(macos(10.4)) = 5,
    kvImageGamma_sRGB_forward_half_precision API_AVAILABLE(macos(10.4)) = 6,
    kvImageGamma_sRGB_reverse_half_precision API_AVAILABLE(macos(10.4)) = 7,
    kvImageGamma_11_over_9_half_precision API_AVAILABLE(macos(10.4)) = 8,
    kvImageGamma_9_over_11_half_precision API_AVAILABLE(macos(10.4)) = 9,
    kvImageGamma_BT709_forward_half_precision API_AVAILABLE(macos(10.4)) = 10,
    kvImageGamma_BT709_reverse_half_precision API_AVAILABLE(macos(10.4)) = 11
};
__attribute__((visibility("default"))) GammaFunction vImageCreateGammaFunction(float gamma, int gamma_type, vImage_Flags flags) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) void vImageDestroyGammaFunction(GammaFunction f) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageGamma_Planar8toPlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const GammaFunction gamma, vImage_Flags flags) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageGamma_PlanarFtoPlanar8(const vImage_Buffer *src, const vImage_Buffer *dest, const GammaFunction gamma, vImage_Flags flags) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageGamma_PlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const GammaFunction gamma, vImage_Flags flags) __attribute__((nonnull(1, 2))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewiseGamma_Planar8(const vImage_Buffer *src, const vImage_Buffer *dest, const float exponentialCoeffs[3], const float gamma, const float linearCoeffs[2], const Pixel_8 boundary, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 5))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewiseGamma_Planar8toPlanar16Q12(const vImage_Buffer *src, const vImage_Buffer *dest, const float exponentialCoeffs[3], const float gamma, const float linearCoeffs[2], const Pixel_8 boundary, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 5))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewiseGamma_Planar16Q12(const vImage_Buffer *src, const vImage_Buffer *dest, const float exponentialCoeffs[3], const float gamma, const float linearCoeffs[2], const Pixel_16S boundary, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 5))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewiseGamma_Planar16Q12toPlanar8(const vImage_Buffer *src, const vImage_Buffer *dest, const float exponentialCoeffs[3], const float gamma, const float linearCoeffs[2], const Pixel_16S boundary, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 5))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewiseGamma_Planar8toPlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const float exponentialCoeffs[3], const float gamma, const float linearCoeffs[2], const Pixel_8 boundary, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 5))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewiseGamma_PlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const float exponentialCoeffs[3], const float gamma, const float linearCoeffs[2], const float boundary, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 5))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewiseGamma_PlanarFtoPlanar8(const vImage_Buffer *src, const vImage_Buffer *dest, const float exponentialCoeffs[3], const float gamma, const float linearCoeffs[2], const float boundary, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 5))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageSymmetricPiecewiseGamma_Planar16Q12(const vImage_Buffer *src, const vImage_Buffer *dest, const float exponentialCoeffs[3], const float gamma, const float linearCoeffs[2], const Pixel_16S boundary, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 5))) API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));
__attribute__((visibility("default"))) vImage_Error vImageSymmetricPiecewiseGamma_PlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const float exponentialCoeffs[3], const float gamma, const float linearCoeffs[2], const float boundary, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 5))) API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewisePolynomial_PlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const float **coefficients, const float *boundaries, uint32_t order, uint32_t log2segments, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 4))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewisePolynomial_Planar8toPlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const float **coefficients, const float *boundaries, uint32_t order, uint32_t log2segments, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 4))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewisePolynomial_PlanarFtoPlanar8(const vImage_Buffer *src, const vImage_Buffer *dest, const float **coefficients, const float *boundaries, uint32_t order, uint32_t log2segments, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 4))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageSymmetricPiecewisePolynomial_PlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const float **coefficients, const float *boundaries, uint32_t order, uint32_t log2segments, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 4))) API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
__attribute__((visibility("default"))) vImage_Error vImagePiecewiseRational_PlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const float **topCoefficients, const float **bottomCoefficients, const float *boundaries, uint32_t topOrder, uint32_t bottomOrder, uint32_t log2segments, vImage_Flags flags) __attribute__((nonnull(1, 2, 3, 4, 5))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageLookupTable_Planar8toPlanar16(const vImage_Buffer *src, const vImage_Buffer *dest, const Pixel_16U table[256], vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageLookupTable_Planar8toPlanar24(const vImage_Buffer *src, const vImage_Buffer *dest, const uint32_t table[256], vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageLookupTable_Planar8toPlanar48(const vImage_Buffer *src, const vImage_Buffer *dest, const uint64_t table[256], vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageLookupTable_Planar8toPlanar96(const vImage_Buffer *src, const vImage_Buffer *dest, const Pixel_FFFF table[256], vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageLookupTable_Planar8toPlanar128(const vImage_Buffer *src, const vImage_Buffer *dest, const Pixel_FFFF table[256], vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageLookupTable_Planar8toPlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const Pixel_F table[256], vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageLookupTable_PlanarFtoPlanar8(const vImage_Buffer *src, const vImage_Buffer *dest, const Pixel_8 table[4096], vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
__attribute__((visibility("default"))) vImage_Error vImageLookupTable_8to64U(const vImage_Buffer *src, const vImage_Buffer *dest, const uint64_t LUT[256], vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageLookupTable_Planar16(const vImage_Buffer *src, const vImage_Buffer *dest, const Pixel_16U table[65536], vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageInterpolatedLookupTable_PlanarF(const vImage_Buffer *src, const vImage_Buffer *dest, const Pixel_F *table, vImagePixelCount tableEntries, float maxFloat, float minFloat, vImage_Flags flags) __attribute__((nonnull(1, 2, 3))) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));
struct vImage_MultidimensionalTableData;
typedef struct vImage_MultidimensionalTableData *vImage_MultidimensionalTable;

typedef enum {
    kvImageMDTableHint_16Q12 API_AVAILABLE(macos(10.4)) = 1,
    kvImageMDTableHint_Float API_AVAILABLE(macos(10.4)) = 2
} vImageMDTableUsageHint;
__attribute__((visibility("default"))) vImage_MultidimensionalTable vImageMultidimensionalTable_Create(const uint16_t *tableData, uint32_t numSrcChannels, uint32_t numDestChannels, const uint8_t table_entries_per_dimension[], vImageMDTableUsageHint hint, vImage_Flags flags, vImage_Error *err) __attribute__((nonnull(1, 4))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageMultidimensionalTable_Retain(vImage_MultidimensionalTable table) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageMultidimensionalTable_Release(vImage_MultidimensionalTable table) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));

typedef enum {
    kvImageNoInterpolation API_AVAILABLE(macos(10.4)) = 0,
    kvImageFullInterpolation API_AVAILABLE(macos(10.4)) = 1,
    kvImageHalfInterpolation API_AVAILABLE(macos(10.4)) = 2
} vImage_InterpolationMethod;
__attribute__((visibility("default"))) vImage_Error vImageMultiDimensionalInterpolatedLookupTable_PlanarF(const vImage_Buffer srcs[], const vImage_Buffer dests[], void *tempBuffer, vImage_MultidimensionalTable table, vImage_InterpolationMethod method, vImage_Flags flags) __attribute__((nonnull(1, 2, 4))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageMultiDimensionalInterpolatedLookupTable_Planar16Q12(const vImage_Buffer srcs[], const vImage_Buffer dests[], void *tempBuffer, vImage_MultidimensionalTable table, vImage_InterpolationMethod method, vImage_Flags flags) __attribute__((nonnull(1, 2, 4))) API_AVAILABLE(macos(10.9), ios(7.0), watchos(1.0), tvos(7.0));
__attribute__((visibility("default"))) vImage_Error vImageFloodFill_Planar8(const vImage_Buffer *srcDest, void *tempBuffer, vImagePixelCount seedX, vImagePixelCount seedY, Pixel_8 newValue, int connectivity, vImage_Flags flags) __attribute__((nonnull(1))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));
__attribute__((visibility("default"))) vImage_Error vImageFloodFill_Planar16U(const vImage_Buffer *srcDest, void *tempBuffer, vImagePixelCount seedX, vImagePixelCount seedY, Pixel_16U newValue, int connectivity, vImage_Flags flags) __attribute__((nonnull(1))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));
__attribute__((visibility("default"))) vImage_Error vImageFloodFill_ARGB8888(const vImage_Buffer *srcDest, void *tempBuffer, vImagePixelCount seedX, vImagePixelCount seedY, Pixel_8888 newValue, int connectivity, vImage_Flags flags) __attribute__((nonnull(1))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));
__attribute__((visibility("default"))) vImage_Error vImageFloodFill_ARGB16U(const vImage_Buffer *srcDest, void *tempBuffer, vImagePixelCount seedX, vImagePixelCount seedY, Pixel_ARGB_16U newValue, int connectivity, vImage_Flags flags) __attribute__((nonnull(1))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

#ifdef __cplusplus
}
#endif
