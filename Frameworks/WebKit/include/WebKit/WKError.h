#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull WKErrorDomain API_AVAILABLE(macos(10.10), ios(8.0));
enum __attribute__((enum_extensibility(open))) WKErrorCode : NSInteger;
typedef enum WKErrorCode WKErrorCode;

enum API_AVAILABLE(macos(10.10), ios(8.0)) WKErrorCode : NSInteger {
    WKErrorUnknown = 1,
    WKErrorWebContentProcessTerminated,
    WKErrorWebViewInvalidated,
    WKErrorJavaScriptExceptionOccurred,
    WKErrorJavaScriptResultTypeIsUnsupported API_AVAILABLE(macos(10.11), ios(9.0)),
    WKErrorContentRuleListStoreCompileFailed API_AVAILABLE(macos(10.13), ios(11.0)),
    WKErrorContentRuleListStoreLookUpFailed API_AVAILABLE(macos(10.13), ios(11.0)),
    WKErrorContentRuleListStoreRemoveFailed API_AVAILABLE(macos(10.13), ios(11.0)),
    WKErrorContentRuleListStoreVersionMismatch API_AVAILABLE(macos(10.13), ios(11.0)),
    WKErrorAttributedStringContentFailedToLoad API_AVAILABLE(macos(10.15), ios(13.0)),
    WKErrorAttributedStringContentLoadTimedOut API_AVAILABLE(macos(10.15), ios(13.0)),
    WKErrorJavaScriptInvalidFrameTarget API_AVAILABLE(macos(11.0), ios(14.0)),
    WKErrorNavigationAppBoundDomain API_AVAILABLE(macos(11.0), ios(14.0)),
    WKErrorJavaScriptAppBoundDomain API_AVAILABLE(macos(11.0), ios(14.0)),
    WKErrorDuplicateCredential API_AVAILABLE(macos(13.0), ios(16.0)),
    WKErrorMalformedCredential API_AVAILABLE(macos(13.0), ios(16.0)),
    WKErrorCredentialNotFound API_AVAILABLE(macos(13.0), ios(16.0))
};

#ifdef __cplusplus
}
#endif
