#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIOExports.h>
#import <ModelIO/MDLAsset.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) __attribute__((visibility("default")))
@interface MDLUtility : NSObject
+ (void)convertToUSDZ:(nonnull NSURL *)inputURL writeToURL:(nonnull NSURL *)outputURL;
@end

#ifdef __cplusplus
}
#endif
