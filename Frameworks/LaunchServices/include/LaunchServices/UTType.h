#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef _Nonnull kUTExportedTypeDeclarationsKey API_AVAILABLE(ios(3.0), macos(10.3), tvos(9.0), watchos(1.0));
extern const CFStringRef _Nonnull kUTImportedTypeDeclarationsKey API_AVAILABLE(ios(3.0), macos(10.3), tvos(9.0), watchos(1.0));
extern const CFStringRef _Nonnull kUTTypeIdentifierKey API_AVAILABLE(ios(3.0), macos(10.3), tvos(9.0), watchos(1.0));
extern const CFStringRef _Nonnull kUTTypeTagSpecificationKey API_AVAILABLE(ios(3.0), macos(10.3), tvos(9.0), watchos(1.0));
extern const CFStringRef _Nonnull kUTTypeConformsToKey API_AVAILABLE(ios(3.0), macos(10.3), tvos(9.0), watchos(1.0));
extern const CFStringRef _Nonnull kUTTypeDescriptionKey API_AVAILABLE(ios(3.0), macos(10.3), tvos(9.0), watchos(1.0));
extern const CFStringRef _Nonnull kUTTypeIconFileKey API_AVAILABLE(ios(3.0), macos(10.3), tvos(9.0), watchos(1.0));
extern const CFStringRef _Nonnull kUTTypeReferenceURLKey API_AVAILABLE(ios(3.0), macos(10.3), tvos(9.0), watchos(1.0));
extern const CFStringRef _Nonnull kUTTypeVersionKey API_AVAILABLE(ios(3.0), macos(10.3), tvos(9.0), watchos(1.0));
extern const CFStringRef _Nonnull kUTTagClassFilenameExtension API_DEPRECATED("No longer supported.", ios(3.0, 15.0), macos(10.3, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern const CFStringRef _Nonnull kUTTagClassMIMEType API_DEPRECATED("No longer supported.", ios(3.0, 15.0), macos(10.3, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern const CFStringRef kUTTagClassNSPboardType API_DEPRECATED("No longer supported.", macos(10.3, 12.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kUTTagClassOSType API_DEPRECATED("No longer supported.", macos(10.3, 12.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef _Nullable UTTypeCreatePreferredIdentifierForTag(CFStringRef _Nonnull inTagClass, CFStringRef _Nonnull inTag, CFStringRef _Nullable inConformingToUTI) API_DEPRECATED("No longer supported.", ios(3.0, 15.0), macos(10.3, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern CFArrayRef _Nullable UTTypeCreateAllIdentifiersForTag(CFStringRef _Nonnull inTagClass, CFStringRef _Nonnull inTag, CFStringRef _Nullable inConformingToUTI) API_DEPRECATED("No longer supported.", ios(3.0, 15.0), macos(10.3, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern CFStringRef _Nullable UTTypeCopyPreferredTagWithClass(CFStringRef _Nonnull inUTI, CFStringRef _Nonnull inTagClass) API_DEPRECATED("No longer supported.", ios(3.0, 15.0), macos(10.3, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern CFArrayRef _Nullable UTTypeCopyAllTagsWithClass(CFStringRef _Nonnull inUTI, CFStringRef _Nonnull inTagClass) API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern Boolean UTTypeEqual(CFStringRef _Nonnull inUTI1, CFStringRef _Nonnull inUTI2) API_DEPRECATED("No longer supported.", ios(3.0, 15.0), macos(10.3, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern Boolean UTTypeConformsTo(CFStringRef _Nonnull inUTI, CFStringRef _Nonnull inConformsToUTI) API_DEPRECATED("No longer supported.", ios(3.0, 15.0), macos(10.3, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern CFStringRef _Nullable UTTypeCopyDescription(CFStringRef _Nonnull inUTI) API_DEPRECATED("No longer supported.", ios(3.0, 15.0), macos(10.3, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern Boolean UTTypeIsDeclared(CFStringRef _Nonnull inUTI) API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern Boolean UTTypeIsDynamic(CFStringRef _Nonnull inUTI) API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern CFDictionaryRef _Nullable UTTypeCopyDeclaration(CFStringRef _Nonnull inUTI) API_DEPRECATED("No longer supported.", ios(3.0, 15.0), macos(10.3, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0));
extern CFURLRef _Nullable UTTypeCopyDeclaringBundleURL(CFStringRef _Nonnull inUTI) API_DEPRECATED("No longer supported.", ios(3.0, 14.0), macos(10.3, 11.0), tvos(9.0, 14.0), watchos(1.0, 7.0));
extern CFStringRef _Nonnull UTCreateStringForOSType(OSType inOSType) API_DEPRECATED("No longer supported.", macos(10.3, 12.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSType UTGetOSTypeFromString(CFStringRef _Nonnull inString) API_DEPRECATED("No longer supported.", macos(10.3, 12.0)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
