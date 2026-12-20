#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The service that supplies a token for the current device.
API_AVAILABLE(ios(11.0), macos(10.15), tvos(11.0), watchos(9.0))
@interface DCDevice : NSObject
/// Returns the device token service.
@property (class, readonly) DCDevice *currentDevice;

/// Whether device token generation is available.
@property (getter=isSupported, readonly) BOOL supported;

/// Requests a token, completing with the token or a failure.
- (void)generateTokenWithCompletionHandler:(void (^)(NSData * _Nullable token, NSError * _Nullable error))completion;
@end

NS_ASSUME_NONNULL_END
