// Placeholder bodies for what LaunchServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <LaunchServices/LaunchServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "LaunchServices: %s is not implemented\n", name);
    abort();
}

OSErr AcquireIconRef(IconRef theIconRef) { Stop(__func__); }
OSErr CompositeIconRef(IconRef backgroundIconRef, IconRef foregroundIconRef, IconRef *compositeIconRef) { Stop(__func__); }
OSErr GetCustomIconsEnabled(SInt16 vRefNum, Boolean *customIconsEnabled) { Stop(__func__); }
OSErr GetIconRef(SInt16 vRefNum, OSType creator, OSType iconType, IconRef *theIconRef) { Stop(__func__); }
OSStatus GetIconRefFromComponent(Component inComponent, IconRef *outIconRef) { Stop(__func__); }
OSStatus GetIconRefFromFileInfo(const FSRef *inRef, UniCharCount inFileNameLength, const UniChar *inFileName, FSCatalogInfoBitmap inWhichInfo, const FSCatalogInfo *inCatalogInfo, IconServicesUsageFlags inUsageFlags, IconRef *outIconRef, SInt16 *outLabel) { Stop(__func__); }
OSErr GetIconRefFromFolder(SInt16 vRefNum, SInt32 parentFolderID, SInt32 folderID, SInt8 attributes, SInt8 accessPrivileges, IconRef *theIconRef) { Stop(__func__); }
OSStatus GetIconRefFromIconFamilyPtr(const IconFamilyResource *inIconFamilyPtr, Size inSize, IconRef *outIconRef) { Stop(__func__); }
OSErr GetIconRefFromTypeInfo(OSType inCreator, OSType inType, CFStringRef inExtension, CFStringRef inMIMEType, IconServicesUsageFlags inUsageFlags, IconRef *outIconRef) { Stop(__func__); }
OSErr GetIconRefOwners(IconRef theIconRef, UInt16 *owners) { Stop(__func__); }
Boolean IsDataAvailableInIconRef(OSType inIconKind, IconRef inIconRef) { Stop(__func__); }
OSErr IsIconRefComposite(IconRef compositeIconRef, IconRef *backgroundIconRef, IconRef *foregroundIconRef) { Stop(__func__); }
Boolean IsValidIconRef(IconRef theIconRef) { Stop(__func__); }
OSStatus LSCanRefAcceptItem(const FSRef *inItemFSRef, const FSRef *inTargetRef, LSRolesMask inRoleMask, LSAcceptanceFlags inFlags, Boolean *outAcceptsItem) { Stop(__func__); }
OSStatus LSCanURLAcceptURL(CFURLRef _Nonnull inItemURL, CFURLRef _Nonnull inTargetURL, LSRolesMask inRoleMask, LSAcceptanceFlags inFlags, Boolean * _Nonnull outAcceptsItem) { Stop(__func__); }
CFArrayRef _Nullable LSCopyAllHandlersForURLScheme(CFStringRef _Nonnull inURLScheme) { Stop(__func__); }
CFArrayRef _Nullable LSCopyAllRoleHandlersForContentType(CFStringRef _Nonnull inContentType, LSRolesMask inRole) { Stop(__func__); }
OSStatus LSCopyApplicationForMIMEType(CFStringRef inMIMEType, LSRolesMask inRoleMask, CFURLRef *outAppURL) { Stop(__func__); }
CFArrayRef _Nullable LSCopyApplicationURLsForBundleIdentifier(CFStringRef _Nonnull inBundleIdentifier, CFErrorRef _Nullable * _Nullable outError) { Stop(__func__); }
CFArrayRef _Nullable LSCopyApplicationURLsForURL(CFURLRef _Nonnull inURL, LSRolesMask inRoleMask) { Stop(__func__); }
CFURLRef _Nullable LSCopyDefaultApplicationURLForContentType(CFStringRef _Nonnull inContentType, LSRolesMask inRoleMask, CFErrorRef _Nullable * _Nullable outError) { Stop(__func__); }
CFURLRef _Nullable LSCopyDefaultApplicationURLForURL(CFURLRef _Nonnull inURL, LSRolesMask inRoleMask, CFErrorRef _Nullable * _Nullable outError) { Stop(__func__); }
CFStringRef _Nullable LSCopyDefaultHandlerForURLScheme(CFStringRef _Nonnull inURLScheme) { Stop(__func__); }
CFStringRef _Nullable LSCopyDefaultRoleHandlerForContentType(CFStringRef _Nonnull inContentType, LSRolesMask inRole) { Stop(__func__); }
OSStatus LSCopyDisplayNameForRef(const FSRef *inRef, CFStringRef *outDisplayName) { Stop(__func__); }
OSStatus LSCopyDisplayNameForURL(CFURLRef inURL, CFStringRef *outDisplayName) { Stop(__func__); }
OSStatus LSCopyItemAttribute(const FSRef *inItem, LSRolesMask inRoles, CFStringRef inAttributeName, CFTypeRef *outValue) { Stop(__func__); }
OSStatus LSCopyItemAttributes(const FSRef *inItem, LSRolesMask inRoles, CFArrayRef inAttributeNames, CFDictionaryRef *outValues) { Stop(__func__); }
OSStatus LSCopyItemInfoForRef(const FSRef *inItemRef, LSRequestedInfo inWhichInfo, LSItemInfoRecord *outItemInfo) { Stop(__func__); }
OSStatus LSCopyItemInfoForURL(CFURLRef inURL, LSRequestedInfo inWhichInfo, LSItemInfoRecord *outItemInfo) { Stop(__func__); }
OSStatus LSCopyKindStringForMIMEType(CFStringRef inMIMEType, CFStringRef *outKindString) { Stop(__func__); }
OSStatus LSCopyKindStringForRef(const FSRef *inFSRef, CFStringRef *outKindString) { Stop(__func__); }
OSStatus LSCopyKindStringForTypeInfo(OSType inType, OSType inCreator, CFStringRef inExtension, CFStringRef *outKindString) { Stop(__func__); }
OSStatus LSCopyKindStringForURL(CFURLRef inURL, CFStringRef *outKindString) { Stop(__func__); }
OSStatus LSFindApplicationForInfo(OSType inCreator, CFStringRef inBundleID, CFStringRef inName, FSRef *outAppRef, CFURLRef *outAppURL) { Stop(__func__); }
OSStatus LSGetApplicationForInfo(OSType inType, OSType inCreator, CFStringRef inExtension, LSRolesMask inRoleMask, FSRef *outAppRef, CFURLRef *outAppURL) { Stop(__func__); }
OSStatus LSGetApplicationForItem(const FSRef *inItemRef, LSRolesMask inRoleMask, FSRef *outAppRef, CFURLRef *outAppURL) { Stop(__func__); }
OSStatus LSGetApplicationForURL(CFURLRef inURL, LSRolesMask inRoleMask, FSRef *outAppRef, CFURLRef *outAppURL) { Stop(__func__); }
OSStatus LSGetExtensionInfo(UniCharCount inNameLen, const UniChar inNameBuffer[], UniCharCount *outExtStartIndex) { Stop(__func__); }
LSHandlerOptions LSGetHandlerOptionsForContentType(CFStringRef inContentType) { Stop(__func__); }
OSStatus LSOpenApplication(const LSApplicationParameters *appParams, ProcessSerialNumber *outPSN) { Stop(__func__); }
OSStatus LSOpenCFURLRef(CFURLRef _Nonnull inURL, CFURLRef _Nullable * _Nullable outLaunchedURL) { Stop(__func__); }
OSStatus LSOpenFSRef(const FSRef *inRef, FSRef *outLaunchedRef) { Stop(__func__); }
OSStatus LSOpenFromRefSpec(const LSLaunchFSRefSpec *inLaunchSpec, FSRef *outLaunchedRef) { Stop(__func__); }
OSStatus LSOpenFromURLSpec(const LSLaunchURLSpec * _Nonnull inLaunchSpec, CFURLRef _Nullable * _Nullable outLaunchedURL) { Stop(__func__); }
OSStatus LSOpenItemsWithRole(const FSRef *inItems, CFIndex inItemCount, LSRolesMask inRole, const AEKeyDesc *inAEParam, const LSApplicationParameters *inAppParams, ProcessSerialNumber *outPSNs, CFIndex inMaxPSNCount) { Stop(__func__); }
OSStatus LSOpenURLsWithRole(CFArrayRef inURLs, LSRolesMask inRole, const AEKeyDesc *inAEParam, const LSApplicationParameters *inAppParams, ProcessSerialNumber *outPSNs, CFIndex inMaxPSNCount) { Stop(__func__); }
OSStatus LSRegisterFSRef(const FSRef *inRef, Boolean inUpdate) { Stop(__func__); }
OSStatus LSRegisterURL(CFURLRef _Nonnull inURL, Boolean inUpdate) { Stop(__func__); }
OSStatus LSSetDefaultHandlerForURLScheme(CFStringRef _Nonnull inURLScheme, CFStringRef _Nonnull inHandlerBundleID) { Stop(__func__); }
OSStatus LSSetDefaultRoleHandlerForContentType(CFStringRef _Nonnull inContentType, LSRolesMask inRole, CFStringRef _Nonnull inHandlerBundleID) { Stop(__func__); }
OSStatus LSSetExtensionHiddenForRef(const FSRef *inRef, Boolean inHide) { Stop(__func__); }
OSStatus LSSetExtensionHiddenForURL(CFURLRef inURL, Boolean inHide) { Stop(__func__); }
OSStatus LSSetHandlerOptionsForContentType(CFStringRef inContentType, LSHandlerOptions inOptions) { Stop(__func__); }
OSStatus LSSetItemAttribute(const FSRef *inItem, LSRolesMask inRoles, CFStringRef inAttributeName, CFTypeRef inValue) { Stop(__func__); }
OSErr OverrideIconRef(IconRef oldIconRef, IconRef newIconRef) { Stop(__func__); }
OSStatus ReadIconFromFSRef(const FSRef *ref, IconFamilyHandle *iconFamily) { Stop(__func__); }
OSStatus RegisterIconRefFromFSRef(OSType creator, OSType iconType, const FSRef *iconFile, IconRef *theIconRef) { Stop(__func__); }
OSErr RegisterIconRefFromIconFamily(OSType creator, OSType iconType, IconFamilyHandle iconFamily, IconRef *theIconRef) { Stop(__func__); }
OSErr ReleaseIconRef(IconRef theIconRef) { Stop(__func__); }
OSErr RemoveIconRefOverride(IconRef theIconRef) { Stop(__func__); }
OSErr SetCustomIconsEnabled(SInt16 vRefNum, Boolean enableCustomIcons) { Stop(__func__); }
CFStringRef _Nonnull UTCreateStringForOSType(OSType inOSType) { Stop(__func__); }
OSType UTGetOSTypeFromString(CFStringRef _Nonnull inString) { Stop(__func__); }
Boolean UTTypeConformsTo(CFStringRef _Nonnull inUTI, CFStringRef _Nonnull inConformsToUTI) { Stop(__func__); }
CFArrayRef _Nullable UTTypeCopyAllTagsWithClass(CFStringRef _Nonnull inUTI, CFStringRef _Nonnull inTagClass) { Stop(__func__); }
CFDictionaryRef _Nullable UTTypeCopyDeclaration(CFStringRef _Nonnull inUTI) { Stop(__func__); }
CFURLRef _Nullable UTTypeCopyDeclaringBundleURL(CFStringRef _Nonnull inUTI) { Stop(__func__); }
CFStringRef _Nullable UTTypeCopyDescription(CFStringRef _Nonnull inUTI) { Stop(__func__); }
CFStringRef _Nullable UTTypeCopyPreferredTagWithClass(CFStringRef _Nonnull inUTI, CFStringRef _Nonnull inTagClass) { Stop(__func__); }
CFArrayRef _Nullable UTTypeCreateAllIdentifiersForTag(CFStringRef _Nonnull inTagClass, CFStringRef _Nonnull inTag, CFStringRef _Nullable inConformingToUTI) { Stop(__func__); }
CFStringRef _Nullable UTTypeCreatePreferredIdentifierForTag(CFStringRef _Nonnull inTagClass, CFStringRef _Nonnull inTag, CFStringRef _Nullable inConformingToUTI) { Stop(__func__); }
Boolean UTTypeEqual(CFStringRef _Nonnull inUTI1, CFStringRef _Nonnull inUTI2) { Stop(__func__); }
Boolean UTTypeIsDeclared(CFStringRef _Nonnull inUTI) { Stop(__func__); }
Boolean UTTypeIsDynamic(CFStringRef _Nonnull inUTI) { Stop(__func__); }
OSErr UnregisterIconRef(OSType creator, OSType iconType) { Stop(__func__); }
OSErr UpdateIconRef(IconRef theIconRef) { Stop(__func__); }
