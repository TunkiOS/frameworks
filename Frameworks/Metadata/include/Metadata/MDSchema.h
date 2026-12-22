#pragma once
#include <os/availability.h>

#define __MDSCHEMA__ 1

#include <CoreFoundation/CoreFoundation.h>
#include <Metadata/MDItem.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFDictionaryRef MDSchemaCopyAttributesForContentType(CFStringRef contentTypeUTI) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDictionaryRef MDSchemaCopyMetaAttributesForAttribute(CFStringRef name) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef MDSchemaCopyAllAttributes(void) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef MDSchemaCopyDisplayNameForAttribute(CFStringRef name) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef MDSchemaCopyDisplayDescriptionForAttribute(CFStringRef name) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDAttributeDisplayValues API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDAttributeAllValues API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDAttributeReadOnlyValues API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDExporterAvaliable API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDAttributeName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDAttributeType API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDAttributeMultiValued API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
