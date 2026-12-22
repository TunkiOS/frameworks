#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID CSIdentityQueryGetTypeID(void) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));

enum {
    kCSIdentityQueryGenerateUpdateEvents = 1,
    kCSIdentityQueryIncludeHiddenIdentities = 2
};
typedef CFOptionFlags CSIdentityQueryFlags;

enum {
    kCSIdentityQueryStringEquals = 1,
    kCSIdentityQueryStringBeginsWith = 2
};
typedef CFIndex CSIdentityQueryStringComparisonMethod;
extern CSIdentityQueryRef CSIdentityQueryCreate(CFAllocatorRef allocator, CSIdentityClass identityClass, CSIdentityAuthorityRef authority) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CSIdentityQueryRef CSIdentityQueryCreateForName(CFAllocatorRef allocator, CFStringRef name, CSIdentityQueryStringComparisonMethod comparisonMethod, CSIdentityClass identityClass, CSIdentityAuthorityRef authority) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern CSIdentityQueryRef CSIdentityQueryCreateForUUID(CFAllocatorRef allocator, CFUUIDRef uuid, CSIdentityAuthorityRef authority) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CSIdentityQueryRef CSIdentityQueryCreateForPosixID(CFAllocatorRef allocator, id_t posixID, CSIdentityClass identityClass, CSIdentityAuthorityRef authority) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CSIdentityQueryRef CSIdentityQueryCreateForPersistentReference(CFAllocatorRef allocator, CFDataRef referenceData) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern CSIdentityQueryRef CSIdentityQueryCreateForCurrentUser(CFAllocatorRef allocator) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef CSIdentityQueryCopyResults(CSIdentityQueryRef query) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern Boolean CSIdentityQueryExecute(CSIdentityQueryRef query, CSIdentityQueryFlags flags, CFErrorRef *error) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));

enum {
    kCSIdentityQueryEventSearchPhaseFinished = 1,
    kCSIdentityQueryEventResultsAdded = 2,
    kCSIdentityQueryEventResultsChanged = 3,
    kCSIdentityQueryEventResultsRemoved = 4,
    kCSIdentityQueryEventErrorOccurred = 5
};
typedef CFIndex CSIdentityQueryEvent;
typedef void (*CSIdentityQueryReceiveEventCallback)(CSIdentityQueryRef, CSIdentityQueryEvent, CFArrayRef, CFErrorRef, void *);

#pragma pack(push, 2)
struct CSIdentityQueryClientContext {
    CFIndex version;
    void *info;
    CFAllocatorRetainCallBack retainInfo;
    CFAllocatorReleaseCallBack releaseInfo;
    CFAllocatorCopyDescriptionCallBack copyInfoDescription;
    CSIdentityQueryReceiveEventCallback receiveEvent;
};
#pragma pack(pop)
typedef struct CSIdentityQueryClientContext CSIdentityQueryClientContext;
extern Boolean CSIdentityQueryExecuteAsynchronously(CSIdentityQueryRef query, CSIdentityQueryFlags flags, const CSIdentityQueryClientContext *clientContext, CFRunLoopRef runLoop, CFStringRef runLoopMode) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));
extern void CSIdentityQueryStop(CSIdentityQueryRef query) API_AVAILABLE(ios(5.0), macos(10.5), tvos(9.0), watchos(1.0));

#ifdef __cplusplus
}
#endif
