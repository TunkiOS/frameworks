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

/// What became of a question for permission.
enum API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos) AVContentAuthorizationStatus : NSInteger {
    /// Nobody asked.
    AVContentAuthorizationUnknown = 0,
    /// It was answered.
    AVContentAuthorizationCompleted = 1,
    /// It was stopped.
    AVContentAuthorizationCancelled = 2,
    /// Nobody answered in time.
    AVContentAuthorizationTimedOut = 3,
    /// Another question is being asked.
    AVContentAuthorizationBusy = 4,
    /// There is nobody to ask.
    AVContentAuthorizationNotAvailable = 5,
    /// It can't be allowed.
    AVContentAuthorizationNotPossible = 6
};

/// Whether one may play it.
@interface AVPlayerItem(AVPlayerItemProtectedContent)
/// Whether somebody has to allow it. Never here.
@property (readonly, getter=isAuthorizationRequiredForPlayback, nonatomic) BOOL authorizationRequiredForPlayback API_AVAILABLE(macCatalyst(13.0), macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Whether the program may play it. Always here.
@property (readonly, getter=isApplicationAuthorizedForPlayback, nonatomic) BOOL applicationAuthorizedForPlayback API_AVAILABLE(macCatalyst(13.0), macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Whether it may be played. Always here.
@property (readonly, getter=isContentAuthorizedForPlayback, nonatomic) BOOL contentAuthorizedForPlayback API_AVAILABLE(macCatalyst(13.0), macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Asks for permission. Nothing needs one here.
- (void)requestContentAuthorizationAsynchronouslyWithTimeoutInterval:(NSTimeInterval)timeoutInterval completionHandler:(nonnull void (^)(void))handler API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Stops asking.
- (void)cancelContentAuthorizationRequest API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// What became of the last question.
@property (readonly, nonatomic) AVContentAuthorizationStatus contentAuthorizationRequestStatus API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
