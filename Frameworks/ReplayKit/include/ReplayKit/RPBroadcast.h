#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>

@protocol RPBroadcastActivityViewControllerDelegate;
@protocol RPBroadcastControllerDelegate;
@class RPBroadcastController;
@protocol RPBroadcastActivityControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 27.0))
@interface RPBroadcastActivityController : NSObject
+ (void)showBroadcastPickerAtPoint:(CGPoint)point fromWindow:(NSWindow * _Nullable)window preferredExtensionIdentifier:(NSString * _Nullable)preferredExtension completionHandler:(nonnull void (^)(RPBroadcastActivityController * _Nullable __strong, NSError * _Nullable))handler API_DEPRECATED("No longer supported.", macos(11.0, 27.0));
@property (nonatomic, weak, nullable) id<RPBroadcastActivityControllerDelegate> delegate;
@end

API_DEPRECATED("No longer supported.", macos(11.0, 27.0))
@protocol RPBroadcastActivityControllerDelegate <NSObject>
- (void)broadcastActivityController:(nonnull RPBroadcastActivityController *)broadcastActivityController didFinishWithBroadcastController:(nullable RPBroadcastController *)broadcastController error:(nullable NSError *)error API_DEPRECATED("No longer supported.", macos(11.0, 27.0));
@end

API_DEPRECATED("No longer supported.", ios(10.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0))
@interface RPBroadcastController : NSObject
@property (readonly, getter=isBroadcasting, nonatomic) BOOL broadcasting;
@property (readonly, getter=isPaused, nonatomic) BOOL paused;
@property (readonly, nonatomic) NSURL * _Nonnull broadcastURL;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,NSObject<NSCoding> *> *serviceInfo;
@property (nonatomic, weak) id<RPBroadcastControllerDelegate> _Nullable delegate;
@property (readonly, nonatomic, nullable) NSString *broadcastExtensionBundleID API_DEPRECATED("No longer supported.", ios(10.0, 11.0), tvos(10.0, 11.0)) API_UNAVAILABLE(macos);
- (void)startBroadcastWithHandler:(nonnull void (^)(NSError * _Nullable))handler;
- (void)pauseBroadcast;
- (void)resumeBroadcast;
- (void)finishBroadcastWithHandler:(nonnull void (^)(NSError * _Nullable))handler;
@end

API_DEPRECATED("No longer supported.", ios(10.0, 27.0), macos(11.0, 27.0), tvos(10.0, 27.0))
@protocol RPBroadcastControllerDelegate <NSObject>
@optional
- (void)broadcastController:(nonnull RPBroadcastController *)broadcastController didFinishWithError:(nullable NSError *)error;
- (void)broadcastController:(nonnull RPBroadcastController *)broadcastController didUpdateServiceInfo:(nonnull NSDictionary<NSString *,NSObject<NSCoding> *> *)serviceInfo;
- (void)broadcastController:(nonnull RPBroadcastController *)broadcastController didUpdateBroadcastURL:(nonnull NSURL *)broadcastURL API_DEPRECATED("No longer supported.", ios(11.0, 27.0), tvos(11.0, 27.0));
@end

#ifdef __cplusplus
}
#endif
