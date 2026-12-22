#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SWHighlightCenterErrorCode : NSInteger;
typedef enum SWHighlightCenterErrorCode SWHighlightCenterErrorCode;

enum API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) SWHighlightCenterErrorCode : NSInteger {
    SWHighlightCenterErrorCodeNoError = 0,
    SWHighlightCenterErrorCodeInternalError,
    SWHighlightCenterErrorCodeInvalidURL,
    SWHighlightCenterErrorCodeAccessDenied
};

#ifdef __cplusplus
}
#endif
