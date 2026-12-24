// Keeping and letting go of converters and video image formats, for C
// programs. Swift does both by itself, and so declares neither function.

#include <CoreFoundation/CoreFoundation.h>
#include <vImage/vImage.h>

void vImageConverter_Retain(vImageConverterRef converter) {
    if (converter) CFRetain(converter);
}

void vImageConverter_Release(vImageConverterRef converter) {
    if (converter) CFRelease(converter);
}

void vImageCVImageFormat_Retain(vImageCVImageFormatRef format) {
    if (format) CFRetain(format);
}

void vImageCVImageFormat_Release(vImageCVImageFormatRef format) {
    if (format) CFRelease(format);
}
