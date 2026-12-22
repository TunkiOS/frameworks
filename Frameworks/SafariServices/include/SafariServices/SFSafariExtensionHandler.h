#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>
#import <SafariServices/SFSafariExtensionHandling.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariExtensionHandler : NSObject <NSExtensionRequestHandling, SFSafariExtensionHandling>
@end

#ifdef __cplusplus
}
#endif
