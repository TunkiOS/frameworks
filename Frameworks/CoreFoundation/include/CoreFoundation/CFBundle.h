#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFBUNDLE__ 1

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFError.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>
#include <mach/machine.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __CFBundle;
typedef struct __CFBundle *CFBundleRef;
struct __attribute__((objc_bridge(id))) __CFBundle;
typedef struct __CFBundle *CFPlugInRef;
extern const CFStringRef kCFBundleInfoDictionaryVersionKey;
extern const CFStringRef kCFBundleExecutableKey;
extern const CFStringRef kCFBundleIdentifierKey;
extern const CFStringRef kCFBundleVersionKey;
extern const CFStringRef kCFBundleDevelopmentRegionKey;
extern const CFStringRef kCFBundleNameKey;
extern const CFStringRef kCFBundleLocalizationsKey;
extern CFBundleRef CFBundleGetMainBundle(void);
extern CFBundleRef CFBundleGetBundleWithIdentifier(CFStringRef bundleID);
extern CFArrayRef CFBundleGetAllBundles(void);
extern CFTypeID CFBundleGetTypeID(void);
extern CFBundleRef CFBundleCreate(CFAllocatorRef allocator, CFURLRef bundleURL);
extern CFArrayRef CFBundleCreateBundlesFromDirectory(CFAllocatorRef allocator, CFURLRef directoryURL, CFStringRef bundleType);
extern CFURLRef CFBundleCopyBundleURL(CFBundleRef bundle);
extern CFTypeRef CFBundleGetValueForInfoDictionaryKey(CFBundleRef bundle, CFStringRef key);
extern CFDictionaryRef CFBundleGetInfoDictionary(CFBundleRef bundle);
extern CFDictionaryRef CFBundleGetLocalInfoDictionary(CFBundleRef bundle);
extern void CFBundleGetPackageInfo(CFBundleRef bundle, UInt32 *packageType, UInt32 *packageCreator);
extern CFStringRef CFBundleGetIdentifier(CFBundleRef bundle);
extern UInt32 CFBundleGetVersionNumber(CFBundleRef bundle);
extern CFStringRef CFBundleGetDevelopmentRegion(CFBundleRef bundle);
extern CFURLRef CFBundleCopySupportFilesDirectoryURL(CFBundleRef bundle);
extern CFURLRef CFBundleCopyResourcesDirectoryURL(CFBundleRef bundle);
extern CFURLRef CFBundleCopyPrivateFrameworksURL(CFBundleRef bundle);
extern CFURLRef CFBundleCopySharedFrameworksURL(CFBundleRef bundle);
extern CFURLRef CFBundleCopySharedSupportURL(CFBundleRef bundle);
extern CFURLRef CFBundleCopyBuiltInPlugInsURL(CFBundleRef bundle);
extern CFDictionaryRef CFBundleCopyInfoDictionaryInDirectory(CFURLRef bundleURL);
extern Boolean CFBundleGetPackageInfoInDirectory(CFURLRef url, UInt32 *packageType, UInt32 *packageCreator);
extern CFURLRef CFBundleCopyResourceURL(CFBundleRef bundle, CFStringRef resourceName, CFStringRef resourceType, CFStringRef subDirName);
extern CFArrayRef CFBundleCopyResourceURLsOfType(CFBundleRef bundle, CFStringRef resourceType, CFStringRef subDirName);
extern CFStringRef CFBundleCopyLocalizedString(CFBundleRef bundle, CFStringRef key, CFStringRef value, CFStringRef tableName) __attribute__((format_arg(2)));
extern CFStringRef CFBundleCopyLocalizedStringForLocalizations(CFBundleRef bundle, CFStringRef key, CFStringRef value, CFStringRef tableName, CFArrayRef localizations) __attribute__((cf_returns_retained)) __attribute__((format_arg(2))) API_AVAILABLE(macos(15.4), ios(18.4), watchos(11.4), tvos(18.4), visionos(2.4));
extern CFURLRef CFBundleCopyResourceURLInDirectory(CFURLRef bundleURL, CFStringRef resourceName, CFStringRef resourceType, CFStringRef subDirName);
extern CFArrayRef CFBundleCopyResourceURLsOfTypeInDirectory(CFURLRef bundleURL, CFStringRef resourceType, CFStringRef subDirName);
extern CFArrayRef CFBundleCopyBundleLocalizations(CFBundleRef bundle);
extern CFArrayRef CFBundleCopyPreferredLocalizationsFromArray(CFArrayRef locArray);
extern CFArrayRef CFBundleCopyLocalizationsForPreferences(CFArrayRef locArray, CFArrayRef prefArray);
extern CFURLRef CFBundleCopyResourceURLForLocalization(CFBundleRef bundle, CFStringRef resourceName, CFStringRef resourceType, CFStringRef subDirName, CFStringRef localizationName);
extern CFArrayRef CFBundleCopyResourceURLsOfTypeForLocalization(CFBundleRef bundle, CFStringRef resourceType, CFStringRef subDirName, CFStringRef localizationName);
extern CFDictionaryRef CFBundleCopyInfoDictionaryForURL(CFURLRef url);
extern CFArrayRef CFBundleCopyLocalizationsForURL(CFURLRef url);
extern CFArrayRef CFBundleCopyExecutableArchitecturesForURL(CFURLRef url) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern CFURLRef CFBundleCopyExecutableURL(CFBundleRef bundle);

enum API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0)) {
    kCFBundleExecutableArchitectureI386 = 7,
    kCFBundleExecutableArchitecturePPC = 18,
    kCFBundleExecutableArchitectureX86_64 = 16777223,
    kCFBundleExecutableArchitecturePPC64 = 16777234,
    kCFBundleExecutableArchitectureARM64 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 16777228
};
extern CFArrayRef CFBundleCopyExecutableArchitectures(CFBundleRef bundle) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern Boolean CFBundlePreflightExecutable(CFBundleRef bundle, CFErrorRef *error) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern Boolean CFBundleLoadExecutableAndReturnError(CFBundleRef bundle, CFErrorRef *error) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern Boolean CFBundleLoadExecutable(CFBundleRef bundle);
extern Boolean CFBundleIsExecutableLoaded(CFBundleRef bundle);
extern void CFBundleUnloadExecutable(CFBundleRef bundle);
extern void *CFBundleGetFunctionPointerForName(CFBundleRef bundle, CFStringRef functionName);
extern void CFBundleGetFunctionPointersForNames(CFBundleRef bundle, CFArrayRef functionNames, void *ftbl[]);
extern void *CFBundleGetDataPointerForName(CFBundleRef bundle, CFStringRef symbolName);
extern void CFBundleGetDataPointersForNames(CFBundleRef bundle, CFArrayRef symbolNames, void *stbl[]);
extern CFURLRef CFBundleCopyAuxiliaryExecutableURL(CFBundleRef bundle, CFStringRef executableName);
extern Boolean CFBundleIsExecutableLoadable(CFBundleRef bundle) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern Boolean CFBundleIsExecutableLoadableForURL(CFURLRef url) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern Boolean CFBundleIsArchitectureLoadable(cpu_type_t arch) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern CFPlugInRef CFBundleGetPlugIn(CFBundleRef bundle);
typedef int CFBundleRefNum;
extern CFBundleRefNum CFBundleOpenBundleResourceMap(CFBundleRef bundle) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern SInt32 CFBundleOpenBundleResourceFiles(CFBundleRef bundle, CFBundleRefNum *refNum, CFBundleRefNum *localizedRefNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern void CFBundleCloseBundleResourceMap(CFBundleRef bundle, CFBundleRefNum refNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.15)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
