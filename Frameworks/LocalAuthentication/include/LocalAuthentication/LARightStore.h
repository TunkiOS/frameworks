#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class LAPersistedRight, LARight, LASecret;

/// Persistent storage for rights, keyed by identifier.
API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos)
@interface LARightStore: NSObject

/// The app's store.
@property (class, readonly) LARightStore *sharedStore;

/// Looks up a saved right.
- (void)rightForIdentifier:(NSString *)identifier completion:(void (NS_SWIFT_SENDABLE ^)(LAPersistedRight *_Nullable, NSError *_Nullable))handler;
/// Saves a right under the identifier.
- (void)saveRight:(LARight *)right identifier:(NSString *)identifier completion:(void (NS_SWIFT_SENDABLE ^)(LAPersistedRight *_Nullable, NSError *_Nullable))handler NS_SWIFT_NAME(saveRight(_:identifier:completion:));
/// Saves a right under the identifier, guarding the given secret.
- (void)saveRight:(LARight *)right identifier:(NSString *)identifier secret:(NSData *)secret completion:(void (NS_SWIFT_SENDABLE ^)(LAPersistedRight *_Nullable, NSError *_Nullable))handler NS_SWIFT_NAME(saveRight(_:identifier:secret:completion:));
/// Deletes a saved right.
- (void)removeRight:(LAPersistedRight *)right completion:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))handler NS_SWIFT_NAME(removeRight(_:completion:));
/// Deletes the right saved under the identifier.
- (void)removeRightForIdentifier:(NSString *)identifier completion:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))handler NS_SWIFT_NAME(removeRight(forIdentifier:completion:));
/// Deletes every saved right.
- (void)removeAllRightsWithCompletion:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))handler;

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
