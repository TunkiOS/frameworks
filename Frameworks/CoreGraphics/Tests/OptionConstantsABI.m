// The text of the constants that name options, as macOS 27.0.1's Core Graphics has it.
#import <CoreGraphics/CoreGraphics.h>
#include <stdio.h>

int main(void) {
    const struct { CFStringRef value; CFStringRef text; } all[] = {
        {kCGAdaptiveMaximumBitDepth, CFSTR("kCGAdaptiveMaximumBitDepth")},
        {kCGContentAverageLightLevel, CFSTR("kCGContentAverageLightLevel")},
        {kCGContentAverageLightLevelNits, CFSTR("kCGContentAverageLightLevelNits")},
        {kCGDynamicRangeConstrained, CFSTR("kCGDynamicRangeConstrained")},
        {kCGDynamicRangeHigh, CFSTR("kCGDynamicRangeHigh")},
        {kCGDynamicRangeStandard, CFSTR("kCGDynamicRangeStandard")},
        {kCGEXRToneMappingGammaDefog, CFSTR("kCGEXRToneMappingGammaDefog")},
        {kCGEXRToneMappingGammaExposure, CFSTR("kCGEXRToneMappingGammaExposure")},
        {kCGEXRToneMappingGammaKneeHigh, CFSTR("kCGEXRToneMappingGammaKneeHigh")},
        {kCGEXRToneMappingGammaKneeLow, CFSTR("kCGEXRToneMappingGammaKneeLow")},
        {kCGPDFContextAccessPermissions, CFSTR("kCGPDFContextAccessPermissions")},
        {kCGPDFContextAllowsCopying, CFSTR("kCGPDFContextAllowsCopying")},
        {kCGPDFContextAllowsPrinting, CFSTR("kCGPDFContextAllowsPrinting")},
        {kCGPDFContextArtBox, CFSTR("ArtBox")},
        {kCGPDFContextAuthor, CFSTR("kCGPDFContextAuthor")},
        {kCGPDFContextBleedBox, CFSTR("BleedBox")},
        {kCGPDFContextCreator, CFSTR("kCGPDFContextCreator")},
        {kCGPDFContextCropBox, CFSTR("CropBox")},
        {kCGPDFContextEncryptionKeyLength, CFSTR("kCGPDFContextEncryptionKeyLength")},
        {kCGPDFContextKeywords, CFSTR("kCGPDFContextKeywords")},
        {kCGPDFContextMediaBox, CFSTR("MediaBox")},
        {kCGPDFContextOwnerPassword, CFSTR("kCGPDFContextOwnerPassword")},
        {kCGPDFContextSubject, CFSTR("kCGPDFContextSubject")},
        {kCGPDFContextTitle, CFSTR("kCGPDFContextTitle")},
        {kCGPDFContextTrimBox, CFSTR("TrimBox")},
        {kCGPDFContextUserPassword, CFSTR("kCGPDFContextUserPassword")},
        {kCGPDFOutlineChildren, CFSTR("Children")},
        {kCGPDFOutlineDestination, CFSTR("Destination")},
        {kCGPDFOutlineDestinationRect, CFSTR("DestinationRect")},
        {kCGPDFOutlineTitle, CFSTR("Title")},
        {kCGPreferredDynamicRange, CFSTR("kCGPreferredDynamicRange")},
        {kCGSkipBoostToHDR, CFSTR("kCGSkipBoostToHDR")},
        {kCGUse100nitsHLGOOTF, CFSTR("kCGUse100nitsHLGOOTF")},
        {kCGUseBT1886ForCoreVideoGamma, CFSTR("kCGUseBT1886ForCoreVideoGamma")},
        {kCGUseLegacyHDREcosystem, CFSTR("kCGUseLegacyHDREcosystem")},
    };
    for (size_t i = 0; i < sizeof all / sizeof *all; i++) {
        if (!CFEqual(all[i].value, all[i].text)) {
            printf("FAIL: option constant %zu\n", i);
            return 1;
        }
    }
    printf("PASS: option constants\n");
    return 0;
}
