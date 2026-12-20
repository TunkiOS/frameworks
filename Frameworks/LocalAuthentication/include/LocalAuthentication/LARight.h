#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class LAAuthenticationRequirement;

/// Where a right is in its authorization cycle.
typedef NS_ENUM(NSInteger, LARightState) {
    /// The state has not been determined.
    LARightStateUnknown = 0,
    /// An authorization request is in progress.
    LARightStateAuthorizing = 1,
    /// The user authorized the right.
    LARightStateAuthorized = 2,
    /// The last attempt did not authorize the right.
    LARightStateNotAuthorized = 3,
} NS_SWIFT_NAME(LARight.State) API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos);

/// A permission the user grants by authenticating.
API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos)
@interface LARight: NSObject

/// Where the right is in its authorization cycle.
@property (nonatomic, readonly) LARightState state;
/// A value for the app's own bookkeeping.
@property (nonatomic) NSInteger tag;

/// Creates a right with the default requirement.
- (instancetype)init;
/// Creates a right with the given requirement.
- (instancetype)initWithRequirement:(LAAuthenticationRequirement *)requirement;

/// Asks the user to authenticate to authorize the right.
- (void)authorizeWithLocalizedReason:(NSString *)localizedReason completion:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))handler NS_SWIFT_NAME(authorize(localizedReason:completion:));
/// Reports without prompting whether authorization could succeed.
- (void)checkCanAuthorizeWithCompletion:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))handler;
/// Revokes a prior authorization.
- (void)deauthorizeWithCompletion:(void (^)(void))handler;

@end

NS_ASSUME_NONNULL_END
