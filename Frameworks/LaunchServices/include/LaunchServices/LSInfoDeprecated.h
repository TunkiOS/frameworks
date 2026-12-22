#pragma once
#include <os/availability.h>
#include <LaunchServices/LSInfo.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) LSRequestedInfo : OptionBits;
typedef enum LSRequestedInfo LSRequestedInfo;

enum LSRequestedInfo : OptionBits {
    kLSRequestExtension API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 1,
    kLSRequestTypeCreator API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 2,
    kLSRequestBasicFlagsOnly API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 4,
    kLSRequestAppTypeFlags API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 8,
    kLSRequestAllFlags API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 16,
    kLSRequestIconAndKind API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 32,
    kLSRequestExtensionFlagsOnly API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 64,
    kLSRequestAllInfo API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = (UInt32)4294967295U
};
#else
typedef OptionBits LSRequestedInfo;

enum {
    kLSRequestExtension API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 1,
    kLSRequestTypeCreator API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 2,
    kLSRequestBasicFlagsOnly API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 4,
    kLSRequestAppTypeFlags API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 8,
    kLSRequestAllFlags API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 16,
    kLSRequestIconAndKind API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 32,
    kLSRequestExtensionFlagsOnly API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 64,
    kLSRequestAllInfo API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = (UInt32)4294967295U
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) LSItemInfoFlags : OptionBits;
typedef enum LSItemInfoFlags LSItemInfoFlags;

enum LSItemInfoFlags : OptionBits {
    kLSItemInfoIsPlainFile API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 1,
    kLSItemInfoIsPackage API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 2,
    kLSItemInfoIsApplication API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 4,
    kLSItemInfoIsContainer API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 8,
    kLSItemInfoIsAliasFile API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 16,
    kLSItemInfoIsSymlink API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 32,
    kLSItemInfoIsInvisible API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 64,
    kLSItemInfoIsNativeApp API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 128,
    kLSItemInfoIsClassicApp API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 256,
    kLSItemInfoAppPrefersNative API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 512,
    kLSItemInfoAppPrefersClassic API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 1024,
    kLSItemInfoAppIsScriptable API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 2048,
    kLSItemInfoIsVolume API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 4096,
    kLSItemInfoExtensionIsHidden API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 1048576
};
#else
typedef OptionBits LSItemInfoFlags;

enum {
    kLSItemInfoIsPlainFile API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 1,
    kLSItemInfoIsPackage API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 2,
    kLSItemInfoIsApplication API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 4,
    kLSItemInfoIsContainer API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 8,
    kLSItemInfoIsAliasFile API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 16,
    kLSItemInfoIsSymlink API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 32,
    kLSItemInfoIsInvisible API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 64,
    kLSItemInfoIsNativeApp API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 128,
    kLSItemInfoIsClassicApp API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 256,
    kLSItemInfoAppPrefersNative API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 512,
    kLSItemInfoAppPrefersClassic API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 1024,
    kLSItemInfoAppIsScriptable API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 2048,
    kLSItemInfoIsVolume API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 4096,
    kLSItemInfoExtensionIsHidden API_DEPRECATED("No longer supported.", macos(10.11, 10.11)) = 1048576
};
#endif

#pragma pack(push, 2)
struct LSItemInfoRecord {
    LSItemInfoFlags flags;
    OSType filetype;
    OSType creator;
    CFStringRef extension;
};
#pragma pack(pop)
typedef struct LSItemInfoRecord LSItemInfoRecord API_DEPRECATED("No longer supported.", macos(10.11, 10.11));
extern OSStatus LSCopyItemInfoForURL(CFURLRef inURL, LSRequestedInfo inWhichInfo, LSItemInfoRecord *outItemInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCopyItemInfoForRef(const FSRef *inItemRef, LSRequestedInfo inWhichInfo, LSItemInfoRecord *outItemInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSGetExtensionInfo(UniCharCount inNameLen, const UniChar inNameBuffer[], UniCharCount *outExtStartIndex) API_DEPRECATED("No longer supported.", macos(10.1, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCopyDisplayNameForRef(const FSRef *inRef, CFStringRef *outDisplayName) API_DEPRECATED("No longer supported.", macos(10.1, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCopyDisplayNameForURL(CFURLRef inURL, CFStringRef *outDisplayName) API_DEPRECATED("No longer supported.", macos(10.1, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSetExtensionHiddenForRef(const FSRef *inRef, Boolean inHide) API_DEPRECATED("No longer supported.", macos(10.1, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSetExtensionHiddenForURL(CFURLRef inURL, Boolean inHide) API_DEPRECATED("No longer supported.", macos(10.1, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCopyKindStringForRef(const FSRef *inFSRef, CFStringRef *outKindString) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCopyKindStringForURL(CFURLRef inURL, CFStringRef *outKindString) API_DEPRECATED("No longer supported.", macos(10.0, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCopyKindStringForTypeInfo(OSType inType, OSType inCreator, CFStringRef inExtension, CFStringRef *outKindString) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCopyKindStringForMIMEType(CFStringRef inMIMEType, CFStringRef *outKindString) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSGetApplicationForItem(const FSRef *inItemRef, LSRolesMask inRoleMask, FSRef *outAppRef, CFURLRef *outAppURL) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSGetApplicationForInfo(OSType inType, OSType inCreator, CFStringRef inExtension, LSRolesMask inRoleMask, FSRef *outAppRef, CFURLRef *outAppURL) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCopyApplicationForMIMEType(CFStringRef inMIMEType, LSRolesMask inRoleMask, CFURLRef *outAppURL) API_DEPRECATED("No longer supported.", macos(10.2, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSGetApplicationForURL(CFURLRef inURL, LSRolesMask inRoleMask, FSRef *outAppRef, CFURLRef *outAppURL) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSFindApplicationForInfo(OSType inCreator, CFStringRef inBundleID, CFStringRef inName, FSRef *outAppRef, CFURLRef *outAppURL) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCanRefAcceptItem(const FSRef *inItemFSRef, const FSRef *inTargetRef, LSRolesMask inRoleMask, LSAcceptanceFlags inFlags, Boolean *outAcceptsItem) API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSRegisterFSRef(const FSRef *inRef, Boolean inUpdate) API_DEPRECATED("No longer supported.", macos(10.3, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kLSItemContentType API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.4, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern const CFStringRef kLSItemFileType API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.4, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern const CFStringRef kLSItemFileCreator API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.4, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern const CFStringRef kLSItemExtension API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.4, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern const CFStringRef kLSItemDisplayName API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.4, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern const CFStringRef kLSItemDisplayKind API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.4, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern const CFStringRef kLSItemRoleHandlerDisplayName API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.4, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern const CFStringRef kLSItemIsInvisible API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.4, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern const CFStringRef kLSItemExtensionIsHidden API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.4, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern const CFStringRef kLSItemQuarantineProperties API_DEPRECATED("No longer supported.", ios(4.0, 8.0), macos(10.5, 10.10), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern OSStatus LSCopyItemAttribute(const FSRef *inItem, LSRolesMask inRoles, CFStringRef inAttributeName, CFTypeRef *outValue) API_DEPRECATED("No longer supported.", macos(10.4, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSCopyItemAttributes(const FSRef *inItem, LSRolesMask inRoles, CFArrayRef inAttributeNames, CFDictionaryRef *outValues) API_DEPRECATED("No longer supported.", macos(10.4, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSetItemAttribute(const FSRef *inItem, LSRolesMask inRoles, CFStringRef inAttributeName, CFTypeRef inValue) API_DEPRECATED("No longer supported.", macos(10.5, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) LSHandlerOptions : OptionBits;
typedef enum LSHandlerOptions LSHandlerOptions;

enum LSHandlerOptions : OptionBits {
    kLSHandlerOptionsDefault API_DEPRECATED("No longer supported.", ios(4.0, 9.0), macos(10.4, 10.11), tvos(9.0, 9.0), watchos(4.0, 4.0)) = 0,
    kLSHandlerOptionsIgnoreCreator API_DEPRECATED("No longer supported.", ios(4.0, 9.0), macos(10.4, 10.11), tvos(9.0, 9.0), watchos(4.0, 4.0)) = 1
};
#else
typedef OptionBits LSHandlerOptions;

enum {
    kLSHandlerOptionsDefault API_DEPRECATED("No longer supported.", ios(4.0, 9.0), macos(10.4, 10.11), tvos(9.0, 9.0), watchos(4.0, 4.0)) = 0,
    kLSHandlerOptionsIgnoreCreator API_DEPRECATED("No longer supported.", ios(4.0, 9.0), macos(10.4, 10.11), tvos(9.0, 9.0), watchos(4.0, 4.0)) = 1
};
#endif
extern LSHandlerOptions LSGetHandlerOptionsForContentType(CFStringRef inContentType) API_DEPRECATED("No longer supported.", ios(4.0, 9.0), macos(10.4, 10.11), tvos(9.0, 9.0), watchos(4.0, 4.0));
extern OSStatus LSSetHandlerOptionsForContentType(CFStringRef inContentType, LSHandlerOptions inOptions) API_DEPRECATED("No longer supported.", ios(4.0, 9.0), macos(10.4, 10.11), tvos(9.0, 9.0), watchos(4.0, 4.0));

#ifdef __cplusplus
}
#endif
