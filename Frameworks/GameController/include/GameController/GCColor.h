#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A color for a device's light.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCColor : NSObject <NSCopying, NSSecureCoding>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes a color from parts from 0 to 1.
- (nonnull instancetype)initWithRed:(float)red green:(float)green blue:(float)blue;
/// How much red.
@property (readonly) float red;
/// How much green.
@property (readonly) float green;
/// How much blue.
@property (readonly) float blue;
@end

#ifdef __cplusplus
}
#endif
