#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, visionos, watchos)
@interface PHAssetResourceUploadJobOptions : NSObject <NSCopying>
@property (assign, nonatomic) BOOL preventsExpensiveNetworkAccess;
@end

#ifdef __cplusplus
}
#endif
