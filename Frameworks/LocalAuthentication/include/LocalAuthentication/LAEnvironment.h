#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LAEnvironmentState.h>

NS_ASSUME_NONNULL_BEGIN

@protocol LAEnvironmentObserver;

/// The authentication mechanisms available to the current user, with change notification.
API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0))
@interface LAEnvironment : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/// Starts delivering state changes to the observer.
- (void)addObserver:(id<LAEnvironmentObserver>)observer NS_SWIFT_NAME(addObserver(_:));
/// Stops delivering state changes to the observer.
- (void)removeObserver:(id<LAEnvironmentObserver>)observer NS_SWIFT_NAME(removeObserver(_:));

/// The environment of the signed-in user.
@property (nonatomic, readonly, class) LAEnvironment *currentUser;
/// The current snapshot of the environment.
@property (nonatomic, readonly) LAEnvironmentState *state;

@end

/// Receives notice that the environment changed.
API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0))
NS_SWIFT_NAME(LAEnvironment.Observer)
@protocol LAEnvironmentObserver<NSObject>
@optional
/// Called after the state changed, with the state it replaced.
- (void)environment:(LAEnvironment *)environment stateDidChangeFromOldState:(LAEnvironmentState *)oldState;
@end

NS_ASSUME_NONNULL_END
