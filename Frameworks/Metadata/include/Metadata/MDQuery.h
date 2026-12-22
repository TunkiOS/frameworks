#pragma once
#include <os/availability.h>

#define __MDQUERY__ 1

#include <CoreFoundation/CoreFoundation.h>
#include <Metadata/MDItem.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __MDQuery;
typedef struct __MDQuery *MDQueryRef;

typedef enum {
    kMDQuerySynchronous = 1,
    kMDQueryWantsUpdates = 4,
    kMDQueryAllowFSTranslation = 8
} MDQueryOptionFlags;
extern CFTypeID MDQueryGetTypeID(void) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern MDQueryRef MDQueryCreate(CFAllocatorRef allocator, CFStringRef queryString, CFArrayRef valueListAttrs, CFArrayRef sortingAttrs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern MDQueryRef MDQueryCreateSubset(CFAllocatorRef allocator, MDQueryRef query, CFStringRef queryString, CFArrayRef valueListAttrs, CFArrayRef sortingAttrs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern MDQueryRef MDQueryCreateForItems(CFAllocatorRef allocator, CFStringRef queryString, CFArrayRef valueListAttrs, CFArrayRef sortingAttrs, CFArrayRef items) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef MDQueryCopyQueryString(MDQueryRef query) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef MDQueryCopyValueListAttributes(MDQueryRef query) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef MDQueryCopySortingAttributes(MDQueryRef query) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

typedef struct {
    size_t first_max_num;
    size_t first_max_ms;
    size_t progress_max_num;
    size_t progress_max_ms;
    size_t update_max_num;
    size_t update_max_ms;
} MDQueryBatchingParams;
extern MDQueryBatchingParams MDQueryGetBatchingParameters(MDQueryRef query) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern void MDQuerySetBatchingParameters(MDQueryRef query, MDQueryBatchingParams params) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef const void *(*MDQueryCreateResultFunction)(MDQueryRef, MDItemRef, void *);
extern void MDQuerySetCreateResultFunction(MDQueryRef query, MDQueryCreateResultFunction func, void *context, const CFArrayCallBacks *cb) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef const void *(*MDQueryCreateValueFunction)(MDQueryRef, CFStringRef, CFTypeRef, void *);
extern void MDQuerySetCreateValueFunction(MDQueryRef query, MDQueryCreateValueFunction func, void *context, const CFArrayCallBacks *cb) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern void MDQuerySetDispatchQueue(MDQueryRef query, dispatch_queue_t queue) API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean MDQueryExecute(MDQueryRef query, CFOptionFlags optionFlags) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern void MDQueryStop(MDQueryRef query) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern void MDQueryDisableUpdates(MDQueryRef query) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern void MDQueryEnableUpdates(MDQueryRef query) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean MDQueryIsGatheringComplete(MDQueryRef query) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFIndex MDQueryGetResultCount(MDQueryRef query) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const void *MDQueryGetResultAtIndex(MDQueryRef query, CFIndex idx) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFIndex MDQueryGetIndexOfResult(MDQueryRef query, const void *result) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern void *MDQueryGetAttributeValueOfResultAtIndex(MDQueryRef query, CFStringRef name, CFIndex idx) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef MDQueryCopyValuesOfAttribute(MDQueryRef query, CFStringRef name) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFIndex MDQueryGetCountOfResultsWithAttributeValue(MDQueryRef query, CFStringRef name, CFTypeRef value) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean MDQuerySetSortOrder(MDQueryRef query, CFArrayRef sortingAttrs) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);

typedef enum {
    kMDQueryReverseSortOrderFlag = (1 << 0)
} MDQuerySortOptionFlags;
extern Boolean MDQuerySetSortOptionFlagsForAttribute(MDQueryRef query, CFStringRef fieldName, uint32_t flags) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
extern uint32_t MDQueryGetSortOptionFlagsForAttribute(MDQueryRef query, CFStringRef fieldName) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos);
typedef CFComparisonResult (*MDQuerySortComparatorFunction)(const CFTypeRef *, const CFTypeRef *, void *);
extern void MDQuerySetSortComparator(MDQueryRef query, MDQuerySortComparatorFunction comparator, void *context) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern void MDQuerySetSortComparatorBlock(MDQueryRef query, CFComparisonResult (^comparator)(const CFTypeRef *, const CFTypeRef *)) API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryProgressNotification API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryDidFinishNotification API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryDidUpdateNotification API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryUpdateAddedItems API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryUpdateChangedItems API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryUpdateRemovedItems API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryResultContentRelevance API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern void MDQuerySetSearchScope(MDQueryRef query, CFArrayRef scopeDirectories, OptionBits scopeOptions) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryScopeHome API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryScopeComputer API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryScopeNetwork API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryScopeAllIndexed API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryScopeComputerIndexed API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kMDQueryScopeNetworkIndexed API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);
extern void MDQuerySetMaxCount(MDQueryRef query, CFIndex size) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
