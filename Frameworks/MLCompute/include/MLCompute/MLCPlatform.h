#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(12.0, 14.3), ios(15.0, 17.4), tvos(15.0, 17.4))
@interface MLCPlatform : NSObject
+ (void)setRNGSeedTo:(nonnull NSNumber *)seed;
+ (NSNumber * _Nullable)getRNGseed;
@end

#ifdef __cplusplus
}
#endif
