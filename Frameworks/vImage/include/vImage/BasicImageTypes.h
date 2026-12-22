#pragma once
#include <os/availability.h>
#include <vImage/vImage_Types.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kvImage_PNG_FILTER_VALUE_NONE = 0,
    kvImage_PNG_FILTER_VALUE_SUB = 1,
    kvImage_PNG_FILTER_VALUE_UP = 2,
    kvImage_PNG_FILTER_VALUE_AVG = 3,
    kvImage_PNG_FILTER_VALUE_PAETH = 4
};
__attribute__((visibility("default"))) vImage_Error vImagePNGDecompressionFilter(const vImage_Buffer *buffer, vImagePixelCount startScanline, vImagePixelCount scanlineCount, uint32_t bitsPerPixel, uint32_t filterMethodNumber, uint32_t filterType, vImage_Flags flags) API_AVAILABLE(macos(10.4), ios(5.0), watchos(1.0), tvos(5.0));

#ifdef __cplusplus
}
#endif
