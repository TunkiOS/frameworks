#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MediaAccessibility/MADefinitions.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSNotificationName MAMusicHapticsManagerActiveStatusDidChangeNotification API_AVAILABLE(ios(18.0), tvos(18.0), watchos(11.0), macos(15.0), visionos(2.0)) __attribute__((swift_name("MAMusicHapticsManager.activeStatusDidChangeNotification")));

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), tvos(18.0), watchos(11.0), macos(15.0), visionos(2.0))
@interface MAMusicHapticsManager : NSObject
@property (readonly, nonatomic, class) MAMusicHapticsManager * _Nonnull sharedManager;
@property (readonly, nonatomic) BOOL isActive;
- (void)checkHapticTrackAvailabilityForMediaMatchingCode:(nonnull NSString *)internationalStandardRecordingCode completionHandler:(void (^ _Nullable)(BOOL))completionHandler __attribute__((swift_async_name("isHapticTrackAvailable(forMediaMatching:)")));
- (nullable id<NSCopying>)addStatusObserver:(nonnull void (^)(NSString * _Nonnull __strong, BOOL))statusHandler;
- (void)removeStatusObserver:(nonnull id<NSCopying>)registrationToken;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
