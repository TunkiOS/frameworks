#pragma once
#include <os/availability.h>
#include <HIToolbox/HIToolbox.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueURLReference;
typedef struct OpaqueURLReference *URLReference;
typedef UInt32 URLOpenFlags;

enum {
    kURLReplaceExistingFlag = 1 << 0,
    kURLBinHexFileFlag = 1 << 1,
    kURLExpandFileFlag = 1 << 2,
    kURLDisplayProgressFlag = 1 << 3,
    kURLDisplayAuthFlag = 1 << 4,
    kURLUploadFlag = 1 << 5,
    kURLIsDirectoryHintFlag = 1 << 6,
    kURLDoNotTryAnonymousFlag = 1 << 7,
    kURLDirectoryListingFlag = 1 << 8,
    kURLExpandAndVerifyFlag = 1 << 9,
    kURLNoAutoRedirectFlag = 1 << 10,
    kURLDebinhexOnlyFlag = 1 << 11,
    kURLDoNotDeleteOnErrorFlag = 1 << 12,
    kURLResumeDownloadFlag = 1 << 13,
    kURLReservedFlag = (unsigned int)(1 << 31)
};
typedef UInt32 URLState;

enum {
    kURLNullState = 0,
    kURLInitiatingState = 1,
    kURLLookingUpHostState = 2,
    kURLConnectingState = 3,
    kURLResourceFoundState = 4,
    kURLDownloadingState = 5,
    kURLDataAvailableState = 16 + kURLDownloadingState,
    kURLTransactionCompleteState = 6,
    kURLErrorOccurredState = 7,
    kURLAbortingState = 8,
    kURLCompletedState = 9,
    kURLUploadingState = 10
};
typedef UInt32 URLEvent;

enum {
    kURLInitiatedEvent = kURLInitiatingState,
    kURLResourceFoundEvent = kURLResourceFoundState,
    kURLDownloadingEvent = kURLDownloadingState,
    kURLAbortInitiatedEvent = kURLAbortingState,
    kURLCompletedEvent = kURLCompletedState,
    kURLErrorOccurredEvent = kURLErrorOccurredState,
    kURLDataAvailableEvent = kURLDataAvailableState,
    kURLTransactionCompleteEvent = kURLTransactionCompleteState,
    kURLUploadingEvent = kURLUploadingState,
    kURLSystemEvent = 29,
    kURLPercentEvent = 30,
    kURLPeriodicEvent = 31,
    kURLPropertyChangedEvent = 32
};
typedef unsigned long URLEventMask;

enum {
    kURLInitiatedEventMask = 1 << (kURLInitiatedEvent - 1),
    kURLResourceFoundEventMask = 1 << (kURLResourceFoundEvent - 1),
    kURLDownloadingMask = 1 << (kURLDownloadingEvent - 1),
    kURLUploadingMask = 1 << (kURLUploadingEvent - 1),
    kURLAbortInitiatedMask = 1 << (kURLAbortInitiatedEvent - 1),
    kURLCompletedEventMask = 1 << (kURLCompletedEvent - 1),
    kURLErrorOccurredEventMask = 1 << (kURLErrorOccurredEvent - 1),
    kURLDataAvailableEventMask = 1 << (kURLDataAvailableEvent - 1),
    kURLTransactionCompleteEventMask = 1 << (kURLTransactionCompleteEvent - 1),
    kURLSystemEventMask = 1 << (kURLSystemEvent - 1),
    kURLPercentEventMask = 1 << (kURLPercentEvent - 1),
    kURLPeriodicEventMask = 1 << (kURLPeriodicEvent - 1),
    kURLPropertyChangedEventMask = 1 << (kURLPropertyChangedEvent - 1),
    kURLAllBufferEventsMask = kURLDataAvailableEventMask + kURLTransactionCompleteEventMask,
    kURLAllNonBufferEventsMask = kURLInitiatedEventMask + kURLDownloadingMask + kURLUploadingMask + kURLAbortInitiatedMask + kURLCompletedEventMask + kURLErrorOccurredEventMask + kURLPercentEventMask + kURLPeriodicEventMask + kURLPropertyChangedEventMask,
    kURLAllEventsMask = (int)4294967295U
};

#pragma pack(push, 2)
struct URLCallbackInfo {
    UInt32 version;
    URLReference urlRef;
    const char *property;
    UInt32 currentSize;
    EventRecord *systemEvent;
};
#pragma pack(pop)
typedef struct URLCallbackInfo URLCallbackInfo;

enum {
    kUserNameAndPasswordFlag = 1
};

#define kURLURL "URLString"
#define kURLResourceSize "URLResourceSize"
#define kURLLastModifiedTime "URLLastModifiedTime"
#define kURLMIMEType "URLMIMEType"
#define kURLFileType "URLFileType"
#define kURLFileCreator "URLFileCreator"
#define kURLCharacterSet "URLCharacterSet"
#define kURLResourceName "URLResourceName"
#define kURLHost "URLHost"
#define kURLAuthType "URLAuthType"
#define kURLUserName "URLUserName"
#define kURLPassword "URLPassword"
#define kURLStatusString "URLStatusString"
#define kURLIsSecure "URLIsSecure"
#define kURLCertificate "URLCertificate"
#define kURLTotalItems "URLTotalItems"
#define kURLConnectTimeout "URLConnectTimeout"
#define kURLHTTPRequestMethod "URLHTTPRequestMethod"
#define kURLHTTPRequestHeader "URLHTTPRequestHeader"
#define kURLHTTPRequestBody "URLHTTPRequestBody"
#define kURLHTTPRespHeader "URLHTTPRespHeader"
#define kURLHTTPUserAgent "URLHTTPUserAgent"
#define kURLHTTPRedirectedURL "URLHTTPRedirectedURL"
#define kURLSSLCipherSuite "URLSSLCipherSuite"

typedef OSStatus (*URLNotifyProcPtr)(void *, URLEvent, URLCallbackInfo *);
typedef OSStatus (*URLSystemEventProcPtr)(void *, EventRecord *);
typedef URLNotifyProcPtr URLNotifyUPP;
typedef URLSystemEventProcPtr URLSystemEventUPP;
extern URLNotifyUPP NewURLNotifyUPP(URLNotifyProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern URLSystemEventUPP NewURLSystemEventUPP(URLSystemEventProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern void DisposeURLNotifyUPP(URLNotifyUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern void DisposeURLSystemEventUPP(URLSystemEventUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern OSStatus InvokeURLNotifyUPP(void *userContext, URLEvent event, URLCallbackInfo *callbackInfo, URLNotifyUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern OSStatus InvokeURLSystemEventUPP(void *userContext, EventRecord *event, URLSystemEventUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));

#ifdef __cplusplus
}
#endif
