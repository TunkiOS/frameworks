#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// One way of authenticating that the user's environment offers.
API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0))
NS_SWIFT_NAME(LAEnvironment.Mechanism)
NS_SWIFT_SENDABLE
@interface LAEnvironmentMechanism : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/// Whether the mechanism can be used right now.
@property (nonatomic, readonly) BOOL isUsable;
/// A user-facing name for the mechanism.
@property (nonatomic, readonly) NSString *localizedName;
/// The symbol name of an icon representing the mechanism.
@property (nonatomic, readonly) NSString *iconSystemName;

@end

NS_ASSUME_NONNULL_END
