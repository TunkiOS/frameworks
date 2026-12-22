// Placeholder bodies for what SearchKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SearchKit/SearchKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SearchKit: %s is not implemented\n", name);
    abort();
}

CFURLRef SKDocumentCopyURL(SKDocumentRef inDocument) { Stop(__func__); }
SKDocumentRef SKDocumentCreate(CFStringRef inScheme, SKDocumentRef inParent, CFStringRef inName) { Stop(__func__); }
SKDocumentRef SKDocumentCreateWithURL(CFURLRef inURL) { Stop(__func__); }
CFStringRef SKDocumentGetName(SKDocumentRef inDocument) { Stop(__func__); }
SKDocumentRef SKDocumentGetParent(SKDocumentRef inDocument) { Stop(__func__); }
CFStringRef SKDocumentGetSchemeName(SKDocumentRef inDocument) { Stop(__func__); }
CFTypeID SKDocumentGetTypeID(void) { Stop(__func__); }
Boolean SKIndexAddDocument(SKIndexRef inIndex, SKDocumentRef inDocument, CFStringRef inMIMETypeHint, Boolean inCanReplace) { Stop(__func__); }
Boolean SKIndexAddDocumentWithText(SKIndexRef inIndex, SKDocumentRef inDocument, CFStringRef inDocumentText, Boolean inCanReplace) { Stop(__func__); }
void SKIndexClose(SKIndexRef inIndex) { Stop(__func__); }
Boolean SKIndexCompact(SKIndexRef inIndex) { Stop(__func__); }
SKDocumentRef SKIndexCopyDocumentForDocumentID(SKIndexRef inIndex, SKDocumentID inDocumentID) { Stop(__func__); }
CFArrayRef SKIndexCopyDocumentIDArrayForTermID(SKIndexRef inIndex, CFIndex inTermID) { Stop(__func__); }
CFDictionaryRef SKIndexCopyDocumentProperties(SKIndexRef inIndex, SKDocumentRef inDocument) { Stop(__func__); }
void SKIndexCopyDocumentRefsForDocumentIDs(SKIndexRef inIndex, CFIndex inCount, SKDocumentID *inDocumentIDsArray, SKDocumentRef *outDocumentRefsArray) { Stop(__func__); }
void SKIndexCopyDocumentURLsForDocumentIDs(SKIndexRef inIndex, CFIndex inCount, SKDocumentID *inDocumentIDsArray, CFURLRef *outDocumentURLsArray) { Stop(__func__); }
void SKIndexCopyInfoForDocumentIDs(SKIndexRef inIndex, CFIndex inCount, SKDocumentID *inDocumentIDsArray, CFStringRef *outNamesArray, SKDocumentID *outParentIDsArray) { Stop(__func__); }
CFArrayRef SKIndexCopyTermIDArrayForDocumentID(SKIndexRef inIndex, SKDocumentID inDocumentID) { Stop(__func__); }
CFStringRef SKIndexCopyTermStringForTermID(SKIndexRef inIndex, CFIndex inTermID) { Stop(__func__); }
SKIndexRef SKIndexCreateWithMutableData(CFMutableDataRef inData, CFStringRef inIndexName, SKIndexType inIndexType, CFDictionaryRef inAnalysisProperties) { Stop(__func__); }
SKIndexRef SKIndexCreateWithURL(CFURLRef inURL, CFStringRef inIndexName, SKIndexType inIndexType, CFDictionaryRef inAnalysisProperties) { Stop(__func__); }
SKDocumentRef SKIndexDocumentIteratorCopyNext(SKIndexDocumentIteratorRef inIterator) { Stop(__func__); }
SKIndexDocumentIteratorRef SKIndexDocumentIteratorCreate(SKIndexRef inIndex, SKDocumentRef inParentDocument) { Stop(__func__); }
CFTypeID SKIndexDocumentIteratorGetTypeID(void) { Stop(__func__); }
Boolean SKIndexFlush(SKIndexRef inIndex) { Stop(__func__); }
CFDictionaryRef SKIndexGetAnalysisProperties(SKIndexRef inIndex) { Stop(__func__); }
CFIndex SKIndexGetDocumentCount(SKIndexRef inIndex) { Stop(__func__); }
SKDocumentID SKIndexGetDocumentID(SKIndexRef inIndex, SKDocumentRef inDocument) { Stop(__func__); }
SKDocumentIndexState SKIndexGetDocumentState(SKIndexRef inIndex, SKDocumentRef inDocument) { Stop(__func__); }
CFIndex SKIndexGetDocumentTermCount(SKIndexRef inIndex, SKDocumentID inDocumentID) { Stop(__func__); }
CFIndex SKIndexGetDocumentTermFrequency(SKIndexRef inIndex, SKDocumentID inDocumentID, CFIndex inTermID) { Stop(__func__); }
SKIndexType SKIndexGetIndexType(SKIndexRef inIndex) { Stop(__func__); }
CFIndex SKIndexGetMaximumBytesBeforeFlush(SKIndexRef inIndex) { Stop(__func__); }
SKDocumentID SKIndexGetMaximumDocumentID(SKIndexRef inIndex) { Stop(__func__); }
CFIndex SKIndexGetMaximumTermID(SKIndexRef inIndex) { Stop(__func__); }
CFIndex SKIndexGetTermDocumentCount(SKIndexRef inIndex, CFIndex inTermID) { Stop(__func__); }
CFIndex SKIndexGetTermIDForTermString(SKIndexRef inIndex, CFStringRef inTermString) { Stop(__func__); }
CFTypeID SKIndexGetTypeID(void) { Stop(__func__); }
Boolean SKIndexMoveDocument(SKIndexRef inIndex, SKDocumentRef inDocument, SKDocumentRef inNewParent) { Stop(__func__); }
SKIndexRef SKIndexOpenWithData(CFDataRef inData, CFStringRef inIndexName) { Stop(__func__); }
SKIndexRef SKIndexOpenWithMutableData(CFMutableDataRef inData, CFStringRef inIndexName) { Stop(__func__); }
SKIndexRef SKIndexOpenWithURL(CFURLRef inURL, CFStringRef inIndexName, Boolean inWriteAccess) { Stop(__func__); }
Boolean SKIndexRemoveDocument(SKIndexRef inIndex, SKDocumentRef inDocument) { Stop(__func__); }
Boolean SKIndexRenameDocument(SKIndexRef inIndex, SKDocumentRef inDocument, CFStringRef inNewName) { Stop(__func__); }
void SKIndexSetDocumentProperties(SKIndexRef inIndex, SKDocumentRef inDocument, CFDictionaryRef inProperties) { Stop(__func__); }
void SKIndexSetMaximumBytesBeforeFlush(SKIndexRef inIndex, CFIndex inBytesForUpdate) { Stop(__func__); }
void SKLoadDefaultExtractorPlugIns(void) { Stop(__func__); }
void SKSearchCancel(SKSearchRef inSearch) { Stop(__func__); }
SKSearchRef SKSearchCreate(SKIndexRef inIndex, CFStringRef inQuery, SKSearchOptions inSearchOptions) { Stop(__func__); }
Boolean SKSearchFindMatches(SKSearchRef inSearch, CFIndex inMaximumCount, SKDocumentID *outDocumentIDsArray, float *outScoresArray, CFTimeInterval maximumTime, CFIndex *outFoundCount) { Stop(__func__); }
CFTypeID SKSearchGetTypeID(void) { Stop(__func__); }
CFArrayRef SKSearchGroupCopyIndexes(SKSearchGroupRef inSearchGroup) { Stop(__func__); }
SKSearchGroupRef SKSearchGroupCreate(CFArrayRef inArrayOfInIndexes) { Stop(__func__); }
CFTypeID SKSearchGroupGetTypeID(void) { Stop(__func__); }
CFArrayRef SKSearchResultsCopyMatchingTerms(SKSearchResultsRef inSearchResults, CFIndex inItem) { Stop(__func__); }
SKSearchResultsRef SKSearchResultsCreateWithDocuments(SKSearchGroupRef inSearchGroup, CFArrayRef inExampleDocuments, CFIndex inMaxFoundDocuments, void *inContext, SKSearchResultsFilterCallBack inFilterCallBack) { Stop(__func__); }
SKSearchResultsRef SKSearchResultsCreateWithQuery(SKSearchGroupRef inSearchGroup, CFStringRef inQuery, SKSearchType inSearchType, CFIndex inMaxFoundDocuments, void *inContext, SKSearchResultsFilterCallBack inFilterCallBack) { Stop(__func__); }
CFIndex SKSearchResultsGetCount(SKSearchResultsRef inSearchResults) { Stop(__func__); }
CFIndex SKSearchResultsGetInfoInRange(SKSearchResultsRef inSearchResults, CFRange inRange, SKDocumentRef *outDocumentsArray, SKIndexRef *outIndexesArray, float *outScoresArray) { Stop(__func__); }
CFTypeID SKSearchResultsGetTypeID(void) { Stop(__func__); }
CFStringRef SKSummaryCopyParagraphAtIndex(SKSummaryRef summary, CFIndex i) { Stop(__func__); }
CFStringRef SKSummaryCopyParagraphSummaryString(SKSummaryRef summary, CFIndex numParagraphs) { Stop(__func__); }
CFStringRef SKSummaryCopySentenceAtIndex(SKSummaryRef summary, CFIndex i) { Stop(__func__); }
CFStringRef SKSummaryCopySentenceSummaryString(SKSummaryRef summary, CFIndex numSentences) { Stop(__func__); }
SKSummaryRef SKSummaryCreateWithString(CFStringRef inString) { Stop(__func__); }
CFIndex SKSummaryGetParagraphCount(SKSummaryRef summary) { Stop(__func__); }
CFIndex SKSummaryGetParagraphSummaryInfo(SKSummaryRef summary, CFIndex numParagraphsInSummary, CFIndex *outRankOrderOfParagraphs, CFIndex *outParagraphIndexOfParagraphs) { Stop(__func__); }
CFIndex SKSummaryGetSentenceCount(SKSummaryRef summary) { Stop(__func__); }
CFIndex SKSummaryGetSentenceSummaryInfo(SKSummaryRef summary, CFIndex numSentencesInSummary, CFIndex *outRankOrderOfSentences, CFIndex *outSentenceIndexOfSentences, CFIndex *outParagraphIndexOfSentences) { Stop(__func__); }
CFTypeID SKSummaryGetTypeID(void) { Stop(__func__); }
