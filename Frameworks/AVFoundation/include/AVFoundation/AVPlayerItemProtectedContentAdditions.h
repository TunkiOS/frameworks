#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVPlayerItem.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVContentAuthorizationStatus : NSInteger;
typedef enum AVContentAuthorizationStatus AVContentAuthorizationStatus;

enum API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos) AVContentAuthorizationStatus : NSInteger {
    AVContentAuthorizationUnknown = 0,
    AVContentAuthorizationCompleted = 1,
    AVContentAuthorizationCancelled = 2,
    AVContentAuthorizationTimedOut = 3,
    AVContentAuthorizationBusy = 4,
    AVContentAuthorizationNotAvailable = 5,
    AVContentAuthorizationNotPossible = 6
};

@interface AVPlayerItem(AVPlayerItemProtectedContent)
@property (readonly, getter=isAuthorizationRequiredForPlayback, nonatomic) BOOL authorizationRequiredForPlayback API_AVAILABLE(macCatalyst(13.0), macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, getter=isApplicationAuthorizedForPlayback, nonatomic) BOOL applicationAuthorizedForPlayback API_AVAILABLE(macCatalyst(13.0), macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, getter=isContentAuthorizedForPlayback, nonatomic) BOOL contentAuthorizedForPlayback API_AVAILABLE(macCatalyst(13.0), macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (void)requestContentAuthorizationAsynchronouslyWithTimeoutInterval:(NSTimeInterval)timeoutInterval completionHandler:(nonnull void (^)(void))handler API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (void)cancelContentAuthorizationRequest API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, nonatomic) AVContentAuthorizationStatus contentAuthorizationRequestStatus API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
