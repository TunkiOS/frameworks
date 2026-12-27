#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTLDrawable;
/// A block to call: drawable presented.
typedef void (NS_SWIFT_SENDABLE ^MTLDrawablePresentedHandler)(id<MTLDrawable> _Nonnull);

#ifdef __cplusplus
extern "C" {
#endif

/// Something that can be shown.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLDrawable <NSObject>
/// Shows it as soon as possible.
- (void)present;
/// Shows it at a time.
- (void)presentAtTime:(CFTimeInterval)presentationTime;
/// Shows it after the one before was there for some seconds.
- (void)presentAfterMinimumDuration:(CFTimeInterval)duration API_AVAILABLE(macos(10.15.4), ios(10.3), macCatalyst(13.4));
/// Has a block called when it was shown.
- (void)addPresentedHandler:(nonnull MTLDrawablePresentedHandler)block API_AVAILABLE(macos(10.15.4), ios(10.3), macCatalyst(13.4));
/// When it was shown, or 0.
@property (readonly, nonatomic) CFTimeInterval presentedTime API_AVAILABLE(ios(10.3), macCatalyst(13.4), macos(10.15.4));
/// The drawable ID.
@property (readonly, nonatomic) NSUInteger drawableID API_AVAILABLE(ios(10.3), macCatalyst(13.4), macos(10.15.4));
@end

#ifdef __cplusplus
}
#endif
