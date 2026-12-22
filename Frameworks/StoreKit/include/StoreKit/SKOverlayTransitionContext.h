#pragma once
#include <os/availability.h>
#import <StoreKit/StoreKitDefines.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) __attribute__((swift_name("SKOverlay.TransitionContext"))) API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface SKOverlayTransitionContext : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)addAnimationBlock:(nonnull void (^)(void))block __attribute__((swift_name("addAnimation(_:)"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, visionos, tvos);
@property (readonly, nonatomic) CGRect startFrame API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@property (readonly, nonatomic) CGRect endFrame API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
