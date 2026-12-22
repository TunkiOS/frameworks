#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIOExports.h>
#import <ModelIO/MDLAsset.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Things that belong nowhere else.
API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) __attribute__((visibility("default")))
@interface MDLUtility : NSObject
/// Makes a USDZ file of another file.
+ (void)convertToUSDZ:(nonnull NSURL *)inputURL writeToURL:(nonnull NSURL *)outputURL;
@end

#ifdef __cplusplus
}
#endif
