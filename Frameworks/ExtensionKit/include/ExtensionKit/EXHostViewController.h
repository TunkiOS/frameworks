#pragma once
#include <os/availability.h>
#import <ExtensionFoundation/ExtensionFoundation.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

@protocol EXHostViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos) __attribute__((visibility("default")))
@interface EXHostViewController : NSViewController
@property (nonatomic, weak, nullable) id<EXHostViewControllerDelegate> delegate;
@property (nonatomic, strong) NSView * _Nonnull placeholderView;
- (nullable NSXPCConnection *)makeXPCConnectionWithError:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(ios(26.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@protocol EXHostViewControllerDelegate <NSObject>
@optional
- (void)hostViewControllerDidActivate:(nonnull EXHostViewController *)viewController __attribute__((swift_attr("@MainActor")));
- (void)hostViewControllerWillDeactivate:(nonnull EXHostViewController *)viewController error:(nullable NSError *)error __attribute__((swift_attr("@MainActor")));
@end

#ifdef __cplusplus
}
#endif
