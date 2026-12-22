#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

@class SKOverlay;
@class SKOverlayTransitionContext;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol SKOverlayDelegate <NSObject>
@optional
- (void)storeOverlay:(nonnull SKOverlay *)overlay didFailToLoadWithError:(nonnull NSError *)error __attribute__((swift_name("storeOverlayDidFailToLoad(_:error:)")));
- (void)storeOverlay:(nonnull SKOverlay *)overlay willStartPresentation:(nonnull SKOverlayTransitionContext *)transitionContext __attribute__((swift_name("storeOverlayWillStartPresentation(_:transitionContext:)")));
- (void)storeOverlay:(nonnull SKOverlay *)overlay didFinishPresentation:(nonnull SKOverlayTransitionContext *)transitionContext __attribute__((swift_name("storeOverlayDidFinishPresentation(_:transitionContext:)")));
- (void)storeOverlay:(nonnull SKOverlay *)overlay willStartDismissal:(nonnull SKOverlayTransitionContext *)transitionContext __attribute__((swift_name("storeOverlayWillStartDismissal(_:transitionContext:)")));
- (void)storeOverlay:(nonnull SKOverlay *)overlay didFinishDismissal:(nonnull SKOverlayTransitionContext *)transitionContext __attribute__((swift_name("storeOverlayDidFinishDismissal(_:transitionContext:)")));
@end

@class SKOverlayConfiguration;

__attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) API_AVAILABLE(ios(14.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface SKOverlay : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithConfiguration:(nonnull SKOverlayConfiguration *)configuration __attribute__((objc_designated_initializer));
@property (nonatomic, weak, nullable) id<SKOverlayDelegate> delegate;
@property (readonly, copy) SKOverlayConfiguration * _Nonnull configuration;
@end

#ifdef __cplusplus
}
#endif
