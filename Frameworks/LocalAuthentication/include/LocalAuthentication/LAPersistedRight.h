#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LARight.h>

NS_ASSUME_NONNULL_BEGIN

@class LASecret, LAPrivateKey;

/// A right saved in the right store, with a key pair and a secret that it guards.
API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos)
@interface LAPersistedRight: LARight

/// The key pair guarded by the right.
@property (nonatomic, readonly) LAPrivateKey *key;
/// The secret guarded by the right.
@property (nonatomic, readonly) LASecret *secret;

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
