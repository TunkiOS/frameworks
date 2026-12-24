// The exported matrices of Y'CbCr, which are data and so are not written in Swift.

#include <vImage/vImage.h>

// The ITU-R matrices, from each standard's weights of red and blue in luma.
#define ARGB_TO_YCBCR(kr, kb) \
    { (kr), 1.0f - (kr) - (kb), (kb), -0.5f * (kr) / (1.0f - (kb)), -0.5f * (1.0f - (kr) - (kb)) / (1.0f - (kb)), 0.5f, \
      -0.5f * (1.0f - (kr) - (kb)) / (1.0f - (kr)), -0.5f * (kb) / (1.0f - (kr)) }
#define YCBCR_TO_ARGB(kr, kb) \
    { 1.0f, 2.0f * (1.0f - (kr)), -2.0f * (kr) * (1.0f - (kr)) / (1.0f - (kr) - (kb)), \
      -2.0f * (kb) * (1.0f - (kb)) / (1.0f - (kr) - (kb)), 2.0f * (1.0f - (kb)) }

static const vImage_ARGBToYpCbCrMatrix argb_to_ycbcr_601 = ARGB_TO_YCBCR(0.299f, 0.114f);
static const vImage_ARGBToYpCbCrMatrix argb_to_ycbcr_709 = ARGB_TO_YCBCR(0.2126f, 0.0722f);
static const vImage_YpCbCrToARGBMatrix ycbcr_to_argb_601 = YCBCR_TO_ARGB(0.299f, 0.114f);
static const vImage_YpCbCrToARGBMatrix ycbcr_to_argb_709 = YCBCR_TO_ARGB(0.2126f, 0.0722f);

const vImage_ARGBToYpCbCrMatrix *kvImage_ARGBToYpCbCrMatrix_ITU_R_601_4 = &argb_to_ycbcr_601;
const vImage_ARGBToYpCbCrMatrix *kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2 = &argb_to_ycbcr_709;
const vImage_YpCbCrToARGBMatrix *kvImage_YpCbCrToARGBMatrix_ITU_R_601_4 = &ycbcr_to_argb_601;
const vImage_YpCbCrToARGBMatrix *kvImage_YpCbCrToARGBMatrix_ITU_R_709_2 = &ycbcr_to_argb_709;
