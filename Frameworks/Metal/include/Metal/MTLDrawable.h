#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTLDrawable;
typedef void (^MTLDrawablePresentedHandler)(id<MTLDrawable> _Nonnull);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLDrawable <NSObject>
- (void)present;
- (void)presentAtTime:(CFTimeInterval)presentationTime;
- (void)presentAfterMinimumDuration:(CFTimeInterval)duration API_AVAILABLE(macos(10.15.4), ios(10.3), macCatalyst(13.4));
- (void)addPresentedHandler:(nonnull MTLDrawablePresentedHandler)block API_AVAILABLE(macos(10.15.4), ios(10.3), macCatalyst(13.4));
@property (readonly, nonatomic) CFTimeInterval presentedTime API_AVAILABLE(ios(10.3), macCatalyst(13.4), macos(10.15.4));
@property (readonly, nonatomic) NSUInteger drawableID API_AVAILABLE(ios(10.3), macCatalyst(13.4), macos(10.15.4));
@end

#ifdef __cplusplus
}
#endif
