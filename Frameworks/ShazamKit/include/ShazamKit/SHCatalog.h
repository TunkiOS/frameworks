#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ShazamKit/SHDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface SHCatalog : NSObject
@property (readonly, assign, atomic) NSTimeInterval minimumQuerySignatureDuration;
@property (readonly, assign, atomic) NSTimeInterval maximumQuerySignatureDuration;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
