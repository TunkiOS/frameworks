#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFDate.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __SKSearch;
typedef struct __SKSearch *SKSearchRef;
extern CFTypeID SKSearchGetTypeID(void) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
typedef UInt32 SKSearchOptions;

enum {
    kSKSearchOptionDefault = 0,
    kSKSearchOptionNoRelevanceScores = 1L << 0,
    kSKSearchOptionSpaceMeansOR = 1L << 1,
    kSKSearchOptionFindSimilar = 1L << 2
};
extern SKSearchRef SKSearchCreate(SKIndexRef inIndex, CFStringRef inQuery, SKSearchOptions inSearchOptions) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern void SKSearchCancel(SKSearchRef inSearch) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern Boolean SKSearchFindMatches(SKSearchRef inSearch, CFIndex inMaximumCount, SKDocumentID *outDocumentIDsArray, float *outScoresArray, CFTimeInterval maximumTime, CFIndex *outFoundCount) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern void SKIndexCopyInfoForDocumentIDs(SKIndexRef inIndex, CFIndex inCount, SKDocumentID *inDocumentIDsArray, CFStringRef *outNamesArray, SKDocumentID *outParentIDsArray) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern void SKIndexCopyDocumentRefsForDocumentIDs(SKIndexRef inIndex, CFIndex inCount, SKDocumentID *inDocumentIDsArray, SKDocumentRef *outDocumentRefsArray) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern void SKIndexCopyDocumentURLsForDocumentIDs(SKIndexRef inIndex, CFIndex inCount, SKDocumentID *inDocumentIDsArray, CFURLRef *outDocumentURLsArray) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
struct __SKSearchGroup;
typedef struct __SKSearchGroup *SKSearchGroupRef;
extern CFTypeID SKSearchGroupGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);
struct __SKSearchResults;
typedef struct __SKSearchResults *SKSearchResultsRef;
extern CFTypeID SKSearchResultsGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);

enum SKSearchType {
    kSKSearchRanked = 0,
    kSKSearchBooleanRanked = 1,
    kSKSearchRequiredRanked = 2,
    kSKSearchPrefixRanked = 3
};
typedef enum SKSearchType SKSearchType;
typedef Boolean (*SKSearchResultsFilterCallBack)(SKIndexRef, SKDocumentRef, void *);
extern SKSearchGroupRef SKSearchGroupCreate(CFArrayRef inArrayOfInIndexes) API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);
extern CFArrayRef SKSearchGroupCopyIndexes(SKSearchGroupRef inSearchGroup) API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);
extern SKSearchResultsRef SKSearchResultsCreateWithQuery(SKSearchGroupRef inSearchGroup, CFStringRef inQuery, SKSearchType inSearchType, CFIndex inMaxFoundDocuments, void *inContext, SKSearchResultsFilterCallBack inFilterCallBack) API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);
extern SKSearchResultsRef SKSearchResultsCreateWithDocuments(SKSearchGroupRef inSearchGroup, CFArrayRef inExampleDocuments, CFIndex inMaxFoundDocuments, void *inContext, SKSearchResultsFilterCallBack inFilterCallBack) API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKSearchResultsGetCount(SKSearchResultsRef inSearchResults) API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKSearchResultsGetInfoInRange(SKSearchResultsRef inSearchResults, CFRange inRange, SKDocumentRef *outDocumentsArray, SKIndexRef *outIndexesArray, float *outScoresArray) API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);
extern CFArrayRef SKSearchResultsCopyMatchingTerms(SKSearchResultsRef inSearchResults, CFIndex inItem) API_DEPRECATED("No longer supported.", macos(10.3, 10.4)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
