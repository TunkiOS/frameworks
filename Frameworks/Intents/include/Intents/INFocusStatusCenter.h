#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INFocusStatus.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INFocusStatusAuthorizationStatus : NSInteger;
typedef enum INFocusStatusAuthorizationStatus INFocusStatusAuthorizationStatus;

/// Whether an app may know if the user wants to be left alone.
enum API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos) INFocusStatusAuthorizationStatus : NSInteger {
    /// The user hasn't been asked.
    INFocusStatusAuthorizationStatusNotDetermined = 0,
    /// The user can't allow it.
    INFocusStatusAuthorizationStatusRestricted,
    /// No.
    INFocusStatusAuthorizationStatusDenied,
    /// The user allows it.
    INFocusStatusAuthorizationStatusAuthorized
};

/// Tells whether the user wants to be left alone.
API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INFocusStatusCenter : NSObject
/// The one there is.
@property (readonly, nonatomic, strong, class) INFocusStatusCenter * _Nonnull defaultCenter;
/// The focus status.
@property (readonly, nonatomic) INFocusStatus * _Nonnull focusStatus;
/// The authorization status.
@property (readonly, nonatomic) INFocusStatusAuthorizationStatus authorizationStatus;
/// Asks the user to allow it.
- (void)requestAuthorizationWithCompletionHandler:(void (^ _Nullable)(INFocusStatusAuthorizationStatus))completionHandler;
@end

#ifdef __cplusplus
}
#endif
