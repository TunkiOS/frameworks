#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFString.h>
#include <Availability.h>

typedef OSType TECPluginSignature;
typedef UInt32 TECPluginVersion;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kTECSignature = 'encv',
    kTECUnicodePluginSignature = 'puni',
    kTECJapanesePluginSignature = 'pjpn',
    kTECChinesePluginSignature = 'pzho',
    kTECKoreanPluginSignature = 'pkor'
};
struct OpaqueTECObjectRef;
typedef struct OpaqueTECObjectRef *TECObjectRef;
struct OpaqueTECSnifferObjectRef;
typedef struct OpaqueTECSnifferObjectRef *TECSnifferObjectRef;
typedef OSType TECPluginSig;

#pragma pack(push, 2)
struct TECConversionInfo {
    TextEncoding sourceEncoding;
    TextEncoding destinationEncoding;
    UInt16 reserved1;
    UInt16 reserved2;
};
#pragma pack(pop)
typedef struct TECConversionInfo TECConversionInfo;
typedef UInt32 TECInternetNameUsageMask;

enum {
    kTECInternetNameDefaultUsageMask = 0,
    kTECInternetNameStrictUsageMask = 1,
    kTECInternetNameTolerantUsageMask = 2
};

enum {
    kTEC_MIBEnumDontCare = -1
};

enum {
    kTECDisableFallbacksBit = 16,
    kTECDisableLooseMappingsBit = 17
};

enum {
    kTECDisableFallbacksMask = 1L << kTECDisableFallbacksBit,
    kTECDisableLooseMappingsMask = 1L << kTECDisableLooseMappingsBit
};
extern OSStatus TECCountAvailableTextEncodings(ItemCount *numberEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetAvailableTextEncodings(TextEncoding availableEncodings[], ItemCount maxAvailableEncodings, ItemCount *actualAvailableEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECCountDirectTextEncodingConversions(ItemCount *numberOfEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetDirectTextEncodingConversions(TECConversionInfo availableConversions[], ItemCount maxAvailableConversions, ItemCount *actualAvailableConversions) API_AVAILABLE(macos(10.0));
extern OSStatus TECCountDestinationTextEncodings(TextEncoding inputEncoding, ItemCount *numberOfEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetDestinationTextEncodings(TextEncoding inputEncoding, TextEncoding destinationEncodings[], ItemCount maxDestinationEncodings, ItemCount *actualDestinationEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetTextEncodingInternetName(TextEncoding textEncoding, Str255 encodingName) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetTextEncodingFromInternetName(TextEncoding *textEncoding, ConstStr255Param encodingName) API_AVAILABLE(macos(10.0));
extern OSStatus TECCreateConverter(TECObjectRef *newEncodingConverter, TextEncoding inputEncoding, TextEncoding outputEncoding) API_AVAILABLE(macos(10.0));
extern OSStatus TECCreateConverterFromPath(TECObjectRef *newEncodingConverter, const TextEncoding inPath[], ItemCount inEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECDisposeConverter(TECObjectRef newEncodingConverter) API_AVAILABLE(macos(10.0));
extern OSStatus TECClearConverterContextInfo(TECObjectRef encodingConverter) API_AVAILABLE(macos(10.0));
extern OSStatus TECConvertText(TECObjectRef encodingConverter, ConstTextPtr inputBuffer, ByteCount inputBufferLength, ByteCount *actualInputLength, TextPtr outputBuffer, ByteCount outputBufferLength, ByteCount *actualOutputLength) API_AVAILABLE(macos(10.0));
extern OSStatus TECFlushText(TECObjectRef encodingConverter, TextPtr outputBuffer, ByteCount outputBufferLength, ByteCount *actualOutputLength) API_AVAILABLE(macos(10.0));
extern OSStatus TECCountSubTextEncodings(TextEncoding inputEncoding, ItemCount *numberOfEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetSubTextEncodings(TextEncoding inputEncoding, TextEncoding subEncodings[], ItemCount maxSubEncodings, ItemCount *actualSubEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetEncodingList(TECObjectRef encodingConverter, ItemCount *numEncodings, Handle *encodingList) API_AVAILABLE(macos(10.0));
extern OSStatus TECCreateOneToManyConverter(TECObjectRef *newEncodingConverter, TextEncoding inputEncoding, ItemCount numOutputEncodings, const TextEncoding outputEncodings[]) API_AVAILABLE(macos(10.0));
extern OSStatus TECConvertTextToMultipleEncodings(TECObjectRef encodingConverter, ConstTextPtr inputBuffer, ByteCount inputBufferLength, ByteCount *actualInputLength, TextPtr outputBuffer, ByteCount outputBufferLength, ByteCount *actualOutputLength, TextEncodingRun outEncodingsBuffer[], ItemCount maxOutEncodingRuns, ItemCount *actualOutEncodingRuns) API_AVAILABLE(macos(10.0));
extern OSStatus TECFlushMultipleEncodings(TECObjectRef encodingConverter, TextPtr outputBuffer, ByteCount outputBufferLength, ByteCount *actualOutputLength, TextEncodingRun outEncodingsBuffer[], ItemCount maxOutEncodingRuns, ItemCount *actualOutEncodingRuns) API_AVAILABLE(macos(10.0));
extern OSStatus TECCountWebTextEncodings(RegionCode locale, ItemCount *numberEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetWebTextEncodings(RegionCode locale, TextEncoding availableEncodings[], ItemCount maxAvailableEncodings, ItemCount *actualAvailableEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECCountMailTextEncodings(RegionCode locale, ItemCount *numberEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetMailTextEncodings(RegionCode locale, TextEncoding availableEncodings[], ItemCount maxAvailableEncodings, ItemCount *actualAvailableEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECCountAvailableSniffers(ItemCount *numberOfEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetAvailableSniffers(TextEncoding availableSniffers[], ItemCount maxAvailableSniffers, ItemCount *actualAvailableSniffers) API_AVAILABLE(macos(10.0));
extern OSStatus TECCreateSniffer(TECSnifferObjectRef *encodingSniffer, const TextEncoding testEncodings[], ItemCount numTextEncodings) API_AVAILABLE(macos(10.0));
extern OSStatus TECSniffTextEncoding(TECSnifferObjectRef encodingSniffer, ConstTextPtr inputBuffer, ByteCount inputBufferLength, TextEncoding testEncodings[], ItemCount numTextEncodings, ItemCount numErrsArray[], ItemCount maxErrs, ItemCount numFeaturesArray[], ItemCount maxFeatures) API_AVAILABLE(macos(10.0));
extern OSStatus TECDisposeSniffer(TECSnifferObjectRef encodingSniffer) API_AVAILABLE(macos(10.0));
extern OSStatus TECClearSnifferContextInfo(TECSnifferObjectRef encodingSniffer) API_AVAILABLE(macos(10.0));
extern OSStatus TECSetBasicOptions(TECObjectRef encodingConverter, OptionBits controlFlags) API_AVAILABLE(macos(10.3));
extern OSStatus TECCopyTextEncodingInternetNameAndMIB(TextEncoding textEncoding, TECInternetNameUsageMask usage, CFStringRef *encodingNamePtr, SInt32 *mibEnumPtr) API_AVAILABLE(macos(10.3));
extern OSStatus TECGetTextEncodingFromInternetNameOrMIB(TextEncoding *textEncodingPtr, TECInternetNameUsageMask usage, CFStringRef encodingName, SInt32 mibEnum) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
