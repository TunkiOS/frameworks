#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <CoreServices/CoreServices.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueTranslationRef;
typedef struct OpaqueTranslationRef *TranslationRef;

enum {
    badTranslationRefErr = -3031
};
typedef OptionBits TranslationFlags;

enum {
    kTranslationDataTranslation = (1 << 0),
    kTranslationFileTranslation = (1 << 1)
};
extern CFTypeID TranslationGetTypeID(void) API_AVAILABLE(macos(10.3));
extern OSStatus TranslationCreate(CFStringRef inSourceType, CFStringRef inDestinationType, TranslationFlags inTranslationFlags, TranslationRef *outTranslation) API_AVAILABLE(macos(10.3));
extern OSStatus TranslationCreateWithSourceArray(CFArrayRef inSourceTypes, TranslationFlags inTranslationFlags, CFArrayRef *outDestinationTypes, CFDictionaryRef *outTranslations) API_AVAILABLE(macos(10.3));
extern OSStatus TranslationPerformForData(TranslationRef inTranslation, CFDataRef inSourceData, CFDataRef *outDestinationData) API_AVAILABLE(macos(10.3));
extern OSStatus TranslationPerformForFile(TranslationRef inTranslation, const FSRef *inSourceFile, const FSRef *inDestinationDirectory, CFStringRef inDestinationName, FSRef *outTranslatedFile) API_AVAILABLE(macos(10.3));
extern OSStatus TranslationPerformForURL(TranslationRef inTranslation, CFURLRef inSourceURL, CFURLRef inDestinationURL, CFURLRef *outTranslatedURL) API_AVAILABLE(macos(10.3));
extern OSStatus TranslationCopySourceType(TranslationRef inTranslation, CFStringRef *outSourceType) API_AVAILABLE(macos(10.3));
extern OSStatus TranslationCopyDestinationType(TranslationRef inTranslation, CFStringRef *outDestinationType) API_AVAILABLE(macos(10.3));
extern OSStatus TranslationGetTranslationFlags(TranslationRef inTranslation, TranslationFlags *outTranslationFlags) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
