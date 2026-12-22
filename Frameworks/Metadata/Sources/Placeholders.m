// Placeholder bodies for what Metadata declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Metadata/Metadata.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Metadata: %s is not implemented\n", name);
    abort();
}

CFArrayRef MDCopyLabelKinds(void) { Stop(__func__); }
MDLabelRef MDCopyLabelWithUUID(CFUUIDRef labelUUID) { Stop(__func__); }
CFArrayRef MDCopyLabelsMatchingExpression(CFStringRef simpleQueryString) { Stop(__func__); }
CFArrayRef MDCopyLabelsWithKind(CFStringRef kind) { Stop(__func__); }
CFTypeRef MDItemCopyAttribute(MDItemRef item, CFStringRef name) { Stop(__func__); }
CFArrayRef MDItemCopyAttributeNames(MDItemRef item) { Stop(__func__); }
CFDictionaryRef MDItemCopyAttributes(MDItemRef item, CFArrayRef names) { Stop(__func__); }
CFArrayRef MDItemCopyLabels(MDItemRef item) { Stop(__func__); }
MDItemRef MDItemCreate(CFAllocatorRef allocator, CFStringRef path) { Stop(__func__); }
MDItemRef MDItemCreateWithURL(CFAllocatorRef allocator, CFURLRef url) { Stop(__func__); }
void MDItemGetCacheFileDescriptors(CFArrayRef items, void (^completionHandler)(CFArrayRef)) { Stop(__func__); }
CFTypeID MDItemGetTypeID(void) { Stop(__func__); }
Boolean MDItemRemoveLabel(MDItemRef item, MDLabelRef label) { Stop(__func__); }
Boolean MDItemSetLabel(MDItemRef item, MDLabelRef label) { Stop(__func__); }
CFArrayRef MDItemsCopyAttributes(CFArrayRef items, CFArrayRef names) { Stop(__func__); }
CFArrayRef MDItemsCreateWithURLs(CFAllocatorRef allocator, CFArrayRef urls) { Stop(__func__); }
CFTypeRef MDLabelCopyAttribute(MDLabelRef label, CFStringRef name) { Stop(__func__); }
CFStringRef MDLabelCopyAttributeName(MDLabelRef label) { Stop(__func__); }
MDLabelRef MDLabelCreate(CFAllocatorRef allocator, CFStringRef displayName, CFStringRef kind, MDLabelDomain domain) { Stop(__func__); }
Boolean MDLabelDelete(MDLabelRef label) { Stop(__func__); }
CFTypeID MDLabelGetTypeID(void) { Stop(__func__); }
Boolean MDLabelSetAttributes(MDLabelRef label, CFDictionaryRef attrs) { Stop(__func__); }
CFStringRef MDQueryCopyQueryString(MDQueryRef query) { Stop(__func__); }
CFArrayRef MDQueryCopySortingAttributes(MDQueryRef query) { Stop(__func__); }
CFArrayRef MDQueryCopyValueListAttributes(MDQueryRef query) { Stop(__func__); }
CFArrayRef MDQueryCopyValuesOfAttribute(MDQueryRef query, CFStringRef name) { Stop(__func__); }
MDQueryRef MDQueryCreate(CFAllocatorRef allocator, CFStringRef queryString, CFArrayRef valueListAttrs, CFArrayRef sortingAttrs) { Stop(__func__); }
MDQueryRef MDQueryCreateForItems(CFAllocatorRef allocator, CFStringRef queryString, CFArrayRef valueListAttrs, CFArrayRef sortingAttrs, CFArrayRef items) { Stop(__func__); }
MDQueryRef MDQueryCreateSubset(CFAllocatorRef allocator, MDQueryRef query, CFStringRef queryString, CFArrayRef valueListAttrs, CFArrayRef sortingAttrs) { Stop(__func__); }
void MDQueryDisableUpdates(MDQueryRef query) { Stop(__func__); }
void MDQueryEnableUpdates(MDQueryRef query) { Stop(__func__); }
Boolean MDQueryExecute(MDQueryRef query, CFOptionFlags optionFlags) { Stop(__func__); }
void *MDQueryGetAttributeValueOfResultAtIndex(MDQueryRef query, CFStringRef name, CFIndex idx) { Stop(__func__); }
MDQueryBatchingParams MDQueryGetBatchingParameters(MDQueryRef query) { Stop(__func__); }
CFIndex MDQueryGetCountOfResultsWithAttributeValue(MDQueryRef query, CFStringRef name, CFTypeRef value) { Stop(__func__); }
CFIndex MDQueryGetIndexOfResult(MDQueryRef query, const void *result) { Stop(__func__); }
const void *MDQueryGetResultAtIndex(MDQueryRef query, CFIndex idx) { Stop(__func__); }
CFIndex MDQueryGetResultCount(MDQueryRef query) { Stop(__func__); }
CFTypeID MDQueryGetTypeID(void) { Stop(__func__); }
Boolean MDQueryIsGatheringComplete(MDQueryRef query) { Stop(__func__); }
void MDQuerySetBatchingParameters(MDQueryRef query, MDQueryBatchingParams params) { Stop(__func__); }
void MDQuerySetCreateResultFunction(MDQueryRef query, MDQueryCreateResultFunction func, void *context, const CFArrayCallBacks *cb) { Stop(__func__); }
void MDQuerySetCreateValueFunction(MDQueryRef query, MDQueryCreateValueFunction func, void *context, const CFArrayCallBacks *cb) { Stop(__func__); }
void MDQuerySetDispatchQueue(MDQueryRef query, dispatch_queue_t queue) { Stop(__func__); }
void MDQuerySetMaxCount(MDQueryRef query, CFIndex size) { Stop(__func__); }
void MDQuerySetSearchScope(MDQueryRef query, CFArrayRef scopeDirectories, OptionBits scopeOptions) { Stop(__func__); }
void MDQuerySetSortComparator(MDQueryRef query, MDQuerySortComparatorFunction comparator, void *context) { Stop(__func__); }
void MDQuerySetSortComparatorBlock(MDQueryRef query, CFComparisonResult (^comparator)(const CFTypeRef *, const CFTypeRef *)) { Stop(__func__); }
Boolean MDQuerySetSortOptionFlagsForAttribute(MDQueryRef query, CFStringRef fieldName, uint32_t flags) { Stop(__func__); }
Boolean MDQuerySetSortOrder(MDQueryRef query, CFArrayRef sortingAttrs) { Stop(__func__); }
void MDQueryStop(MDQueryRef query) { Stop(__func__); }
CFArrayRef MDSchemaCopyAllAttributes(void) { Stop(__func__); }
CFDictionaryRef MDSchemaCopyAttributesForContentType(CFStringRef contentTypeUTI) { Stop(__func__); }
CFStringRef MDSchemaCopyDisplayDescriptionForAttribute(CFStringRef name) { Stop(__func__); }
CFStringRef MDSchemaCopyDisplayNameForAttribute(CFStringRef name) { Stop(__func__); }
CFDictionaryRef MDSchemaCopyMetaAttributesForAttribute(CFStringRef name) { Stop(__func__); }
CFDictionaryRef __MDItemCopyAttributesEllipsis1(MDItemRef item, ...) { Stop(__func__); }
