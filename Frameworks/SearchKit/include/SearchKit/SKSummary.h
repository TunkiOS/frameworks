#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFString.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __SKSummary;
typedef struct __SKSummary *SKSummaryRef;
extern CFTypeID SKSummaryGetTypeID(void) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern SKSummaryRef SKSummaryCreateWithString(CFStringRef inString) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKSummaryGetSentenceCount(SKSummaryRef summary) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKSummaryGetParagraphCount(SKSummaryRef summary) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern CFStringRef SKSummaryCopySentenceAtIndex(SKSummaryRef summary, CFIndex i) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern CFStringRef SKSummaryCopyParagraphAtIndex(SKSummaryRef summary, CFIndex i) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern CFStringRef SKSummaryCopySentenceSummaryString(SKSummaryRef summary, CFIndex numSentences) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern CFStringRef SKSummaryCopyParagraphSummaryString(SKSummaryRef summary, CFIndex numParagraphs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKSummaryGetSentenceSummaryInfo(SKSummaryRef summary, CFIndex numSentencesInSummary, CFIndex *outRankOrderOfSentences, CFIndex *outSentenceIndexOfSentences, CFIndex *outParagraphIndexOfSentences) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);
extern CFIndex SKSummaryGetParagraphSummaryInfo(SKSummaryRef summary, CFIndex numParagraphsInSummary, CFIndex *outRankOrderOfParagraphs, CFIndex *outParagraphIndexOfParagraphs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
