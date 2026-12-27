// The keys and values of options: of PDF contexts and outlines, and of tone mapping and high dynamic range.
// Their text is what the constants of macOS 27.0.1's library hold (Tests/OptionConstantsABI.m).
#import <CoreGraphics/CoreGraphics.h>

const CFStringRef kCGAdaptiveMaximumBitDepth = CFSTR("kCGAdaptiveMaximumBitDepth");
const CFStringRef kCGContentAverageLightLevel = CFSTR("kCGContentAverageLightLevel");
const CFStringRef kCGContentAverageLightLevelNits = CFSTR("kCGContentAverageLightLevelNits");
const CFStringRef kCGDynamicRangeConstrained = CFSTR("kCGDynamicRangeConstrained");
const CFStringRef kCGDynamicRangeHigh = CFSTR("kCGDynamicRangeHigh");
const CFStringRef kCGDynamicRangeStandard = CFSTR("kCGDynamicRangeStandard");
const CFStringRef kCGEXRToneMappingGammaDefog = CFSTR("kCGEXRToneMappingGammaDefog");
const CFStringRef kCGEXRToneMappingGammaExposure = CFSTR("kCGEXRToneMappingGammaExposure");
const CFStringRef kCGEXRToneMappingGammaKneeHigh = CFSTR("kCGEXRToneMappingGammaKneeHigh");
const CFStringRef kCGEXRToneMappingGammaKneeLow = CFSTR("kCGEXRToneMappingGammaKneeLow");
const CFStringRef kCGPDFContextAccessPermissions = CFSTR("kCGPDFContextAccessPermissions");
const CFStringRef kCGPDFContextAllowsCopying = CFSTR("kCGPDFContextAllowsCopying");
const CFStringRef kCGPDFContextAllowsPrinting = CFSTR("kCGPDFContextAllowsPrinting");
const CFStringRef kCGPDFContextArtBox = CFSTR("ArtBox");
const CFStringRef kCGPDFContextAuthor = CFSTR("kCGPDFContextAuthor");
const CFStringRef kCGPDFContextBleedBox = CFSTR("BleedBox");
const CFStringRef kCGPDFContextCreator = CFSTR("kCGPDFContextCreator");
const CFStringRef kCGPDFContextCropBox = CFSTR("CropBox");
const CFStringRef kCGPDFContextEncryptionKeyLength = CFSTR("kCGPDFContextEncryptionKeyLength");
const CFStringRef kCGPDFContextKeywords = CFSTR("kCGPDFContextKeywords");
const CFStringRef kCGPDFContextMediaBox = CFSTR("MediaBox");
const CFStringRef kCGPDFContextOwnerPassword = CFSTR("kCGPDFContextOwnerPassword");
const CFStringRef kCGPDFContextSubject = CFSTR("kCGPDFContextSubject");
const CFStringRef kCGPDFContextTitle = CFSTR("kCGPDFContextTitle");
const CFStringRef kCGPDFContextTrimBox = CFSTR("TrimBox");
const CFStringRef kCGPDFContextUserPassword = CFSTR("kCGPDFContextUserPassword");
const CFStringRef kCGPDFOutlineChildren = CFSTR("Children");
const CFStringRef kCGPDFOutlineDestination = CFSTR("Destination");
const CFStringRef kCGPDFOutlineDestinationRect = CFSTR("DestinationRect");
const CFStringRef kCGPDFOutlineTitle = CFSTR("Title");
const CFStringRef kCGPreferredDynamicRange = CFSTR("kCGPreferredDynamicRange");
const CFStringRef kCGSkipBoostToHDR = CFSTR("kCGSkipBoostToHDR");
const CFStringRef kCGUse100nitsHLGOOTF = CFSTR("kCGUse100nitsHLGOOTF");
const CFStringRef kCGUseBT1886ForCoreVideoGamma = CFSTR("kCGUseBT1886ForCoreVideoGamma");
const CFStringRef kCGUseLegacyHDREcosystem = CFSTR("kCGUseLegacyHDREcosystem");
