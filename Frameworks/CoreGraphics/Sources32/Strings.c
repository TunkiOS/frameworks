// The strings Core Graphics exports on Linux: the names of color spaces and
// colors, and the keys of font variations and PDF contexts, up to those of
// macOS 10.13, the last with 32-bit programs in full.
#if !defined(__APPLE__)
#include <stdint.h>
#include <string.h>

typedef const struct __CFString *CFStringRef;
extern CFStringRef CFStringCreateWithCString(const void *allocator, const char *text, uint32_t encoding);

#define CONSTANTS \
    CONSTANT(kCGColorSpaceGenericGray, "kCGColorSpaceGenericGray") \
    CONSTANT(kCGColorSpaceGenericRGB, "kCGColorSpaceGenericRGB") \
    CONSTANT(kCGColorSpaceGenericCMYK, "kCGColorSpaceGenericCMYK") \
    CONSTANT(kCGColorSpaceDisplayP3, "kCGColorSpaceDisplayP3") \
    CONSTANT(kCGColorSpaceGenericRGBLinear, "kCGColorSpaceGenericRGBLinear") \
    CONSTANT(kCGColorSpaceAdobeRGB1998, "kCGColorSpaceAdobeRGB1998") \
    CONSTANT(kCGColorSpaceSRGB, "kCGColorSpaceSRGB") \
    CONSTANT(kCGColorSpaceGenericGrayGamma2_2, "kCGColorSpaceGenericGrayGamma2_2") \
    CONSTANT(kCGColorSpaceGenericXYZ, "kCGColorSpaceGenericXYZ") \
    CONSTANT(kCGColorSpaceGenericLab, "kCGColorSpaceGenericLab") \
    CONSTANT(kCGColorSpaceACESCGLinear, "kCGColorSpaceACESCGLinear") \
    CONSTANT(kCGColorSpaceITUR_709, "kCGColorSpaceITUR_709") \
    CONSTANT(kCGColorSpaceITUR_2020, "kCGColorSpaceITUR_2020") \
    CONSTANT(kCGColorSpaceROMMRGB, "kCGColorSpaceROMMRGB") \
    CONSTANT(kCGColorSpaceDCIP3, "kCGColorSpaceDCIP3") \
    CONSTANT(kCGColorSpaceExtendedSRGB, "kCGColorSpaceExtendedSRGB") \
    CONSTANT(kCGColorSpaceLinearSRGB, "kCGColorSpaceLinearSRGB") \
    CONSTANT(kCGColorSpaceExtendedLinearSRGB, "kCGColorSpaceExtendedLinearSRGB") \
    CONSTANT(kCGColorSpaceExtendedGray, "kCGColorSpaceExtendedGray") \
    CONSTANT(kCGColorSpaceLinearGray, "kCGColorSpaceLinearGray") \
    CONSTANT(kCGColorSpaceExtendedLinearGray, "kCGColorSpaceExtendedLinearGray") \
    CONSTANT(kCGColorWhite, "kCGColorWhite") \
    CONSTANT(kCGColorBlack, "kCGColorBlack") \
    CONSTANT(kCGColorClear, "kCGColorClear") \
    CONSTANT(kCGFontVariationAxisName, "kCGFontVariationAxisName") \
    CONSTANT(kCGFontVariationAxisMinValue, "kCGFontVariationAxisMinValue") \
    CONSTANT(kCGFontVariationAxisMaxValue, "kCGFontVariationAxisMaxValue") \
    CONSTANT(kCGFontVariationAxisDefaultValue, "kCGFontVariationAxisDefaultValue") \
    CONSTANT(kCGPDFContextMediaBox, "MediaBox") \
    CONSTANT(kCGPDFContextCropBox, "CropBox") \
    CONSTANT(kCGPDFContextBleedBox, "BleedBox") \
    CONSTANT(kCGPDFContextTrimBox, "TrimBox") \
    CONSTANT(kCGPDFContextArtBox, "ArtBox") \
    CONSTANT(kCGPDFContextTitle, "kCGPDFContextTitle") \
    CONSTANT(kCGPDFContextAuthor, "kCGPDFContextAuthor") \
    CONSTANT(kCGPDFContextSubject, "kCGPDFContextSubject") \
    CONSTANT(kCGPDFContextKeywords, "kCGPDFContextKeywords") \
    CONSTANT(kCGPDFContextCreator, "kCGPDFContextCreator") \
    CONSTANT(kCGPDFContextOwnerPassword, "kCGPDFContextOwnerPassword") \
    CONSTANT(kCGPDFContextUserPassword, "kCGPDFContextUserPassword") \
    CONSTANT(kCGPDFContextEncryptionKeyLength, "kCGPDFContextEncryptionKeyLength") \
    CONSTANT(kCGPDFContextAllowsPrinting, "kCGPDFContextAllowsPrinting") \
    CONSTANT(kCGPDFContextAllowsCopying, "kCGPDFContextAllowsCopying") \
    CONSTANT(kCGPDFContextAccessPermissions, "kCGPDFContextAccessPermissions")

#define CONSTANT(name, text) CFStringRef name;
CONSTANTS
#undef CONSTANT

static const struct { const char *name; CFStringRef *constant; const char *text; } constants[] = {
#define CONSTANT(name, text) { #name, &name, text },
    CONSTANTS
#undef CONSTANT
};
enum { count = sizeof constants / sizeof *constants };

// Made as the library is loaded: on PowerPC a constant string of the compiler's can't be looked up in a dictionary.
__attribute__((constructor)) static void makeStrings(void) {
    enum { ascii = 0x0600 };
    for (int index = 0; index < count; index++) {
        *constants[index].constant = CFStringCreateWithCString(NULL, constants[index].text, ascii);
    }
}

/// The library's own string of a name, or NULL for a name it has none of.
__attribute__((visibility("hidden")))
CFStringRef CoreGraphicsConstant(const char *name) {
    for (int index = 0; index < count; index++) {
        if (strcmp(constants[index].name, name) == 0) return *constants[index].constant;
    }
    return NULL;
}
#endif
