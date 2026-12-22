#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSMutableFileDataBuffer : NSObject
@property (readonly) NSUInteger length API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull void *)mutableBytes API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif
