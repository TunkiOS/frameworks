#pragma once
#include <os/availability.h>

#define __MDLABEL__ 1

#include <CoreFoundation/CoreFoundation.h>
#include <Metadata/MDItem.h>
#include <Metadata/MDQuery.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __MDLabel;
typedef struct __MDLabel *MDLabelRef;
extern CFTypeID MDLabelGetTypeID(void) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef MDItemCopyLabels(MDItemRef item) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean MDItemSetLabel(MDItemRef item, MDLabelRef label) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean MDItemRemoveLabel(MDItemRef item, MDLabelRef label) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);

typedef enum {
    kMDLabelUserDomain,
    kMDLabelLocalDomain
} MDLabelDomain;
extern MDLabelRef MDLabelCreate(CFAllocatorRef allocator, CFStringRef displayName, CFStringRef kind, MDLabelDomain domain) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFTypeRef MDLabelCopyAttribute(MDLabelRef label, CFStringRef name) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef MDLabelCopyAttributeName(MDLabelRef label) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean MDLabelDelete(MDLabelRef label) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean MDLabelSetAttributes(MDLabelRef label, CFDictionaryRef attrs) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef MDCopyLabelKinds(void) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef MDCopyLabelsMatchingExpression(CFStringRef simpleQueryString) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef MDCopyLabelsWithKind(CFStringRef kind) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern MDLabelRef MDCopyLabelWithUUID(CFUUIDRef labelUUID) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelBundleURL API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelContentChangeDate API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelDisplayName API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelIconData API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelIconUUID API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelIsMutuallyExclusiveSetMember API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelKind API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelSetsFinderColor API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelUUID API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelVisibility API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelKindIsMutuallyExclusiveSetKey API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDLabelKindVisibilityKey API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDPrivateVisibility API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kMDPublicVisibility API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDLabelAddedNotification API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDLabelChangedNotification API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDLabelRemovedNotification API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
