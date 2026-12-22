#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) extern NSString *const SFErrorDomain API_AVAILABLE(macos(10.12));
enum __attribute__((enum_extensibility(open))) SFErrorCode : NSInteger;
typedef enum SFErrorCode SFErrorCode;

enum API_AVAILABLE(macos(10.12)) SFErrorCode : NSInteger {
    SFErrorNoExtensionFound = 1,
    SFErrorNoAttachmentFound = 2,
    SFErrorLoadingInterrupted = 3
};
#endif

#ifdef __cplusplus
}
#endif
