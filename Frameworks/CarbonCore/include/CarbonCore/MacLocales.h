#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueLocaleRef;
typedef struct OpaqueLocaleRef *LocaleRef;
typedef UInt32 LocalePartMask;

enum {
    kLocaleLanguageMask = 1L << 0,
    kLocaleLanguageVariantMask = 1L << 1,
    kLocaleScriptMask = 1L << 2,
    kLocaleScriptVariantMask = 1L << 3,
    kLocaleRegionMask = 1L << 4,
    kLocaleRegionVariantMask = 1L << 5,
    kLocaleAllPartsMask = 63
};
typedef FourCharCode LocaleOperationClass;
typedef FourCharCode LocaleOperationVariant;

#pragma pack(push, 2)
struct LocaleAndVariant {
    LocaleRef locale;
    LocaleOperationVariant opVariant;
};
#pragma pack(pop)
typedef struct LocaleAndVariant LocaleAndVariant;
typedef UInt32 LocaleNameMask;

enum {
    kLocaleNameMask = 1L << 0,
    kLocaleOperationVariantNameMask = 1L << 1,
    kLocaleAndVariantNameMask = 3
};
extern OSStatus LocaleRefFromLangOrRegionCode(LangCode lang, RegionCode region, LocaleRef *locale) API_AVAILABLE(macos(10.0));
extern OSStatus LocaleRefFromLocaleString(const char localeString[], LocaleRef *locale) API_AVAILABLE(macos(10.0));
extern OSStatus LocaleRefGetPartString(LocaleRef locale, LocalePartMask partMask, ByteCount maxStringLen, char partString[]) API_AVAILABLE(macos(10.0));
extern OSStatus LocaleStringToLangAndRegionCodes(const char localeString[], LangCode *lang, RegionCode *region) API_AVAILABLE(macos(10.0));
extern OSStatus LocaleOperationCountLocales(LocaleOperationClass opClass, ItemCount *localeCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus LocaleOperationGetLocales(LocaleOperationClass opClass, ItemCount maxLocaleCount, ItemCount *actualLocaleCount, LocaleAndVariant localeVariantList[]) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus LocaleGetName(LocaleRef locale, LocaleOperationVariant opVariant, LocaleNameMask nameMask, LocaleRef displayLocale, UniCharCount maxNameLen, UniCharCount *actualNameLen, UniChar displayName[]) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus LocaleCountNames(LocaleRef locale, LocaleOperationVariant opVariant, LocaleNameMask nameMask, ItemCount *nameCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus LocaleGetIndName(LocaleRef locale, LocaleOperationVariant opVariant, LocaleNameMask nameMask, ItemCount nameIndex, UniCharCount maxNameLen, UniCharCount *actualNameLen, UniChar displayName[], LocaleRef *displayLocale) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus LocaleOperationGetName(LocaleOperationClass opClass, LocaleRef displayLocale, UniCharCount maxNameLen, UniCharCount *actualNameLen, UniChar displayName[]) API_AVAILABLE(macos(10.0));
extern OSStatus LocaleOperationCountNames(LocaleOperationClass opClass, ItemCount *nameCount) API_AVAILABLE(macos(10.0));
extern OSStatus LocaleOperationGetIndName(LocaleOperationClass opClass, ItemCount nameIndex, UniCharCount maxNameLen, UniCharCount *actualNameLen, UniChar displayName[], LocaleRef *displayLocale) API_AVAILABLE(macos(10.0));

#ifdef __cplusplus
}
#endif
