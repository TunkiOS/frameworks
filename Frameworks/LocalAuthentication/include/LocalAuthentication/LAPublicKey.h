#pragma once
#import <Foundation/Foundation.h>
#import <Security/SecKey.h>

NS_ASSUME_NONNULL_BEGIN

/// The public half of a key pair owned by a persisted right.
API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos)
@interface LAPublicKey: NSObject

/// Exports the key in its external representation.
- (void)exportBytesWithCompletion:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable, NSError *_Nullable))handler NS_SWIFT_ASYNC_NAME(getter:bytes());
/// Encrypts data with the key.
- (void)encryptData:(NSData *)data secKeyAlgorithm:(SecKeyAlgorithm)algorithm completion:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable, NSError *_Nullable))handler NS_SWIFT_NAME(encrypt(_:algorithm:completion:));
/// Reports whether the key supports encryption with the algorithm.
- (BOOL)canEncryptUsingSecKeyAlgorithm:(SecKeyAlgorithm)algorithm NS_SWIFT_NAME(canEncrypt(using:));
/// Checks a signature over the data.
- (void)verifyData:(NSData *)signedData signature:(NSData *)signature secKeyAlgorithm:(SecKeyAlgorithm)algorithm completion:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable))handler
#pragma push_macro("verify")
#undef verify
NS_SWIFT_NAME(verify(_:signature:algorithm:completion:));
#pragma pop_macro("verify")
/// Reports whether the key supports signature verification with the algorithm.
- (BOOL)canVerifyUsingSecKeyAlgorithm:(SecKeyAlgorithm)algorithm NS_SWIFT_NAME(canVerify(using:));

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
