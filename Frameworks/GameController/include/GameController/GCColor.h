#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCColor : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithRed:(float)red green:(float)green blue:(float)blue;
@property (readonly) float red;
@property (readonly) float green;
@property (readonly) float blue;
@end

#ifdef __cplusplus
}
#endif
