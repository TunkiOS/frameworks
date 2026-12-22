#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFDictionary.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __SKIndex;
typedef struct __SKIndex *SKIndexRef;
extern CFTypeID SKIndexGetTypeID(void) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
struct __SKIndexDocumentIterator;
typedef struct __SKIndexDocumentIterator *SKIndexDocumentIteratorRef;
extern CFTypeID SKIndexDocumentIteratorGetTypeID(void) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);

enum SKIndexType {
    kSKIndexUnknown = 0,
    kSKIndexInverted = 1,
    kSKIndexVector = 2,
    kSKIndexInvertedVector = 3
};
typedef enum SKIndexType SKIndexType;

enum SKDocumentIndexState {
    kSKDocumentStateNotIndexed = 0,
    kSKDocumentStateIndexed = 1,
    kSKDocumentStateAddPending = 2,
    kSKDocumentStateDeletePending = 3
};
typedef enum SKDocumentIndexState SKDocumentIndexState;
extern SKIndexRef SKIndexCreateWithURL(CFURLRef inURL, CFStringRef inIndexName, SKIndexType inIndexType, CFDictionaryRef inAnalysisProperties) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKIndexRef SKIndexOpenWithURL(CFURLRef inURL, CFStringRef inIndexName, Boolean inWriteAccess) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKIndexRef SKIndexCreateWithMutableData(CFMutableDataRef inData, CFStringRef inIndexName, SKIndexType inIndexType, CFDictionaryRef inAnalysisProperties) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKIndexRef SKIndexOpenWithData(CFDataRef inData, CFStringRef inIndexName) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKIndexRef SKIndexOpenWithMutableData(CFMutableDataRef inData, CFStringRef inIndexName) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern Boolean SKIndexFlush(SKIndexRef inIndex) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern void SKIndexSetMaximumBytesBeforeFlush(SKIndexRef inIndex, CFIndex inBytesForUpdate) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKIndexGetMaximumBytesBeforeFlush(SKIndexRef inIndex) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern Boolean SKIndexCompact(SKIndexRef inIndex) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKIndexType SKIndexGetIndexType(SKIndexRef inIndex) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFDictionaryRef SKIndexGetAnalysisProperties(SKIndexRef inIndex) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKIndexGetDocumentCount(SKIndexRef inIndex) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern void SKIndexClose(SKIndexRef inIndex) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
typedef CFIndex SKDocumentID;
extern Boolean SKIndexAddDocumentWithText(SKIndexRef inIndex, SKDocumentRef inDocument, CFStringRef inDocumentText, Boolean inCanReplace) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern Boolean SKIndexAddDocument(SKIndexRef inIndex, SKDocumentRef inDocument, CFStringRef inMIMETypeHint, Boolean inCanReplace) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern Boolean SKIndexRemoveDocument(SKIndexRef inIndex, SKDocumentRef inDocument) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFDictionaryRef SKIndexCopyDocumentProperties(SKIndexRef inIndex, SKDocumentRef inDocument) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern void SKIndexSetDocumentProperties(SKIndexRef inIndex, SKDocumentRef inDocument, CFDictionaryRef inProperties) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKDocumentIndexState SKIndexGetDocumentState(SKIndexRef inIndex, SKDocumentRef inDocument) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKDocumentID SKIndexGetDocumentID(SKIndexRef inIndex, SKDocumentRef inDocument) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKDocumentRef SKIndexCopyDocumentForDocumentID(SKIndexRef inIndex, SKDocumentID inDocumentID) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern Boolean SKIndexRenameDocument(SKIndexRef inIndex, SKDocumentRef inDocument, CFStringRef inNewName) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern Boolean SKIndexMoveDocument(SKIndexRef inIndex, SKDocumentRef inDocument, SKDocumentRef inNewParent) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKIndexDocumentIteratorRef SKIndexDocumentIteratorCreate(SKIndexRef inIndex, SKDocumentRef inParentDocument) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKDocumentRef SKIndexDocumentIteratorCopyNext(SKIndexDocumentIteratorRef inIterator) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern SKDocumentID SKIndexGetMaximumDocumentID(SKIndexRef inIndex) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKIndexGetDocumentTermCount(SKIndexRef inIndex, SKDocumentID inDocumentID) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFArrayRef SKIndexCopyTermIDArrayForDocumentID(SKIndexRef inIndex, SKDocumentID inDocumentID) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKIndexGetDocumentTermFrequency(SKIndexRef inIndex, SKDocumentID inDocumentID, CFIndex inTermID) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKIndexGetMaximumTermID(SKIndexRef inIndex) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKIndexGetTermDocumentCount(SKIndexRef inIndex, CFIndex inTermID) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFArrayRef SKIndexCopyDocumentIDArrayForTermID(SKIndexRef inIndex, CFIndex inTermID) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFStringRef SKIndexCopyTermStringForTermID(SKIndexRef inIndex, CFIndex inTermID) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKIndexGetTermIDForTermString(SKIndexRef inIndex, CFStringRef inTermString) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);
extern void SKLoadDefaultExtractorPlugIns(void) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
