/* Bundles: a directory with a program or library, its Info.plist and its
 * resources. See "CFBundle" in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_BUNDLE_H
#define _SYSROOT_CF_BUNDLE_H

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFError.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFBundle;
typedef struct __CFBundle *CFBundleRef;
/* The same as a plug-in, for <CoreFoundation/CFPlugIn.h>. */
typedef struct __CFBundle *CFPlugInRef;

CF_EXPORT CFTypeID CFBundleGetTypeID(void);

/* The program's own, one already made, and one at a place. */
CF_EXPORT CFBundleRef CFBundleGetMainBundle(void);
CF_EXPORT CFBundleRef CFBundleGetBundleWithIdentifier(CFStringRef identifier);
CF_EXPORT CFArrayRef CFBundleGetAllBundles(void);
CF_EXPORT CFBundleRef CFBundleCreate(CFAllocatorRef allocator, CFURLRef url);
CF_EXPORT CFArrayRef CFBundleCreateBundlesFromDirectory(CFAllocatorRef allocator, CFURLRef directory,
                                                        CFStringRef extension);

/* Its Info.plist: some of the keys, and what is under them. */
CF_EXPORT const CFStringRef kCFBundleInfoDictionaryVersionKey;
CF_EXPORT const CFStringRef kCFBundleExecutableKey;
CF_EXPORT const CFStringRef kCFBundleIdentifierKey;
CF_EXPORT const CFStringRef kCFBundleVersionKey;
CF_EXPORT const CFStringRef kCFBundleDevelopmentRegionKey;
CF_EXPORT const CFStringRef kCFBundleNameKey;
CF_EXPORT const CFStringRef kCFBundleLocalizationsKey;
CF_EXPORT CFDictionaryRef CFBundleGetInfoDictionary(CFBundleRef bundle);
CF_EXPORT CFDictionaryRef CFBundleGetLocalInfoDictionary(CFBundleRef bundle);
CF_EXPORT CFTypeRef CFBundleGetValueForInfoDictionaryKey(CFBundleRef bundle, CFStringRef key);
CF_EXPORT CFStringRef CFBundleGetIdentifier(CFBundleRef bundle);
CF_EXPORT UInt32 CFBundleGetVersionNumber(CFBundleRef bundle);
CF_EXPORT CFStringRef CFBundleGetDevelopmentRegion(CFBundleRef bundle);
CF_EXPORT void CFBundleGetPackageInfo(CFBundleRef bundle, UInt32 *type, UInt32 *creator);
CF_EXPORT CFDictionaryRef CFBundleCopyInfoDictionaryInDirectory(CFURLRef directory);
CF_EXPORT CFDictionaryRef CFBundleCopyInfoDictionaryForURL(CFURLRef url);

/* Its directories. */
CF_EXPORT CFURLRef CFBundleCopyBundleURL(CFBundleRef bundle);
CF_EXPORT CFURLRef CFBundleCopySupportFilesDirectoryURL(CFBundleRef bundle);
CF_EXPORT CFURLRef CFBundleCopyResourcesDirectoryURL(CFBundleRef bundle);
CF_EXPORT CFURLRef CFBundleCopyPrivateFrameworksURL(CFBundleRef bundle);
CF_EXPORT CFURLRef CFBundleCopySharedFrameworksURL(CFBundleRef bundle);
CF_EXPORT CFURLRef CFBundleCopySharedSupportURL(CFBundleRef bundle);

/* Its resources, those of a localization where one is named. */
CF_EXPORT CFURLRef CFBundleCopyResourceURL(CFBundleRef bundle, CFStringRef name, CFStringRef type,
                                           CFStringRef directory);
CF_EXPORT CFArrayRef CFBundleCopyResourceURLsOfType(CFBundleRef bundle, CFStringRef type, CFStringRef directory);
CF_EXPORT CFURLRef CFBundleCopyResourceURLForLocalization(CFBundleRef bundle, CFStringRef name, CFStringRef type,
                                                          CFStringRef directory, CFStringRef localization);
CF_EXPORT CFArrayRef CFBundleCopyResourceURLsOfTypeForLocalization(CFBundleRef bundle, CFStringRef type,
                                                                   CFStringRef directory, CFStringRef localization);
CF_EXPORT CFURLRef CFBundleCopyResourceURLInDirectory(CFURLRef bundle, CFStringRef name, CFStringRef type,
                                                      CFStringRef directory);
CF_EXPORT CFArrayRef CFBundleCopyResourceURLsOfTypeInDirectory(CFURLRef bundle, CFStringRef type,
                                                               CFStringRef directory);

/* Text in the person's language, from a .strings file ("table"). */
CF_EXPORT CFStringRef CFBundleCopyLocalizedString(CFBundleRef bundle, CFStringRef key, CFStringRef value,
                                                  CFStringRef table) CF_FORMAT_ARGUMENT(2);
CF_EXPORT CFArrayRef CFBundleCopyBundleLocalizations(CFBundleRef bundle);
CF_EXPORT CFArrayRef CFBundleCopyPreferredLocalizationsFromArray(CFArrayRef localizations);
CF_EXPORT CFArrayRef CFBundleCopyLocalizationsForPreferences(CFArrayRef localizations, CFArrayRef languages);
CF_EXPORT CFArrayRef CFBundleCopyLocalizationsForURL(CFURLRef url);

/* The comment is for the tool that collects the strings to translate. The
 * key is what there is to show without a translation. */
#define CFCopyLocalizedString(key, comment) \
    CFBundleCopyLocalizedString(CFBundleGetMainBundle(), (key), (key), NULL)
#define CFCopyLocalizedStringFromTable(key, table, comment) \
    CFBundleCopyLocalizedString(CFBundleGetMainBundle(), (key), (key), (table))
#define CFCopyLocalizedStringFromTableInBundle(key, table, bundle, comment) \
    CFBundleCopyLocalizedString((bundle), (key), (key), (table))
#define CFCopyLocalizedStringWithDefaultValue(key, table, bundle, value, comment) \
    CFBundleCopyLocalizedString((bundle), (key), (value), (table))

/* Its code: where it is, the processors it is for (as in Mach-O), loading
 * it, and finding what it exports. */
enum {
    kCFBundleExecutableArchitectureI386 = 0x00000007,
    kCFBundleExecutableArchitecturePPC = 0x00000012,
    kCFBundleExecutableArchitectureX86_64 = 0x01000007,
    kCFBundleExecutableArchitecturePPC64 = 0x01000012,
    kCFBundleExecutableArchitectureARM64 = 0x0100000c
};
CF_EXPORT CFURLRef CFBundleCopyExecutableURL(CFBundleRef bundle);
CF_EXPORT CFURLRef CFBundleCopyAuxiliaryExecutableURL(CFBundleRef bundle, CFStringRef name);
CF_EXPORT CFArrayRef CFBundleCopyExecutableArchitectures(CFBundleRef bundle);
CF_EXPORT CFArrayRef CFBundleCopyExecutableArchitecturesForURL(CFURLRef url);
CF_EXPORT Boolean CFBundlePreflightExecutable(CFBundleRef bundle, CFErrorRef *error);
CF_EXPORT Boolean CFBundleLoadExecutable(CFBundleRef bundle);
CF_EXPORT Boolean CFBundleLoadExecutableAndReturnError(CFBundleRef bundle, CFErrorRef *error);
CF_EXPORT Boolean CFBundleIsExecutableLoaded(CFBundleRef bundle);
CF_EXPORT void CFBundleUnloadExecutable(CFBundleRef bundle);
CF_EXPORT void *CFBundleGetFunctionPointerForName(CFBundleRef bundle, CFStringRef name);
CF_EXPORT void CFBundleGetFunctionPointersForNames(CFBundleRef bundle, CFArrayRef names, void *functions[]);
CF_EXPORT void *CFBundleGetDataPointerForName(CFBundleRef bundle, CFStringRef name);
CF_EXPORT void CFBundleGetDataPointersForNames(CFBundleRef bundle, CFArrayRef names, void *data[]);

/* The bundle as a plug-in, or NULL if it is not one. */
CF_EXPORT CFPlugInRef CFBundleGetPlugIn(CFBundleRef bundle);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
