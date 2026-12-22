#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ShazamKit/SHDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0)) __attribute__((swift_private))
@interface SHRange : NSObject <NSSecureCoding, NSCopying>
@property (readonly, assign, atomic) double lowerBound;
@property (readonly, assign, atomic) double upperBound;
+ (nonnull instancetype)rangeWithLowerBound:(double)lowerBound upperBound:(double)upperBound;
- (nonnull instancetype)initWithLowerBound:(double)lowerBound upperBound:(double)upperBound __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
